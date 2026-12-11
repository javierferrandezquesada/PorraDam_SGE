import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../bienvenida/providers/alias_provider.dart';
import '../bienvenida/providers/grupo_provider.dart';
import '../clasificacion/providers/puntos_provider.dart';

class PantallaPerfil extends ConsumerStatefulWidget {
  const PantallaPerfil({super.key});

  @override
  ConsumerState<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends ConsumerState<PantallaPerfil> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _aliasController;
  late final TextEditingController _grupoController;

  @override
  void initState() {
    super.initState();
    // Los inputs empiezan rellenos con los datos actuales.
    _aliasController = TextEditingController(text: ref.read(aliasProvider));
    _grupoController = TextEditingController(text: ref.read(grupoProvider));
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _grupoController.dispose();
    super.dispose();
  }

  void _guardarCambios() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(aliasProvider.notifier).cambiar(_aliasController.text);
    ref.read(grupoProvider.notifier).cambiar(_grupoController.text);
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil actualizado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String alias = ref.watch(aliasProvider);
    final int puntos = ref.watch(puntosTotalesProvider);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xFFD1FAE5),
                      child: Text(
                        alias.isNotEmpty ? alias[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      alias,
                      style: const TextStyle(
                        fontFamily: 'Boldonse',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      '$puntos puntos acumulados',
                      style: const TextStyle(
                        fontFamily: 'HostGrotesk',
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'TU ALIAS',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _aliasController,
                    validator: validarAlias,
                    decoration: InputDecoration(
                      hintText: 'Escribe tu nombre o alias',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'CÓDIGO DEL GRUPO',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _grupoController,
                    decoration: InputDecoration(
                      hintText: 'p. ej. 1A - DAM - 2026',
                      prefixIcon: const Icon(Icons.people_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _guardarCambios,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text(
                        'Guardar cambios',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
