# LoyerApp/urls.py
from django.urls import path
from .views import (
    # Authentification
    RegisterView, ProfileView, CustomTokenObtainPairView,
    LogoutView, RefreshTokenView,
    # Gestion des biens
    PropertyListCreateView, PropertyDetailView, MyPropertiesView,
    PropertyImageView, NearbyPropertiesView,
    # Favoris
    FavoriteListCreateView,
    FavoriteDeleteView,  # ← AJOUTEZ CETTE LIGNE
    # Contact
    ContactCreateView, MyMessagesView, MarkMessageReadView
)

urlpatterns = [
    # ========== AUTHENTIFICATION ==========
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', CustomTokenObtainPairView.as_view(), name='login'),
    path('refresh/', RefreshTokenView.as_view(), name='refresh'),
    path('profile/', ProfileView.as_view(), name='profile'),
    path('logout/', LogoutView.as_view(), name='logout'),
    
    # ========== GESTION DES BIENS ==========
    path('properties/', PropertyListCreateView.as_view(), name='property-list'),
    path('properties/<int:pk>/', PropertyDetailView.as_view(), name='property-detail'),
    path('my-properties/', MyPropertiesView.as_view(), name='my-properties'),
    path('properties/<int:property_id>/images/', PropertyImageView.as_view(), name='property-images'),
    path('properties/nearby/', NearbyPropertiesView.as_view(), name='nearby-properties'),
    
    # ========== FAVORIS ==========
    path('favorites/', FavoriteListCreateView.as_view(), name='favorites'),
    path('favorites/<int:property_id>/', FavoriteDeleteView.as_view(), name='favorite-delete'),  # ← MODIFIEZ ICI
    
    # ========== CONTACT ==========
    path('contacts/', ContactCreateView.as_view(), name='contact-create'),
    path('messages/', MyMessagesView.as_view(), name='my-messages'),
    path('messages/<int:message_id>/read/', MarkMessageReadView.as_view(), name='mark-read'),
]