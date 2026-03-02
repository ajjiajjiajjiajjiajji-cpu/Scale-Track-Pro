import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';
import 'package:weighing_machine_manager/core/providers/branch_context_provider.dart';

class BranchSelectorWidget extends ConsumerWidget {
  const BranchSelectorWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserDataProvider).value;
    final selectedBranch = ref.watch(selectedBranchIdProvider);
    
    if (user == null || user.branchIds.isEmpty) return const SizedBox.shrink();
    if (user.branchIds.length == 1) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('Branch: ${user.branchIds.first}', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      );
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedBranch ?? user.branchIds.first,
        icon: const Icon(Icons.location_on_outlined, color: Colors.white),
        dropdownColor: Theme.of(context).colorScheme.primaryContainer,
        items: user.branchIds.map((branchId) {
          return DropdownMenuItem(
            value: branchId,
            child: Text('Branch: $branchId', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary)),
          );
        }).toList(),
        onChanged: (newBranch) {
          if (newBranch != null) {
            ref.read(selectedBranchIdProvider.notifier).setBranch(newBranch);
          }
        },
      ),
    );
  }
}
