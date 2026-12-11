from django.urls import path
from shop import views

urlpatterns = [
    path('', views.main_view, name='main'),
    path('login/', views.login_view, name='login'),
    path('logout/', views.logout_view, name='logout'),
    path('products/<int:product_id>/', views.product_view, name='product'),
    path('cart/', views.cart_view, name='cart'),
]
