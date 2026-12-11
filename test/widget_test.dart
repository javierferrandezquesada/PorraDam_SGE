import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_estructura_espacios_flutter/app/app.dart';
import 'package:ui_estructura_espacios_flutter/features/bienvenida/pantalla_bienvenida.dart';
import 'package:ui_estructura_espacios_flutter/features/bienvenida/providers/alias_provider.dart';
import 'package:ui_estructura_espacios_flutter/features/bienvenida/providers/grupo_provider.dart';
import 'package:ui_estructura_espacios_flutter/features/jornada/pantalla_jornadas.dart';
import 'package:ui_estructura_espacios_flutter/features/perfil/pantalla_perfil.dart';

Future<void> _arrancarApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: PorraApp()));
  await tester.pumpAndSettle();
}

void main() {
  // rootBundle guarda en caché el Future de cada JSON. Ese Future se creó
  // dentro de otro test y aquí no se completaría nunca, así que se limpia.
  setUp(() => rootBundle.clear());

  testWidgets('la app arranca y redirige a Bienvenida si no hay alias',
      (tester) async {
    await _arrancarApp(tester);

    expect(find.byType(PantallaBienvenida), findsOneWidget);
    expect(find.byType(PantallaJornadas), findsNothing);
    expect(find.text('Entrar en la porra'), findsOneWidget);
  });

  testWidgets('no deja entrar sin alias y muestra el error de validación',
      (tester) async {
    await _arrancarApp(tester);

    await tester.tap(find.text('Entrar en la porra'));
    await tester.pumpAndSettle();

    expect(
      find.text('Introduce tu nombre o alias para entrar'),
      findsOneWidget,
    );
    expect(find.byType(PantallaBienvenida), findsOneWidget);
  });

  testWidgets('con un alias válido navega a Jornadas y saluda al usuario',
      (tester) async {
    await _entrar(tester, alias: 'Ana', grupo: '1A - DAM');

    expect(find.byType(PantallaJornadas), findsOneWidget);
    expect(
      find.text('Bienvenido, Ana · Tu porra para esta temporada'),
      findsOneWidget,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PantallaJornadas)),
    );
    expect(container.read(grupoProvider), '1A - DAM');
  });

  testWidgets('Jornadas solo muestra partidos de la jornada 1',
      (tester) async {
    await _entrar(tester, alias: 'Ana');

    expect(find.text('Jornada 1'), findsOneWidget); // solo el título
    expect(find.text('Partido 1'), findsOneWidget);
    expect(find.text('Jornada 2'), findsNothing);
    expect(find.textContaining('Pronosticado'), findsNothing);
  });

  testWidgets('Perfil permite cambiar alias y código de grupo',
      (tester) async {
    await _entrar(tester, alias: 'Ana', grupo: '1A - DAM');

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaPerfil), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Luis');
    await tester.enterText(find.byType(TextFormField).at(1), '2B - DAM');
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PantallaPerfil)),
    );
    expect(container.read(aliasProvider), 'Luis');
    expect(container.read(grupoProvider), '2B - DAM');
    expect(find.text('Perfil actualizado'), findsOneWidget);
  });
}

Future<void> _entrar(
  WidgetTester tester, {
  required String alias,
  String grupo = '',
}) async {
  await _arrancarApp(tester);
  await tester.enterText(find.byType(TextFormField).at(0), alias);
  await tester.enterText(find.byType(TextFormField).at(1), grupo);
  await tester.tap(find.text('Entrar en la porra'));
  await tester.pumpAndSettle();
}
