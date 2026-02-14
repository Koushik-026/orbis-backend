from django.urls import path
from . import views

urlpatterns = [
    path('bookings/', views.get_my_bookings, name='my-bookings'),
    path('bookings/create/', views.create_booking, name='create-booking'),
]