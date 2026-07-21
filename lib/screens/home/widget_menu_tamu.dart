import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'guest_screen.dart';

class WidgetMenuTamu extends ConsumerStatefulWidget {
  const WidgetMenuTamu({super.key});

  @override
  ConsumerState<WidgetMenuTamu> createState() => _WidgetMenuTamuState();
}

class _WidgetMenuTamuState extends ConsumerState<WidgetMenuTamu> {
  String? kategoriTerpilih;
  
  // Controller dan State untuk Fitur Pencarian Aktif
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  // Data Kategori Utama
  final List<Map<String, dynamic>> daftarKategori = [
    {
      'nama': 'Kopi Berbasis Espresso',
      'deskripsi': 'Espresso, Latte, Americano, dan Macchiato pilihan.',
      'ikon': Icons.coffee_rounded,
      'jumlah': '3 Menu Tersedia',
      'gambar': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=500&auto=format&fit=crop',
    },
    {
      'nama': 'Non-Coffee Signature',
      'deskripsi': 'Matcha, Cokelat Premium, Artisan Tea, dan Mocktail segar.',
      'ikon': Icons.local_bar_rounded,
      'jumlah': '3 Menu Tersedia',
      'gambar': 'https://images.unsplash.com/photo-1536935338788-846bb9981813?q=80&w=500&auto=format&fit=crop',
    },
    {
      'nama': 'Pastry & Bakery',
      'deskripsi': 'Croissant hangat, Croffle renyah, dan Cake pendamping kopi.',
      'ikon': Icons.cake_rounded,
      'jumlah': '3 Menu Tersedia',
      'gambar': 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=500&auto=format&fit=crop',
    },
  ];

  // Data Item Menu Berdasarkan Kategori
  final Map<String, List<Map<String, dynamic>>> dataMenuPerKategori = {
    'Kopi Berbasis Espresso': [
      {
        'nama': 'Café Latte Premium',
        'harga': 'Rp 32.000',
        'desc': 'Perpaduan espresso house-blend dengan susu segar bertekstur lembut.',
        'gambar': 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Iced Americano',
        'harga': 'Rp 26.000',
        'desc': 'Double shot espresso dengan air murni dan es batu, sangat menyegarkan.',
        'gambar': 'https://images.unsplash.com/photo-1551033406-611cf9a28f67?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Caramel Macchiato',
        'harga': 'Rp 38.000',
        'desc': 'Espresso, sirup vanilla, susu cair, dengan toping saus caramel premium.',
        'gambar': 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?q=80&w=300&auto=format&fit=crop'
      },
    ],
    'Non-Coffee Signature': [
      {
        'nama': 'Uji Matcha Latte',
        'harga': 'Rp 35.000',
        'desc': 'Matcha murni asli Jepang berpadu dengan gurihnya susu segar.',
        'gambar': 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Dark Chocolate Artisan',
        'harga': 'Rp 34.000',
        'desc': 'Cokelat hitam premium dengan rasa bold, manis yang pas, dan sedikit pahit mewah.',
        'gambar': 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Summer Berry Mocktail',
        'harga': 'Rp 36.000',
        'desc': 'Racikan teh buah berry, sirup lemon, soda, dan daun mint segar.',
        'gambar': 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?q=80&w=300&auto=format&fit=crop'
      },
    ],
    'Pastry & Bakery': [
      {
        'nama': 'Butter Croissant',
        'harga': 'Rp 28.000',
        'desc': 'Pastry klasik Prancis yang renyah di luar, lembut dan buttery di dalam.',
        'gambar': 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Almond Croissant',
        'harga': 'Rp 35.000',
        'desc': 'Croissant dengan isian krim almond manis dan taburan kacang almond renyah.',
        'gambar': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=300&auto=format&fit=crop'
      },
      {
        'nama': 'Cinnamon Roll',
        'harga': 'Rp 30.000',
        'desc': 'Roti gulung kayu manis dengan lelehan cream cheese yang lumer.',
        'gambar': 'https://images.unsplash.com/photo-1509365465985-25d11c17e812?q=80&w=300&auto=format&fit=crop'
      },
    ],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi Logika untuk Memfilter Menu berdasarkan input pencarian
  List<Map<String, dynamic>> _dapatkanMenuTerfilter() {
    List<Map<String, dynamic>> menuTersedia = [];

    if (kategoriTerpilih == null) {
      // Jika di halaman utama, cari ke SEMUA kategori menu
      dataMenuPerKategori.forEach((key, value) {
        menuTersedia.addAll(value);
      });
    } else {
      // Jika di dalam kategori, hanya cari di kategori yang sedang dibuka
      menuTersedia = List.from(dataMenuPerKategori[kategoriTerpilih] ?? []);
    }

    if (_searchQuery.isEmpty) return menuTersedia;

    return menuTersedia.where((menu) {
      final namaMenu = menu['nama']!.toLowerCase();
      final deskripsiMenu = menu['desc']!.toLowerCase();
      final keyword = _searchQuery.toLowerCase();
      return namaMenu.contains(keyword) || deskripsiMenu.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GuestScreen.kGreen,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── HEADER SECTION ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 26, 24),
              child: Row(
                children: [
                  if (kategoriTerpilih != null) ...[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 22),
                      onPressed: () {
                        setState(() {
                          kategoriTerpilih = null;
                          _searchController.clear();
                          _searchQuery = ""; // Reset pencarian saat kembali
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                  ] else ...[
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kategoriTerpilih == null ? 'Eksplor Rasa Terbaik Kami' : 'Kategori Terpilih', 
                          style: GoogleFonts.dmSans(color: Colors.white.withValues(alpha: 0.6), fontSize: 13, letterSpacing: 0.5)
                        ),
                        const SizedBox(height: 4),
                        Text(
                          kategoriTerpilih ?? 'Buku Menu Digital', 
                          style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ─── CONTENT AREA (CREAM CONTAINER) ──────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: GuestScreen.kCream, 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40))
                ),
                child: Column(
                  children: [
                    // ─── PINNED REAL TEXTFIELD SEARCH BAR ────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: GuestScreen.kPaper,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value; // Update query secara realtime
                            });
                          },
                          style: GoogleFonts.dmSans(color: GuestScreen.kInk, fontSize: 14),
                          decoration: InputDecoration(
                            icon: Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 22),
                            hintText: kategoriTerpilih == null 
                                ? 'Cari kopi atau pastry favoritmu...' 
                                : 'Cari di kategori ini...',
                            hintStyle: GoogleFonts.dmSans(color: Colors.grey.shade400, fontSize: 14),
                            border: InputBorder.none,
                            // Tombol 'X' untuk menghapus teks pencarian dengan cepat
                            suffixIcon: _searchQuery.isNotEmpty 
                                ? GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _searchController.clear();
                                        _searchQuery = "";
                                      });
                                    },
                                    child: Icon(Icons.clear_rounded, color: Colors.grey.shade400, size: 20),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),

