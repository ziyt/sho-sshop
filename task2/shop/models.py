from django.db import models
from .database import calculate_price, MONTH_START, ORDER_DATE, RESOURCES


class Category(models.Model):
    category_id = models.AutoField(primary_key=True)
    category_name = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Categories'


class Manufacturer(models.Model):
    manufacturer_id = models.AutoField(primary_key=True)
    manufacturer_name = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Manufacturers'


class OrderItem(models.Model):
    order_item_id = models.AutoField(primary_key=True)
    order = models.ForeignKey('Order', models.DO_NOTHING, blank=True, null=True)
    stock_item = models.ForeignKey('StockItem', models.DO_NOTHING, blank=True, null=True)
    quantity = models.IntegerField(blank=True, null=True)
    unit_price = models.DecimalField(max_digits=12, decimal_places=2)

    class Meta:
        managed = False
        db_table = 'OrderItems'


class Order(models.Model):
    order_id = models.AutoField(primary_key=True)
    order_date = models.TextField(blank=True, null=True)
    user = models.ForeignKey('User', models.DO_NOTHING, blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Orders'


class Product(models.Model):
    product_id = models.AutoField(primary_key=True)
    sku = models.TextField(blank=True, null=True)
    product_name = models.TextField(blank=True, null=True)
    subcategory = models.ForeignKey('Subcategory', models.DO_NOTHING, blank=True, null=True)
    manufacturer = models.ForeignKey(Manufacturer, models.DO_NOTHING, blank=True, null=True)
    image_path = models.TextField(blank=True, null=True)
    description = models.TextField(blank=True, null=True)
    material = models.TextField(blank=True, null=True)
    base_price = models.DecimalField(max_digits=12, decimal_places=2)

    class Meta:
        managed = False
        db_table = 'Products'


    def __str__(self):
        return self.product_name

    @property
    def count(self):
        return sum(item.available_quantity for item in self.stockitem_set.all())

    @property
    def count_as_word(self):
        return 'много' if self.count > 5 else 'мало'

    @property
    def bg_class(self):
        return 'low-stock' if self.count <= 3 else 'sub-bg'

    @property
    def has_prev_month_orders(self):
        return OrderItem.objects.filter(
            stock_item__product=self,
            order__order_date__gte=MONTH_START.isoformat(),
            order__order_date__lt=ORDER_DATE.isoformat()
        ).exists()

    @property
    def price(self):
        return calculate_price(self.base_price, self.has_prev_month_orders)

    @property
    def image_file(self):
        if self.image_path and (RESOURCES / self.image_path).is_file():
            return self.image_path
        return 'picture.png'


class Role(models.Model):
    role_id = models.AutoField(primary_key=True)
    role_name = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Roles'


class StockItem(models.Model):
    stock_item_id = models.AutoField(primary_key=True)
    product = models.ForeignKey(Product, models.DO_NOTHING, blank=True, null=True)
    variant = models.ForeignKey('Variant', models.DO_NOTHING, blank=True, null=True)
    available_quantity = models.IntegerField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'StockItems'


class Subcategory(models.Model):
    subcategory_id = models.AutoField(primary_key=True)
    category = models.ForeignKey(Category, models.DO_NOTHING, blank=True, null=True)
    subcategory_name = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Subcategories'


class User(models.Model):
    user_id = models.AutoField(primary_key=True)
    last_name = models.TextField(blank=True, null=True)
    first_name = models.TextField(blank=True, null=True)
    patronymic = models.TextField(blank=True, null=True)
    login = models.TextField(blank=True, null=True)
    role = models.ForeignKey(Role, models.DO_NOTHING, blank=True, null=True)

    @property
    def full_name(self):
        return ' '.join(part for part in [self.last_name, self.first_name, self.patronymic] if part)

    @property
    def is_staff(self):
        return self.role.role_name in ('Менеджер', 'Администратор') if self.role else False

    @property
    def is_admin(self):
        return self.role.role_name == 'Администратор' if self.role else False

    class Meta:
        managed = False
        db_table = 'Users'


class Variant(models.Model):
    variant_id = models.AutoField(primary_key=True)
    variant_name = models.TextField(blank=True, null=True)

    class Meta:
        managed = False
        db_table = 'Variants'
