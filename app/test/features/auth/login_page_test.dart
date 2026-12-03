import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad_erp/core/error/failure.dart';
import 'package:sanad_erp/core/theme/app_colors.dart';
import 'package:sanad_erp/core/theme/app_theme.dart';
import 'package:sanad_erp/features/auth/domain/repositories/auth_repository.dart';
import 'package:sanad_erp/features/auth/presentation/pages/login_page.dart';
import 'package:sanad_erp/features/auth/presentation/providers/auth_providers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('renders Arabic RTL LoginPage with white background and errors',
      (tester) async {
    final mockRepo = MockAuthRepository();
    when(() => mockRepo.restoreSession()).thenAnswer((_) async => null);
    when(
      () => mockRepo.login(
        email: 'bad@sanad.test',
        password: 'wrong',
      ),
    ).thenAnswer(
      (_) async => const Err(
        UnauthorizedFailure('الإيميل أو الباسورد غير صحيح'),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: LoginPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.background);
    expect(find.text('تسجيل الدخول'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'bad@sanad.test');
    await tester.enterText(fields.at(1), 'wrong');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('الإيميل أو الباسورد غير صحيح'), findsOneWidget);
  });
}
