from django.urls import path
from . import views

urlpatterns = [
    path('', views.inicio, name='inicio'),
    path('posiciones/', views.posiciones, name='posiciones'),
    path('jugador/', views.jugador, name='jugador'),
    path('partidos/', views.partidos, name='partidos'),
]
