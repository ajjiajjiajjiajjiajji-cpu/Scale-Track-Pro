import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weighing_machine_manager/core/providers/branch_context_provider.dart';
import 'package:weighing_machine_manager/models/customer_model.dart';
import 'package:weighing_machine_manager/repositories/customer_repository.dart';
import 'package:weighing_machine_manager/ui/core/branch_selector_widget.dart';

final customersStreamProvider = StreamProvider.autoDispose<List<CustomerModel>>((ref) {
  final branchId = ref.watch(selectedBranchIdProvider);
  if (branchId == null) return Stream.value([]);
  return ref.watch(customerRepositoryProvider).getCustomersForBranch(branchId);
});

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(customersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: const [BranchSelectorWidget(), SizedBox(width: 16)],
      ),
      body: state.when(
        data: (customers) {
          if (customers.isEmpty) {
             return const Center(child: Text('No customers found in this branch.'));
          }
          return ListView.builder(
            itemCount: customers.length,
            itemBuilder: (context, index) {
              final customer = customers[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(customer.customerName),
                subtitle: Text(customer.companyName.isEmpty ? 'N/A' : customer.companyName),
                trailing: Text(customer.whatsappNumberRaw),
                onTap: () {
                   // Navigate to detail
                },
              );
            },
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Open ADD form
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
