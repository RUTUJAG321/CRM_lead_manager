import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/lead.dart';
import '../domain/lead_repository.dart';
import '../domain/lead_status.dart';
import 'leads_controller.dart';

final leadDetailControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<LeadDetailController, Lead, String>(
  LeadDetailController.new,
);

class LeadDetailController extends AutoDisposeFamilyAsyncNotifier<Lead, String> {
  LeadRepository get _repo => ref.read(leadRepositoryProvider);

  @override
  Future<Lead> build(String arg) => _repo.getLeadById(arg);

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.getLeadById(arg));
  }

  Future<Lead> updateStatus(LeadStatus status) async {
    final updated = await _repo.updateLeadStatus(arg, status);
    state = AsyncData(updated);
    ref.read(leadsControllerProvider.notifier).applyLeadUpdate(updated);
    return updated;
  }

  Future<Lead> updateLead(Lead lead) async {
    final updated = await _repo.updateLead(lead);
    state = AsyncData(updated);
    ref.read(leadsControllerProvider.notifier).applyLeadUpdate(updated);
    return updated;
  }

  Future<void> addNote({
    required String content,
    required String authorName,
  }) async {
    final note = await _repo.addNote(
      arg,
      content: content,
      authorName: authorName,
    );
    final current = state.valueOrNull;
    if (current != null) {
      final updated = current.copyWith(notes: [note, ...current.notes]);
      state = AsyncData(updated);
      ref.read(leadsControllerProvider.notifier).applyLeadUpdate(updated);
    } else {
      await refresh();
    }
  }
}
