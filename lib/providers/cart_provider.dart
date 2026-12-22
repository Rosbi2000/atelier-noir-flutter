import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get nombreArticles =>
      _items.fold(0, (total, item) => total + item.quantite);

  int get montantTotal =>
      _items.fold(0, (total, item) => total + item.sousTotal);

  String get montantTotalFormate => formaterFcfa(montantTotal);

  static String formaterFcfa(int montant) {
    final chaine = montant.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < chaine.length; i++) {
      final reste = chaine.length - i;
      if (i > 0 && reste % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(chaine[i]);
    }
    return '${buffer.toString()} FCFA';
  }

  /// Ajoute un produit ou incrémente sa quantité si même id + même taille.
  void ajouterProduit(Product product, String taille) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id && item.taille == taille,
    );

    if (index >= 0) {
      _items[index].quantite += 1;
    } else {
      _items.add(CartItem(product: product, taille: taille));
    }
    notifyListeners();
  }

  /// Augmente la quantité d'un article existant.
  void augmenterQuantite(String productId, String taille) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId && item.taille == taille,
    );
    if (index >= 0) {
      _items[index].quantite += 1;
      notifyListeners();
    }
  }

  /// Diminue la quantité ou supprime l'article si la quantité atteint 0.
  void diminuerQuantite(String productId, String taille) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId && item.taille == taille,
    );
    if (index < 0) return;

    if (_items[index].quantite > 1) {
      _items[index].quantite -= 1;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  /// Supprime complètement un article (produit + taille) du panier.
  void supprimerArticle(String productId, String taille) {
    _items.removeWhere(
      (item) => item.product.id == productId && item.taille == taille,
    );
    notifyListeners();
  }

  /// Vide entièrement le panier.
  void viderPanier() {
    _items.clear();
    notifyListeners();
  }
}