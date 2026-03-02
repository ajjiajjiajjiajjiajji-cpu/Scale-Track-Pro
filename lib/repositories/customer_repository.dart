import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';
import 'package:weighing_machine_manager/models/customer_model.dart';
import 'package:weighing_machine_manager/models/user_model.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final userDetails = ref.watch(currentUserDataProvider).value;
  return CustomerRepository(firestore, userDetails);
});

class CustomerRepository {
  final FirebaseFirestore _firestore;
  final UserModel? _user;

  CustomerRepository(this._firestore, this._user);

  CollectionReference get _collection => _firestore.collection('customers');

  Stream<List<CustomerModel>> getCustomersForBranch(String branchId) {
    if (_user == null || !_user!.branchIds.contains(branchId)) {
      return Stream.value([]);
    }

    return _collection
        .where('branchId', isEqualTo: branchId)
        .orderBy('customerNameLower')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return CustomerModel.fromJson(data);
      }).toList();
    });
  }

  Future<void> addCustomer(CustomerModel customer) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = customer.toJson();
    data.remove('id'); 
    data['createdBy'] = _user!.uid;
    data['createdAt'] = FieldValue.serverTimestamp();

    await _collection.add(data);
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = customer.toJson();
    final id = data.remove('id');
    
    // Prevent tampering with server computed fields in client
    data.remove('whatsappDigits');
    data.remove('customerNameLower');
    data.remove('companyNameLower');
    data.remove('createdBy');
    data.remove('createdAt');
    
    data['updatedBy'] = _user!.uid;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _collection.doc(id).update(data);
  }
}
