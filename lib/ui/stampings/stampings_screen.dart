import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:weighing_machine_manager/core/providers/branch_context_provider.dart';
import 'package:weighing_machine_manager/models/stamping_model.dart';
import 'package:weighing_machine_manager/ui/core/branch_selector_widget.dart';

final stampingsDummyProvider = StreamProvider.autoDispose<List<StampingModel>>((ref) {
   return Stream.value([]); 
});

class StampingsScreen extends ConsumerWidget {
  const StampingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stampingsDummyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stampings'),
        actions: const [BranchSelectorWidget(), SizedBox(width: 16)],
      ),
      body: state.when(
        data: (stampings) {
          if (stampings.isEmpty) {
             return const Center(child: Text('Select a customer to view or add stampings.'));
          }
          return ListView.builder(
            itemCount: stampings.length,
            itemBuilder: (context, index) {
              final s = stampings[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.verified)),
                title: Row(
                  children: [
                    Text('Stamping #${s.stampingNumber}'),
                    if (s.duplicateInYear) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('DUPLICATE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    ]
                  ],
                ),
                subtitle: Text('Valid Until: ${DateFormat.yMd().format(s.validUntil ?? DateTime.now())}'),
                trailing: IconButton(
                   icon: const Icon(Icons.edit),
                   onPressed: () {},
                ),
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
