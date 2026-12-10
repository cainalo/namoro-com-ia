import 'dart:convert';

import 'academic_data.dart';

// Controle de faltas por disciplina.
//
// Regra da UFSCar: frequência mínima de 75% da carga horária, ou seja,
// no máximo 25% de faltas. Cada falta registrada é uma aula perdida, com
// data e duração em minutos (um bloco de aula tem 2 h; uma manhã ou tarde
// inteira de laboratório pode ter 4 h). Nada aqui é inventado: a carga
// horária total vem dos créditos do catálogo e as faltas são registradas
// pelo estudante.

/// Limite de faltas: 25% da carga horária.
const double attendanceLimitPercent = 25.0;

/// Frequência mínima exigida: 75%.
const double attendanceMinimumPercent = 75.0;

enum AttendanceStatus {
  /// Menos de 15% de faltas.
  ok,

  /// De 15% a menos de 20%: perto do limite, vale atenção.
  warning,

  /// De 20% a menos de 25%: risco real de reprovação por falta.
  risk,

  /// 25% ou mais: reprovado por falta.
  failed,
}

String attendanceStatusLabel(AttendanceStatus status) {
  return switch (status) {
    AttendanceStatus.ok => 'Dentro do limite',
    AttendanceStatus.warning => 'Atenção',
    AttendanceStatus.risk => 'Risco de reprovação',
    AttendanceStatus.failed => 'Reprovado por falta',
  };
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.courseCode,
    required this.date,
    required this.minutes,
  });

  final String id;
  final String courseCode;

  /// Dia da aula perdida (sem hora).
  final DateTime date;

  /// Duração da aula perdida, em minutos (120 = um bloco de 2 h).
  final int minutes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseCode': courseCode,
    'date': date.toIso8601String(),
    'minutes': minutes,
  };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse(json['date']?.toString() ?? '');
    return AttendanceRecord(
      id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      courseCode: json['courseCode']?.toString() ?? '',
      date: parsedDate == null ? DateTime.now() : DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      minutes: (json['minutes'] as num?)?.toInt() ?? 120,
    );
  }

  AttendanceRecord copyWith({String? courseCode, DateTime? date, int? minutes}) {
    return AttendanceRecord(
      id: id,
      courseCode: courseCode ?? this.courseCode,
      date: date ?? this.date,
      minutes: minutes ?? this.minutes,
    );
  }
}

List<AttendanceRecord> decodeAttendanceRecords(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((entry) => AttendanceRecord.fromJson(Map<String, dynamic>.from(entry)))
        .where((record) => record.courseCode.isNotEmpty && record.minutes > 0)
        .toList();
  } catch (_) {
    return [];
  }
}

class AttendanceSummary {
  const AttendanceSummary({
    required this.unit,
    required this.missedMinutes,
    required this.missedCount,
    required this.totalMinutes,
    required this.limitMinutes,
    required this.remainingMinutes,
    required this.missedPercent,
    required this.status,
  });

  final CourseUnit unit;

  /// Minutos de aula perdidos.
  final int missedMinutes;

  /// Quantidade de faltas registradas.
  final int missedCount;

  /// Carga horária total da disciplina, em minutos.
  final int totalMinutes;

  /// Limite de faltas (25% da carga horária), em minutos.
  final int limitMinutes;

  /// Minutos de falta que ainda podem ocorrer antes do limite.
  final int remainingMinutes;

  /// Percentual da carga horária perdido.
  final double missedPercent;

  final AttendanceStatus status;

  /// Aulas de 2 h que ainda podem ser perdidas antes do limite.
  double get remainingClasses => remainingMinutes / 120;

  /// Horas perdidas, com uma casa decimal quando necessário.
  String get missedHoursLabel => formatAttendanceHours(missedMinutes);

  String get limitHoursLabel => formatAttendanceHours(limitMinutes);
}

String formatAttendanceHours(int minutes) {
  if (minutes % 60 == 0) return '${minutes ~/ 60} h';
  return '${(minutes / 60).toStringAsFixed(1).replaceAll('.', ',')} h';
}

AttendanceStatus statusForPercent(double percent) {
  if (percent >= attendanceLimitPercent) return AttendanceStatus.failed;
  if (percent >= 20) return AttendanceStatus.risk;
  if (percent >= 15) return AttendanceStatus.warning;
  return AttendanceStatus.ok;
}

List<AttendanceSummary> computeAttendance({
  required List<CourseUnit> units,
  required List<AttendanceRecord> records,
}) {
  return units.map((unit) {
    final unitRecords = records.where((record) => record.courseCode == unit.code).toList();
    final missed = unitRecords.fold<int>(0, (sum, record) => sum + record.minutes);
    final totalMinutes = unit.hours * 60;
    final limitMinutes = (totalMinutes * attendanceLimitPercent / 100).round();
    final percent = totalMinutes == 0 ? 0.0 : missed / totalMinutes * 100;
    return AttendanceSummary(
      unit: unit,
      missedMinutes: missed,
      missedCount: unitRecords.length,
      totalMinutes: totalMinutes,
      limitMinutes: limitMinutes,
      remainingMinutes: limitMinutes - missed,
      missedPercent: percent,
      status: statusForPercent(percent),
    );
  }).toList();
}
