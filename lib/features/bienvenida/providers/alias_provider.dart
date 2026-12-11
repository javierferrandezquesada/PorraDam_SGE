import 'package:flutter_riverpod/flutter_riverpod.dart';

class AliasNotifier extends Notifier<String> {
  @override
  String build() => '';

  void cambiar(String nuevoAlias) {
    state = nuevoAlias.trim();
  }
}

final aliasProvider = NotifierProvider<AliasNotifier, String>(
  AliasNotifier.new,
);

/// Validador del alias, compartido por Bienvenida y Perfil.
String? validarAlias(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'Introduce tu nombre o alias para entrar';
  }
  if (valor.trim().length < 2) {
    return 'El alias debe tener al menos 2 caracteres';
  }
  return null;
}