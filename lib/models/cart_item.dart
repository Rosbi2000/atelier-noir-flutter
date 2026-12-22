import 'product.dart';

class CartItem {
  final Product product;
  final String taille;
  int quantite;

  CartItem({
    required this.product,
    required this.taille,
    this.quantite = 1,
  });

  int get sousTotal => product.prix * quantite;
}