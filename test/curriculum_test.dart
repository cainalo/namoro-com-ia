import 'package:flutter_test/flutter_test.dart';
import 'package:ufscar_vida_academica/academic_data.dart';
import 'package:ufscar_vida_academica/curriculum.dart';

void main() {
  test('a configuração padrão é Química, São Carlos, 2º perfil, com catálogo carregado', () {
    expect(defaultAcademicConfig.displayName, 'Bacharelado em Química');
    expect(isCatalogLoaded(defaultAcademicConfig), isTrue);
    expect(unitsForConfig(defaultAcademicConfig), secondProfileUnits);
  });

  test('outro curso não tem catálogo e não inventa disciplinas', () {
    const other = AcademicConfig(
      campus: 'Campus Sorocaba',
      course: 'Engenharia de Produção',
      degree: 'Bacharelado',
      profile: '2º perfil',
    );
    expect(isCatalogLoaded(other), isFalse);
    expect(unitsForConfig(other), isEmpty);
    const otherProfile = AcademicConfig(
      campus: 'Campus São Carlos',
      course: 'Química',
      degree: 'Bacharelado',
      profile: '1º perfil',
    );
    expect(isCatalogLoaded(otherProfile), isFalse);
    expect(unitsForConfig(otherProfile), isEmpty);
  });

  test('a configuração sobrevive à serialização em JSON', () {
    const config = AcademicConfig(
      campus: 'Campus Araras',
      course: 'Agronomia',
      degree: 'Bacharelado',
      profile: '3º perfil',
    );
    final restored = AcademicConfig.fromJson(config.toJson());
    expect(restored, config);
    expect(restored.displayName, 'Bacharelado em Agronomia');
  });

  test('conteúdo inválido volta para a configuração padrão', () {
    expect(decodeAcademicConfig(null), defaultAcademicConfig);
    expect(decodeAcademicConfig(''), defaultAcademicConfig);
    expect(decodeAcademicConfig('não é json'), defaultAcademicConfig);
    expect(decodeAcademicConfig('{"campus": "Campus São Carlos"}'), defaultAcademicConfig);
  });
}
