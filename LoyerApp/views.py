# LoyerApp/views.py
from rest_framework import generics, permissions, filters, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework_simplejwt.views import TokenObtainPairView
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model
from django.shortcuts import get_object_or_404
from django.db.models import Q
from .models import Property, PropertyImage, Favorite, Contact
from .serializers import (
    RegisterSerializer, UserSerializer,
    PropertyListSerializer, PropertyDetailSerializer,
    PropertyCreateUpdateSerializer, PropertyImageSerializer,
    FavoriteSerializer, ContactSerializer
)
from .permissions import IsOwnerOrReadOnly

User = get_user_model()


# ========== AUTHENTIFICATION ==========

class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = RegisterSerializer
    permission_classes = [permissions.AllowAny]


class ProfileView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        serializer = UserSerializer(request.user)
        return Response(serializer.data)
    
    def put(self, request):
        serializer = UserSerializer(request.user, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class CustomTokenObtainPairView(TokenObtainPairView):
    permission_classes = [permissions.AllowAny]
    
    def post(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        
        try:
            serializer.is_valid(raise_exception=True)
        except Exception:
            return Response(
                {"error": "Email ou mot de passe incorrect"},
                status=status.HTTP_401_UNAUTHORIZED
            )
        
        return Response({
            "access": serializer.validated_data['access'],
            "refresh": serializer.validated_data['refresh'],
            "user": UserSerializer(serializer.user).data
        })


class LogoutView(APIView):
    permission_classes = [permissions.IsAuthenticated]
    
    def post(self, request):
        try:
            refresh_token = request.data.get("refresh")
            if not refresh_token:
                return Response(
                    {"error": "Refresh token required"},
                    status=status.HTTP_400_BAD_REQUEST
                )
            token = RefreshToken(refresh_token)
            token.blacklist()
            return Response({"message": "Déconnexion réussie"}, status=status.HTTP_205_RESET_CONTENT)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)


class RefreshTokenView(APIView):
    permission_classes = [permissions.AllowAny]
    
    def post(self, request):
        refresh_token = request.data.get("refresh")
        if not refresh_token:
            return Response(
                {"error": "Refresh token required"},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        try:
            refresh = RefreshToken(refresh_token)
            return Response({
                "access": str(refresh.access_token),
                "message": "Token rafraîchi avec succès"
            })
        except Exception:
            return Response(
                {"error": "Refresh token invalide"},
                status=status.HTTP_401_UNAUTHORIZED
            )


# ========== GESTION DES BIENS ==========

class PropertyListCreateView(generics.ListCreateAPIView):
    """
    GET: Liste de tous les biens disponibles
    POST: Créer un nouveau bien (tout utilisateur authentifié peut publier)
    """
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [filters.SearchFilter, filters.OrderingFilter]
    search_fields = ['title', 'description', 'address', 'city']
    ordering_fields = ['price', 'created_at', 'bedrooms']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return PropertyCreateUpdateSerializer
        return PropertyListSerializer
    
    def get_serializer_context(self):
        context = super().get_serializer_context()
        context['request'] = self.request
        return context
    
    def get_queryset(self):
        queryset = Property.objects.filter(is_available=True)
        
        # Filtres
        min_price = self.request.query_params.get('min_price')
        max_price = self.request.query_params.get('max_price')
        bedrooms = self.request.query_params.get('bedrooms')
        city = self.request.query_params.get('city')
        
        if min_price:
            queryset = queryset.filter(price__gte=min_price)
        if max_price:
            queryset = queryset.filter(price__lte=max_price)
        if bedrooms:
            queryset = queryset.filter(bedrooms=bedrooms)
        if city:
            queryset = queryset.filter(city__icontains=city)
        
        return queryset
    
    def perform_create(self, serializer):
        # Tout utilisateur authentifié peut publier (comme Facebook)
        serializer.save(owner=self.request.user)


class PropertyDetailView(generics.RetrieveUpdateDestroyAPIView):
    """
    GET: Détail d'un bien
    PUT/PATCH: Modifier un bien (propriétaire uniquement)
    DELETE: Supprimer un bien (propriétaire uniquement)
    """
    queryset = Property.objects.all()
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]
    
    def get_serializer_class(self):
        if self.request.method in ['PUT', 'PATCH']:
            return PropertyCreateUpdateSerializer
        return PropertyDetailSerializer
    
    def get_serializer_context(self):
        context = super().get_serializer_context()
        context['request'] = self.request
        return context


class MyPropertiesView(generics.ListAPIView):
    """
    GET: Liste des biens de l'utilisateur connecté
    """
    serializer_class = PropertyListSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Property.objects.filter(owner=self.request.user)
    
    def get_serializer_context(self):
        context = super().get_serializer_context()
        context['request'] = self.request
        return context


class PropertyImageView(APIView):
    """
    POST: Ajouter une image à un bien
    DELETE: Supprimer une image
    """
    permission_classes = [permissions.IsAuthenticated]
    
    def post(self, request, property_id):
        property_obj = get_object_or_404(Property, id=property_id)
        
        if property_obj.owner != request.user:
            return Response(
                {"error": "Vous n'êtes pas le propriétaire de ce bien"},
                status=status.HTTP_403_FORBIDDEN
            )
        
        image_url = request.data.get('image_url')
        is_main = request.data.get('is_main', False)
        
        if not image_url:
            return Response(
                {"error": "L'URL de l'image est requise"},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        image = PropertyImage.objects.create(
            property=property_obj,
            image_url=image_url,
            is_main=is_main
        )
        
        serializer = PropertyImageSerializer(image)
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    
    def delete(self, request, property_id):
        image_id = request.data.get('image_id')
        if not image_id:
            return Response(
                {"error": "image_id requis"},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        image = get_object_or_404(PropertyImage, id=image_id, property_id=property_id)
        
        if image.property.owner != request.user:
            return Response(
                {"error": "Vous n'êtes pas autorisé"},
                status=status.HTTP_403_FORBIDDEN
            )
        
        image.delete()
        return Response({"message": "Image supprimée"}, status=status.HTTP_204_NO_CONTENT)


class NearbyPropertiesView(APIView):
    """
    GET: Biens à proximité géographique
    """
    permission_classes = [permissions.IsAuthenticated]
    
    def get(self, request):
        latitude = request.query_params.get('latitude')
        longitude = request.query_params.get('longitude')
        
        if not latitude or not longitude:
            return Response(
                {"error": "Latitude et longitude requises"},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        properties = Property.objects.filter(
            is_available=True,
            latitude__isnull=False,
            longitude__isnull=False
        )
        
        serializer = PropertyListSerializer(properties, many=True, context={'request': request})
        return Response(serializer.data)


# ========== FAVORIS ==========

# LoyerApp/views.py

# LoyerApp/views.py

class FavoriteListCreateView(generics.ListCreateAPIView):
    """
    GET: Liste des favoris de l'utilisateur
    POST: Ajouter un bien aux favoris
    """
    serializer_class = FavoriteSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Favorite.objects.filter(user=self.request.user)
    
    def get_serializer_context(self):
        context = super().get_serializer_context()
        context['request'] = self.request
        return context
    
    # Ou remplacez-la par :
    def perform_create(self, serializer):
        serializer.save()  # Ne passez PAS user ici

# LoyerApp/views.py - Ajoutez cette nouvelle vue

class FavoriteDeleteView(APIView):
    """
    DELETE: Supprimer un bien des favoris
    """
    permission_classes = [permissions.IsAuthenticated]
    
    def delete(self, request, property_id):
        favorite = Favorite.objects.filter(
            user=request.user,
            property_id=property_id
        ).first()
        
        if not favorite:
            return Response(
                {"error": "Bien non trouvé dans les favoris"},
                status=status.HTTP_404_NOT_FOUND
            )
        
        favorite.delete()
        return Response(
            {"message": "Bien retiré des favoris"},
            status=status.HTTP_204_NO_CONTENT
        )

# ========== CONTACT ==========

class ContactCreateView(generics.CreateAPIView):
    """
    POST: Envoyer un message au propriétaire du bien
    """
    serializer_class = ContactSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def perform_create(self, serializer):
        serializer.save(sender=self.request.user)


class MyMessagesView(generics.ListAPIView):
    """
    GET: Messages reçus et envoyés par l'utilisateur
    """
    serializer_class = ContactSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Contact.objects.filter(
            Q(sender=self.request.user) | Q(receiver=self.request.user)
        )


class MarkMessageReadView(APIView):
    """
    POST: Marquer un message comme lu
    """
    permission_classes = [permissions.IsAuthenticated]
    
    def post(self, request, message_id):
        message = get_object_or_404(Contact, id=message_id, receiver=request.user)
        message.is_read = True
        message.save()
        return Response({"message": "Message marqué comme lu"})