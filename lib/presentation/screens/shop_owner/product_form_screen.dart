import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../domain/entities/product_entity.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/common/common_widgets.dart';
import '../../../data/datasources/remote/shop_remote_datasource.dart';
import '../../../services/storage_service.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final ProductEntity? product; // null = create, non-null = edit
  const ProductFormScreen({super.key, this.product});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  String? _selectedCategoryId;
  File? _imageFile;
  String? _existingImageUrl;
  bool _isAvailable = true;
  bool _isSaving = false;
  final _picker = ImagePicker();
  final _storage = StorageService();

  static const _categories = [
    ('grocery', 'Grocery'),
    ('fruits', 'Fruits'),
    ('vegetables', 'Vegetables'),
    ('medical', 'Medical'),
    ('bakery', 'Bakery'),
    ('hardware', 'Hardware'),
    ('electronics', 'Electronics'),
    ('general', 'General Store'),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toString();
      _stockCtrl.text = p.stockQuantity.toString();
      _unitCtrl.text = p.unit;
      _selectedCategoryId = p.categoryId;
      _existingImageUrl = p.imageUrl;
      _isAvailable = p.isAvailable;
    } else {
      _unitCtrl.text = 'piece';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(source: source, imageQuality: 80);
    if (xFile != null) setState(() => _imageFile = File(xFile.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }
    setState(() => _isSaving = true);
    try {
      String? imageUrl = _existingImageUrl;
      if (_imageFile != null) {
        imageUrl = await _storage.uploadImage(_imageFile!, 'products');
      }
      final ds = ref.read(shopRemoteDatasourceProvider);
      final shopAsync = ref.read(ownerShopProvider);
      final shop = shopAsync.value;
      if (shop == null) throw Exception('Shop not loaded');

      if (widget.product == null) {
        await ds.addProduct(shop.id, {
          'name': _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'price': double.parse(_priceCtrl.text),
          'stock_quantity': int.parse(_stockCtrl.text),
          'category_id': _selectedCategoryId,
          'unit': _unitCtrl.text.trim(),
          if (imageUrl != null) 'image_url': imageUrl,
        });
      } else {
        await ds.updateProduct(widget.product!.id, {
          'name': _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'price': double.parse(_priceCtrl.text),
          'stock_quantity': int.parse(_stockCtrl.text),
          'category_id': _selectedCategoryId,
          'unit': _unitCtrl.text.trim(),
          'is_available': _isAvailable,
          if (imageUrl != null) 'image_url': imageUrl,
        });
      }

      ref.invalidate(ownerProductsProvider(shop.id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.product == null
                ? 'Product added successfully!'
                : 'Product updated!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      appBar: GradientAppBar(title: isEdit ? 'Edit Product' : 'Add Product'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image picker
              Center(
                child: GestureDetector(
                  onTap: () => _showImageSourceSheet(),
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                          style: BorderStyle.solid),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        : _existingImageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(_existingImageUrl!,
                                    fit: BoxFit.cover),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_photo_alternate_rounded,
                                      color: AppColors.primary, size: 40),
                                  const SizedBox(height: 8),
                                  const Text('Add Photo',
                                      style: TextStyle(
                                          fontFamily: 'Outfit',
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  labelText: 'Product Name',
                  hintText: 'e.g. Basmati Rice 5kg',
                ),
                validator: (v) => Validators.required(v, 'Product name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.description_outlined),
                  labelText: 'Description',
                  hintText: 'Brief description...',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                        labelText: 'Price',
                        hintText: '0.00',
                      ),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.numbers_rounded),
                        labelText: 'Stock Qty',
                      ),
                      validator: (v) => Validators.required(v, 'Stock'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.straighten_rounded),
                  labelText: 'Unit',
                  hintText: 'e.g. kg, litre, piece, pack',
                ),
              ),
              const SizedBox(height: 16),
              // Category
              Text('Category',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final selected = _selectedCategoryId == cat.$1;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategoryId = cat.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat.$2,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.primary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (isEdit) ...[
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Available',
                      style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600)),
                  subtitle: const Text('Toggle product availability',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 12)),
                  value: _isAvailable,
                  activeColor: AppColors.success,
                  onChanged: (v) => setState(() => _isAvailable = v),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
              const SizedBox(height: 24),
              LoadingButton(
                label: isEdit ? 'Update Product' : 'Add Product',
                isLoading: _isSaving,
                onPressed: _save,
                icon: Icon(
                  isEdit ? Icons.save_rounded : Icons.add_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Image Source',
                style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.pop();
                      _pickImage(ImageSource.camera);
                    },
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.pop();
                      _pickImage(ImageSource.gallery);
                    },
                    icon: const Icon(Icons.photo_library_rounded),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
