// Simulador de média final.
//
// Na UFSCar, a média final mínima para aprovação direta é 6,0. Este
// simulador responde, a partir das avaliações já registradas, qual nota
// falta tirar nas avaliações restantes para alcançar uma meta — e mostra
// cenários do que acontece com cada nota possível na próxima avaliação.
// Nada aqui inventa notas: os cálculos usam só as avaliações registradas
// pelo estudante (ou as simuladas, quando não há registro).

/// Nota mínima para aprovação direta na UFSCar.
const double passingGrade = 6.0;

/// Nota necessária nas avaliações restantes (de peso igual) para alcançar
/// a meta, a partir das notas já registradas.
///
/// Retorna null quando não há avaliações restantes para simular. O valor
/// pode ser maior que 10 (meta inalcançável) ou menor ou igual a 0 (meta
/// já garantida mesmo com zero nas restantes).
double? requiredScore({
  required List<double> currentScores,
  required int remainingCount,
  double target = passingGrade,
}) {
  if (remainingCount <= 0) return null;
  final sum = currentScores.fold<double>(0, (total, score) => total + score);
  final total = currentScores.length + remainingCount;
  return (target * total - sum) / remainingCount;
}

/// Verdadeiro quando a meta já está garantida mesmo com zero nas
/// avaliações restantes.
bool targetAlreadyReached({required List<double> currentScores, required int remainingCount, double target = passingGrade}) {
  final required = requiredScore(currentScores: currentScores, remainingCount: remainingCount, target: target);
  return required != null && required <= 0;
}

/// Verdadeiro quando a meta não pode mais ser alcançada, mesmo com 10 em
/// todas as avaliações restantes.
bool targetUnreachable({required List<double> currentScores, required int remainingCount, double target = passingGrade}) {
  final required = requiredScore(currentScores: currentScores, remainingCount: remainingCount, target: target);
  return required != null && required > 10;
}

/// Média final resultante se o estudante tirar [nextScore] em cada uma
/// das avaliações restantes (de peso igual).
double scenarioAverage({
  required List<double> currentScores,
  required int remainingCount,
  required double nextScore,
}) {
  final sum = currentScores.fold<double>(0, (total, score) => total + score);
  final total = currentScores.length + remainingCount;
  if (total == 0) return 0;
  return (sum + nextScore * remainingCount) / total;
}

/// Tabela de cenários: para cada nota hipotética na próxima avaliação (ou
/// na média das restantes), a média final resultante.
Map<double, double> scenarioTable({
  required List<double> currentScores,
  required int remainingCount,
}) {
  const hypothetical = [5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
  return {
    for (final score in hypothetical)
      score: scenarioAverage(currentScores: currentScores, remainingCount: remainingCount, nextScore: score),
  };
}
