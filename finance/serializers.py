from rest_framework import serializers
from .models import Booking, Payment
from inventory.serializers import PlotSerializer

class PaymentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Payment
        fields = '__all__'

class BookingSerializer(serializers.ModelSerializer):
    # We want to see full plot details (Name, Size), not just the ID "14"
    plot = PlotSerializer(read_only=True)
    
    class Meta:
        model = Booking
        fields = '__all__'

# Add this at the bottom of finance/serializers.py
class CreateBookingSerializer(serializers.ModelSerializer):
    class Meta:
        model = Booking
        fields = '__all__'