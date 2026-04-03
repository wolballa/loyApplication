# LoyerApp/permissions.py
from rest_framework import permissions

class IsOwnerOrReadOnly(permissions.BasePermission):
    """
    Permission personnalisée :
    - Lecture : tout le monde
    - Écriture : uniquement le propriétaire
    """
    
    def has_object_permission(self, request, view, obj):
        # Les méthodes de lecture sont autorisées pour tous
        if request.method in permissions.SAFE_METHODS:
            return True
        
        # Les méthodes d'écriture sont réservées au propriétaire
        return obj.owner == request.user