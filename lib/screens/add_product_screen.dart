import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';
import '../services/supabase_service.dart';

class AddProductScreen extends StatefulWidget {
  final VoidCallback? onProductPublished;

  const AddProductScreen({
    super.key,
    this.onProductPublished,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const Color _obsidian = Color(0xFF09090B);
  static const Color _softGray = Color(0xFFF4F4F5);
  static const Color _hairlineBorder = Color(0xFFE4E4E7);
  static const List<String> _vetementSizes = ['S', 'M', 'L', 'XL', 'XXL'];
  static const List<String> _chaussureSizes = [
    '38',
    '39',
    '40',
    '41',
    '42',
    '43',
    '44',
    '45',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final SupabaseService _supabaseService = SupabaseService();

  late final List<String> _categoriesDisponibles;
  late String _selectedCategorie;
  final Set<String> _selectedTailles = {};

  XFile? _selectedImage;
  Uint8List? _imageBytes;
  bool _isSubmitting = false;
  bool _showImageError = false;
  bool _showSizesError = false;

  bool get _isChaussures => _selectedCategorie.toLowerCase() == 'chaussures';

  List<String> get _taillesDisponibles =>
      _isChaussures ? _chaussureSizes : _vetementSizes;

  @override
  void initState() {
    super.initState();
    _categoriesDisponibles =
        Product.categories.where((c) => c != 'Tous').toList();
    _selectedCategorie = _categoriesDisponibles.first;
    _selectedTailles.addAll(
      _isChaussures ? const ['40', '41', '42'] : const ['M', 'L'],
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prixController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_isSubmitting) return;

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (picked == null) return;

    final Uint8List bytes = await picked.readAsBytes();
    if (!mounted) return;

    setState(() {
      _selectedImage = picked;
      _imageBytes = bytes;
      _showImageError = false;
    });
  }

  void _toggleTaille(String taille) {
    if (_isSubmitting) return;
    setState(() {
      if (_selectedTailles.contains(taille)) {
        _selectedTailles.remove(taille);
      } else {
        _selectedTailles.add(taille);
      }
      if (_selectedTailles.isNotEmpty) {
        _showSizesError = false;
      }
    });
  }

  Future<void> _submitProduct() async {
    if (_isSubmitting) return;

    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool hasImage = _selectedImage != null;
    final bool hasSizes = _selectedTailles.isNotEmpty;

    setState(() {
      _showImageError = !hasImage;
      _showSizesError = !hasSizes;
    });

    if (!formValid || !hasImage || !hasSizes) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final int prix = int.parse(_prixController.text.trim());
      final List<String> orderedTailles = _taillesDisponibles
          .where((taille) => _selectedTailles.contains(taille))
          .toList();

      await _supabaseService.addProduct(
        nom: _nomController.text,
        categorie: _selectedCategorie,
        prix: prix,
        tailles: orderedTailles,
        description: _descriptionController.text,
        image: _selectedImage!,
      );

      if (!mounted) return;

      widget.onProductPublished?.call();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement publié avec succès.'),
          backgroundColor: _obsidian,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la publication : $error'),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _signOut() async {
    if (_isSubmitting) return;

    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session administrateur fermée.'),
        backgroundColor: _obsidian,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop(false);
  }

  InputDecoration _inputDecoration({
    required String hintText,
    String? suffixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 14),
      suffixText: suffixText,
      suffixStyle: const TextStyle(
        color: _obsidian,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: _softGray,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _hairlineBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _hairlineBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _obsidian, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _obsidian,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOUVEAU VÊTEMENT'),
        actions: [
          IconButton(
            onPressed: _isSubmitting ? null : _signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ajouter un article au catalogue',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: _obsidian,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'La photo sera envoyée dans le bucket vetements et publiée en boutique.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF71717A),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Zone cliquable pour choisir une photo
                      _buildLabel('Photo du vêtement'),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 220,
                          width: double.infinity,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: _softGray,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _showImageError
                                  ? const Color(0xFFDC2626)
                                  : (_imageBytes != null
                                      ? _obsidian
                                      : _hairlineBorder),
                              width: _imageBytes != null ? 1.5 : 1,
                            ),
                          ),
                          child: _imageBytes != null
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.memory(
                                      _imageBytes!,
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      right: 12,
                                      bottom: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _obsidian.withValues(
                                            alpha: 0.88,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.photo_library_outlined,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Changer',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 38,
                                      color: _obsidian,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Choisir une photo depuis la galerie',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: _obsidian,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Formats JPG, PNG ou WEBP',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF71717A),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      if (_showImageError)
                        const Padding(
                          padding: EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            'Veuillez sélectionner une photo pour le vêtement.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),

                      const SizedBox(height: 18),
                      _buildLabel('Nom du vêtement'),
                      TextFormField(
                        controller: _nomController,
                        enabled: !_isSubmitting,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _inputDecoration(
                          hintText: 'Ex : Veste Minimaliste Coton',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir le nom du vêtement.';
                          }
                          if (value.trim().length < 2) {
                            return 'Le nom doit contenir au moins 2 caractères.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildLabel('Prix (en FCFA)'),
                      TextFormField(
                        controller: _prixController,
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _inputDecoration(
                          hintText: 'Ex : 18500',
                          suffixText: 'FCFA',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir un prix en FCFA.';
                          }
                          final int? parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Veuillez saisir un montant valide supérieur à 0.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildLabel('Catégorie'),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategorie,
                        decoration: _inputDecoration(
                          hintText: 'Sélectionner une catégorie',
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: _obsidian,
                        ),
                        dropdownColor: Colors.white,
                        items: _categoriesDisponibles
                            .map(
                              (categorie) => DropdownMenuItem<String>(
                                value: categorie,
                                child: Text(
                                  categorie,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: _obsidian,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                if (value == null ||
                                    value == _selectedCategorie) {
                                  return;
                                }
                                setState(() {
                                  final bool wasChaussures = _isChaussures;
                                  _selectedCategorie = value;
                                  final bool isNowChaussures = _isChaussures;

                                  if (wasChaussures != isNowChaussures) {
                                    _selectedTailles
                                      ..clear()
                                      ..addAll(
                                        isNowChaussures
                                            ? const ['40', '41', '42']
                                            : const ['M', 'L'],
                                      );
                                    _showSizesError = false;
                                  }
                                });
                              },
                      ),

                      const SizedBox(height: 18),
                      _buildLabel(
                        _isChaussures
                            ? 'Pointures disponibles'
                            : 'Tailles disponibles',
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _taillesDisponibles.map((taille) {
                          final bool isSelected =
                              _selectedTailles.contains(taille);
                          return InkWell(
                            onTap: () => _toggleTaille(taille),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              constraints: const BoxConstraints(
                                minWidth: 56,
                                minHeight: 44,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? _obsidian : _softGray,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _showSizesError
                                      ? const Color(0xFFDC2626)
                                      : (isSelected
                                          ? _obsidian
                                          : _hairlineBorder),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                    size: 16,
                                    color:
                                        isSelected ? Colors.white : _obsidian,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    taille,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          isSelected ? Colors.white : _obsidian,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      if (_showSizesError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Text(
                            _isChaussures
                                ? 'Sélectionnez au moins une pointure disponible.'
                                : 'Sélectionnez au moins une taille disponible.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),

                      const SizedBox(height: 18),
                      _buildLabel('Description'),
                      TextFormField(
                        controller: _descriptionController,
                        enabled: !_isSubmitting,
                        minLines: 4,
                        maxLines: 6,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _inputDecoration(
                          hintText:
                              'Matière, coupe, finitions et conseils d’entretien...',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez rédiger une description du vêtement.';
                          }
                          if (value.trim().length < 10) {
                            return 'La description doit contenir au moins 10 caractères.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bouton fixe de publication
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _hairlineBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _submitProduct,
                  style: FilledButton.styleFrom(
                    backgroundColor: _obsidian,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF52525B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Publication en cours...',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Publier le vêtement',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}