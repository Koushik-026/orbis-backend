from django.contrib import admin
from .models import Venture, Plot

@admin.register(Venture)
class VentureAdmin(admin.ModelAdmin):
    list_display = ('name', 'organization', 'location')
    search_fields = ('name', 'organization__name')

@admin.register(Plot)
class PlotAdmin(admin.ModelAdmin):
    list_display = ('plot_number', 'venture', 'status', 'size_sqft', 'base_price')
    list_filter = ('status', 'venture')
    search_fields = ('plot_number',)