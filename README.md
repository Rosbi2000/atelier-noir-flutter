🛍️ Atelier Noir — Application Mobile E-Commerce (Flutter & Supabase)

Atelier Noir est une application mobile e-commerce minimaliste dédiée à la vente de vêtements et d'accessoires conçue avec Flutter et propulsée par Supabase.

✨ Fonctionnalités principales

Côté Client
* Catalogue dynamique & Responsive : Affichage adaptatif sur mobile, tablette et desktop (`SliverGridDelegateWithMaxCrossAxisExtent`).
* Recherche & Filtrage : Filtrage par catégories (T-shirts, Pantalons, Chemises, Robes, Jupes, Chaussures) et recherche instantanée par nom.
* Fiche produit détaillée : Sélection interactive des tailles (S, M, L, XL) et transitions animées (`Hero`).
* Panier intelligent : Gestion d'état réactive avec Provider (ajout, modification des quantités, calcul automatique en FCFA).
* Tunnel de commande : Formulaire de livraison validé avec choix du mode de paiement (Paiement à la livraison, Orange Money, Moov Money).

Côté Administrateur (Sécurisé)
* Authentification sécurisée : Connexion protégée par Supabase Auth.
* Sécurité des données (RLS) : Politiques *Row Level Security* garantissant que seul l'administrateur authentifié peut gérer le catalogue et consulter les commandes.
* Gestion du catalogue : Ajout de nouveaux articles avec upload d'images depuis la galerie vers Supabase Storage.

# 🛠️ Stack Technique
**Frontend :** Flutter (3.50.0) & Dart
**Gestion d'état :** Provider
**Backend / Base de données :** Supabase (PostgreSQL, Auth, Storage, RLS)

## 🚀 Installation en local

1. Cloner le dépôt :
   ```bash
   git clone https://github.com/Rosbi2000/atelier-noir-flutter.git
   ```
2. Installer les dépendances :
   ```bash
   flutter pub get
   ```
3. Configurer vos identifiants Supabase dans `lib/main.dart` et lancer l'application :
   ```bash
   flutter run
   ```
