from django.contrib import admin
from .models import Booking, Payment

@admin.register(Booking)
class BookingAdmin(admin.ModelAdmin):
    list_display = ('application_number', 'customer', 'plot', 'total_amount', 'status')
    list_filter = ('status', 'booking_date')
    search_fields = ('application_number', 'customer__phone_number')

@admin.register(Payment)
class PaymentAdmin(admin.ModelAdmin):
    list_display = ('booking', 'amount', 'payment_date', 'transaction_id')