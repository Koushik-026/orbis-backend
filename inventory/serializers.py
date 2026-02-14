from rest_framework import serializers
from .models import Venture, Plot

class PlotSerializer(serializers.ModelSerializer):
    class Meta:
        model = Plot
        fields = '__all__'  # Send everything (Price, Size, Status, Map Pin)

class VentureSerializer(serializers.ModelSerializer):
    # We want to see how many plots are available in this venture
    available_plots = serializers.SerializerMethodField()

    class Meta:
        model = Venture
        fields = ['id', 'name', 'location', 'layout_image', 'brochure', 'available_plots']

    def get_available_plots(self, obj):
        # Count how many plots have status='AVAILABLE'
        return obj.plots.filter(status='AVAILABLE').count()