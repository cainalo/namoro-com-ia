import 'package:flutter/material.dart';

import '../academic_data.dart';
import '../theme.dart';

// Widgets compartilhados entre as telas do aplicativo.

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.icon, required this.value, required this.label, required this.detail});
  final IconData icon;
  final String value;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: orange, size: 20),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class OverviewPanel extends StatelessWidget {
  const OverviewPanel({super.key, required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: orange, size: 21),
                const SizedBox(width: 9),
                Expanded(child: Text(title, style: const TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.w800))),
              ],
            ),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}

class CourseUnitCard extends StatelessWidget {
  const CourseUnitCard({super.key, required this.unit});
  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: ufscarOrangeSoft, borderRadius: BorderRadius.circular(9)),
                  child: Text(unit.code, style: const TextStyle(color: orange, fontWeight: FontWeight.w900, fontSize: 12)),
                ),
                const Spacer(),
                Text(unit.credits.toString() + ' créditos', style: const TextStyle(color: navy, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 11),
            Text(unit.name, style: const TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                SmallTag(label: unit.hours.toString() + ' h no semestre'),
                SmallTag(label: unit.theoryCredits.toString() + ' teóricos'),
                SmallTag(label: unit.practiceCredits.toString() + ' práticos'),
              ],
            ),
            const SizedBox(height: 11),
            Text('Pré-requisito: ' + unit.prerequisite, style: const TextStyle(color: muted, fontSize: 13)),
            const SizedBox(height: 6),
            Text('Horário no catálogo: ' + unit.scheduleReference, style: const TextStyle(color: navy, fontSize: 12, fontWeight: FontWeight.w600)),
            if (unit.observation != null) ...[
              const SizedBox(height: 5),
              Text('Observação: ' + unit.observation!, style: const TextStyle(color: muted, fontSize: 12)),
            ],
            const SizedBox(height: 4),
            Text(unit.department, style: const TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 9),
          ],
        ),
      ),
    );
  }
}

class SmallTag extends StatelessWidget {
  const SmallTag({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFEAF3F9), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class EmptyAcademicState extends StatelessWidget {
  const EmptyAcademicState({super.key, required this.icon, required this.title, required this.text, required this.actionLabel, required this.onAction});
  final IconData icon;
  final String title;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 29),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(color: ufscarOrangeSoft, borderRadius: BorderRadius.circular(17)),
              child: Icon(icon, color: orange, size: 29),
            ),
            const SizedBox(height: 15),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.55)),
            ),
            const SizedBox(height: 17),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white),
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class DocumentCard extends StatelessWidget {
  const DocumentCard({super.key, required this.icon, required this.title, required this.description, required this.action, required this.onTap});
  final IconData icon;
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: ufscarSkyPale, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: navy),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: navy, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 5),
                  Text(description, style: const TextStyle(color: muted, height: 1.4)),
                  const SizedBox(height: 7),
                  TextButton(onPressed: onTap, child: Text(action)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReadOnlyDetail extends StatelessWidget {
  const ReadOnlyDetail({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: const Color(0xFFF0F5F9), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox(width: 112, child: Text(label, style: const TextStyle(color: muted, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

// Marca tipográfica do aplicativo, nas cores oficiais da UFSCar.
// Não é o arquivo oficial da logo da universidade: veja o comentário em
// theme.dart sobre a homologação da identidade visual.
class UFSCarWordmark extends StatelessWidget {
  const UFSCarWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 37,
          height: 37,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ufscarDeep, ufscarBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              const Center(child: Icon(Icons.auto_stories_rounded, color: Colors.white, size: 22)),
              Positioned(
                right: 5,
                bottom: 5,
                child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: orange, shape: BoxShape.circle)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('UFSCar', style: TextStyle(color: navy, fontSize: 17, height: 1.0, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('PLANNER', style: TextStyle(color: orange, fontSize: 9, height: 1.0, letterSpacing: 2.0, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}

class MoreDestinationTile extends StatelessWidget {
  const MoreDestinationTile({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF0F5F9),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: navy, size: 21),
              const SizedBox(width: 9),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: navy, fontWeight: FontWeight.w800))),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
