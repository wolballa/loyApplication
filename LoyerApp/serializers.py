# LoyerApp/serializers.py
from rest_framework import serializers
from .models import User, Property, PropertyImage, Favorite, Contact

# ========== AUTHENTIFICATION ==========

class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=6)

    class Meta:
        model = User
        fields = ['id', 'email', 'username', 'password', 'phone']

    def create(self, validated_data):
        password = validated_data.pop('password')
        user = User.objects.create_user(
            email=validated_data['email'],
            username=validated_data['username'],
            password=password
        )
        user.phone = validated_data.get('phone', '')
        user.save()
        return user


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id', 'email', 'username', 'phone', 'avatar']


# ========== GESTION DES BIENS ==========

class PropertyImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = PropertyImage
        fields = ['id', 'image_url', 'is_main', 'created_at']


class PropertyListSerializer(serializers.ModelSerializer):
    """Sérializer pour la liste des biens"""
    main_image = serializers.SerializerMethodField()
    owner_name = serializers.CharField(source='owner.username', read_only=True)
    owner_avatar = serializers.CharField(source='owner.avatar', read_only=True)
    is_favorited = serializers.SerializerMethodField()
    
    class Meta:
        model = Property
        fields = [
            'id', 'title', 'price', 'address', 'city',
            'bedrooms', 'bathrooms', 'surface',
            'latitude', 'longitude', 'is_available',
            'main_image', 'owner_name', 'owner_avatar',
            'created_at', 'is_favorited'
        ]
    
    def get_main_image(self, obj):
        main_image = obj.images.filter(is_main=True).first()
        if main_image:
            return main_image.image_url
        first_image = obj.images.first()
        return first_image.image_url if first_image else None
    
    def get_is_favorited(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Favorite.objects.filter(user=request.user, property=obj).exists()
        return False


class PropertyDetailSerializer(serializers.ModelSerializer):
    """Sérializer pour le détail d'un bien"""
    images = PropertyImageSerializer(many=True, read_only=True)
    owner = UserSerializer(read_only=True)
    is_favorited = serializers.SerializerMethodField()
    
    class Meta:
        model = Property
        fields = [
            'id', 'owner', 'title', 'description', 'price',
            'latitude', 'longitude', 'address', 'city',
            'bedrooms', 'bathrooms', 'surface',
            'created_at', 'updated_at', 'is_available',
            'images', 'is_favorited'
        ]
    
    def get_is_favorited(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Favorite.objects.filter(user=request.user, property=obj).exists()
        return False


class PropertyCreateUpdateSerializer(serializers.ModelSerializer):
    """Sérializer pour la création et modification"""
    class Meta:
        model = Property
        fields = [
            'title', 'description', 'price',
            'latitude', 'longitude', 'address', 'city',
            'bedrooms', 'bathrooms', 'surface'
        ]
    
    def validate_price(self, value):
        if value <= 0:
            raise serializers.ValidationError("Le prix doit être supérieur à 0")
        return value


# ========== FAVORIS ==========

# LoyerApp/serializers.py

class FavoriteSerializer(serializers.ModelSerializer):
    property = PropertyListSerializer(read_only=True)
    property_id = serializers.IntegerField(write_only=True)
    
    class Meta:
        model = Favorite
        fields = ['id', 'property', 'property_id', 'created_at']
        read_only_fields = ['id', 'user', 'created_at']
    
    def create(self, validated_data):
        # Extraire property_id
        property_id = validated_data.pop('property_id')
        property_obj = Property.objects.get(id=property_id)
        
        # Récupérer l'utilisateur depuis le contexte
        user = self.context['request'].user
        
        # Créer le favori
        return Favorite.objects.create(
            user=user,
            property=property_obj,
            **validated_data
        )

# ========== CONTACT ==========

# LoyerApp/serializers.py

class ContactSerializer(serializers.ModelSerializer):
    property_title = serializers.CharField(source='property.title', read_only=True)
    sender_name = serializers.CharField(source='sender.username', read_only=True)
    receiver_name = serializers.CharField(source='receiver.username', read_only=True)
    
    class Meta:
        model = Contact
        fields = ['id', 'property', 'property_title', 'message', 
                  'sender', 'sender_name', 'receiver', 'receiver_name',
                  'created_at', 'is_read']
        read_only_fields = ['sender', 'receiver', 'created_at', 'is_read']
    
    def validate(self, data):
        property_obj = data['property']
        sender = self.context['request'].user
        receiver = property_obj.owner  # Le propriétaire du bien
        
        # Un utilisateur ne peut pas s'envoyer un message à lui-même
        if sender == receiver:
            raise serializers.ValidationError(
                "Vous ne pouvez pas envoyer un message à vous-même"
            )
        
        data['receiver'] = receiver
        return data