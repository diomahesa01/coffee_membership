import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/menu_model.dart';
import '../../providers/menu_provider.dart';
import '../../services/menu_service.dart';
import '../../constants/admin_design.dart';

class AdminMenuScreen extends ConsumerStatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  ConsumerState<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends ConsumerState<AdminMenuScreen> {
  void _tampilTambah() {
    final namaC = TextEditingController();
    final hargaC = TextEditingController();
    final keteranganC = TextEditingController();
    String kategori = MenuModel.kategoriList.first;
    XFile? pickedImage;
    Uint8List? processedImageBytes;
    ImageFormat? imageFormat;
    Object? uploadError;
    String? uploadUrl;
    bool isSaving = false;
    double uploadProgress = 0;

    void resetState(StateSetter setDState) {
      setDState(() {
        isSaving = false;
        uploadProgress = 0;
        uploadError = null;
      });
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDState) {
          Future<void> handleSave() async {
            final nama = namaC.text.trim();
            final hargaStr = hargaC.text.trim();
            final keterangan = keteranganC.text.trim();

            if (nama.isEmpty) {
              _showError('Nama menu wajib diisi');
              return;
            }
            final harga = int.tryParse(hargaStr);
            if (harga == null || harga < 0) {
              _showError('Harga harus berupa angka yang valid');
              return;
            }

            setDState(() {
              isSaving = true;
              uploadError = null;
              uploadProgress = 0;
            });

            try {
              String gambarUrl = '';
              if (processedImageBytes != null && imageFormat != null) {
                gambarUrl = await ref
                    .read(menuServiceProvider)
                    .uploadGambar(
                      ProcessedImage(
                        bytes: processedImageBytes!,
                        format: imageFormat!,
                      ),
                      onProgress: (p) {
                        setDState(() => uploadProgress = p);
                      },
                    );
                setDState(() => uploadUrl = gambarUrl);
              }

              await ref.read(menuServiceProvider).tambahMenu(
                nama: nama,
                harga: harga,
                keterangan: keterangan,
                gambarUrl: gambarUrl,
                kategori: kategori,
              );

              if (ctx.mounted) {
                Navigator.pop(ctx);
                _showSuccess('Menu berhasil ditambahkan');
              }
            } on TimeoutException {
              setDState(() {
                isSaving = false;
                uploadError = 'Upload terlalu lama. Periksa koneksi internet dan coba lagi.';
              });
            } on FirebaseException catch (e) {
              setDState(() {
                isSaving = false;
                switch (e.code) {
                  case 'invalid-format':
                    uploadError = 'Format gambar tidak didukung. Gunakan PNG, JPG, JPEG, atau HEIC.';
                    break;
                  case 'too-large':
                    uploadError = 'Ukuran gambar masih terlalu besar. Silakan pilih gambar lain.';
                    break;
                  case 'permission-denied':
                    uploadError = 'Tidak memiliki izin untuk mengupload gambar. Hubungi administrator.';
                    break;
                  case 'unauthenticated':
                    uploadError = 'Sesi login telah berakhir. Silakan login ulang.';
                    break;
                  case 'object-not-found':
                    uploadError = 'File gambar tidak dapat dibaca. Silakan pilih gambar lain.';
                    break;
                  case 'upload-failed':
                    uploadError = 'Gagal mengupload gambar ke server. Coba lagi.';
                    break;
                  case 'quota-exceeded':
                    uploadError = 'Kapasitas penyimpanan penuh. Hubungi administrator.';
                    break;
                  case 'retry-limit-exceeded':
                    uploadError = 'Upload gagal setelah beberapa kali percobaan. Periksa koneksi dan coba lagi.';
                    break;
                  default:
                    uploadError = 'Gagal mengupload gambar ke server. (${e.code}) Coba lagi.';
                }
              });
            } on SocketException {
              setDState(() {
                isSaving = false;
                uploadError = 'Koneksi internet terputus. Periksa koneksi dan coba lagi.';
              });
            } on HttpException {
              setDState(() {
                isSaving = false;
                uploadError = 'Gagal terhubung ke server. Periksa koneksi internet dan coba lagi.';
              });
            } catch (e) {
              setDState(() {
                isSaving = false;
                uploadError = 'Terjadi kesalahan: ${e.toString()}';
              });
            }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
            ),
            title: Text(
              'Tambah Menu',
              style: AdminStyle.heading('md'),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: isSaving ? null : () async {
                      final image = await ref
                          .read(menuServiceProvider)
                          .pickGambar();
                      if (image != null) {
                        try {
                          final processed = await ref
                              .read(menuServiceProvider)
                              .prepareGambar(image);
                          setDState(() {
                            pickedImage = image;
                            processedImageBytes = processed.bytes;
                            imageFormat = processed.format;
                            uploadError = null;
                          });
                        } on FirebaseException catch (e) {
                          setDState(() {
                            pickedImage = null;
                            processedImageBytes = null;
                            imageFormat = null;
                            switch (e.code) {
                              case 'invalid-format':
                                uploadError = 'Format gambar tidak didukung. Gunakan PNG, JPG, JPEG, atau HEIC.';
                                break;
                              case 'too-large':
                                uploadError = 'Ukuran gambar masih terlalu besar. Silakan pilih gambar lain.';
                                break;
                              default:
                                uploadError = 'File gambar tidak dapat dibaca. Silakan pilih gambar lain.';
                            }
                          });
                        } catch (_) {
                          setDState(() {
                            pickedImage = null;
                            processedImageBytes = null;
                            imageFormat = null;
                            uploadError = 'File gambar tidak dapat dibaca. Silakan pilih gambar lain.';
                          });
                        }
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        color: AdminStyle.divider.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                        border: Border.all(
                          color: processedImageBytes != null
                              ? AdminStyle.success
                              : AdminStyle.divider,
                        ),
                      ),
                      child: processedImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(AdminStyle.inputRadius - 1),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.memory(
                                    processedImageBytes!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.broken_image,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: GestureDetector(
                                      onTap: isSaving ? null : () {
                                        setDState(() {
                                          pickedImage = null;
                                          processedImageBytes = null;
                                          imageFormat = null;
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 36,
                                  color: AdminStyle.muted,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tap untuk pilih foto menu',
                                  style: GoogleFonts.poppins(
                                    color: AdminStyle.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: namaC,
                    enabled: !isSaving,
                    decoration: InputDecoration(
                      labelText: 'Nama Menu',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                      ),
                      prefixIcon: const Icon(Icons.coffee_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: hargaC,
                    enabled: !isSaving,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Harga',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                      ),
                      prefixIcon: const Icon(Icons.monetization_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: keteranganC,
                    enabled: !isSaving,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Keterangan Menu',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                      ),
                      prefixIcon: const Icon(Icons.description_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  IgnorePointer(
                    ignoring: isSaving,
                    child: DropdownButtonFormField<String>(
                      initialValue: kategori,
                      decoration: InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminStyle.inputRadius),
                        ),
                        prefixIcon: const Icon(Icons.category_outlined),
                      ),
                      items: MenuModel.kategoriList
                          .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                          .toList(),
                      onChanged: (v) => setDState(() => kategori = v ?? MenuModel.kategoriList.first),
                    ),
                  ),
                  if (isSaving && processedImageBytes != null) ...[
                    const SizedBox(height: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mengupload gambar... ${(uploadProgress * 100).toInt()}%',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AdminStyle.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: uploadProgress > 0 ? uploadProgress : null,
                            minHeight: 6,
                            backgroundColor: AdminStyle.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AdminStyle.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (uploadError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AdminStyle.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$uploadError',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: handleSave,
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('Coba Lagi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AdminStyle.error,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(ctx),
                child: Text(
                  'Batal',
                  style: GoogleFonts.poppins(
                    color: isSaving ? AdminStyle.muted : AdminStyle.error,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: isSaving ? null : handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminStyle.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AdminStyle.primary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
                  ),
                ),
                child: isSaving
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            pickedImage != null ? 'Menyimpan...' : 'Menyimpan...',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      )
                    : const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _hapusMenu(String id, String nama) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminStyle.cardRadius),
        ),
        title: const Text('Hapus Menu'),
        content: Text('Hapus "$nama"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminStyle.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminStyle.buttonRadius),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (konfirmasi == true && mounted) {
      await ref.read(menuServiceProvider).hapusMenu(id);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AdminStyle.error),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AdminStyle.success),
    );
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Kopi':
        return Icons.coffee_rounded;
      case 'Non-Kopi':
        return Icons.local_bar_rounded;
      case 'Makanan':
        return Icons.restaurant_rounded;
      case 'Pastry':
        return Icons.bakery_dining_rounded;
      default:
        return Icons.restaurant_menu_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilTambah,
        backgroundColor: AdminStyle.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.read(menuServiceProvider).getMenus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return AdminStyle.loadingState('Memuat menu...');
          }
          if (snapshot.hasError) {
            return AdminStyle.errorState(
              message: 'Gagal memuat data menu',
              onRetry: () => setState(() {}),
            );
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return AdminStyle.emptyState(
              icon: Icons.restaurant_menu_rounded,
              title: 'Belum Ada Menu',
              subtitle: 'Tekan tombol + untuk menambah menu baru',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final menu = MenuModel.fromMap(data, doc.id);
              final warnaKat = _warnaKategori(menu.kategori);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: AdminStyle.card(),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AdminStyle.smallRadius),
                        child: menu.gambarUrl.isNotEmpty
                            ? Image.network(
                                menu.gambarUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 56,
                                  height: 56,
                                  color: warnaKat.withValues(alpha: 0.1),
                                  child: Icon(
                                    _ikonKategori(menu.kategori),
                                    color: warnaKat,
                                    size: 28,
                                  ),
                                ),
                              )
                            : Container(
                                width: 56,
                                height: 56,
                                color: warnaKat.withValues(alpha: 0.1),
                                child: Icon(
                                  _ikonKategori(menu.kategori),
                                  color: warnaKat,
                                  size: 28,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              menu.nama,
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AdminStyle.darkText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: warnaKat.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    menu.kategori,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: warnaKat,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Rp${_formatHarga(menu.harga)}',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: AdminStyle.primary,
                                  ),
                                ),
                              ],
                            ),
                            if (menu.keterangan.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                menu.keterangan,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AdminStyle.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: AdminStyle.error,
                        onPressed: () => _hapusMenu(menu.id, menu.nama),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Kopi':
        return Colors.brown;
      case 'Non-Kopi':
        return Colors.teal;
      case 'Makanan':
        return Colors.orange;
      case 'Pastry':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
  }
}
