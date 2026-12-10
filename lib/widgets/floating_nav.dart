import 'package:flutter/material.dart';

import '../theme.dart';
import 'ufscar_icons.dart';

// Barra de navegação inferior flutuante e arredondada.
//
// Fica suspensa sobre o conteúdo, com gradiente UFSCar, sombra suave e um
// indicador animado (pílula laranja) atrás do ícone selecionado. Os ícones
// são os ícones próprios do aplicativo (UfscarIcon).

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final void Function(int index) onSelected;

  static const _items = [
    (kind: UfscarIconKind.home, label: 'Início'),
    (kind: UfscarIconKind.calendar, label: 'Agenda'),
    (kind: UfscarIconKind.book, label: 'Curso'),
    (kind: UfscarIconKind.grid, label: 'Mais'),
  ];

  @override
  Widget build(BuildContext context) {
    // SafeArea na parte inferior: quando as barras do sistema reaparecem
    // temporariamente (gesto de arrastar), a barra flutuante sobe acima
    // delas em vez de ficar tampada pela barra de gestos do Android. Com
    // o modo imersivo ativo as barras ficam recolhidas e o SafeArea não
    // acrescenta nada, mantendo só a margem de 18 px.
    return SafeArea(
      top: false,
      bottom: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      height: 68,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ufscarDeep, ufscarBlue],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: ufscarDeep.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final selected = index == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onSelected(index),
              borderRadius: BorderRadius.circular(34),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected ? ufscarOrange : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: UfscarIcon(
                      kind: item.kind,
                      size: 23,
                      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.72),
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                    child: Text(item.label),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
      ),
    );
  }
}

// Entrada animada escalonada para listas: o item surge de baixo para cima
// com fade, com um pequeno atraso por posição na lista.
class AnimatedEntrance extends StatefulWidget {
  const AnimatedEntrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _offset = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    Future.delayed(Duration(milliseconds: widget.index * 70), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
