
import 'dart:convert';
import 'package:flutter/services.dart';

typedef FidesJson = Map<String, dynamic>;

class FidesContent {
  FidesContent({
    required this.studies,
    required this.prayers,
    required this.conscience,
    required this.rosaryMysteries,
    required this.celebrationCatalog,
    required this.bibleIndex,
    required this.studyNotes,
    required this.liturgicalYears,
  });

  final List<FidesJson> studies;
  final List<FidesJson> prayers;
  final List<FidesJson> conscience;
  final List<FidesJson> rosaryMysteries;
  final FidesJson celebrationCatalog;
  final FidesJson bibleIndex;
  final List<FidesJson> studyNotes;
  final Map<int, FidesJson> liturgicalYears;
  final Map<String, FidesJson> _volumeCache = {};

  static Future<FidesContent> load() async {
    Future<dynamic> read(String path) async =>
        jsonDecode(await rootBundle.loadString(path));
    final values = await Future.wait([
      read('assets/data/studies.json'),
      read('assets/data/prayers.json'),
      read('assets/data/conscience.json'),
      read('assets/data/rosary-mysteries.json'),
      read('assets/data/celebration-catalog.json'),
      read('assets/data/bible/index.json'),
      read('assets/data/bible/study-notes.json'),
      read('assets/data/liturgy/ordinary-brazil-2026.json'),
      read('assets/data/liturgy/ordinary-brazil-2027.json'),
    ]);
    return FidesContent(
      studies: _maps(values[0]),
      prayers: _maps(values[1]),
      conscience: _maps(values[2]),
      rosaryMysteries: _maps(values[3]),
      celebrationCatalog: _map(values[4]),
      bibleIndex: _map(values[5]),
      studyNotes: _maps(values[6]),
      liturgicalYears: {
        2026: _map(values[7]),
        2027: _map(values[8]),
      },
    );
  }

  Future<FidesJson> bibleVolume(int number) async {
    final path = 'assets/data/bible/volume-' + number.toString() + '.json';
    if (_volumeCache.containsKey(path)) return _volumeCache[path]!;
    final volume = _map(jsonDecode(await rootBundle.loadString(path)));
    _volumeCache[path] = volume;
    return volume;
  }

  List<FidesJson> get bibleBooks => _maps(bibleIndex['books']);

  FidesJson? liturgicalDay([DateTime? date]) {
    final day = date ?? DateTime.now();
    final year = liturgicalYears[day.year];
    if (year == null) return null;
    final dateKey = day.year.toString().padLeft(4, '0') + '-' +
        day.month.toString().padLeft(2, '0') + '-' +
        day.day.toString().padLeft(2, '0');
    for (final item in _maps(year['days'])) {
      if (item['date'] == dateKey) return item;
    }
    return null;
  }

  static FidesJson _map(dynamic value) {
    if (value is Map) return value.map((key, value) => MapEntry('$key', value));
    return <String, dynamic>{};
  }

  static List<FidesJson> _maps(dynamic value) {
    if (value is! List) return <FidesJson>[];
    return value.whereType<Map>().map(_map).toList();
  }
}
