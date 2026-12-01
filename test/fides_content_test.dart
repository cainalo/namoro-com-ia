
import 'package:flutter_test/flutter_test.dart';
import 'package:fides_et_oratio/core/fides_content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FidesContent content;

  setUpAll(() async {
    content = await FidesContent.load();
  });

  test('keeps all Fides studies and prayer texts', () {
    expect(content.studies, hasLength(38));
    expect(content.prayers, hasLength(17));
    expect(content.studies.any((study) => study['id'] == 'cristo'), isTrue);
    expect(content.prayers.any((prayer) => prayer['id'] == 'our-father'), isTrue);
  });

  test('includes the complete Catholic Bible index', () {
    expect(content.bibleBooks, hasLength(73));
    expect(content.bibleIndex['totalChapters'], 1334);
    expect(content.bibleIndex['totalVerses'], 35816);
  });

  test('loads the Bible volume on demand', () async {
    final volume = await content.bibleVolume(1);
    final books = volume['books'] as List;
    expect(books, isNotEmpty);
    expect(books.first['id'], 'GEN');
    final chapters = books.first['chapters'] as Map;
    final firstVerse = (chapters['1'] as List).first;
    expect(firstVerse['v'], 1);
    expect(firstVerse['t'], isNotEmpty);
  });

  test('loads the Brazilian liturgical calendar for 2026', () {
    final day = content.liturgicalDay(DateTime(2026, 12, 1));
    expect(day, isNotNull);
    expect(day!['date'], '2026-12-01');
    expect(day['season']['name']['pt-BR'], 'Advento');
  });

  test('retains examination, rosary and celebration material', () {
    expect(content.conscience, hasLength(10));
    expect(content.rosaryMysteries, hasLength(4));
    expect(content.celebrationCatalog['groups'], hasLength(4));
  });
}
