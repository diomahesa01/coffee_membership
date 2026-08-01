import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../utils/formatters.dart';
import '../models/product_model.dart';
import '../models/cashier_category_model.dart';
import '../models/discount_model.dart';
import '../providers/cashier_provider.dart';

class CashierMenuManagementScreen extends ConsumerStatefulWidget {
  const CashierMenuManagementScreen({super.key});

  @override
  ConsumerState<CashierMenuManagementScreen> createState() =>
      _CashierMenuManagementScreenState();
}

class _CashierMenuManagementScreenState
    extends ConsumerState<CashierMenuManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Input Menu',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD4A04A),
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: const Color(0xFFD4A04A),
          unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
          labelStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle:
              GoogleFonts.dmSans(fontWeight: FontWeight.w400, fontSize: 12),
          tabs: const [
            Tab(text: 'Barang'),
            Tab(text: 'Kategori'),
            Tab(text: 'Diskon'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ProductsTab(),
          _CategoriesTab(),
          _DiscountsTab(),
        ],
      ),
    );
  }
}

class _ProductsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productService = ref.read(cashierProductProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: GestureDetector(
            onTap: () => _showAddProductSheet(context, ref, null),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text('Input Menu Baru',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: productService.getProducts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF3E2723)));
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Belum ada menu yang ditambahkan',
                          style: GoogleFonts.dmSans(
                              color: Colors.grey[500], fontSize: 14)),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final product =
                      CashierProduct.fromFirestore(data, docs[index].id);
                  return _ProductManageCard(
                    product: product,
                    onEdit: () => _showAddProductSheet(
                        context, ref, product),
                    onDelete: () => _confirmDeleteProduct(
                        context, ref, product),
                    onToggleAvailability: () => _confirmToggleAvailability(
                        context, ref, product),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showAddProductSheet(
      BuildContext context, WidgetRef ref, CashierProduct? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProductFormSheet(
        existing: existing,
        onSaved: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _confirmToggleAvailability(
      BuildContext context, WidgetRef ref, CashierProduct product) async {
    final willClose = product.tersedia;
    final title = willClose ? 'Tutup Menu ${product.nama}?' : 'Buka kembali menu ${product.nama}?';
    final content = willClose
        ? 'Menu ini tidak akan dapat ditambahkan ke pesanan baru sampai dibuka kembali.'
        : 'Menu ini akan tersedia kembali untuk dipesan.';
    final confirmLabel = willClose ? 'Tutup Menu' : 'Buka Menu';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(content, style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Batal', style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel,
                style: GoogleFonts.dmSans(
                    color: willClose ? Colors.red : Colors.green,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(cashierProductProvider).toggleAvailability(
            product.id,
            product.tersedia,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              willClose
                  ? '✓ Menu ${product.nama} berhasil ditutup.'
                  : '✓ Menu ${product.nama} tersedia kembali.',
              style: GoogleFonts.dmSans(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteProduct(
      BuildContext context, WidgetRef ref, CashierProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Menu',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(
            'Apakah Anda yakin ingin menghapus "${product.nama}"?',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Batal', style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(cashierProductProvider).deleteProduct(product.id);
    }
  }
}

class _ProductFormSheet extends ConsumerStatefulWidget {
  final CashierProduct? existing;
  final VoidCallback onSaved;

  const _ProductFormSheet({this.existing, required this.onSaved});

  @override
  ConsumerState<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends ConsumerState<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  String? _selectedCategory;
  String? _imageUrl;
  bool _isUploading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _nameController.text = widget.existing!.nama;
      _priceController.text = widget.existing!.harga.toString();
      _descController.text = widget.existing!.keterangan;
      _selectedCategory = widget.existing!.kategori;
      _imageUrl = widget.existing!.gambarUrl.isNotEmpty
          ? widget.existing!.gambarUrl
          : null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (picked == null) return;

    setState(() => _isUploading = true);
    try {
      final file = File(picked.path);
      final ref = FirebaseStorage.instance
          .ref('cashier/products/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      setState(() => _imageUrl = url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal mengupload gambar: $e',
                  style: GoogleFonts.dmSans())),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Silakan pilih kategori',
                style: GoogleFonts.dmSans())),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final service = ref.read(cashierProductProvider);
      final nama = _nameController.text.trim();
      final harga = int.tryParse(_priceController.text.trim()) ?? 0;

      if (widget.existing != null) {
        await service.updateProduct(
          id: widget.existing!.id,
          nama: nama,
          harga: harga,
          kategori: _selectedCategory!,
          keterangan: _descController.text.trim(),
          gambarUrl: _imageUrl ?? '',
        );
      } else {
        await service.addProduct(
          nama: nama,
          harga: harga,
          kategori: _selectedCategory!,
          keterangan: _descController.text.trim(),
          gambarUrl: _imageUrl ?? '',
        );
      }
      widget.onSaved();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal menyimpan data: $e',
                  style: GoogleFonts.dmSans())),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productService = ref.read(cashierProductProvider);
    final isEdit = widget.existing != null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Color(0xFFFDF6EE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isEdit ? 'Edit Menu' : 'Input Menu Baru',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723))),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        const Icon(Icons.close, color: Colors.grey, size: 20),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel('Nama Menu'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Nama menu wajib diisi' : null,
                      style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF3E2723)),
                      decoration: _inputDec('Contoh: Cappuccino'),
                    ),
                    const SizedBox(height: 18),
                    _FieldLabel('Harga'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Harga wajib diisi';
                        if (int.tryParse(v.trim()) == null) return 'Harga harus angka';
                        return null;
                      },
                      style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF3E2723)),
                      decoration: _inputDec('Rp').copyWith(
                        prefixText: 'Rp ',
                        prefixStyle: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3E2723)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _FieldLabel('Keterangan'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFF3E2723)),
                      decoration: _inputDec('Deskripsi menu (opsional)'),
                    ),
                    const SizedBox(height: 18),
                    _FieldLabel('Kategori'),
                    const SizedBox(height: 6),
                    StreamBuilder<QuerySnapshot>(
                      stream: productService.getCategories(),
                      builder: (context, snapshot) {
                        final List<String> categories = [];
                        if (snapshot.hasData) {
                          for (final doc in snapshot.data!.docs) {
                            final data = doc.data() as Map<String, dynamic>;
                            categories.add(data['name'] as String);
                          }
                          if (_selectedCategory != null &&
                              !categories.contains(_selectedCategory)) {
                            Future.microtask(() {
                              if (mounted) {
                                setState(() => _selectedCategory = null);
                              }
                            });
                          }
                        }
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButtonFormField<String>(
                              key: const ValueKey('category_dropdown'),
                              value: _selectedCategory,
                              hint: Text('Pilih Kategori',
                                  style: GoogleFonts.dmSans(
                                      color: Colors.grey[400], fontSize: 14)),
                              isExpanded: true,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: GoogleFonts.dmSans(
                                  fontSize: 14, color: const Color(0xFF3E2723)),
                              items: categories.map((cat) {
                                return DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat,
                                      style: GoogleFonts.dmSans(
                                          color: const Color(0xFF3E2723))),
                                );
                              }).toList(),
                              onChanged: (v) {
                                setState(() => _selectedCategory = v);
                              },
                              validator: (v) {
                                if (v == null) return 'Silakan pilih kategori';
                                return null;
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    _FieldLabel('Foto Menu'),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _isUploading ? null : _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.grey[300]!, style: BorderStyle.solid),
                        ),
                        child: _isUploading
                            ? const Center(
                                child: CircularProgressIndicator())
                            : _imageUrl != null
                                ? Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(13),
                                        child: Image.network(
                                          _imageUrl!,
                                          width: double.infinity,
                                          height: 140,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) =>
                                                  _uploadPlaceholder(),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: GestureDetector(
                                          onTap: () => setState(
                                              () => _imageUrl = null),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: Colors.black
                                                  .withValues(alpha: 0.5),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                                Icons.close,
                                                size: 16,
                                                color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : _uploadPlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: _isSaving ? null : _save,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                          ),
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF3E2723)
                                  .withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isSaving)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            else ...[
                              Icon(
                                  widget.existing != null
                                      ? Icons.save_rounded
                                      : Icons.add_circle_outline,
                                  color: Colors.white,
                                  size: 20),
                              const SizedBox(width: 8),
                              Text(
                                  widget.existing != null
                                      ? 'Simpan Perubahan'
                                      : 'Simpan Menu',
                                  style: GoogleFonts.dmSans(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      fontSize: 15)),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: Colors.grey[300]),
        const SizedBox(height: 8),
        Text('Tambah Foto',
            style: GoogleFonts.dmSans(
                color: Colors.grey[500], fontSize: 13)),
      ],
    );
  }

  InputDecoration _inputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.dmSans(color: Colors.grey[400], fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3E2723)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.all(14),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: GoogleFonts.dmSans(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: const Color(0xFF3E2723)));
  }
}

