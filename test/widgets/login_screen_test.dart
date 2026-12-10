import 'package:crm_lead_manager/core/error/app_exception.dart';
import 'package:crm_lead_manager/core/network/connectivity_provider.dart';
import 'package:crm_lead_manager/core/theme/app_theme.dart';
import 'package:crm_lead_manager/features/auth/domain/auth_repository.dart';
import 'package:crm_lead_manager/features/auth/domain/user.dart';
import 'package:crm_lead_manager/features/auth/presentation/auth_controller.dart';
import 'package:crm_lead_manager/features/auth/presentation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.restoreSession()).thenAnswer((_) async => null);
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        isOfflineProvider.overrideWith((ref) => Stream.value(false)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const LoginScreen(),
      ),
    );
  }

  testWidgets('validates empty fields and toggles password visibility',
      (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pump();

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();
    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  testWidgets('displays inline error banner on invalid credentials',
      (tester) async {
    when(() => repo.login('wrong@crm.com', 'Wrong123'))
        .thenThrow(const InvalidCredentialsException());

    await tester.pumpWidget(buildSubject());
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Work Email'),
      'wrong@crm.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Wrong123',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid email or password.'), findsOneWidget);
  });

  testWidgets('calls repository login when valid credentials are submitted',
      (tester) async {
    const user = User(
      id: 'u1',
      name: 'Rutuja Patil',
      email: 'admin@crm.com',
      phone: '+919876543210',
      role: 'Sales Manager',
    );
    when(() => repo.login('admin@crm.com', 'Admin@123'))
        .thenAnswer((_) async => user);

    await tester.pumpWidget(buildSubject());
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Work Email'),
      'admin@crm.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Admin@123',
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    verify(() => repo.login('admin@crm.com', 'Admin@123')).called(1);
    expect(find.text('Invalid email or password.'), findsNothing);
  });
}
