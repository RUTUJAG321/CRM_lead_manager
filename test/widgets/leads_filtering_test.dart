import 'package:crm_lead_manager/core/storage/cache_service.dart';
import 'package:crm_lead_manager/core/theme/app_theme.dart';
import 'package:crm_lead_manager/features/leads/data/lead_repository_impl.dart';
import 'package:crm_lead_manager/features/leads/data/mock_lead_datasource.dart';
import 'package:crm_lead_manager/features/leads/presentation/leads_controller.dart';
import 'package:crm_lead_manager/features/leads/presentation/leads_screen.dart';
import 'package:crm_lead_manager/features/leads/presentation/widgets/lead_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('LeadsScreen filters by status chip and debounced search',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dataSource = MockLeadDataSource(latency: Duration.zero);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mockLeadDataSourceProvider.overrideWithValue(dataSource),
          leadRepositoryProvider.overrideWithValue(
            LeadRepositoryImpl(dataSource, CacheService()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const LeadsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('25'), findsOneWidget);
    expect(find.byType(LeadCard), findsWidgets);

    await tester.tap(find.widgetWithText(FilterChip, 'Converted'));
    await tester.pumpAndSettle();

    expect(find.text('Rahul Verma'), findsOneWidget);
    expect(find.text('Amit Sharma'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '984509');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.byType(LeadCard), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'NoSuchLeadXYZ');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('No matching leads'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });
}
