from rest_framework import serializers
from .models import User, Organization

class OrganizationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Organization
        fields = ['id', 'name', 'logo', 'address']

class UserSerializer(serializers.ModelSerializer):
    # We want to see the full organization details, not just the ID
    organization = OrganizationSerializer(read_only=True)

    class Meta:
        model = User
        fields = ['id', 'phone_number', 'role', 'profile_photo', 'organization', 'is_active']