import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_estructura_espacios_flutter/app/app.dart';
import 'package:ui_estructura_espacios_flutter/features/bienvenida/pantalla_bienvenida.dart';
import 'package:ui_estructura_espacios_flutter/features/jornada/pantalla_jornadas.dart';

Future<void> _arrancarApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: PorraApp()));
  await tester.pumpAndSettle();
}

void main() {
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
    await _arrancarApp(tester);

    await tester.enterText(find.byType(TextFormField).first, 'Ana');
    await tester.tap(find.text('Entrar en la porra'));
    await tester.pumpAndSettle();

    expect(find.byType(PantallaJornadas), findsOneWidget);
    expect(
      find.text('Bienvenido, Ana · Tu porra para esta temporada'),
      findsOneWidget,
    );
  });
}
