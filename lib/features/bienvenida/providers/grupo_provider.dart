import 'package:flutter_riverpod/flutter_riverpod.dart';

class GrupoNotifier extends Notifier<String> {
  @override
  String build() => '';

  void cambiar(String nuevoGrupo) {
    state = nuevoGrupo.trim();
  }
}

final grupoProvider = NotifierProvider<GrupoNotifier, String>(
  GrupoNotifier.new,
);
