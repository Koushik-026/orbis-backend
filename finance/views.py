from .serializers import BookingSerializer, CreateBookingSerializer 
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from .models import Booking
from .serializers import BookingSerializer

@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_my_bookings(request):
    # If Admin -> Show ALL bookings
    if request.user.role == 'ADMIN':
        bookings = Booking.objects.all()
    # If Agent/Customer -> Show only THEIR bookings
    else:
        bookings = Booking.objects.filter(customer=request.user)
        
    serializer = BookingSerializer(bookings, many=True)
    return Response(serializer.data)

@api_view(['POST'])
@permission_classes([IsAuthenticated])
def create_booking(request):
    # 1. Copy the data sent from Flutter
    data = request.data.copy()
    
    # 2. Automatically set the "Customer" to the logged-in user
    data['customer'] = request.user.id
    
    # 3. Save the Booking
    serializer = CreateBookingSerializer(data=data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status=201) # 201 = Created Successfully
    else:
        return Response(serializer.errors, status=400) # 400 = Bad Data
    
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_my_bookings(request):
    # 1. Filter bookings where 'customer' is the logged-in User
    my_bookings = Booking.objects.filter(customer=request.user).order_by('-booking_date')
    
    # 2. We need a custom structure to send readable names, not just IDs
    data = []
    for booking in my_bookings:
        data.append({
            'id': booking.id,
            'application_number': booking.application_number,
            'venture_name': booking.plot.venture.name,   # Get Venture Name
            'plot_number': booking.plot.plot_number,     # Get Plot Number
            'total_amount': booking.total_amount,
            'status': booking.status,                    # e.g., 'Pending Approval'
            'date': booking.booking_date.strftime("%Y-%m-%d"),
        })
        
    return Response(data)