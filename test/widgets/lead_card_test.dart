import 'package:crm_lead_manager/core/theme/app_colors.dart';
import 'package:crm_lead_manager/core/theme/app_theme.dart';
import 'package:crm_lead_manager/features/leads/domain/lead.dart';
import 'package:crm_lead_manager/features/leads/domain/lead_status.dart';
import 'package:crm_lead_manager/features/leads/presentation/widgets/lead_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LeadCard displays all lead fields in light & dark pastel themes',
      (tester) async {
    var tapped = false;
    final lead = Lead(
      id: 'L-101',
      name: 'Amit Sharma',
      mobile: '+919820112233',
      email: 'amit.sharma@novatech.in',
      company: 'NovaTech Systems',
      source: 'Website',
      status: LeadStatus.interested,
      assignedAgent: 'Rutuja Patil',
      description: 'Enterprise inquiry',
      createdAt: DateTime(2026, 3, 15),
    );

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: Scaffold(
            body: LeadCard(
              lead: lead,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      final ctx = tester.element(find.byType(LeadCard));
      expect(Theme.of(ctx).extension<AppStatusColors>(), isNotNull);

      expect(find.text('Amit Sharma'), findsOneWidget);
      expect(find.text('+919820112233'), findsOneWidget);
      expect(find.text('amit.sharma@novatech.in'), findsOneWidget);
      expect(find.text('Interested'), findsOneWidget);
      expect(find.text('Rutuja Patil'), findsOneWidget);
      expect(find.text('15 Mar 2026'), findsOneWidget);

      await tester.tap(find.byType(LeadCard));
      expect(tapped, isTrue);
    }
  });
}
