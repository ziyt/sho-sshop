import shutil
import sqlite3
import tempfile
import unittest
from decimal import Decimal
from pathlib import Path
from unittest.mock import patch

from django.conf import settings
from django.db import connection
from django.test import Client

from .database import calculate_price, create_order
from .models import Order, OrderItem, Product, StockItem


class ShopTests(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.db_path = Path(self.folder.name) / 'test.sqlite3'
        shutil.copy2(Path(settings.BASE_DIR) / 'db.sqlite3', self.db_path)
        connection.close()
        self.database = patch.dict(connection.settings_dict, {'NAME': self.db_path})
        self.database.start()
        self.client = Client()
        with sqlite3.connect(self.db_path) as db:
            db.execute('UPDATE StockItems SET available_quantity = 5 WHERE stock_item_id IN (5, 6)')
            db.execute("UPDATE Products SET product_name = 'Рюкзак Тест', description = 'Прочный туристический рюкзак' WHERE product_id = 2")

    def tearDown(self):
        connection.close()
        self.database.stop()
        self.folder.cleanup()

    def login(self, login='l.drozdova'):
        response = self.client.post('/login/', {'login': login})
        self.assertEqual(response.status_code, 302)

    def add(self, stock_id=5, quantity=1):
        return self.client.post('/products/2/', {'stock_id': stock_id, 'quantity': quantity})

    def test_guest_catalog_and_access(self):
        response = self.client.get('/')
        self.assertEqual(response.status_code, 200)
        self.assertNotContainsText(response, 'id="filters"')
        for url in ['/cart/', '/products/2/']:
            self.assertEqual(self.client.get(url).url, '/login/')

    def assertNotContainsText(self, response, text):
        self.assertNotIn(text, response.content.decode())

    def test_login_unknown_and_full_name(self):
        response = self.client.post('/login/', {'login': 'unknown'})
        self.assertIn('Логин не найден', response.content.decode())
        self.assertNotIn('user_id', self.client.session)
        self.login()
        response = self.client.get('/')
        self.assertIn('Дроздова', response.content.decode())
        self.assertIn('id="filters"', response.content.decode())
        self.client.post('/logout/')
        self.assertNotIn('user_id', self.client.session)

    def test_combined_search_category_sort(self):
        self.login()
        category = Product.objects.get(pk=2).subcategory.category_id
        response = self.client.get('/', {'q': 'ПРОЧНЫЙ', 'category': category, 'sort': 'price_desc'}, headers={'X-Requested-With': 'XMLHttpRequest'})
        self.assertIn('Рюкзак Тест', response.content.decode())
        self.assertNotContainsText(response, '<html')
        response = self.client.get('/', {'q': 'не существующий товар', 'category': category, 'sort': 'price_desc'})
        self.assertIn('Товары не найдены', response.content.decode())
        self.assertIn('value="price_desc" selected', response.content.decode())
        self.assertEqual(self.client.get('/', {'category': 'bad'}).status_code, 200)

    def test_sort_by_discounted_price(self):
        self.login()
        response = self.client.get('/', {'sort': 'price_desc'})
        products = response.context['products']
        prices = [p.price for p in products]
        self.assertEqual(prices, sorted(prices, reverse=True))

    def test_cart_update_remove_and_cancel_do_not_change_stock(self):
        self.login()
        self.add()
        self.client.post('/cart/', {'action': 'update', 'stock_id': 5, 'quantity': 3})
        self.assertEqual(self.client.session['cart'], {'5': 3})
        self.client.post('/cart/', {'action': 'remove', 'stock_id': 5})
        self.assertEqual(self.client.session['cart'], {})
        self.add()
        self.client.post('/cart/', {'action': 'clear'})
        self.assertEqual(self.client.session['cart'], {})
        self.assertEqual(StockItem.objects.get(pk=5).available_quantity, 5)

    def test_invalid_quantity_and_other_product_variant(self):
        self.login()
        for quantity in ['0', '-1', '1.5', 'text', '6']:
            self.assertEqual(self.add(quantity=quantity).status_code, 200)
            self.assertEqual(self.client.session.get('cart', {}), {})
        self.add(stock_id=1)
        self.assertEqual(self.client.session.get('cart', {}), {})
        self.add(quantity=4)
        self.add(quantity=2)
        self.assertEqual(self.client.session['cart'], {'5': 4})

    def test_checkout_saves_items_prices_date_and_stock_once(self):
        self.login()
        self.add(stock_id=5, quantity=2)
        self.add(stock_id=6, quantity=1)
        expected_price = Product.objects.get(pk=2).price
        count = Order.objects.count()
        response = self.client.post('/cart/', {'action': 'checkout'})
        self.assertEqual(response.status_code, 302)
        self.assertEqual(Order.objects.count(), count + 1)
        order = Order.objects.order_by('-order_id').first()
        self.assertEqual(order.user_id, 12)
        self.assertEqual(order.order_date, '2027-06-01')
        self.assertEqual(order.orderitem_set.count(), 2)
        self.assertEqual(order.orderitem_set.first().unit_price, expected_price)
        self.assertEqual(StockItem.objects.get(pk=5).available_quantity, 3)
        self.assertEqual(StockItem.objects.get(pk=6).available_quantity, 4)
        self.assertEqual(self.client.session['cart'], {})
        self.client.post('/cart/', {'action': 'checkout'})
        self.assertEqual(Order.objects.count(), count + 1)

    def test_checkout_rechecks_stock_and_rolls_back_whole_order(self):
        self.login()
        self.add(stock_id=5, quantity=2)
        self.add(stock_id=6, quantity=2)
        with sqlite3.connect(self.db_path) as db:
            db.execute('UPDATE StockItems SET available_quantity = 0 WHERE stock_item_id = 6')
        count = Order.objects.count()
        response = self.client.post('/cart/', {'action': 'checkout'})
        self.assertIn('Нет нужного количества', response.content.decode())
        self.assertEqual(Order.objects.count(), count)
        self.assertEqual(StockItem.objects.get(pk=5).available_quantity, 5)
        self.assertEqual(self.client.session['cart'], {'5': 2, '6': 2})

    def test_price_rounding_and_invalid_orders(self):
        self.assertEqual(calculate_price('10.01', False), Decimal('7.51'))
        self.assertEqual(calculate_price('10.01', True), Decimal('10.01'))
        for items in [[], [(5, 0)], [(5, -1)], [(5, 1.5)], [(5, 1000)]]:
            with self.assertRaises(ValueError):
                create_order(12, items, self.db_path)

    def test_csrf_required_for_changes(self):
        browser = Client(enforce_csrf_checks=True)
        self.assertEqual(browser.post('/login/', {'login': 'l.drozdova'}).status_code, 403)
        browser.get('/login/')
        token = browser.cookies['csrftoken'].value
        self.assertEqual(browser.post('/login/', {'login': 'l.drozdova', 'csrfmiddlewaretoken': token}).status_code, 302)
        self.assertEqual(browser.post('/products/2/', {'stock_id': 5, 'quantity': 1}).status_code, 403)
