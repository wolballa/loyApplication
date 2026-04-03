# LoyerApp/admin.py
from django.contrib import admin
from .models import User, Property, PropertyImage, Favorite, Contact

@admin.register(User)
class UserAdmin(admin.ModelAdmin):
    list_display = ('email', 'username', 'phone', 'is_active', 'date_joined')
    search_fields = ('email', 'username')
    list_filter = ('is_active', 'is_staff')


@admin.register(Property)
class PropertyAdmin(admin.ModelAdmin):
    list_display = ('title', 'owner', 'price', 'city', 'is_available', 'created_at')
    search_fields = ('title', 'description', 'city')
    list_filter = ('is_available', 'city', 'created_at')


@admin.register(PropertyImage)
class PropertyImageAdmin(admin.ModelAdmin):
    list_display = ('property', 'is_main', 'created_at')


@admin.register(Favorite)
class FavoriteAdmin(admin.ModelAdmin):
    list_display = ('user', 'property', 'created_at')


@admin.register(Contact)
class ContactAdmin(admin.ModelAdmin):
    list_display = ('property', 'sender', 'receiver', 'is_read', 'created_at')
    list_filter = ('is_read', 'created_at')
