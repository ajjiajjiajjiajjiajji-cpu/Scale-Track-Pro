import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';

part 'branch_context_provider.g.dart';

@Riverpod(keepAlive: true)
class SelectedBranchId extends _$SelectedBranchId {
  @override
  String? build() {
    final user = ref.watch(currentUserDataProvider).value;
    if (user != null && user.branchIds.isNotEmpty) {
      return user.branchIds.first;
    }
    return null;
  }

  void setBranch(String branchId) {
    final user = ref.read(currentUserDataProvider).value;
    if (user != null && user.branchIds.contains(branchId)) {
      state = branchId;
    }
  }
}
