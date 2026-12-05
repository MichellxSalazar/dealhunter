import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/auth/presentation/sign_in_page.dart';

import 'fake_auth_repository.dart';

void main() {
  testWidgets('SignInPage muestra errores de validacion al enviar vacio', (
    tester,
  ) async {
    final viewModel = AuthViewModel(FakeAuthRepository());

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: SignInPage()),
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Escribe tu correo electrónico'), findsOneWidget);
    expect(
      find.text('La contraseña debe tener al menos 6 caracteres'),
      findsOneWidget,
    );
  });

  testWidgets('SignInPage permite iniciar sesion con datos validos', (
    tester,
  ) async {
    final viewModel = AuthViewModel(FakeAuthRepository());

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: SignInPage()),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'madelyn@correo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      '123456',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(viewModel.status, AuthStatus.authenticated);
    expect(viewModel.user?.email, 'madelyn@correo.com');
  });
}
