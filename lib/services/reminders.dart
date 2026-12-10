import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../planner_data.dart';

// Lembretes locais das atividades da agenda.
//
// Cada lembrete é uma regra por atividade: avisar no dia do prazo ou um
// dia antes, no horário escolhido pelo estudante. Não há notificações
// remotas nem backend: tudo é agendado no próprio dispositivo com
// flutter_local_notifications. Na versão web o plugin não é suportado
// pelo navegador, então o serviço fica inativo e a tela informa isso.
//
// As funções puras (decode, reminderDateTime) são testadas sem depender
// do plugin; o ReminderService só envolve as chamadas ao sistema.

class ReminderRule {
  const ReminderRule({
    required this.taskId,
    required this.kind,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  /// Identificador da atividade na agenda.
  final String taskId;

  /// 'sameDay' (no dia do prazo) ou 'dayBefore' (um dia antes).
  final String kind;
  final int hour;
  final int minute;
  final bool enabled;

  bool get isDayBefore => kind == 'dayBefore';

  String get label => isDayBefore ? 'Um dia antes' : 'No dia do prazo';

  Map<String, dynamic> toJson() => {
    'taskId': taskId,
    'kind': kind,
    'hour': hour,
    'minute': minute,
    'enabled': enabled,
  };

  factory ReminderRule.fromJson(Map<String, dynamic> json) => ReminderRule(
    taskId: json['taskId']?.toString() ?? '',
    kind: json['kind']?.toString() == 'dayBefore' ? 'dayBefore' : 'sameDay',
    hour: (json['hour'] as num?)?.toInt().clamp(0, 23) ?? 8,
    minute: (json['minute'] as num?)?.toInt().clamp(0, 59) ?? 0,
  );

  ReminderRule copyWith({bool? enabled, int? hour, int? minute}) => ReminderRule(
    taskId: taskId,
    kind: kind,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
  );
}

List<ReminderRule> decodeReminderRules(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((entry) => ReminderRule.fromJson(Map<String, dynamic>.from(entry)))
        .where((rule) => rule.taskId.isNotEmpty)
        .toList();
  } catch (_) {
    return [];
  }
}

/// Data e hora em que uma regra dispara para uma atividade, ou null
/// quando a regra está desligada. O horário é o escolhido pelo estudante;
/// o dia é o do prazo (sameDay) ou o dia anterior (dayBefore).
DateTime? reminderDateTime(PlannerTask task, ReminderRule rule) {
  if (!rule.enabled) return null;
  final base = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day, rule.hour, rule.minute);
  return rule.isDayBefore ? base.subtract(const Duration(days: 1)) : base;
}

/// Todas as datas e horas ativas de uma atividade, ordenadas.
List<DateTime> reminderDateTimes(PlannerTask task, List<ReminderRule> rules) {
  final moments = rules
      .where((rule) => rule.taskId == task.id)
      .map((rule) => reminderDateTime(task, rule))
      .whereType<DateTime>()
      .toList();
  moments.sort();
  return moments;
}

bool taskHasReminder(String taskId, List<ReminderRule> rules) {
  return rules.any((rule) => rule.taskId == taskId && rule.enabled);
}

class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Lembretes só funcionam fora da web: o plugin não é suportado pelo
  /// navegador, e as chamadas viram operações sem efeito.
  bool get supported => !kIsWeb;

  Future<bool> initialize() async {
    if (!supported) return false;
    if (_initialized) return true;
    try {
      tzdata.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: settings);
      _initialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Pede a permissão de notificações em tempo de execução (Android 13+).
  /// Retorna false quando não é suportado ou a permissão foi negada.
  Future<bool> requestPermission() async {
    if (!supported) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return false;
      return await android.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  int _notificationId(String taskId, String kind) {
    var hash = 2166136261;
    for (final unit in taskId.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return (hash % 100000000) * 2 + (kind == 'dayBefore' ? 1 : 0);
  }

  Future<void> scheduleTask(
    PlannerTask task,
    List<ReminderRule> rules, {
    required bool globalEnabled,
  }) async {
    await cancelTask(task.id);
    if (!supported || !globalEnabled || task.isDone) return;
    if (!await initialize()) return;
    final now = DateTime.now();
    for (final rule in rules.where((item) => item.taskId == task.id)) {
      final moment = reminderDateTime(task, rule);
      if (moment == null || !moment.isAfter(now)) continue;
      try {
        await _plugin.zonedSchedule(
          id: _notificationId(task.id, rule.kind),
          title: task.title,
          body: 'Prazo ' + (rule.isDayBefore ? 'amanhã' : 'hoje') + ' • UFSCar Planner',
          scheduledDate: tz.TZDateTime.from(moment, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'ufscar_planner_reminders',
              'Lembretes acadêmicos',
              channelDescription: 'Lembretes de provas, trabalhos e prazos da agenda.',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (_) {
        // Um agendamento que falha não impede os demais.
      }
    }
  }

  Future<void> cancelTask(String taskId) async {
    if (!supported) return;
    try {
      await _plugin.cancel(id: _notificationId(taskId, 'sameDay'));
      await _plugin.cancel(id: _notificationId(taskId, 'dayBefore'));
    } catch (_) {
      // Sem efeito quando o plugin não está disponível.
    }
  }

  Future<void> cancelAll() async {
    if (!supported) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Sem efeito quando o plugin não está disponível.
    }
  }

  Future<void> rescheduleAll(
    List<PlannerTask> tasks,
    List<ReminderRule> rules, {
    required bool globalEnabled,
  }) async {
    if (!supported) return;
    await cancelAll();
    if (!globalEnabled) return;
    for (final task in tasks) {
      await scheduleTask(task, rules, globalEnabled: globalEnabled);
    }
  }
}
