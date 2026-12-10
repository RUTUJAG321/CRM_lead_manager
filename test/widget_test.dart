import 'package:crm_lead_manager/app.dart';
import 'package:crm_lead_manager/core/network/connectivity_provider.dart';
import 'package:crm_lead_manager/features/auth/domain/auth_repository.dart';
import 'package:crm_lead_manager/features/auth/presentation/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('CrmApp redirects unauthenticated user to LoginScreen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = _MockAuthRepository();
    when(() => repo.restoreSession()).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          isOfflineProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: const CrmApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('CRM Lead Manager'), findsOneWidget);
  });
}
