from django.urls import path
from . import views

urlpatterns = [
    path('profile/', views.get_my_profile, name='my-profile'),
    path('login/', views.login_user, name='login'),
]