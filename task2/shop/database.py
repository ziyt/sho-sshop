import sqlite3
from datetime import date
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

FOLDER = Path(__file__).resolve().parent.parent
DATABASE = FOLDER / 'db.sqlite3'
RESOURCES = FOLDER / 'static'
ORDER_DATE = date(2027, 6, 1)
MONTH_START = date(2027, 5, 1)


def calculate_price(base_price, ordered_last_month):
    price = Decimal(str(base_price))
    if not ordered_last_month:
        price *= Decimal('0.75')
    return price.quantize(Decimal('0.01'), rounding=ROUND_HALF_UP)


def load_products(db_path=DATABASE):
    connection = sqlite3.connect(db_path)
    connection.row_factory = sqlite3.Row
    try:
        return connection.execute('''
            SELECT p.*, c.category_name, m.manufacturer_name,
                   COALESCE(SUM(s.available_quantity), 0) AS stock,
                   EXISTS (
                       SELECT 1
                       FROM OrderItems oi
                       JOIN Orders o ON o.order_id = oi.order_id
                       JOIN StockItems si ON si.stock_item_id = oi.stock_item_id
                       WHERE si.product_id = p.product_id
                         AND o.order_date >= ? AND o.order_date < ?
                   ) AS ordered_last_month
            FROM Products p
            JOIN Subcategories sub ON sub.subcategory_id = p.subcategory_id
            JOIN Categories c ON c.category_id = sub.category_id
            JOIN Manufacturers m ON m.manufacturer_id = p.manufacturer_id
            LEFT JOIN StockItems s ON s.product_id = p.product_id
            GROUP BY p.product_id
            ORDER BY p.product_id
        ''', (MONTH_START.isoformat(), ORDER_DATE.isoformat())).fetchall()
    finally:
        connection.close()


def create_order(user_id, items, db_path=DATABASE):
    """items — список пар (ID товарной позиции, количество)."""
    if not items:
        raise ValueError('В заказе нет товаров.')
    quantities = {}
    for stock_id, quantity in items:
        if type(stock_id) is not int or type(quantity) is not int or quantity <= 0:
            raise ValueError('Укажите товар и положительное целое количество.')
        quantities[stock_id] = quantities.get(stock_id, 0) + quantity

    connection = sqlite3.connect(db_path)
    try:
        connection.execute('PRAGMA foreign_keys = ON')
        # Остатки проверяются и изменяются в одной транзакции.
        connection.execute('BEGIN IMMEDIATE')
        if not connection.execute('SELECT 1 FROM Users WHERE user_id = ?', (user_id,)).fetchone():
            raise ValueError('Пользователь не найден.')
        products = {p['product_id']: p for p in load_products(db_path)}
        order_id = connection.execute(
            'INSERT INTO Orders (order_date, user_id) VALUES (?, ?)',
            (ORDER_DATE.isoformat(), user_id)
        ).lastrowid
        for stock_id, quantity in quantities.items():
            stock = connection.execute(
                'SELECT product_id, available_quantity FROM StockItems WHERE stock_item_id = ?',
                (stock_id,)
            ).fetchone()
            if stock is None or quantity > stock[1]:
                raise ValueError('Нет нужного количества товара на складе.')
            product = products[stock[0]]
            price = calculate_price(product['base_price'], product['ordered_last_month'])
            connection.execute(
                'INSERT INTO OrderItems (order_id, stock_item_id, quantity, unit_price) VALUES (?, ?, ?, ?)',
                (order_id, stock_id, quantity, float(price))
            )
            connection.execute(
                'UPDATE StockItems SET available_quantity = available_quantity - ? WHERE stock_item_id = ?',
                (quantity, stock_id)
            )
        connection.commit()
        return order_id
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()



def edit_order(order_id, action, db_path=DATABASE, item_id=None, new_date=None):
    connection = sqlite3.connect(db_path)
    try:
        connection.execute('PRAGMA foreign_keys = ON')
        connection.execute('BEGIN IMMEDIATE')
        if not connection.execute('SELECT 1 FROM Orders WHERE order_id = ?', (order_id,)).fetchone():
            raise ValueError('Заказ не найден. Обновите список заказов.')
        if action == 'date':
            try:
                value = date.fromisoformat(new_date).isoformat()
            except (ValueError, TypeError):
                raise ValueError('Укажите корректную дату заказа.')
            connection.execute('UPDATE Orders SET order_date = ? WHERE order_id = ?', (value, order_id))
        elif action in ('delete', 'remove_item'):
            query = 'SELECT stock_item_id, quantity FROM OrderItems WHERE order_id = ?'
            args = [order_id]
            if action == 'remove_item':
                query += ' AND order_item_id = ?'
                args.append(item_id)
            rows = connection.execute(query, args).fetchall()
            if action == 'remove_item' and not rows:
                raise ValueError('Позиция не найдена в этом заказе.')
            for stock_id, quantity in rows:
                connection.execute(
                    'UPDATE StockItems SET available_quantity = available_quantity + ? WHERE stock_item_id = ?',
                    (quantity, stock_id)
                )
            if action == 'delete':
                connection.execute('DELETE FROM OrderItems WHERE order_id = ?', (order_id,))
                connection.execute('DELETE FROM Orders WHERE order_id = ?', (order_id,))
            else:
                connection.execute('DELETE FROM OrderItems WHERE order_item_id = ? AND order_id = ?', (item_id, order_id))
        else:
            raise ValueError('Неизвестное действие с заказом.')
        connection.commit()
    except Exception:
        connection.rollback()
        raise
    finally:
        connection.close()
