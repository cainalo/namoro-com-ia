import 'package:flutter/material.dart';

import '../grade_simulator.dart';
import '../progress.dart';
import '../theme.dart';

// Simulador de média final: a partir das avaliações já registradas, mostra
// qual nota falta tirar nas avaliações restantes para alcançar a meta
// (6,0 para aprovação direta na UFSCar) e os cenários com cada nota
// possível na próxima avaliação.

class GradeSimulatorDialog extends StatefulWidget {
  const GradeSimulatorDialog({
    super.key,
    required this.courseName,
    required this.currentScores,
    required this.currentAverage,
    this.isSimulated = false,
  });

  final String courseName;
  final List<double> currentScores;
  final double? currentAverage;
  final bool isSimulated;

  @override
  State<GradeSimulatorDialog> createState() => _GradeSimulatorDialogState();
}

class _GradeSimulatorDialogState extends State<GradeSimulatorDialog> {
  int remainingCount = 1;
  double target = passingGrade;

  @override
  Widget build(BuildContext context) {
    final required = requiredScore(
      currentScores: widget.currentScores,
      remainingCount: remainingCount,
      target: target,
    );
    final reached = targetAlreadyReached(
      currentScores: widget.currentScores,
      remainingCount: remainingCount,
      target: target,
    );
    final unreachable = targetUnreachable(
      currentScores: widget.currentScores,
      remainingCount: remainingCount,
      target: target,
    );
    final scenarios = scenarioTable(currentScores: widget.currentScores, remainingCount: remainingCount);
    return AlertDialog(
      title: Text('Simular média — ${widget.courseName}'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text('Média atual', style: TextStyle(color: muted, fontSize: 12)),
                  const Spacer(),
                  Text(
                    formatScore(widget.currentAverage) + (widget.isSimulated ? ' (simulada)' : ''),
                    style: const TextStyle(color: navy, fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              Text(
                widget.currentScores.length.toString() + ' avaliações registradas',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Text('Avaliações restantes', style: TextStyle(fontWeight: FontWeight.w700))),
                  IconButton(
                    tooltip: 'Menos avaliações',
                    onPressed: remainingCount > 1 ? () => setState(() => remainingCount--) : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text(remainingCount.toString(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  IconButton(
                    tooltip: 'Mais avaliações',
                    onPressed: remainingCount < 6 ? () => setState(() => remainingCount++) : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(child: Text('Meta da média final', style: TextStyle(fontWeight: FontWeight.w700))),
                  SizedBox(
                    width: 92,
                    child: TextField(
                      controller: TextEditingController(text: target.toStringAsFixed(1).replaceAll('.', ',')),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(hintText: '6,0'),
                      onChanged: (value) {
                        final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
                        if (parsed != null && parsed >= 0 && parsed <= 10) {
                          setState(() => target = parsed);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: unreachable
                      ? ufscarRed.withValues(alpha: 0.08)
                      : reached
                          ? ufscarGreenSoft
                          : ufscarSkyPale,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reached
                          ? 'Meta já garantida'
                          : unreachable
                              ? 'Meta fora de alcance'
                              : 'Nota necessária',
                      style: const TextStyle(color: navy, fontWeight: FontWeight.w900, fontSize: 13),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      reached
                          ? 'Mesmo com zero nas próximas avaliações, sua média final fica acima de ${formatScore(target)}.'
                          : unreachable
                              ? 'Mesmo com 10 em todas as avaliações restantes, a média final não chega a ${formatScore(target)}.'
                              : 'Você precisa de ${formatScore(required)} em média nas próximas $remainingCount ${remainingCount == 1 ? 'avaliação' : 'avaliações'} para fechar com ${formatScore(target)}.',
                      style: const TextStyle(height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Cenários da média final', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text(
                'Se você tirar a nota abaixo em cada avaliação restante:',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ...scenarios.entries.map((scenario) {
                final passes = scenario.value >= target;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text('Nota ${formatScore(scenario.key)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (scenario.value / 10).clamp(0, 1),
                            minHeight: 8,
                            backgroundColor: ufscarSkyPale,
                            valueColor: AlwaysStoppedAnimation<Color>(passes ? ufscarGreen : ufscarOrange),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 44,
                        child: Text(
                          formatScore(scenario.value),
                          textAlign: TextAlign.right,
                          style: TextStyle(color: passes ? ufscarGreen : navy, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        passes ? Icons.check_circle_rounded : Icons.circle_outlined,
                        size: 17,
                        color: passes ? ufscarGreen : muted,
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              const Text(
                'Aprovação direta na UFSCar exige média final mínima de 6,0.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
      ],
    );
  }
}
