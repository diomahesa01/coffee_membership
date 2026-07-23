import 'package:cloud_firestore/cloud_firestore.dart';

class CashierProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'cashier_products';
  static const String _categoryCollection = 'cashier_categories';

  Stream<QuerySnapshot> getProducts() {
    return _firestore
        .collection(_collection)
        .orderBy('nama')
        .snapshots();
  }

  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _firestore
        .collection(_collection)
        .where('kategori', isEqualTo: category)
        .orderBy('nama')
        .snapshots();
  }

  Future<void> addProduct({
    required String nama,
    required int harga,
    required String kategori,
    String keterangan = '',
    String gambarUrl = '',
    bool tersedia = true,
  }) async {
    await _firestore.collection(_collection).add({
      'nama': nama,
      'harga': harga,
      'kategori': kategori,
      'keterangan': keterangan,
      'gambarUrl': gambarUrl,
      'tersedia': tersedia,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProduct({
    required String id,
    required String nama,
    required int harga,
    required String kategori,
    String keterangan = '',
    String gambarUrl = '',
    bool tersedia = true,
  }) async {
    await _firestore.collection(_collection).doc(id).update({
      'nama': nama,
      'harga': harga,
      'kategori': kategori,
      'keterangan': keterangan,
      'gambarUrl': gambarUrl,
      'tersedia': tersedia,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteProduct(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }

  Future<void> toggleAvailability(String id, bool current) async {
    await _firestore.collection(_collection).doc(id).update({
      'tersedia': !current,
    });
  }

  Future<void> addCategory(String name, String color) async {
    final snapshot = await _firestore
        .collection(_categoryCollection)
        .where('name', isEqualTo: name)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      await _firestore.collection(_categoryCollection).add({
        'name': name,
        'color': color,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String color,
  }) async {
    await _firestore.collection(_categoryCollection).doc(id).update({
      'name': name,
      'color': color,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCategory(String id) async {
    await _firestore.collection(_categoryCollection).doc(id).delete();
  }

  Stream<QuerySnapshot> getCategories() {
    return _firestore
        .collection(_categoryCollection)
        .orderBy('name')
        .snapshots();
  }
}
