from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User, Organization

# 1. Register the Organization table
@admin.register(Organization)
class OrganizationAdmin(admin.ModelAdmin):
    list_display = ('name', 'is_active', 'created_at')
    search_fields = ('name',)

# 2. Register the User table (with special configuration for passwords)
@admin.register(User)
class CustomUserAdmin(UserAdmin):
    # We have to tell Django to order things by phone number, not username
    ordering = ('phone_number',)
    list_display = ('phone_number', 'role', 'organization', 'is_active')
    search_fields = ('phone_number', 'organization__name')
    
    # This part hides the "Username" field since we don't use it
    fieldsets = (
        (None, {'fields': ('phone_number', 'password')}),
        ('Personal info', {'fields': ('first_name', 'last_name', 'email', 'profile_photo')}),
        ('Permissions', {'fields': ('is_active', 'is_staff', 'is_superuser', 'groups', 'user_permissions')}),
        ('Important dates', {'fields': ('last_login', 'date_joined')}),
        ('SaaS Info', {'fields': ('role', 'organization', 'reports_to')}),
    )
    add_fieldsets = (
        (None, {
            'classes': ('wide',),
            'fields': ('phone_number', 'role', 'organization'),
        }),
    )