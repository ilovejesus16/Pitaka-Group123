import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addTransaction(
    String title,
    double amount,
    bool isIncome,
    String category,
    bool isBill,
    DateTime? dueDate,
    int reminderDaysBefore,
  ) async {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).collection('transactions').add({
      'title': title,
      'amount': amount,
      'isIncome': isIncome,
      'category': category,
      'isBill': isBill,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'reminderDaysBefore': reminderDaysBefore,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

 Stream<List<Map<String, dynamic>>> getTransactions() {
  final uid = AuthService().currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return _db
      .collection('users')
      .doc(uid)
      .collection('transactions')
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id; // ✅ IMPORTANT
            return data;
          }).toList());
}

  Future<void> resetTransactions() async {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) return;

    final batch = _db.batch();
    final query = await _db
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .get();

    for (var doc in query.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  Future<void> deleteTransaction(String id) async {
  final uid = AuthService().currentUser?.uid;
  if (uid == null) return;

  await _db
      .collection('users')
      .doc(uid)
      .collection('transactions')
      .doc(id)
      .delete();
}
}