from django.contrib.auth import authenticate
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated 
from rest_framework.response import Response
from .serializers import UserSerializer
from rest_framework.authtoken.models import Token 

# 1. Get My Profile (Requires Login)
@api_view(['GET'])
@permission_classes([IsAuthenticated])
def get_my_profile(request):
    # request.user is the person currently logged in
    serializer = UserSerializer(request.user)
    return Response(serializer.data)

# 2. Login User (Open to Everyone)
@api_view(['POST'])
@permission_classes([AllowAny]) 
def login_user(request):
    phone = request.data.get('phone_number')
    password = request.data.get('password')

    user = authenticate(username=phone, password=password)

    if user is not None:
        # 1. Get or Create the Token for this user
        token, created = Token.objects.get_or_create(user=user)

        # 2. Return Token + User Data
        serializer = UserSerializer(user)
        return Response({
            'status': 'success', 
            'token': token.key,      # <--- Sending the Key!
            'data': serializer.data
        })
    else:
        return Response({'status': 'error', 'message': 'Invalid phone or password'}, status=400)