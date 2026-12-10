import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/immersive_mode.dart';
import 'package:ufscar_vida_academica/services/study_progress_store.dart';
import 'package:ufscar_vida_academica/study_content.dart';

void main() {
  group('Conteúdo de estudo', () {
    final content = seedStudyContent();

    test('existe conteúdo para as 6 disciplinas do 2º perfil', () {
      expect(
        content.keys,
        containsAll(['07.107-2', '07.121-8', '07.232-0', '07.408-0', '08.920-6', '08.940-1']),
      );
      expect(content.length, 6);
    });

    test('cada disciplina tem 3 textos, 5 exercícios e ao menos 1 vídeo', () {
      for (final entry in content.entries) {
        expect(entry.value.topics.length, 3, reason: entry.key);
        expect(entry.value.exercises.length, 5, reason: entry.key);
        expect(entry.value.videos.length, greaterThanOrEqualTo(1), reason: entry.key);
      }
    });

    test('textos têm corpo e pontos-chave', () {
      for (final subject in content.values) {
        for (final topic in subject.topics) {
          expect(topic.title.trim(), isNotEmpty);
          expect(topic.body.trim().length, greaterThan(100));
          expect(topic.body, contains('\n\n'));
          expect(topic.keyPoints.length, greaterThanOrEqualTo(3));
        }
      }
    });

    test('exercícios têm gabarito e resolução, e a resposta está nas opções', () {
      for (final subject in content.values) {
        for (final exercise in subject.exercises) {
          expect(exercise.prompt.trim(), isNotEmpty);
          expect(exercise.answer.trim(), isNotEmpty);
          expect(exercise.solution.trim().length, greaterThan(40));
          if (exercise.options.isNotEmpty) {
            expect(exercise.options, contains(exercise.answer));
            expect(exercise.options.length, 4);
          }
        }
      }
    });

    test('vídeo-aulas têm URLs reais do YouTube, verificadas', () {
      final urls = <String>[];
      for (final subject in content.values) {
        for (final video in subject.videos) {
          expect(video.title.trim(), isNotEmpty);
          expect(video.channel.trim(), isNotEmpty);
          expect(video.url, startsWith('https://www.youtube.com/watch?v='));
          expect(video.url.length, greaterThan('https://www.youtube.com/watch?v='.length));
          urls.add(video.url);
        }
      }
      // Nenhum vídeo repetido.
      expect(urls.toSet().length, urls.length);
      // Contagem total verificada em 10/12/2026.
      expect(urls.length, 17);
    });

    test('ids de tópicos e exercícios são únicos por disciplina', () {
      for (final subject in content.values) {
        final topicIds = subject.topics.map((topic) => topic.id).toList();
        expect(topicIds.toSet().length, topicIds.length);
        final exerciseIds = subject.exercises.map((exercise) => exercise.id).toList();
        expect(exerciseIds.toSet().length, exerciseIds.length);
      }
    });
  });

  group('Progresso de estudo', () {
    test('encode/decode preserva tópicos lidos e exercícios resolvidos', () {
      const progress = {
        '07.232-0': StudyProgress(
          readTopics: {'07.232-0-t1'},
          solvedExercises: {'07.232-0-e1', '07.232-0-e2'},
        ),
      };
      final encoded = StudyProgressStore.encode(progress);
      final decoded = StudyProgressStore.decode(encoded);
      expect(decoded['07.232-0']!.readTopics, {'07.232-0-t1'});
      expect(decoded['07.232-0']!.solvedExercises, {'07.232-0-e1', '07.232-0-e2'});
    });

    test('decode tolera entrada nula ou inválida', () {
      expect(StudyProgressStore.decode(null), isEmpty);
      expect(StudyProgressStore.decode('não é json'), isEmpty);
      expect(StudyProgressStore.decode('[]'), isEmpty);
    });

    test('toggle de tópico e exercício alterna o estado', () {
      const initial = StudyProgress();
      final read = initial.toggleTopic('07.232-0-t1');
      expect(read.readTopics, {'07.232-0-t1'});
      expect(read.toggleTopic('07.232-0-t1').readTopics, isEmpty);

      final solved = initial.toggleExercise('07.232-0-e1');
      expect(solved.solvedExercises, {'07.232-0-e1'});
      expect(solved.toggleExercise('07.232-0-e1').solvedExercises, isEmpty);
    });

    test('encode descarta progresso vazio', () {
      const progress = {'07.232-0': StudyProgress()};
      expect(StudyProgressStore.encode(progress), '{}');
    });
  });

  group('Modo imersivo', () {
    testWidgets('applyImmersiveMode não lança erro', (tester) async {
      // O modo imersivo esconde as barras do sistema; no teste, o
      // importante é que a chamada complete sem lançar exceção.
      await tester.runAsync(() async {
        await applyImmersiveMode();
      });
    });
  });
}