class _ProductManageCard extends StatelessWidget {
  final CashierProduct product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleAvailability;

  const _ProductManageCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.tersedia;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  image: product.gambarUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(product.gambarUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: product.gambarUrl.isEmpty
                    ? Icon(Icons.coffee_rounded,
                        color: isAvailable
                            ? const Color(0xFF3E2723)
                            : Colors.grey[400],
                        size: 26)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.nama,
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: isAvailable
                                ? const Color(0xFF3E2723)
                                : Colors.grey[500])),
                    const SizedBox(height: 2),
                    Text(Formatters.currency(product.harga),
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: const Color(0xFFD4A04A))),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3E2723)
                                .withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(product.kategori,
                              style: GoogleFonts.dmSans(
                                  fontSize: 10,
                                  color: const Color(0xFF3E2723))),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? Colors.green[50]
                                : Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAvailable
                                    ? Icons.check_circle
                                    : Icons.remove_circle,
                                size: 10,
                                color: isAvailable
                                    ? Colors.green[700]
                                    : Colors.orange[700],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                                style: GoogleFonts.dmSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isAvailable
                                      ? Colors.green[700]
                                      : Colors.orange[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onToggleAvailability,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAvailable
                        ? Colors.orange[50]
                        : Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isAvailable ? 'Tutup Menu' : 'Buka Menu',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isAvailable
                          ? Colors.orange[700]
                          : Colors.green[700],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.edit_outlined,
                      color: Color(0xFF3E2723), size: 18),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.delete_outline,
                      color: Colors.red[400], size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoriesTab extends ConsumerWidget {
  static const _colorOptions = [
    '#3E2723',
    '#C62828',
    '#1565C0',
    '#2E7D32',
    '#F9A825',
    '#6A1B9A',
    '#E65100',
    '#00838F',
    '#AD1457',
    '#37474F',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productService = ref.read(cashierProductProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: GestureDetector(
            onTap: () =>
                _showCategoryForm(context, ref, null),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text('Input Kategori Baru',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: productService.getCategories(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF3E2723)));
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.category_outlined,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Belum ada kategori yang dibuat',
                          style: GoogleFonts.dmSans(
                              color: Colors.grey[500], fontSize: 14)),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final cat =
                      CashierCategory.fromFirestore(data, docs[index].id);
                  return _CategoryCard(
                    category: cat,
                    onEdit: () =>
                        _showCategoryForm(context, ref, cat),
                    onDelete: () => _confirmDeleteCategory(
                        context, ref, cat),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showCategoryForm(
      BuildContext context, WidgetRef ref, CashierCategory? existing) {
    String name = existing?.name ?? '';
    String color = existing?.color ?? _colorOptions[0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF6EE),
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: null,
                ),
                Text(
                    existing != null
                        ? 'Edit Kategori'
                        : 'Input Kategori Baru',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723))),
                const SizedBox(height: 18),
                _FieldLabel('Nama Kategori'),
                const SizedBox(height: 6),
                TextField(
                  controller: TextEditingController(text: name),
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: const Color(0xFF3E2723)),
                  decoration: InputDecoration(
                    hintText: 'Contoh: Kopi',
                    hintStyle: GoogleFonts.dmSans(
                        color: Colors.grey[400], fontSize: 14),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  onChanged: (v) => name = v,
                ),
                const SizedBox(height: 18),
                _FieldLabel('Warna Kategori'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colorOptions.map((c) {
                    final isSelected = color == c;
                    return GestureDetector(
                      onTap: () => setDialogState(() => color = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _parseColor(c),
                          borderRadius: BorderRadius.circular(14),
                          border: isSelected
                              ? Border.all(
                                  color: Colors.white, width: 3)
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: _parseColor(c)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () async {
                    if (name.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                            content: Text('Nama kategori wajib diisi',
                                style: GoogleFonts.dmSans())),
                      );
                      return;
                    }
                    try {
                      if (existing != null) {
                        await ref
                            .read(cashierProductProvider)
                            .updateCategory(
                              id: existing.id,
                              name: name.trim(),
                              color: color,
                            );
                      } else {
                        await ref
                            .read(cashierProductProvider)
                            .addCategory(name.trim(), color);
                      }
                      Navigator.pop(ctx);
                    } catch (e) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                            content: Text('Gagal menyimpan: $e',
                                style: GoogleFonts.dmSans())),
                      );
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                            existing != null
                                ? Icons.save_rounded
                                : Icons.add_circle_outline,
                            color: Colors.white,
                            size: 20),
                        const SizedBox(width: 8),
                        Text(
                            existing != null
                                ? 'Simpan Perubahan'
                                : 'Simpan Kategori',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteCategory(
      BuildContext context, WidgetRef ref, CashierCategory category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Kategori',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(
            'Apakah Anda yakin ingin menghapus "${category.name}"?',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Batal', style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(cashierProductProvider).deleteCategory(category.id);
    }
  }

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}

class _CategoryCard extends StatelessWidget {
  final CashierCategory category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _parseColor(category.color);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.category_rounded,
                color: catColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(category.name,
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: const Color(0xFF3E2723))),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.edit_outlined,
                  color: Color(0xFF3E2723), size: 18),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.delete_outline,
                  color: Colors.red[400], size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscountsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discountService = ref.read(cashierDiscountProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: GestureDetector(
            onTap: () =>
                _showDiscountForm(context, ref, null),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text('Input Diskon Baru',
                      style: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: discountService.getDiscounts(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF3E2723)));
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.discount_outlined,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Belum ada diskon yang dibuat',
                          style: GoogleFonts.dmSans(
                              color: Colors.grey[500], fontSize: 14)),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final discount =
                      CashierDiscount.fromFirestore(data, docs[index].id);
                  return _DiscountCard(
                    discount: discount,
                    onEdit: () =>
                        _showDiscountForm(context, ref, discount),
                    onDelete: () => _confirmDeleteDiscount(
                        context, ref, discount),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showDiscountForm(
      BuildContext context, WidgetRef ref, CashierDiscount? existing) {
    String name = existing?.name ?? '';
    String percentage = existing?.percentage.toString() ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            decoration: const BoxDecoration(
              color: Color(0xFFFDF6EE),
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: null,
                ),
                Text(
                    existing != null
                        ? 'Edit Diskon'
                        : 'Input Diskon Baru',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF3E2723))),
                const SizedBox(height: 18),
                _FieldLabel('Nama Diskon'),
                const SizedBox(height: 6),
                TextField(
                  controller: TextEditingController(text: name),
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: const Color(0xFF3E2723)),
                  decoration: InputDecoration(
                    hintText: 'Contoh: Weekend Promo',
                    hintStyle: GoogleFonts.dmSans(
                        color: Colors.grey[400], fontSize: 14),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  onChanged: (v) => name = v,
                ),
                const SizedBox(height: 18),
                _FieldLabel('Nilai Diskon (%)'),
                const SizedBox(height: 6),
                TextField(
                  controller: TextEditingController(text: percentage),
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: const Color(0xFF3E2723)),
                  decoration: InputDecoration(
                    hintText: '10',
                    hintStyle: GoogleFonts.dmSans(
                        color: Colors.grey[400], fontSize: 14),
                    suffixText: '%',
                    suffixStyle: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E2723)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  onChanged: (v) => percentage = v,
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () async {
                    if (name.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                            content: Text('Nama diskon wajib diisi',
                                style: GoogleFonts.dmSans())),
                      );
                      return;
                    }
                    final pct = int.tryParse(percentage);
                    if (pct == null || pct <= 0 || pct > 100) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Nilai diskon harus angka 1-100',
                                style: GoogleFonts.dmSans())),
                      );
                      return;
                    }
                    try {
                      if (existing != null) {
                        await ref
                            .read(cashierDiscountProvider)
                            .updateDiscount(
                              id: existing.id,
                              name: name.trim(),
                              percentage: pct,
                            );
                      } else {
                        await ref
                            .read(cashierDiscountProvider)
                            .addDiscount(
                              name: name.trim(),
                              percentage: pct,
                            );
                      }
                      Navigator.pop(ctx);
                    } catch (e) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(
                            content: Text('Gagal menyimpan: $e',
                                style: GoogleFonts.dmSans())),
                      );
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3E2723), Color(0xFF5D4037)],
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                            existing != null
                                ? Icons.save_rounded
                                : Icons.add_circle_outline,
                            color: Colors.white,
                            size: 20),
                        const SizedBox(width: 8),
                        Text(
                            existing != null
                                ? 'Simpan Perubahan'
                                : 'Simpan Diskon',
                            style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteDiscount(
      BuildContext context, WidgetRef ref, CashierDiscount discount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Diskon',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Text(
            'Apakah Anda yakin ingin menghapus "${discount.name}"?',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                Text('Batal', style: GoogleFonts.dmSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus',
                style: GoogleFonts.dmSans(
                    color: Colors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(cashierDiscountProvider).deleteDiscount(discount.id);
    }
  }
}

class _DiscountCard extends StatelessWidget {
  final CashierDiscount discount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DiscountCard({
    required this.discount,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE65100).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.local_offer_rounded,
                color: Color(0xFFE65100), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(discount.name,
                    style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF3E2723))),
                const SizedBox(height: 2),
                Text('${discount.percentage}%',
                    style: GoogleFonts.playfairDisplay(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: const Color(0xFFE65100))),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF3E2723).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.edit_outlined,
                  color: Color(0xFF3E2723), size: 18),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.delete_outline,
                  color: Colors.red[400], size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
