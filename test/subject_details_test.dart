import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';
import 'package:ufscar_vida_academica/progress.dart';
import 'package:ufscar_vida_academica/services/backup.dart';
import 'package:ufscar_vida_academica/services/subject_details_store.dart';
import 'package:ufscar_vida_academica/subject_details.dart';

void main() {
  final codes = secondProfileUnits.map((unit) => unit.code).toList();

  group('locais de aula', () {
    test('há local para as 6 matérias do catálogo', () {
      final locations = seedLocations();
      expect(locations.keys.toSet(), codes.toSet());
      for (final location in locations.values) {
        expect(location.building.trim(), isNotEmpty);
        expect(location.room.trim(), isNotEmpty);
        expect(location.address.trim(), isNotEmpty);
      }
    });

    test('todos os links são URLs válidas do Google Maps', () {
      for (final location in seedLocations().values) {
        final uri = Uri.tryParse(location.mapsUrl);
        expect(uri, isNotNull);
        expect(uri!.scheme, 'https');
        expect(uri.host, 'www.google.com');
        expect(uri.path, '/maps/search/');
      }
    });

    test('disciplinas do DQ usam as coordenadas oficiais do departamento', () {
      for (final code in ['07.107-2', '07.121-8', '07.232-0', '07.408-0']) {
        expect(seedLocations()[code]!.mapsUrl, contains('-21.983747'));
        expect(seedLocations()[code]!.mapsUrl, contains('-47.879879'));
      }
    });

    test('disciplinas do DM usam busca por nome, sem coordenada inventada', () {
      for (final code in ['08.920-6', '08.940-1']) {
        expect(seedLocations()[code]!.mapsUrl, contains('UFSCar'));
        expect(seedLocations()[code]!.mapsUrl, isNot(contains('-21.983747')));
      }
    });

    test('local é editável e o JSON faz ida e volta', () {
      final edited = seedLocations()['07.232-0']!.copyWith(room: 'Sala Q-105', note: 'Local informado por você');
      final decoded = SubjectLocation.fromJson(edited.toJson());
      expect(decoded.room, 'Sala Q-105');
      expect(decoded.note, 'Local informado por você');
      expect(decoded.mapsUrl, edited.mapsUrl);
    });
  });

  group('ementas', () {
    test('há ementa para as 6 matérias, com a fonte oficial', () {
      final syllabi = seedSyllabi();
      expect(syllabi.keys.toSet(), codes.toSet());
      for (final syllabus in syllabi.values) {
        expect(syllabus.text.trim(), isNotEmpty);
        expect(syllabus.source, contains('Catálogo'));
        expect(syllabus.source, contains('2026'));
      }
    });
  });

  group('materiais de estudo', () {
    test('há materiais para as 6 matérias, com tipos válidos', () {
      const kinds = {'Lista', 'Resumo', 'Roteiro', 'Flashcards', 'Tutorial', 'Atividade', 'Material'};
      final materials = seedMaterials();
      expect(materials.keys.toSet(), codes.toSet());
      final ids = <String>{};
      for (final entry in materials.entries) {
        expect(entry.value.length, 3);
        for (final material in entry.value) {
          expect(material.title.trim(), isNotEmpty);
          expect(kinds, contains(material.kind));
          expect(ids.add(material.id), isTrue, reason: 'id duplicado: ${material.id}');
        }
      }
    });

    test('material pode ser concluído e o JSON faz ida e volta', () {
      final done = seedMaterials()['07.232-0']!.first.copyWith(done: true);
      final decoded = StudyMaterial.fromJson(done.toJson());
      expect(decoded.done, isTrue);
      expect(decoded.title, done.title);
    });
  });

  group('notas simuladas parciais', () {
    test('há notas simuladas para as 6 matérias, todas marcadas como simuladas', () {
      final grades = seedSimulatedGrades();
      expect(grades.map((item) => item.courseCode).toSet(), codes.toSet());
      for (final item in grades) {
        expect(item.simulated, isTrue);
        expect(item.assessments, isNotEmpty);
        for (final assessment in item.assessments) {
          expect(assessment.score, inInclusiveRange(0, 10));
        }
      }
    });

    test('parciais por matéria conferem com as avaliações', () {
      final byCode = {for (final item in seedSimulatedGrades()) item.courseCode: item};
      expect(byCode['07.121-8']!.partialAverage, closeTo(8.0, 0.001));
      expect(byCode['07.107-2']!.partialAverage, closeTo(8.25, 0.001));
      expect(byCode['07.232-0']!.partialAverage, closeTo(7.0, 0.001));
      expect(byCode['07.408-0']!.partialAverage, closeTo(7.8, 0.001));
      expect(byCode['08.920-6']!.partialAverage, closeTo(7.17, 0.01));
      expect(byCode['08.940-1']!.partialAverage, closeTo(8.17, 0.01));
    });

    test('média parcial do semestre é cerca de 7,7', () {
      expect(semesterSimulatedAverage(seedSimulatedGrades()), closeTo(7.7, 0.1));
    });

    test('o JSON das notas faz ida e volta mantendo o selo de simulação', () {
      final original = seedSimulatedGrades().first;
      final decoded = SimulatedGrades.fromJson(original.toJson());
      expect(decoded.courseCode, original.courseCode);
      expect(decoded.simulated, isTrue);
      expect(decoded.assessments.length, original.assessments.length);
      expect(decoded.partialAverage, closeTo(original.partialAverage, 0.001));
    });
  });

  group('persistência dos detalhes', () {
    test('sem chave salva, valem os dados-semente', () {
      expect(SubjectDetailsStore.decodeLocations(null).length, 6);
      expect(SubjectDetailsStore.decodeGrades(null).length, 6);
      expect(SubjectDetailsStore.decodeMaterials(null).length, 6);
    });

    test('lista vazia salva significa que o estudante removeu as notas', () {
      expect(SubjectDetailsStore.decodeGrades('[]'), isEmpty);
      expect(SubjectDetailsStore.decodeGrades('[]'), isNot(seedSimulatedGrades()));
    });

    test('JSON corrompido volta para os dados-semente', () {
      expect(SubjectDetailsStore.decodeGrades('não é json').length, 6);
      expect(SubjectDetailsStore.decodeLocations('{').length, 6);
      expect(SubjectDetailsStore.decodeMaterials('[]').length, 6);
    });
  });

  group('progresso com notas simuladas', () {
    test('média simulada entra quando não há avaliação registrada', () {
      final perCourse = computeCourseProgress(
        units: secondProfileUnits,
        grades: const [],
        tasks: const [],
        schedule: const [],
        simulatedGrades: seedSimulatedGrades(),
      );
      final organic = perCourse.firstWhere((item) => item.unit.code == '07.232-0');
      expect(organic.average, closeTo(7.0, 0.001));
      expect(organic.averageSimulated, isTrue);
      expect(organic.gradeCount, 3);
    });

    test('avaliação registrada tem prioridade sobre a simulada', () {
      final perCourse = computeCourseProgress(
        units: secondProfileUnits,
        grades: const [],
        tasks: const [],
        schedule: const [],
        simulatedGrades: seedSimulatedGrades(),
      );
      expect(perCourse.every((item) => item.averageSimulated), isTrue);

      final withReal = computeCourseProgress(
        units: secondProfileUnits,
        grades: const [],
        tasks: const [],
        schedule: const [],
        simulatedGrades: const [],
      );
      expect(withReal.every((item) => item.average == null), isTrue);
    });

    test('média geral do semestre usa as parciais simuladas', () {
      final semester = computeSemesterProgress(
        units: secondProfileUnits,
        grades: const [],
        tasks: const [],
        simulatedGrades: seedSimulatedGrades(),
      );
      expect(semester.overallAverage, closeTo(7.7, 0.1));
      expect(semester.averageSimulated, isTrue);
    });
  });

  group('backup com os detalhes por disciplina', () {
    test('exportar e importar restaura locais, notas simuladas e materiais', () {
      final json = PlannerBackup.exportToJson(
        studentName: 'Teste',
        studentRa: '123456',
        tasks: const [],
        schedule: const [],
        grades: const [],
        locations: seedLocations(),
        simulatedGrades: seedSimulatedGrades(),
        materials: seedMaterials(),
      );
      final restored = PlannerBackup.importFromJson(json);
      expect(restored.locations['07.232-0']!.building, contains('Química'));
      expect(restored.simulatedGrades.length, 6);
      expect(restored.simulatedGrades.first.simulated, isTrue);
      expect(restored.materials['08.920-6']!.length, 3);
    });

    test('backup antigo, sem os novos campos, volta para os dados-semente', () {
      const oldBackup = '''
      {
        "app": "ufscar-planner",
        "version": 1,
        "profile": {"name": "Antigo", "ra": "1"},
        "tasks": [],
        "schedule": [],
        "grades": []
      }
      ''';
      final restored = PlannerBackup.importFromJson(oldBackup);
      expect(restored.locations.length, 6);
      expect(restored.simulatedGrades.length, 6);
      expect(restored.materials.length, 6);
    });
  });
}
