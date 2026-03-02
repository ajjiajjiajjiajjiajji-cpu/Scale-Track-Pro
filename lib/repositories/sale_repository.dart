import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';
import 'package:weighing_machine_manager/models/sale_model.dart';
import 'package:weighing_machine_manager/models/user_model.dart';

final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  final userDetails = ref.watch(currentUserDataProvider).value;
  return SaleRepository(firestore, userDetails);
});

class SaleRepository {
  final FirebaseFirestore _firestore;
  final UserModel? _user;

  SaleRepository(this._firestore, this._user);

  CollectionReference get _collection => _firestore.collection('sales');

  Stream<List<SaleModel>> getSalesForCustomer(String customerId) {
    if (_user == null) return Stream.value([]);
    // To read sales, user must have branch access, but for simplicity here we assume if they can see the customer, they can see the sales. 
    // The security rules enforce `branchId` directly. So we do a query on branchId and customerId.
    
    // Since Firebase requires index for multiple equality, we could just filter by customerId here.
    return _collection
        .where('customerId', isEqualTo: customerId)
        .orderBy('saleDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return SaleModel.fromJson(data);
      }).toList();
    });
  }

  Future<void> addSale(SaleModel sale) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = sale.toJson();
    data.remove('id'); 
    data['createdBy'] = _user!.uid;
    data['createdAt'] = FieldValue.serverTimestamp();

    await _collection.add(data);
  }

  Future<void> updateSale(SaleModel sale) async {
    if (_user == null) throw Exception('Not authenticated');

    final data = sale.toJson();
    final id = data.remove('id');
    
    data.remove('warrantyEndDate');
    data.remove('createdBy');
    data.remove('createdAt');
    
    data['updatedBy'] = _user!.uid;
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _collection.doc(id).update(data);
  }
}
