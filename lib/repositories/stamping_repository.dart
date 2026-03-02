import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';
import 'package:weighing_machine_manager/models/stamping_model.dart';
import 'package:weighing_machine_manager/models/user_model.dart';

final stampingRepositoryProvider = Provider<StampingRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final userDetails = ref.watch(currentUserDataProvider).value;
  return StampingRepository(firestore, userDetails);
});

class StampingRepository {
  final FirebaseFirestore _firestore;
  final UserModel? _user;

  StampingRepository(this._firestore, this._user);

  CollectionReference get _collection => _firestore.collection('stampings');

  Stream<List<StampingModel>> getStampingsForCustomer(String customerId) {
    if (_user == null) return Stream.value([]);
    
    return _collection
        .where('customerId', isEqualTo: customerId)
        .orderBy('stampingDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return StampingModel.fromJson(data);
      }).toList();
    });
  }

  Stream<List<StampingModel>> getDueRenewals(String branchId) {
     if (_user == null || !_user!.branchIds.contains(branchId)) return Stream.value([]);

      final now = DateTime.now();
      final thirtyDays = now.add(const Duration(days: 30));

      return _collection
        .where('branchId', isEqualTo: branchId)
        .where('validUntil', isLessThanOrEqualTo: Timestamp.fromDate(thirtyDays))
        .orderBy('validUntil')
        .snapshots()
        .map((snapshot) {
           return snapshot.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return StampingModel.fromJson(data);
           }).toList();
        });
  }

  Future<void> addStamping(StampingModel stamping) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = stamping.toJson();
    data.remove('id'); 
    data['createdBy'] = _user!.uid;
    data['createdAt'] = FieldValue.serverTimestamp();

    await _collection.add(data);
  }

  Future<void> updateStamping(StampingModel stamping) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = stamping.toJson();
    final id = data.remove('id');
    
    data.remove('stampingYear');
    data.remove('stampingNumberNorm');
    data.remove('validUntil');
    data.remove('duplicateInYear');
    data.remove('createdBy');
    data.remove('createdAt');
    
    data['updatedBy'] = _user!.uid;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _collection.doc(id).update(data);
  }
}
