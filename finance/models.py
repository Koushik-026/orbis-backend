from django.db import models
from users.models import User
from inventory.models import Plot

class Booking(models.Model):
    STATUS_CHOICES = [
        ('PENDING', 'Pending Approval'),
        ('CONFIRMED', 'Confirmed'),
        ('CANCELLED', 'Cancelled'),
    ]

    # Who, What, and When
    customer = models.ForeignKey(User, on_delete=models.CASCADE, related_name='bookings_made')
    agent = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, related_name='bookings_sold')
    plot = models.OneToOneField(Plot, on_delete=models.CASCADE, related_name='booking_details') # One plot = One active booking
    
    # Financials
    total_amount = models.DecimalField(max_digits=12, decimal_places=2)
    booking_date = models.DateTimeField(auto_now_add=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='PENDING')
    
    # Unique Application Number (e.g., APP-2026-005)
    application_number = models.CharField(max_length=50, unique=True, blank=True)

    def save(self, *args, **kwargs):
        # Auto-generate Application Number if missing
        if not self.application_number:
            import uuid
            self.application_number = str(uuid.uuid4())[:8].upper()
        super().save(*args, **kwargs)

    def __str__(self):
        return f"Booking {self.application_number} - {self.plot}"

class Payment(models.Model):
    booking = models.ForeignKey(Booking, on_delete=models.CASCADE, related_name='payments')
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    payment_date = models.DateTimeField(auto_now_add=True)
    transaction_id = models.CharField(max_length=100, blank=True) # From UPI/Bank
    receipt_image = models.ImageField(upload_to='payment_receipts/', blank=True, null=True)

    def __str__(self):
        return f"₹{self.amount} for {self.booking.application_number}"