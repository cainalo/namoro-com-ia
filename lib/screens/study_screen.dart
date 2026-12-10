import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../academic_data.dart';
import '../services/study_progress_store.dart';
import '../study_content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/ufscar_icons.dart';

// Tela de estudo de uma disciplina: textos para ler, exercícios com
// gabarito e resolução, e vídeo-aulas.
//
// O gabarito e a resolução de cada exercício ficam escondidos até o
// estudante tocar em "Ver gabarito e resolução": a ideia é tentar
// resolver primeiro. O progresso (tópico lido, exercício resolvido) é
// salvo localmente e volta para a tela de detalhe da disciplina.

class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    required this.unit,
    required this.content,
    required this.progress,
    required this.onProgressChanged,
  });

  final CourseUnit unit;
  final SubjectStudyContent content;
  final StudyProgress progress;
  final void Function(StudyProgress progress) onProgressChanged;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late StudyProgress progress;

  /// Gabaritos revelados nesta sessão (não é persistido).
  final Set<String> revealed = {};

  /// Alternativa escolhida em cada exercício nesta sessão.
  final Map<String, String> selectedOptions = {};

  @override
  void initState() {
    super.initState();
    progress = widget.progress;
  }

  void _updateProgress(StudyProgress next) {
    setState(() => progress = next);
    widget.onProgressChanged(next);
  }

  Future<void> _openVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o vídeo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final totalItems = content.topics.length + content.exercises.length;
    final doneItems = progress.readTopics.length + progress.solvedExercises.length;
    final fraction = totalItems == 0 ? 0.0 : doneItems / totalItems;

    return Scaffold(
      appBar: AppBar(
        title: const UFSCarWordmark(),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: ufscarGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.unit.code,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Estudar: ${widget.unit.name}',
                        style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, height: 1.2),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                          valueColor: const AlwaysStoppedAnimation<Color>(ufscarOrange),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$doneItems de $totalItems itens concluídos • ${progress.readTopics.length} textos lidos • ${progress.solvedExercises.length} exercícios resolvidos',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _StudySection(
                  title: 'Textos de estudo',
                  iconKind: UfscarIconKind.book,
                  subtitle: 'Leia cada texto e marque como lido quando terminar.',
                  child: Column(
                    children: content.topics.asMap().entries.map((entry) {
                      final index = entry.key;
                      final topic = entry.value;
                      final read = progress.readTopics.contains(topic.id);
                      return Padding(
                        padding: EdgeInsets.only(bottom: index == content.topics.length - 1 ? 0 : 10),
                        child: Card(
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: read ? ufscarGreenSoft : ufscarSkyPale,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  read ? Icons.check_rounded : Icons.menu_book_rounded,
                                  color: read ? ufscarGreen : navy,
                                  size: 20,
                                ),
                              ),
                              title: Text(topic.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text(
                                read ? 'Lido' : 'Toque para ler',
                                style: const TextStyle(color: muted, fontSize: 12),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ...topic.body.split('\n\n').map(
                                        (paragraph) => Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: Text(paragraph, style: const TextStyle(height: 1.55)),
                                        ),
                                      ),
                                      if (topic.keyPoints.isNotEmpty) ...[
                                        const Text('Pontos-chave', style: TextStyle(fontWeight: FontWeight.w800, color: navy)),
                                        const SizedBox(height: 6),
                                        ...topic.keyPoints.map(
                                          (point) => Padding(
                                            padding: const EdgeInsets.only(bottom: 5),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Icon(Icons.circle, color: orange, size: 7),
                                                const SizedBox(width: 9),
                                                Expanded(child: Text(point, style: const TextStyle(height: 1.4))),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                      ],
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: read ? ufscarGreen : navy,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _updateProgress(progress.toggleTopic(topic.id)),
                                          icon: Icon(read ? Icons.check_circle_rounded : Icons.check_rounded, size: 18),
                                          label: Text(read ? 'Lido — tocar para desmarcar' : 'Marcar como lido'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _StudySection(
                  title: 'Exercícios',
                  iconKind: UfscarIconKind.doc,
                  subtitle: 'Tente resolver antes de ver o gabarito. A resolução só aparece quando você tocar no botão.',
                  child: Column(
                    children: content.exercises.asMap().entries.map((entry) {
                      final index = entry.key;
                      final exercise = entry.value;
                      final solved = progress.solvedExercises.contains(exercise.id);
                      final isRevealed = revealed.contains(exercise.id);
                      final selected = selectedOptions[exercise.id];
                      return Padding(
                        padding: EdgeInsets.only(bottom: index == content.exercises.length - 1 ? 0 : 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: solved ? ufscarGreenSoft : ufscarOrangeSoft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Exercício ${index + 1}',
                                        style: TextStyle(
                                          color: solved ? ufscarGreen : orange,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Checkbox(
                                      value: solved,
                                      onChanged: (_) => _updateProgress(progress.toggleExercise(exercise.id)),
                                    ),
                                    const Text('Resolvi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(exercise.prompt, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45)),
                                if (exercise.options.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  ...exercise.options.map((option) {
                                    final isSelected = selected == option;
                                    final isCorrect = isRevealed && option == exercise.answer;
                                    final isWrongPick = isRevealed && isSelected && option != exercise.answer;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: InkWell(
                                        onTap: isRevealed
                                            ? null
                                            : () => setState(() => selectedOptions[exercise.id] = option),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          decoration: BoxDecoration(
                                            color: isCorrect
                                                ? ufscarGreenSoft
                                                : isWrongPick
                                                    ? const Color(0xFFFDECEA)
                                                    : isSelected
                                                        ? ufscarSkyPale
                                                        : surface,
                                            border: Border.all(
                                              color: isCorrect
                                                  ? ufscarGreen
                                                  : isWrongPick
                                                      ? ufscarRed
                                                      : isSelected
                                                          ? navy
                                                          : line,
                                            ),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                isCorrect
                                                    ? Icons.check_circle_rounded
                                                    : isWrongPick
                                                        ? Icons.cancel_rounded
                                                        : isSelected
                                                            ? Icons.radio_button_checked_rounded
                                                            : Icons.radio_button_unchecked_rounded,
                                                size: 19,
                                                color: isCorrect
                                                    ? ufscarGreen
                                                    : isWrongPick
                                                        ? ufscarRed
                                                        : isSelected
                                                            ? navy
                                                            : muted,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(child: Text(option, style: const TextStyle(height: 1.4))),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                                const SizedBox(height: 10),
                                if (!isRevealed)
                                  OutlinedButton.icon(
                                    onPressed: () => setState(() => revealed.add(exercise.id)),
                                    icon: const Icon(Icons.visibility_rounded, size: 18),
                                    label: const Text('Ver gabarito e resolução'),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: ufscarGreenSoft,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.check_circle_rounded, color: ufscarGreen, size: 19),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                'Gabarito: ${exercise.answer}',
                                                style: const TextStyle(fontWeight: FontWeight.w800, color: ufscarGreen, height: 1.4),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(exercise.solution, style: const TextStyle(height: 1.55)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _StudySection(
                  title: 'Vídeo-aulas',
                  iconKind: UfscarIconKind.flask,
                  subtitle: 'Aulas gratuitas no YouTube, verificadas uma a uma. Tocando no vídeo, ele abre no aplicativo do YouTube.',
                  child: Column(
                    children: content.videos.asMap().entries.map((entry) {
                      final index = entry.key;
                      final video = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: index == content.videos.length - 1 ? 0 : 10),
                        child: InkWell(
                          onTap: () => _openVideo(video.url),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: line),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(color: ufscarRed, borderRadius: BorderRadius.circular(12)),
                                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(video.title, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.35)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${video.channel} • ${video.languageNote}',
                                        style: const TextStyle(color: muted, fontSize: 12, height: 1.35),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.open_in_new_rounded, color: muted, size: 19),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudySection extends StatelessWidget {
  const _StudySection({
    required this.title,
    required this.iconKind,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final UfscarIconKind iconKind;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(11)),
              child: Center(child: UfscarIcon(kind: iconKind, size: 20, color: navy)),
            ),
            const SizedBox(width: 11),
            Expanded(child: Text(title, style: const TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w800))),
          ],
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: muted, height: 1.45)),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
