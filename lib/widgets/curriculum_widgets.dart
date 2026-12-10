import 'package:flutter/material.dart';

import '../curriculum.dart';
import '../theme.dart';

// Diálogo para escolher campus, curso, grau e perfil curricular.
//
// O padrão é o catálogo carregado no aplicativo. Escolher outro curso
// não inventa disciplinas: a tela informa que só o 2º perfil de
// Bacharelado em Química, Campus São Carlos, tem o catálogo carregado.

class AcademicConfigDialog extends StatefulWidget {
  const AcademicConfigDialog({super.key, required this.current});
  final AcademicConfig current;

  @override
  State<AcademicConfigDialog> createState() => _AcademicConfigDialogState();
}

class _AcademicConfigDialogState extends State<AcademicConfigDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController courseController;
  late String campus;
  late String degree;
  late String profile;

  @override
  void initState() {
    super.initState();
    courseController = TextEditingController(text: widget.current.course);
    campus = ufscarCampuses.contains(widget.current.campus) ? widget.current.campus : ufscarCampuses.first;
    degree = academicDegrees.contains(widget.current.degree) ? widget.current.degree : academicDegrees.first;
    profile = curricularProfiles.contains(widget.current.profile) ? widget.current.profile : curricularProfiles[1];
  }

  @override
  void dispose() {
    courseController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    Navigator.of(context).pop(AcademicConfig(
      campus: campus,
      course: courseController.text.trim(),
      degree: degree,
      profile: profile,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final selected = AcademicConfig(campus: campus, course: courseController.text.trim(), degree: degree, profile: profile);
    final catalogLoaded = isCatalogLoaded(selected);
    return AlertDialog(
      title: const Text('Curso e campus'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: campus,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Campus'),
                  items: ufscarCampuses.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => campus = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: courseController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Curso', hintText: 'Química'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Informe o curso.' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: degree,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Grau'),
                  items: academicDegrees.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => degree = value);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: profile,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Perfil curricular'),
                  items: curricularProfiles.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => profile = value);
                  },
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    catalogLoaded
                        ? 'Catálogo carregado: disciplinas, dias e horários do 2º perfil de Bacharelado em Química, Campus São Carlos.'
                        : 'Somente o 2º perfil de Bacharelado em Química, Campus São Carlos, tem o catálogo carregado neste aplicativo. Para outros cursos, a grade começa vazia e você monta a própria grade.',
                    style: const TextStyle(color: navy, fontSize: 12, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: save, child: const Text('Salvar')),
      ],
    );
  }
}
