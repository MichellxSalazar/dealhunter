import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_failure.dart';

AppFailure mapError(Object error) {
  if (error is AppFailure) return error;

  if (error is AuthRetryableFetchException) {
    return const AppFailure('Revisa tu conexión a internet.');
  }
  if (error is AuthException) {
    final text = error.message.toLowerCase();
    if (text.contains('invalid login')) {
      return const AppFailure('Correo o contraseña incorrectos.');
    }
    if (text.contains('already registered')) {
      return const AppFailure('Ese correo ya está registrado.');
    }
    return const AppFailure('No se pudo completar la autenticación.');
  }
  if (error is PostgrestException) {
    switch (error.code) {
      case '42501':
        return const AppFailure('No tienes permiso para esta acción.');
      case '23505':
        return const AppFailure('Ya existe un registro con esos datos.');
      case '23514':
        return const AppFailure('Los datos no cumplen las reglas.');
      default:
        return const AppFailure('El servidor respondió con un error.');
    }
  }
  if (error is TimeoutException) {
    return const AppFailure('El servidor tardó demasiado.');
  }
  final text = error.toString();
  if (error is SocketException ||
      text.contains('SocketException') ||
      text.contains('ClientException')) {
    return const AppFailure('Revisa tu conexión a internet.');
  }
  return const AppFailure('Ocurrió un problema inesperado.');
}
