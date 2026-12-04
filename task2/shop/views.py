from django.shortcuts import render
from .models import Product


def main_view(request):
    products = Product.objects.select_related('manufacturer', 'subcategory__category').prefetch_related('stockitem_set').order_by('product_id')
    return render(request, 'main.html', {'products': products})
