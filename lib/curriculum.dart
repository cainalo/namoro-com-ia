import 'dart:convert';

import 'academic_data.dart';

// Configuração curricular escolhida pelo estudante.
//
// O catálogo carregado no aplicativo é só um: Bacharelado em Química,
// Campus São Carlos, 2º perfil curricular, com as disciplinas, os dias e
// os horários reais desse perfil. Qualquer outra combinação de campus,
// curso, grau e perfil é válida como escolha do estudante, mas não inventa
// disciplinas: a grade começa vazia e o estudante monta a própria grade.

class AcademicConfig {
  const AcademicConfig({
    required this.campus,
    required this.course,
    required this.degree,
    required this.profile,
  });

  final String campus;
  final String course;
  final String degree;
  final String profile;

  String get displayName {
    final trimmed = course.trim();
    if (trimmed.toLowerCase().startsWith(degree.toLowerCase())) return trimmed;
    return '$degree em $trimmed';
  }

  Map<String, dynamic> toJson() => {
    'campus': campus,
    'course': course,
    'degree': degree,
    'profile': profile,
  };

  factory AcademicConfig.fromJson(Map<String, dynamic> json) {
    final campus = json['campus']?.toString().trim() ?? '';
    final course = json['course']?.toString().trim() ?? '';
    final degree = json['degree']?.toString().trim() ?? '';
    final profile = json['profile']?.toString().trim() ?? '';
    if (campus.isEmpty || course.isEmpty || degree.isEmpty || profile.isEmpty) {
      return defaultAcademicConfig;
    }
    return AcademicConfig(campus: campus, course: course, degree: degree, profile: profile);
  }

  @override
  bool operator ==(Object other) =>
      other is AcademicConfig &&
      other.campus == campus &&
      other.course == course &&
      other.degree == degree &&
      other.profile == profile;

  @override
  int get hashCode => Object.hash(campus, course, degree, profile);
}

const defaultAcademicConfig = AcademicConfig(
  campus: 'Campus São Carlos',
  course: 'Química',
  degree: 'Bacharelado',
  profile: '2º perfil',
);

const ufscarCampuses = <String>[
  'Campus São Carlos',
  'Campus Araras',
  'Campus Sorocaba',
  'Campus Lagoa do Sino',
];

const academicDegrees = <String>['Bacharelado', 'Licenciatura', 'Tecnólogo'];

const curricularProfiles = <String>[
  '1º perfil',
  '2º perfil',
  '3º perfil',
  '4º perfil',
  '5º perfil',
];

/// Verdadeiro só para a configuração cujo catálogo está carregado no app.
bool isCatalogLoaded(AcademicConfig config) => config == defaultAcademicConfig;

/// Disciplinas do catálogo para a configuração, ou lista vazia quando o
/// catálogo não está carregado. Nunca inventa disciplinas de outros cursos.
List<CourseUnit> unitsForConfig(AcademicConfig config) {
  return isCatalogLoaded(config) ? secondProfileUnits : const [];
}

AcademicConfig decodeAcademicConfig(String? raw) {
  if (raw == null || raw.isEmpty) return defaultAcademicConfig;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return AcademicConfig.fromJson(decoded);
    if (decoded is Map) return AcademicConfig.fromJson(Map<String, dynamic>.from(decoded));
  } catch (_) {
    // Cai para a configuração padrão abaixo.
  }
  return defaultAcademicConfig;
}
