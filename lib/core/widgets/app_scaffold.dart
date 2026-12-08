import 'package:flutter/material.dart';

/// Scaffold padrão do app.
///
/// - AppBar mostra "Agenda" e, se houver, o nome da tela.
/// - Botões de ação vão no [bottomBar], embaixo, ao alcance do dedo.
/// - No computador o conteúdo fica centralizado, com largura máxima.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.bottomBar,
    this.tabs,
  });

  static const maxWidth = 900.0;

  final String? title;
  final Widget body;
  final Widget? bottomBar;

  /// Abas logo abaixo do título (ex.: um TabBar).
  final PreferredSizeWidget? tabs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Agenda',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (title != null)
              Text(
                title!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        bottom: tabs,
      ),
      bottomNavigationBar: bottomBar,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: body,
        ),
      ),
    );
  }
}

/// Barra de baixo com os botões da tela, lado a lado.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}
