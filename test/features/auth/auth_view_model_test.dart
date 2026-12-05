import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';

import 'fake_auth_repository.dart';

void main() {
  late FakeAuthRepository fakeRepository;
  late AuthViewModel viewModel;

  setUp(() {
    fakeRepository = FakeAuthRepository();
    viewModel = AuthViewModel(fakeRepository);
  });

  group('AuthViewModel', () {
    test('estado inicial es unknown y sin usuario', () {
      expect(viewModel.status, AuthStatus.unknown);
      expect(viewModel.user, isNull);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
    });

    test(
      'restoreSession sin sesion activa deja estado unauthenticated',
      () async {
        fakeRepository.currentUser = null;

        await viewModel.restoreSession();

        expect(viewModel.status, AuthStatus.unauthenticated);
        expect(viewModel.user, isNull);
        expect(viewModel.errorMessage, isNull);
      },
    );

    test(
      'restoreSession con sesion activa deja estado authenticated',
      () async {
        fakeRepository.currentUser = const AppUser(
          id: 'u-10',
          email: 'cazador@dealhunter.com',
          username: 'cazador_pro',
          role: 'cazador',
        );

        await viewModel.restoreSession();

        expect(viewModel.status, AuthStatus.authenticated);
        expect(viewModel.user?.email, 'cazador@dealhunter.com');
        expect(viewModel.user?.isHunter, isTrue);
      },
    );

    test('signIn exitoso autentica al usuario y limpia errores', () async {
      await viewModel.signIn('  madelyn@correo.com  ', '123456');

      expect(viewModel.status, AuthStatus.authenticated);
      expect(viewModel.user?.email, 'madelyn@correo.com');
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoading, isFalse);
    });

    test(
      'signIn con AppFailure guarda mensaje de error y no autentica',
      () async {
        fakeRepository.errorToThrow = const AppFailure(
          'Credenciales incorrectas',
        );

        await viewModel.signIn('madelyn@correo.com', 'clave_mala');

        expect(viewModel.status, AuthStatus.unknown);
        expect(viewModel.user, isNull);
        expect(viewModel.errorMessage, 'Credenciales incorrectas');
        expect(viewModel.isLoading, isFalse);
      },
    );

    test('signUp exitoso crea usuario con rol cazador y autentica', () async {
      await viewModel.signUp(
        'nuevo@correo.com',
        '123456',
        'madelyn',
        'cazador',
      );

      expect(viewModel.status, AuthStatus.authenticated);
      expect(viewModel.user?.username, 'madelyn');
      expect(viewModel.user?.role, 'cazador');
      expect(viewModel.user?.isHunter, isTrue);
    });

    test('signOut limpia el usuario y pasa a unauthenticated', () async {
      await viewModel.signIn('madelyn@correo.com', '123456');
      expect(viewModel.status, AuthStatus.authenticated);

      await viewModel.signOut();

      expect(fakeRepository.signOutCalled, isTrue);
      expect(viewModel.user, isNull);
      expect(viewModel.status, AuthStatus.unauthenticated);
    });
  });
}
