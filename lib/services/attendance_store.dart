import 'dart:convert';

import '../attendance.dart';

// Persistência das faltas registradas pelo estudante.
//
// A chave é nova nesta fase; não há migração de dados antigos porque as
// faltas não existiam antes: quem atualiza o aplicativo começa com a
// lista vazia, sem apagar nenhum outro dado.

class AttendanceStore {
  static const String attendanceKey = 'attendance_v1';

  static String encode(List<AttendanceRecord> records) {
    return jsonEncode(records.map((record) => record.toJson()).toList());
  }

  static List<AttendanceRecord> decode(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    return decodeAttendanceRecords(raw);
  }
}
