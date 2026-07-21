import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';

class QrisScannerScreen extends StatefulWidget {
  const QrisScannerScreen({super.key});

  @override
  State<QrisScannerScreen> createState() => _QrisScannerScreenState();
}

class _QrisScannerScreenState extends State<QrisScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final BarcodeCapture? barcode = await _controller.analyzeImage(
        image.path,
      );

      if (barcode != null && barcode.barcodes.isNotEmpty) {
        final String? rawValue = barcode.barcodes.first.rawValue;
        if (rawValue != null && mounted) {
          Navigator.pop(context, rawValue);
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QRIS tidak ditemukan di gambar ini.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PERHATIKAN BAGIAN INI ---
      appBar: AppBar(
        title: const Text('Scan QRIS Kasir'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        // Tombol galeri ditaruh di sini, di dalam actions:
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_rounded),
            onPressed:
                _pickFromGallery, // Ini memanggil fungsi untuk buka galeri
          ),
        ],
      ),
      // -----------------------------
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String? rawValue = barcodes.first.rawValue;
            if (rawValue != null) {
              Navigator.pop(context, rawValue);
            }
          }
        },
      ),
    );
  }
}
