import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/supabase_service.dart';
import 'add_product_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback? onCatalogChanged;

  const AdminDashboardScreen({
    super.key,
    this.onCatalogChanged,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const Color _inkBlack = Color(0xFF111111);
  static const Color _pageBg = Color(0xFFF8F9FA);
  static const Color _hairlineBorder = Color(0xFFE4E4E7);

  final SupabaseService _supabaseService = SupabaseService();
  late Future<List<Map<String, dynamic>>> _ordersFuture;
  late Future<List<Product>> _productsFuture;
  String? _deletingProductId;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _supabaseService.getOrders();
    _productsFuture = _supabaseService.getProducts();
  }

  Future<void> _refreshOrders() async {
    setState(() {
      _ordersFuture = _supabaseService.getOrders();
    });
    await _ordersFuture;
  }

  Future<void> _refreshProducts() async {
    setState(() {
      _productsFuture = _supabaseService.getProducts();
    });
    await _productsFuture;
  }

  Future<void> _openAddProduct() async {
    await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(
        builder: (_) => const AddProductScreen(),
      ),
    );
    if (mounted) {
      await _refreshProducts();
      widget.onCatalogChanged?.call();
    }
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Supprimer ce vêtement ?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _inkBlack,
            ),
          ),
          content: Text(
            '« ${product.nom} » sera définitivement retiré du catalogue.',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF52525B),
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Annuler',
                style: TextStyle(color: Color(0xFF52525B)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingProductId = product.id);

    try {
      await _supabaseService.deleteProduct(product.id);
      if (!mounted) return;

      await _refreshProducts();
      widget.onCatalogChanged?.call();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('« ${product.nom} » supprimé.'),
          backgroundColor: _inkBlack,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la suppression : $error'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingProductId = null);
      }
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session administrateur fermée.'),
        backgroundColor: _inkBlack,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  String _formatOrderDate(dynamic rawDate) {
    if (rawDate == null) return '';
    final DateTime? parsed = DateTime.tryParse(rawDate.toString())?.toLocal();
    if (parsed == null) return '';
    final String day = parsed.day.toString().padLeft(2, '0');
    final String month = parsed.month.toString().padLeft(2, '0');
    final String hour = parsed.hour.toString().padLeft(2, '0');
    final String minute = parsed.minute.toString().padLeft(2, '0');
    return '$day/$month/${parsed.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _pageBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text('ESPACE ADMIN'),
          actions: [
            IconButton(
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
              tooltip: 'Se déconnecter',
            ),
          ],
          bottom: const TabBar(
            labelColor: _inkBlack,
            unselectedLabelColor: Color(0xFF71717A),
            indicatorColor: _inkBlack,
            indicatorWeight: 2.5,
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            tabs: [
              Tab(
                icon: Icon(Icons.receipt_long_outlined, size: 19),
                text: 'Commandes',
              ),
              Tab(
                icon: Icon(Icons.checkroom_outlined, size: 19),
                text: 'Catalogue',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrdersTab(),
            _buildCatalogTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: _inkBlack,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 40,
                    color: Color(0xFF71717A),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Impossible de charger les commandes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _inkBlack,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshOrders,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Map<String, dynamic>> orders = snapshot.data ?? [];

        return RefreshIndicator(
          color: _inkBlack,
          backgroundColor: Colors.white,
          onRefresh: _refreshOrders,
          child: orders.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(32),
                  children: const [
                    SizedBox(height: 80),
                    Icon(
                      Icons.inbox_outlined,
                      size: 44,
                      color: Color(0xFFA1A1AA),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Aucune commande enregistrée pour le moment.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF71717A),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final Map<String, dynamic> order = orders[index];
                    final String orderId = (order['id'] ?? '').toString();
                    final String clientNom =
                        (order['client_nom'] ?? 'Client').toString();
                    final String telephone =
                        (order['client_telephone'] ?? '').toString();
                    final String adresse =
                        (order['adresse_livraison'] ?? '').toString();
                    final String paiement =
                        (order['mode_paiement'] ?? '').toString();
                    final int montantTotal =
                        (order['montant_total'] as num?)?.toInt() ?? 0;
                    final String formattedDate =
                        _formatOrderDate(order['created_at']);

                    final List<dynamic> rawArticles = order['articles'] is List
                        ? order['articles'] as List<dynamic>
                        : const [];

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _hairlineBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Commande #$orderId',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF71717A),
                                      ),
                                    ),
                                    if (formattedDate.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF71717A),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (paiement.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F4F5),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: _hairlineBorder),
                                  ),
                                  child: Text(
                                    paiement,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _inkBlack,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _OrderInfoRow(
                            icon: Icons.person_outline,
                            text: clientNom,
                            isBold: true,
                          ),
                          if (telephone.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _OrderInfoRow(
                              icon: Icons.phone_outlined,
                              text: telephone,
                            ),
                          ],
                          if (adresse.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _OrderInfoRow(
                              icon: Icons.location_on_outlined,
                              text: adresse,
                            ),
                          ],
                          const SizedBox(height: 14),
                          const Divider(color: _hairlineBorder, height: 1),
                          const SizedBox(height: 12),
                          if (rawArticles.isEmpty)
                            const Text(
                              'Détail des articles indisponible',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF71717A),
                              ),
                            )
                          else
                            ...rawArticles.map((raw) {
                              final Map<String, dynamic> item = raw is Map
                                  ? Map<String, dynamic>.from(raw)
                                  : <String, dynamic>{};
                              final String nom =
                                  (item['nom'] ?? 'Article').toString();
                              final String taille =
                                  (item['taille'] ?? '-').toString();
                              final int quantite =
                                  (item['quantite'] as num?)?.toInt() ?? 1;
                              final int sousTotal =
                                  (item['sous_total'] as num?)?.toInt() ?? 0;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${quantite}x $nom (Taille $taille)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF27272A),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      CartProvider.formaterFcfa(sousTotal),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _inkBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          const SizedBox(height: 8),
                          const Divider(color: _hairlineBorder, height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Montant total',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF52525B),
                                ),
                              ),
                              Text(
                                CartProvider.formaterFcfa(montantTotal),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: _inkBlack,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildCatalogTab() {
    return Scaffold(
      backgroundColor: _pageBg,
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddProduct,
        backgroundColor: _inkBlack,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter un vêtement',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: _inkBlack,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Impossible de charger le catalogue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _inkBlack,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _refreshProducts,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<Product> products = snapshot.data ?? [];

          return RefreshIndicator(
            color: _inkBlack,
            backgroundColor: Colors.white,
            onRefresh: _refreshProducts,
            child: products.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: const [
                      SizedBox(height: 80),
                      Icon(
                        Icons.checkroom_outlined,
                        size: 44,
                        color: Color(0xFFA1A1AA),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Aucun vêtement dans le catalogue.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF71717A),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final Product product = products[index];
                      final bool isDeleting =
                          _deletingProductId == product.id;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _hairlineBorder),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 64,
                                height: 76,
                                color: const Color(0xFFF4F4F5),
                                child: Image.network(
                                  product.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.checkroom_outlined,
                                    color: Color(0xFF71717A),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.categorie,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF71717A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    product.nom,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _inkBlack,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.prixFormate,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: _inkBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            isDeleting
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFDC2626),
                                      ),
                                    ),
                                  )
                                : IconButton(
                                    onPressed: () =>
                                        _confirmDeleteProduct(product),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFDC2626),
                                    ),
                                    tooltip: 'Supprimer ce vêtement',
                                  ),
                          ],
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

class _OrderInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isBold;

  const _OrderInfoRow({
    required this.icon,
    required this.text,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF71717A),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold
                  ? const Color(0xFF111111)
                  : const Color(0xFF52525B),
            ),
          ),
        ),
      ],
    );
  }
}