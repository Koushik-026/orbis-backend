from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from .models import Venture, Plot
from .serializers import VentureSerializer, PlotSerializer

# 1. Get All Ventures (Projects)
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_ventures(request):
    # Filter: Only show ventures belonging to the user's organization
    user_org = request.user.organization
    ventures = Venture.objects.filter(organization=user_org)
    serializer = VentureSerializer(ventures, many=True)
    return Response(serializer.data)

# 2. Get Plots for a specific Venture
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_plots(request, venture_id):
    try:
        # Get the venture and ensure it belongs to user's org
        user_org = request.user.organization
        venture = Venture.objects.get(id=venture_id, organization=user_org)
        
        # Get all plots inside it
        plots = Plot.objects.filter(venture=venture)
        serializer = PlotSerializer(plots, many=True)
        return Response(serializer.data)
        
    except Venture.DoesNotExist:
        return Response({"error": "Venture not found or access denied"}, status=404)