                    // ─── DYNAMIC SCROLL VIEW BODY ────────────────────────────
                    Expanded(
                      child: _buildKontenDinamis(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi Router Pemilih Komponen Konten
  Widget _buildKontenDinamis() {
    if (_searchQuery.isNotEmpty) {
      return _buildTampilanHasilCari();
    }
    return kategoriTerpilih == null 
        ? _buildTampilanKategori() 
        : _buildTampilanItemMenu();
  }

  // ─── 1. TAMPILAN DAFTAR KATEGORI UTAMA ───────────────────────────────────
  Widget _buildTampilanKategori() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      children: [
        Text('Kategori Menu', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
        const SizedBox(height: 16),
        ...daftarKategori.map((kat) {
          final namaKat = kat['nama'] as String;
          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: GuestScreen.kPaper, 
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 6)),
              ],
            ),
            child: InkWell(
              onTap: () {
                setState(() {
                  kategoriTerpilih = namaKat;
                });
              },
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 85,
                      height: 85,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(kat['gambar'] as String, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(kat['ikon'] as IconData, color: GuestScreen.kCaramel, size: 16),
                              const SizedBox(width: 6),
                              Text(kat['jumlah'] as String, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: GuestScreen.kCaramel)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(namaKat, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w800, color: GuestScreen.kInk, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(kat['deskripsi'] as String, style: GoogleFonts.dmSans(color: Colors.grey.shade500, fontSize: 12, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 16),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ─── 2. TAMPILAN DETIL MENU (PER KATEGORI) ────────────────────────────────
  Widget _buildTampilanItemMenu() {
    final listMenu = dataMenuPerKategori[kategoriTerpilih] ?? [];
    return _buildBaseListMenu(listMenu);
  }

  // ─── 3. TAMPILAN LIVE HASIL PENCARIAN ────────────────────────────────────
  Widget _buildTampilanHasilCari() {
    final hasilFilter = _dapatkanMenuTerfilter();

    if (hasilFilter.isEmpty) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 60),
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: GuestScreen.kCaramel.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.search_off_rounded, size: 48, color: GuestScreen.kCaramel),
              ),
              const SizedBox(height: 20),
              Text('Menu Tidak Ditemukan', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w800, color: GuestScreen.kInk)),
              const SizedBox(height: 6),
              Text('Coba gunakan kata kunci rasa atau menu lain.', style: GoogleFonts.dmSans(fontSize: 13, color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }

    return _buildBaseListMenu(hasilFilter);
  }

  // Helper Reusable List Generator untuk merender item menu
  Widget _buildBaseListMenu(List<Map<String, dynamic>> listData) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      itemCount: listData.length,
      itemBuilder: (context, index) {
        final menu = listData[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: GuestScreen.kPaper,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 6)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(menu['gambar']!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(menu['nama']!, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w800, color: GuestScreen.kInk, fontSize: 17)),
                      const SizedBox(height: 6),
                      Text(menu['desc']!, style: GoogleFonts.dmSans(color: Colors.grey.shade500, fontSize: 12, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(menu['harga']!, style: GoogleFonts.dmSans(fontWeight: FontWeight.w800, color: GuestScreen.kGreen, fontSize: 15)),
                          InkWell(
                            onTap: () {
                              GuestScreen.tampilkanLoginSheet(context, pesanKhusus: 'Silakan masuk ke akun membership kamu untuk mulai melakukan pemesanan!');
                            },
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(color: GuestScreen.kCaramel, shape: BoxShape.circle),
                              child: const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}