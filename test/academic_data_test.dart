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

  test('grade apresenta exatamente as faixas informadas para os cinco dias', () {
    expect(weeklySchedule.length, 18);
    expect(weeklySchedule.where((entry) => entry.day == 'Segunda-feira').length, 4);
    expect(weeklySchedule.where((entry) => entry.day == 'Terça-feira').length, 4);
    expect(weeklySchedule.where((entry) => entry.day == 'Quarta-feira').length, 4);
    expect(weeklySchedule.where((entry) => entry.day == 'Quinta-feira').length, 4);
    expect(weeklySchedule.where((entry) => entry.day == 'Sexta-feira').length, 2);
  });

  test('as seis disciplinas recebem quatro horas semanais cada', () {
    for (final unit in secondProfileUnits) {
      final slots = weeklySchedule.where((entry) => entry.courseCode == unit.code).length;
      expect(slots, 2, reason: 'Cada disciplina deve ter dois blocos de duas horas.');
    }
  });

  test('há quatro faixas compondo os dois blocos duplos de laboratório', () {
    expect(weeklySchedule.where((entry) => entry.isDoubleLab).length, 4);
  });

  test('há dados ilustrativos para as seis disciplinas', () {
    expect(demoGrades.length, 6);
    expect(demoGrades.map((grade) => grade.courseCode).toSet().length, 6);
  });
}
