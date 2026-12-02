import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';

void main() {
  test('segundo perfil possui seis componentes e totaliza 24 créditos', () {
    expect(secondProfileUnits.length, 6);
    expect(secondProfileCredits, 24);
    expect(secondProfileHours, 360);
  });

  test('todos os componentes têm código, pré-requisito e departamento', () {
    for (final unit in secondProfileUnits) {
      expect(unit.code, isNotEmpty);
      expect(unit.prerequisite, isNotEmpty);
      expect(unit.department, isNotEmpty);
    }
  });
}
