from django.db import models
from django.contrib.auth.models import AbstractUser
from django.utils.translation import gettext_lazy as _ 
from django.contrib.auth.base_user import BaseUserManager


# 1. The Organization (The Real Estate Company)
class Organization(models.Model):
    name = models.CharField(max_length=255, unique=True)
    logo = models.ImageField(upload_to='org_logos/', blank=True, null=True)
    address = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    is_active = models.BooleanField(default=True) # If false, no one from this company can log in

    def __str__(self):
        return self.name

class CustomUserManager(BaseUserManager):
    def create_user(self, phone_number, password=None, **extra_fields):
        if not phone_number:
            raise ValueError('The Phone Number must be set')
        user = self.model(phone_number=phone_number, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, phone_number, password=None, **extra_fields):
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        extra_fields.setdefault('is_active', True)

        if extra_fields.get('is_staff') is not True:
            raise ValueError('Superuser must have is_staff=True.')
        if extra_fields.get('is_superuser') is not True:
            raise ValueError('Superuser must have is_superuser=True.')

        return self.create_user(phone_number, password, **extra_fields)
# 2. The Custom User (Agent, Admin, or Customer)
class User(AbstractUser):
    # Roles
    ADMIN = 'ADMIN'
    AGENT = 'AGENT'
    CUSTOMER = 'CUSTOMER'
    
    ROLE_CHOICES = [
        (ADMIN, 'Admin'),
        (AGENT, 'Agent'),
        (CUSTOMER, 'Customer'),
    ]

    username = None  # We don't want a username, we want phone numbers!
    phone_number = models.CharField(max_length=15, unique=True)
    
    # Link every user to an Organization (SaaS Magic)
    organization = models.ForeignKey(
        Organization, 
        on_delete=models.CASCADE, 
        related_name='users',
        null=True,   # Superuser (You) won't belong to a specific org
        blank=True
    )
    
    role = models.CharField(max_length=10, choices=ROLE_CHOICES, default=CUSTOMER)
    profile_photo = models.ImageField(upload_to='profile_photos/', blank=True, null=True)
    
    # For Agents: Who is their Team Leader?
    reports_to = models.ForeignKey(
        'self', 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True, 
        related_name='team_members'
    )

    # Use phone number as the unique login ID
    USERNAME_FIELD = 'phone_number'
    REQUIRED_FIELDS = [] # No other fields required for superuser creation

    objects = CustomUserManager() #Default manager

    def __str__(self):
        return f"{self.phone_number} ({self.role})" 