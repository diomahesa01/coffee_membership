import 'package:cloud_firestore/cloud_firestore.dart';

abstract class BaseRepository<T> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String get collectionName;

  Future<List<T>> getAll();
  Future<T?> getById(String id);
  Future<String> create(T item);
  Future<void> update(String id, Map<String, dynamic> data);
  Future<void> delete(String id);

  Stream<List<T>> streamAll();
  Stream<T?> streamById(String id);
}

class FirestoreRepository<T> extends BaseRepository<T> {
  @override
  final String collectionName;
  final T Function(Map<String, dynamic> data, String id) fromFirestore;
  final Map<String, dynamic> Function(T item)? toFirestore;

  FirestoreRepository({
    required this.collectionName,
    required this.fromFirestore,
    this.toFirestore,
  });

  @override
  Future<List<T>> getAll() async {
    final snap = await firestore.collection(collectionName).get();
    return snap.docs.map((doc) => fromFirestore(doc.data(), doc.id)).toList();
  }

  @override
  Future<T?> getById(String id) async {
    final doc = await firestore.collection(collectionName).doc(id).get();
    if (!doc.exists) return null;
    return fromFirestore(doc.data()!, doc.id);
  }

  @override
  Future<String> create(T item) async {
    final data = toFirestore != null ? toFirestore!(item) : (item as Map<String, dynamic>);
    final doc = await firestore.collection(collectionName).add(data);
    return doc.id;
  }

  @override
  Future<void> update(String id, Map<String, dynamic> data) async {
    await firestore.collection(collectionName).doc(id).update(data);
  }

  @override
  Future<void> delete(String id) async {
    await firestore.collection(collectionName).doc(id).delete();
  }

  @override
  Stream<List<T>> streamAll() {
    return firestore.collection(collectionName).snapshots().map(
      (snap) => snap.docs.map((doc) => fromFirestore(doc.data(), doc.id)).toList(),
    );
  }

  @override
  Stream<T?> streamById(String id) {
    return firestore.collection(collectionName).doc(id).snapshots().map(
      (doc) => doc.exists ? fromFirestore(doc.data()!, doc.id) : null,
    );
  }
}
