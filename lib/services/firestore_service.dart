import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<T>> readCollection<T>({
    required String path,
    required T Function(String id, Map<String, Object?> data) fromMap,
    Query<Map<String, dynamic>> Function(Query<Map<String, dynamic>> query)?
    queryBuilder,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }
    final QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> document) =>
              fromMap(document.id, Map<String, Object?>.from(document.data())),
        )
        .toList(growable: false);
  }

  Future<void> setDocument({
    required String path,
    required Map<String, Object?> data,
    bool merge = true,
  }) {
    return _firestore.doc(path).set(data, SetOptions(merge: merge));
  }

  Future<void> updateDocument({
    required String path,
    required Map<String, Object?> data,
  }) {
    return _firestore.doc(path).update(data);
  }

  Future<DocumentSnapshot<Object?>> readDocument(String path) {
    return _firestore.doc(path).get();
  }

  Future<String> addDocument({
    required String collection,
    required Map<String, Object?> data,
  }) async {
    final DocumentReference<Object?> reference = await _firestore
        .collection(collection)
        .add(data);
    return reference.id;
  }
}
