from django.urls import path
from shop.views import main_view

urlpatterns = [path('', main_view, name='main')]
