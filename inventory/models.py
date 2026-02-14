from django.db import models
from users.models import Organization  # We need to link everything to a company

class Venture(models.Model):
    organization = models.ForeignKey(Organization, on_delete=models.CASCADE, related_name='ventures')
    name = models.CharField(max_length=255)
    location = models.CharField(max_length=255)  # e.g., "Hyderabad, Ghatkesar"
    layout_image = models.ImageField(upload_to='venture_layouts/', blank=True, null=True)
    brochure = models.FileField(upload_to='venture_docs/', blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.name} ({self.organization.name})"

class Plot(models.Model):
    STATUS_CHOICES = [
        ('AVAILABLE', 'Available'),
        ('BLOCKED', 'Blocked'),
        ('BOOKED', 'Booked'),
        ('SOLD', 'Sold'),
    ]

    venture = models.ForeignKey(Venture, on_delete=models.CASCADE, related_name='plots')
    plot_number = models.CharField(max_length=50)  # e.g., "A-101"
    size_sqft = models.FloatField()
    base_price = models.DecimalField(max_digits=12, decimal_places=2)  # e.g., 5000000.00
    
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='AVAILABLE')
    
    # Precise Google Map Pin for this specific plot
    latitude = models.FloatField(blank=True, null=True)
    longitude = models.FloatField(blank=True, null=True)

    def __str__(self):
        return f"{self.plot_number} - {self.venture.name}"