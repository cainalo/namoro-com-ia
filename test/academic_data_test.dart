import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';

void main() {
  test('perfil curricular 02 contém seis disciplinas, 24 créditos e 360 horas', () {
    expect(secondProfileUnits.length, 6);
    expect(secondProfileCredits, 24);
    expect(secondProfileHours, 360);
    expect(secondProfileUnits.any((unit) => unit.code == '08.940-1'), isTrue);
    expect(secondProfileUnits.any((unit) => unit.code == '08.940-0'), isFalse);
  });

  test('disciplinas têm códigos únicos e informações curriculares', () {
    final codes = secondProfileUnits.map((unit) => unit.code).toSet();
    expect(codes.length, secondProfileUnits.length);
    expect(secondProfileUnits.every((unit) => unit.name.isNotEmpty), isTrue);
    expect(secondProfileUnits.every((unit) => unit.prerequisite.isNotEmpty), isTrue);
    expect(secondProfileUnits.every((unit) => unit.department.isNotEmpty), isTrue);
  });

  test('componentes práticos e teóricos preservam a carga curricular', () {
    for (final unit in secondProfileUnits) {
      expect(unit.credits, unit.theoryCredits + unit.practiceCredits);
      expect(unit.hours, unit.credits * 15);
    }
  });
}
