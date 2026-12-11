from django.urls import path
from shop import views

urlpatterns = [
    path('', views.main_view, name='main'),
    path('login/', views.login_view, name='login'),
    path('logout/', views.logout_view, name='logout'),
    path('products/<int:product_id>/', views.product_view, name='product'),
    path('cart/', views.cart_view, name='cart'),
    path('orders/', views.orders_view, name='orders'),
    path('orders/<int:order_id>/', views.order_view, name='order'),
    path('orders/<int:order_id>/delete/', views.order_delete_view, name='order_delete'),
    path('orders/<int:order_id>/date/', views.order_date_view, name='order_date'),
    path('orders/<int:order_id>/items/<int:item_id>/delete/', views.order_item_delete_view, name='order_item_delete'),
]
