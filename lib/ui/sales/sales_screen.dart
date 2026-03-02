import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:weighing_machine_manager/core/providers/branch_context_provider.dart';
import 'package:weighing_machine_manager/models/sale_model.dart';
import 'package:weighing_machine_manager/ui/core/branch_selector_widget.dart';

// Note: Requires a complex query or just list all customers, then sales, but for UI sake, we stub the query.
// In a real app we might paginate sales per branch directly via a different repository method.
final salesDummyProvider = StreamProvider.autoDispose<List<SaleModel>>((ref) {
   return Stream.value([]); // Placeholder until we link customer list
});

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(salesDummyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales'),
        actions: const [BranchSelectorWidget(), SizedBox(width: 16)],
      ),
      body: state.when(
        data: (sales) {
          if (sales.isEmpty) {
             return const Center(child: Text('Select a customer to view or add sales.'));
          }
          return ListView.builder(
            itemCount: sales.length,
            itemBuilder: (context, index) {
              final sale = sales[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.shopping_cart)),
                title: Text(sale.itemName),
                subtitle: Text('Warranty: ${sale.warrantyMonths}m (Ends ${DateFormat.yMd().format(sale.warrantyEndDate ?? DateTime.now())})'),
                trailing: Text('\$${sale.pricePaid}'),
              );
            },
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
