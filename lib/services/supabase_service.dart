import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Product>> getProducts() async {
    final List<dynamic> response = await _client
        .from('products')
        .select()
        .order('id', ascending: true);

    return response
        .map((json) => Product.fromJson(Map<String, dynamic>.from(json as Map)))
        .toList();
  }

  Future<void> addProduct({
    required String nom,
    required String categorie,
    required int prix,
    required List<String> tailles,
    required String description,
    required XFile image,
  }) async {
    final Uint8List imageBytes = await image.readAsBytes();
    final String extension = _extractImageExtension(image);
    final String contentType = _mimeTypeForExtension(extension);
    final String fileName =
        'prod_${DateTime.now().millisecondsSinceEpoch}.$extension';

    await _client.storage.from('vetements').uploadBinary(
          fileName,
          imageBytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: false,
          ),
        );

    final String publicImageUrl =
        _client.storage.from('vetements').getPublicUrl(fileName);

    await _client.from('products').insert({
      'nom': nom.trim(),
      'categorie': categorie,
      'prix': prix,
      'image_url': publicImageUrl,
      'tailles': tailles,
      'description': description.trim(),
    });
  }

  Future<void> deleteProduct(dynamic id) async {
    final Object productId =
        id is int ? id : (int.tryParse(id.toString()) ?? id.toString());

    await _client.from('products').delete().eq('id', productId);
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final List<dynamic> response = await _client
        .from('orders')
        .select()
        .order('created_at', ascending: false);

    return response
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
  }

  Future<void> createOrder({
    required String clientNom,
    required String clientTelephone,
    required String adresseLivraison,
    required String modePaiement,
    required int montantTotal,
    required List<CartItem> articles,
  }) async {
    final List<Map<String, dynamic>> articlesJson = articles
        .map(
          (item) => {
            'product_id': item.product.id,
            'nom': item.product.nom,
            'categorie': item.product.categorie,
            'taille': item.taille,
            'quantite': item.quantite,
            'prix_unitaire': item.product.prix,
            'sous_total': item.sousTotal,
          },
        )
        .toList();

    await _client.from('orders').insert({
      'client_nom': clientNom.trim(),
      'client_telephone': clientTelephone.trim(),
      'adresse_livraison': adresseLivraison.trim(),
      'mode_paiement': modePaiement,
      'montant_total': montantTotal,
      'articles': articlesJson,
    });
  }

  String _extractImageExtension(XFile image) {
    final String rawName = image.name.isNotEmpty ? image.name : image.path;
    final int dotIndex = rawName.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < rawName.length - 1) {
      final String ext = rawName.substring(dotIndex + 1).toLowerCase();
      if (const {'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
        return ext == 'jpeg' ? 'jpg' : ext;
      }
    }
    return 'jpg';
  }

  String _mimeTypeForExtension(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      default:
        return 'image/jpeg';
    }
  }
}