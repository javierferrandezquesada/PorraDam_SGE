import 'package:flutter_test/flutter_test.dart';
import 'package:ui_estructura_espacios_flutter/features/clasificacion/puntuacion.dart';
import 'package:ui_estructura_espacios_flutter/features/jornada/models/partido.dart';
import 'package:ui_estructura_espacios_flutter/features/jornada/models/pronostico.dart';

Partido _partido(int golesLocal, int golesVisitante) => Partido(
      id: 1,
      jornada: 1,
      local: 'Local',
      escudoLocal: '',
      visitante: 'Visitante',
      escudoVisitante: '',
      golesLocal: golesLocal,
      golesVisitante: golesVisitante,
    );

Pronostico _pronostico(int local, int visitante) =>
    Pronostico(partidoId: 1, local: local, visitante: visitante);

void main() {
  group('puntosDe con resultado real 2-1 (victoria local)', () {
    final partido = _partido(2, 1);

    test('8 puntos: resultado exacto', () {
      expect(puntosDe(_pronostico(2, 1), partido), 8);
    });

    test('4 puntos: 1X2 + goles del visitante', () {
      expect(puntosDe(_pronostico(3, 1), partido), 4);
    });

    test('4 puntos: 1X2 + goles del local', () {
      expect(puntosDe(_pronostico(2, 0), partido), 4);
    });

    test('2 puntos: solo 1X2', () {
      expect(puntosDe(_pronostico(1, 0), partido), 2);
    });

    test('2 puntos: solo goles del local', () {
      expect(puntosDe(_pronostico(2, 2), partido), 2);
    });

    test('2 puntos: solo goles del visitante', () {
      expect(puntosDe(_pronostico(0, 1), partido), 2);
    });

    test('0 puntos: ningún acierto', () {
      expect(puntosDe(_pronostico(0, 3), partido), 0);
    });
  });

  group('puntosDe con resultado real 1-1 (empate)', () {
    final partido = _partido(1, 1);

    test('8 puntos: empate exacto', () {
      expect(puntosDe(_pronostico(1, 1), partido), 8);
    });

    test('2 puntos: acierta el empate con otro marcador', () {
      expect(puntosDe(_pronostico(0, 0), partido), 2);
    });

    test('2 puntos: falla el signo pero acierta los goles del local', () {
      expect(puntosDe(_pronostico(1, 0), partido), 2);
    });

    test('0 puntos: falla signo y goles', () {
      expect(puntosDe(_pronostico(0, 2), partido), 0);
    });
  });

  group('puntosDe con resultado real 0-2 (victoria visitante)', () {
    final partido = _partido(0, 2);

    test('8 puntos: resultado exacto', () {
      expect(puntosDe(_pronostico(0, 2), partido), 8);
    });

    test('4 puntos: 1X2 + goles del local', () {
      expect(puntosDe(_pronostico(0, 1), partido), 4);
    });

    test('2 puntos: solo 1X2', () {
      expect(puntosDe(_pronostico(1, 3), partido), 2);
    });

    test('0 puntos: pronostica victoria local', () {
      expect(puntosDe(_pronostico(3, 1), partido), 0);
    });
  });
}
