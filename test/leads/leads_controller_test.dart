import 'package:crm_lead_manager/core/error/app_exception.dart';
import 'package:crm_lead_manager/core/storage/cache_service.dart';
import 'package:crm_lead_manager/features/leads/data/lead_repository_impl.dart';
import 'package:crm_lead_manager/features/leads/data/mock_lead_datasource.dart';
import 'package:crm_lead_manager/features/leads/domain/lead_status.dart';
import 'package:crm_lead_manager/features/leads/presentation/leads_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LeadRepositoryImpl', () {
    test('fetches leads online, caches snapshot, and serves offline cache',
        () async {
      SharedPreferences.setMockInitialValues({});
      final cache = CacheService();
      var offline = false;

      final repo = LeadRepositoryImpl(
        MockLeadDataSource(latency: Duration.zero),
        cache,
        isOfflineCheck: () async => offline,
      );

      final page1 = await repo.getLeads(page: 1, pageSize: 10);
      expect(page1.items, hasLength(10));
      expect(page1.hasMore, isTrue);
      expect(page1.totalCount, 25);

      // Switch to offline and verify cached filtering works
      offline = true;
      final offlineFiltered = await repo.getLeads(
        query: 'Amit',
        status: LeadStatus.interested,
      );
      expect(offlineFiltered.items.length, 1);
      expect(offlineFiltered.items.first.name, 'Amit Sharma');
    });

    test('updates status and adds follow-up note', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = LeadRepositoryImpl(
        MockLeadDataSource(latency: Duration.zero),
        CacheService(),
      );

      final updated =
          await repo.updateLeadStatus('L-104', LeadStatus.converted);
      expect(updated.status, LeadStatus.converted);

      final note = await repo.addNote(
        'L-104',
        content: 'Signed contract',
        authorName: 'Rutuja Patil',
      );
      expect(note.content, 'Signed contract');

      final fetched = await repo.getLeadById('L-104');
      expect(fetched.notes.first.content, 'Signed contract');
    });
  });

  group('LeadsController', () {
    late MockLeadDataSource dataSource;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      dataSource = MockLeadDataSource(latency: Duration.zero);
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          mockLeadDataSourceProvider.overrideWithValue(dataSource),
          leadRepositoryProvider.overrideWithValue(
            LeadRepositoryImpl(dataSource, CacheService()),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('loads first page, paginates with loadMore, and filters by status/query',
        () async {
      final container = createContainer();
      final initial = await container.read(leadsControllerProvider.future);

      expect(initial.leads, hasLength(10));
      expect(initial.hasMore, isTrue);

      await container.read(leadsControllerProvider.notifier).loadMore();
      final afterMore = container.read(leadsControllerProvider).valueOrNull!;
      expect(afterMore.leads, hasLength(20));
      expect(afterMore.page, 2);
      expect(afterMore.hasMore, isTrue);

      await container
          .read(leadsControllerProvider.notifier)
          .filterByStatus(LeadStatus.converted);
      final converted = container.read(leadsControllerProvider).valueOrNull!;
      expect(
        converted.leads.every((l) => l.status == LeadStatus.converted),
        isTrue,
      );

      await container.read(leadsControllerProvider.notifier).resetFilters();
      await container.read(leadsControllerProvider.notifier).search('982011');
      final searched = container.read(leadsControllerProvider).valueOrNull!;
      expect(searched.leads, hasLength(1));
      expect(searched.leads.first.name, 'Amit Sharma');
    });

    test('preserves existing leads and records loadMoreError on pagination failure',
        () async {
      final container = createContainer();
      await container.read(leadsControllerProvider.future);

      dataSource.simulateError = true;
      await container.read(leadsControllerProvider.notifier).loadMore();

      final state = container.read(leadsControllerProvider).valueOrNull!;
      expect(state.leads, hasLength(10));
      expect(state.isLoadingMore, isFalse);
      expect(state.loadMoreError, isNotNull);
    });

    test('exposes error state when initial load fails', () async {
      dataSource.simulateError = true;
      final container = createContainer();

      await expectLater(
        container.read(leadsControllerProvider.future),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
