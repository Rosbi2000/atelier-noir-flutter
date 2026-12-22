class Product {
  final String id;
  final String nom;
  final String categorie;
  final int prix; // En FCFA
  final String imageUrl;
  final List<String> tailles;
  final String description;

  const Product({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.prix,
    required this.imageUrl,
    required this.tailles,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawPrix = json['prix'];
    final int parsedPrix = rawPrix is num
        ? rawPrix.round()
        : int.tryParse('${rawPrix ?? 0}') ?? 0;

    final rawTailles = json['tailles'];
    final List<String> parsedTailles = rawTailles is List
        ? rawTailles.map((item) => item.toString()).toList()
        : const ['S', 'M', 'L', 'XL'];

    return Product(
      id: (json['id'] ?? '').toString(),
      nom: (json['nom'] ?? '').toString(),
      categorie: (json['categorie'] ?? '').toString(),
      prix: parsedPrix,
      imageUrl: (json['image_url'] ?? '').toString(),
      tailles: parsedTailles,
      description: (json['description'] ?? '').toString(),
    );
  }

  /// Formate le prix avec séparateur de milliers et devise FCFA.
  String get prixFormate {
    final chaine = prix.toString();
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

  /// Liste des catégories disponibles pour le filtrage.
  static const List<String> categories = [
    'Tous',
    'T-shirts',
    'Pantalons',
    'Chaussures',
    'Chemises',
    'Robes',
    'Jupes',
  ];

  /// Catalogue statique de 6 vêtements variés (conservé en secours).
  static const List<Product> catalogue = [
    Product(
      id: 'prod-01',
      nom: 'T-shirt Oversize Coton Bio',
      categorie: 'T-shirts',
      prix: 12500,
      imageUrl:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'T-shirt coupe oversize en jersey épais 240 g/m² 100 % coton biologique. Col rond côtelé structuré et finitions soignées.',
    ),
    Product(
      id: 'prod-02',
      nom: 'Pantalon Chino Coupe Droite',
      categorie: 'Pantalons',
      prix: 24000,
      imageUrl:
          'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'Pantalon chino noir anthracite en sergé de coton stretch confortable. Coupe droite intemporelle avec plis marqués.',
    ),
    Product(
      id: 'prod-03',
      nom: 'Baskets Minimalistes Cuir',
      categorie: 'Chaussures',
      prix: 45000,
      imageUrl:
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'Baskets basses monochromes en cuir pleine fleur grainé avec semelle en caoutchouc cousue. Légères et polyvalentes.',
    ),
    Product(
      id: 'prod-04',
      nom: 'Chemise Lin Col Mao',
      categorie: 'Chemises',
      prix: 22000,
      imageUrl:
          'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'Chemise respirante 100 % lin lavé avec col officier minimaliste et boutons en nacre naturelle.',
    ),
    Product(
      id: 'prod-05',
      nom: 'Robe Midi Structurée Noire',
      categorie: 'Robes',
      prix: 35000,
      imageUrl:
          'https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'Robe midi sans manches à coupe architecturale, taille cintrée et tombé fluide en crêpe mat infroissable.',
    ),
    Product(
      id: 'prod-06',
      nom: 'Jupe Plissée Taille Haute',
      categorie: 'Jupes',
      prix: 19500,
      imageUrl:
          'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?auto=format&fit=crop&w=800&q=80',
      tailles: ['S', 'M', 'L', 'XL'],
      description:
          'Jupe midi taille haute à plis couteau permanents. Ceinture structurée et tombé aérien.',
    ),
  ];
}