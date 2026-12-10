import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';
import 'package:ufscar_vida_academica/attendance.dart';
import 'package:ufscar_vida_academica/services/attendance_store.dart';

void main() {
  group('Controle de faltas', () {
    test('Carga horária e limite de 25% por disciplina', () {
      final summaries = computeAttendance(units: secondProfileUnits, records: const []);
      final inorganica = summaries.firstWhere((item) => item.unit.code == '07.121-8');
      // 4 créditos = 60 h; limite de 25% = 15 h.
      expect(inorganica.totalMinutes, 60 * 60);
      expect(inorganica.limitMinutes, 15 * 60);
      expect(inorganica.missedMinutes, 0);
      expect(inorganica.missedPercent, 0);
      expect(inorganica.status, AttendanceStatus.ok);
      expect(inorganica.remainingMinutes, 15 * 60);
    });

    test('Percentual e status evoluem com as faltas registradas', () {
      final unit = secondProfileUnits.firstWhere((item) => item.code == '07.121-8');
      AttendanceSummary summarize(int missedMinutes) {
        return computeAttendance(
          units: [unit],
          records: [
            AttendanceRecord(id: 'f1', courseCode: '07.121-8', date: DateTime(2026, 9, 1), minutes: missedMinutes),
          ],
        ).first;
      }
      // 6 h de 60 h = 10%: dentro do limite.
      expect(summarize(6 * 60).status, AttendanceStatus.ok);
      // 9 h de 60 h = 15%: atenção.
      expect(summarize(9 * 60).status, AttendanceStatus.warning);
      expect(summarize(9 * 60).missedPercent, closeTo(15, 0.01));
      // 12 h de 60 h = 20%: risco.
      expect(summarize(12 * 60).status, AttendanceStatus.risk);
      // 15 h de 60 h = 25%: reprovado por falta.
      final failed = summarize(15 * 60);
      expect(failed.status, AttendanceStatus.failed);
      expect(failed.remainingMinutes, 0);
      // Acima do limite: restante negativo.
      expect(summarize(16 * 60).remainingMinutes, -60);
    });

    test('Aulas restantes de 2 h antes do limite', () {
      final unit = secondProfileUnits.firstWhere((item) => item.code == '07.121-8');
      final summary = computeAttendance(
        units: [unit],
        records: [
          AttendanceRecord(id: 'f1', courseCode: '07.121-8', date: DateTime(2026, 9, 1), minutes: 120),
          AttendanceRecord(id: 'f2', courseCode: '07.121-8', date: DateTime(2026, 9, 8), minutes: 120),
        ],
      ).first;
      // Limite 15 h, faltaram 4 h: restam 11 h = 5,5 aulas de 2 h.
      expect(summary.missedMinutes, 240);
      expect(summary.missedCount, 2);
      expect(summary.remainingMinutes, 11 * 60);
      expect(summary.remainingClasses, closeTo(5.5, 0.01));
    });

    test('Faltas de outras disciplinas não se misturam', () {
      final summaries = computeAttendance(
        units: secondProfileUnits,
        records: [
          AttendanceRecord(id: 'f1', courseCode: '08.920-6', date: DateTime(2026, 9, 1), minutes: 120),
        ],
      );
      final calculo = summaries.firstWhere((item) => item.unit.code == '08.920-6');
      final organica = summaries.firstWhere((item) => item.unit.code == '07.232-0');
      expect(calculo.missedMinutes, 120);
      expect(organica.missedMinutes, 0);
    });

    test('Formato de horas de faltas', () {
      expect(formatAttendanceHours(120), '2 h');
      expect(formatAttendanceHours(90), '1,5 h');
      expect(formatAttendanceHours(60), '1 h');
      expect(formatAttendanceHours(0), '0 h');
    });

    test('Rótulos de status', () {
      expect(attendanceStatusLabel(AttendanceStatus.ok), 'Dentro do limite');
      expect(attendanceStatusLabel(AttendanceStatus.warning), 'Atenção');
      expect(attendanceStatusLabel(AttendanceStatus.risk), 'Risco de reprovação');
      expect(attendanceStatusLabel(AttendanceStatus.failed), 'Reprovado por falta');
    });

    test('Encode e decode de faltas preservam os dados', () {
      final records = [
        AttendanceRecord(id: 'f1', courseCode: '07.121-8', date: DateTime(2026, 9, 1), minutes: 120),
        AttendanceRecord(id: 'f2', courseCode: '08.920-6', date: DateTime(2026, 9, 2), minutes: 240),
      ];
      final decoded = AttendanceStore.decode(AttendanceStore.encode(records));
      expect(decoded.length, 2);
      expect(decoded.first.courseCode, '07.121-8');
      expect(decoded.first.minutes, 120);
      expect(decoded.first.date, DateTime(2026, 9, 1));
      expect(decoded.last.minutes, 240);
    });

    test('Decode tolera entrada nula ou inválida', () {
      expect(AttendanceStore.decode(null), isEmpty);
      expect(AttendanceStore.decode(''), isEmpty);
      expect(AttendanceStore.decode('não é json'), isEmpty);
      expect(AttendanceStore.decode('[]'), isEmpty);
      expect(decodeAttendanceRecords('[{"courseCode": "", "minutes": 120}]'), isEmpty);
      expect(decodeAttendanceRecords('[{"courseCode": "07.121-8", "minutes": 0}]'), isEmpty);
    });
  });
}
