
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FidesProgress extends ChangeNotifier {
  FidesProgress({required this.userId, required this.supabaseEnabled});

  final String? userId;
  final bool supabaseEnabled;
  final Set<String> favorites = <String>{};
  final Set<String> completedStudies = <String>{};
  final Set<String> completedPrayers = <String>{};
  bool loading = true;
  bool syncing = false;
  String? syncMessage;

  String get _scope => userId ?? 'local';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    favorites
      ..clear()
      ..addAll(prefs.getStringList('fides:favorites:' + _scope) ?? const []);
    completedStudies
      ..clear()
      ..addAll(prefs.getStringList('fides:completed-studies:' + _scope) ?? const []);
    completedPrayers
      ..clear()
      ..addAll(prefs.getStringList('fides:completed-prayers:' + _scope) ?? const []);

    if (supabaseEnabled && userId != null) {
      try {
        final row = await Supabase.instance.client
            .from('fides_user_progress')
            .select('favorites, completed_studies, completed_prayers')
            .eq('user_id', userId!)
            .maybeSingle();
        if (row != null) {
          favorites
            ..clear()
            ..addAll(_strings(row['favorites']));
          completedStudies
            ..clear()
            ..addAll(_strings(row['completed_studies']));
          completedPrayers
            ..clear()
            ..addAll(_strings(row['completed_prayers']));
          await _saveLocal(prefs);
        }
      } catch (_) {
        syncMessage = 'Progresso local disponível. A sincronização será retomada quando houver conexão.';
      }
    }
    loading = false;
    notifyListeners();
  }

  bool isFavorite(String id) => favorites.contains(id);
  bool isStudyComplete(String id) => completedStudies.contains(id);
  bool isPrayerComplete(String id) => completedPrayers.contains(id);

  void toggleFavorite(String id) {
    if (!favorites.add(id)) favorites.remove(id);
    _changed();
  }

  void setStudyComplete(String id, bool value) {
    if (value) {
      completedStudies.add(id);
    } else {
      completedStudies.remove(id);
    }
    _changed();
  }

  void setPrayerComplete(String id, bool value) {
    if (value) {
      completedPrayers.add(id);
    } else {
      completedPrayers.remove(id);
    }
    _changed();
  }

  void _changed() {
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await _saveLocal(prefs);
    if (!supabaseEnabled || userId == null) return;
    syncing = true;
    syncMessage = null;
    notifyListeners();
    try {
      await Supabase.instance.client.from('fides_user_progress').upsert({
        'user_id': userId,
        'favorites': favorites.toList()..sort(),
        'completed_studies': completedStudies.toList()..sort(),
        'completed_prayers': completedPrayers.toList()..sort(),
      }, onConflict: 'user_id');
    } catch (_) {
      syncMessage = 'Sem conexão: suas alterações permanecem salvas neste aparelho.';
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> _saveLocal(SharedPreferences prefs) async {
    await prefs.setStringList('fides:favorites:' + _scope, favorites.toList());
    await prefs.setStringList(
        'fides:completed-studies:' + _scope, completedStudies.toList());
    await prefs.setStringList(
        'fides:completed-prayers:' + _scope, completedPrayers.toList());
  }

  List<String> _strings(dynamic value) =>
      value is List ? value.whereType<String>().toList() : <String>[];
}
