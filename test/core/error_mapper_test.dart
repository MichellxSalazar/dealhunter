import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/error/error_mapper.dart';

void main() {
  group('mapError', () {
    test('un AppFailure pasa tal cual', () {
      const original = AppFailure('Mensaje propio');
      expect(identical(mapError(original), original), isTrue);
    });

    test('PostgrestException 42501 da el mensaje de permiso', () {
      final failure = mapError(
        const PostgrestException(message: 'rls', code: '42501'),
      );
      expect(failure.message, 'No tienes permiso para esta acción.');
    });

    test('PostgrestException 23505 avisa que ya existe el registro', () {
      final failure = mapError(
        const PostgrestException(message: 'dup', code: '23505'),
      );
      expect(failure.message, 'Ya existe un registro con esos datos.');
    });

    test('PostgrestException 23514 avisa que no cumple las reglas', () {
      final failure = mapError(
        const PostgrestException(message: 'check', code: '23514'),
      );
      expect(failure.message, 'Los datos no cumplen las reglas.');
    });

    test('PostgrestException con otro codigo da el mensaje del servidor', () {
      final failure = mapError(
        const PostgrestException(message: 'otro', code: '99999'),
      );
      expect(failure.message, 'El servidor respondió con un error.');
    });

    test(
      'AuthException de credenciales da correo o contraseña incorrectos',
      () {
        final failure = mapError(
          const AuthException('Invalid login credentials'),
        );
        expect(failure.message, 'Correo o contraseña incorrectos.');
      },
    );

    test('AuthException de correo repetido avisa que ya está registrado', () {
      final failure = mapError(const AuthException('User already registered'));
      expect(failure.message, 'Ese correo ya está registrado.');
    });

    test('TimeoutException da el mensaje de tiempo agotado', () {
      final failure = mapError(TimeoutException('tarda'));
      expect(failure.message, 'El servidor tardó demasiado.');
    });

    test('SocketException da el mensaje de conexión', () {
      final failure = mapError(const SocketException('sin red'));
      expect(failure.message, 'Revisa tu conexión a internet.');
    });

    test('un error desconocido da el mensaje generico', () {
      final failure = mapError(Exception('raro'));
      expect(failure.message, 'Ocurrió un problema inesperado.');
    });
  });
}
