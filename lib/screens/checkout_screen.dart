import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/supabase_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final SupabaseService _supabaseService = SupabaseService();

  static const List<String> _modesPaiement = [
    'Paiement à la livraison',
    'Orange Money',
    'Moov Money',
  ];

  String _modePaiementSelectionne = _modesPaiement.first;
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }

  Future<void> _confirmerCommande() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      await _supabaseService.createOrder(
        clientNom: _nomController.text,
        clientTelephone: _telephoneController.text,
        adresseLivraison: _adresseController.text,
        modePaiement: _modePaiementSelectionne,
        montantTotal: cart.montantTotal,
        articles: cart.items,
      );

      if (!mounted) return;

      cart.viderPanier();

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Commande enregistrée avec succès ! Merci pour votre achat.',
            ),
            backgroundColor: Color(0xFF09090B),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l’envoi : $e'),
            backgroundColor: const Color(0xFF09090B),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF52525B),
      ),
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFFA1A1AA),
      ),
      filled: true,
      fillColor: const Color(0xFFFAFAFA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE4E4E7)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF09090B), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB91C1C)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB91C1C), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('FINALISER LA COMMANDE'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Récapitulatif montant
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE4E4E7)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL À PAYER',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                            color: Color(0xFF71717A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${cart.nombreArticles} article${cart.nombreArticles > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF52525B),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      cart.montantTotalFormate,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF09090B),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),
              const Text(
                'Coordonnées de livraison',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF09090B),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _nomController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  label: 'Nom complet',
                  hint: 'Ex : Aminata Ouédraogo',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Veuillez entrer votre nom complet';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _telephoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  label: 'Téléphone',
                  hint: 'Ex : +226 70 00 00 00',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 8) {
                    return 'Veuillez entrer un numéro de téléphone valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _adresseController,
                textInputAction: TextInputAction.done,
                maxLines: 2,
                decoration: _inputDecoration(
                  label: 'Ville / Quartier de livraison',
                  hint: 'Ex : Ouagadougou, Ouaga 2000',
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 4) {
                    return 'Veuillez préciser la ville et le quartier';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),
              const Text(
                'Mode de paiement',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF09090B),
                ),
              ),
              const SizedBox(height: 12),

              ..._modesPaiement.map((mode) {
                final isSelected = mode == _modePaiementSelectionne;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: _isLoading
                        ? null
                        : () {
                            setState(() => _modePaiementSelectionne = mode);
                          },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF09090B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF09090B)
                              : const Color(0xFFE4E4E7),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 20,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF71717A),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              mode,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF09090B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFE4E4E7), width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmerCommande,
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Confirmer la commande'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}