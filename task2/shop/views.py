import sqlite3
from functools import wraps

from django.conf import settings
from django.contrib import messages
from django.shortcuts import get_object_or_404, redirect, render
from django.views.decorators.http import require_POST

from .context_processors import current_user
from .database import create_order
from .models import Category, Product, StockItem, User


def user_required(view):
    @wraps(view)
    def wrapped(request, *args, **kwargs):
        if current_user(request) is None:
            messages.info(request, 'Для этого действия войдите по своему логину.')
            return redirect('login')
        return view(request, *args, **kwargs)
    return wrapped


def main_view(request):
    products = list(Product.objects.select_related(
        'manufacturer', 'subcategory__category'
    ).prefetch_related('stockitem_set').order_by('product_id'))
    categories = list(Category.objects.order_by('category_name'))
    search = ''
    category = ''
    sort = ''
    if current_user(request):
        search = request.GET.get('q', '').strip()
        category = request.GET.get('category', '')
        sort = request.GET.get('sort', '')
        if category in {str(c.pk) for c in categories}:
            products = [p for p in products if str(p.subcategory.category_id) == category]
        else:
            category = ''
        if search:
            query = search.casefold()
            products = [p for p in products if query in (
                (p.product_name or '') + ' ' + (p.description or '')
            ).casefold()]
        if sort in ('price_asc', 'price_desc'):
            products.sort(key=lambda product: product.price, reverse=sort == 'price_desc')
    template = '_catalog.html' if request.headers.get('X-Requested-With') == 'XMLHttpRequest' else 'main.html'
    return render(request, template, {
        'products': products, 'categories': categories,
        'search': search, 'category': category, 'sort': sort,
    })


def login_view(request):
    if request.method == 'POST':
        user = User.objects.filter(login=request.POST.get('login', '').strip()).first()
        if user:
            request.session.flush()
            request.session['user_id'] = user.pk
            return redirect('main')
        messages.error(request, 'Логин не найден. Введите логин из списка пользователей.')
    return render(request, 'login.html')


@require_POST
def logout_view(request):
    request.session.flush()
    return redirect('main')


@user_required
def product_view(request, product_id):
    product = get_object_or_404(Product.objects.select_related(
        'manufacturer', 'subcategory__category'
    ), pk=product_id)
    stocks = product.stockitem_set.select_related('variant').order_by('stock_item_id')
    if request.method == 'POST':
        try:
            stock_id = int(request.POST.get('stock_id', ''))
            quantity = int(request.POST.get('quantity', ''))
        except (ValueError, TypeError):
            messages.error(request, 'Выберите исполнение и введите целое количество.')
        else:
            stock = stocks.filter(pk=stock_id).first()
            cart = request.session.get('cart', {})
            total = cart.get(str(stock_id), 0) + quantity
            if quantity <= 0:
                messages.error(request, 'Укажите положительное целое количество.')
            elif stock is None or total > stock.available_quantity:
                messages.error(request, 'Недостаточно товара. Выберите доступное исполнение и количество с учётом корзины.')
            else:
                cart[str(stock_id)] = total
                request.session['cart'] = cart
                messages.success(request, 'Товар добавлен в корзину.')
                return redirect('cart')
    return render(request, 'product.html', {'product': product, 'stocks': stocks})


def cart_rows(request):
    rows = []
    total = 0
    cart = request.session.get('cart', {})
    stocks = StockItem.objects.filter(pk__in=cart).select_related('product', 'variant')
    for stock in stocks:
        quantity = cart[str(stock.pk)]
        price = stock.product.price
        subtotal = price * quantity
        total += subtotal
        rows.append({'stock': stock, 'quantity': quantity, 'price': price, 'subtotal': subtotal})
    return rows, total


@user_required
def cart_view(request):
    cart = request.session.get('cart', {})
    if request.method == 'POST':
        action = request.POST.get('action')
        try:
            if action == 'clear':
                cart = {}
            elif action == 'remove':
                cart.pop(request.POST.get('stock_id', ''), None)
            elif action == 'update':
                stock_id = request.POST.get('stock_id', '')
                try:
                    quantity = int(request.POST.get('quantity', ''))
                    stock = StockItem.objects.filter(pk=int(stock_id)).first()
                except (ValueError, TypeError):
                    raise ValueError('Введите целое количество товара.')
                if stock_id not in cart or stock is None or not 0 < quantity <= stock.available_quantity:
                    raise ValueError('Укажите целое количество от 1 до доступного остатка.')
                cart[stock_id] = quantity
            elif action == 'checkout':
                order_id = create_order(current_user(request).pk, [
                    (int(stock_id), quantity) for stock_id, quantity in cart.items()
                ], db_path=settings.DATABASES['default']['NAME'])
                cart = {}
                messages.success(request, f'Заказ № {order_id} оформлен. Остатки обновлены.')
            else:
                raise ValueError('Выберите действие в корзине.')
            request.session['cart'] = cart
            return redirect('cart')
        except ValueError as error:
            messages.error(request, str(error))
        except sqlite3.Error:
            messages.error(request, 'Не удалось сохранить заказ. Обновите страницу и повторите попытку.')
    rows, total = cart_rows(request)
    return render(request, 'cart.html', {'rows': rows, 'total': total})
