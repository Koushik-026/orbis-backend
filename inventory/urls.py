from django.urls import path
from . import views

urlpatterns = [
    path('ventures/', views.get_ventures, name='all-ventures'),
    path('ventures/<int:venture_id>/plots/', views.get_plots, name='venture-plots'),
]