import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Modo imersivo do aplicativo.
//
// Quando o aplicativo está aberto, as barras do sistema Android — a barra
// superior (hora, bateria e notificações) e a barra inferior de navegação
// por gestos — ficam recolhidas, para que a barra de navegação flutuante
// do aplicativo nunca seja tampada por elas. O usuário faz as barras
// reaparecerem temporariamente arrastando o dedo de baixo para cima na
// parte inferior da tela (ou de cima para baixo na parte superior); com o
// modo "immersiveSticky" elas se recolhem sozinhas de novo depois de
// alguns segundos.
//
// O modo precisa ser reaplicado quando o aplicativo volta do segundo
// plano (o sistema pode restaurá-lo no modo normal), por isso
// [applyImmersiveMode] é chamado também no didChangeAppLifecycleState
// do aplicativo (veja main.dart).
//
// Na web este chamado não tem efeito visível e é seguro.

Future<void> applyImmersiveMode() async {
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
}
