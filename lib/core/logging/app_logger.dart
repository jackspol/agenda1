import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Registro de erros no log (no Android: adb logcat -s flutter), inclusive na
/// versão release.
class AppLogger {
  AppLogger._();

  static const _tag = '[AGENDA]';

  static void error(String where, Object error, [StackTrace? stack]) {
    debugPrint('$_tag ERRO em $where: $error');
    if (error is PlatformException && error.stacktrace != null) {
      debugPrint('$_tag pilha nativa:\n${error.stacktrace}');
    }
    if (stack != null) debugPrint('$_tag pilha Dart:\n$stack');
  }

  static void info(String message) => debugPrint('$_tag $message');

  /// Mensagem curta para mostrar na tela (sem pilha de chamadas).
  static String short(Object error) {
    final text = switch (error) {
      PlatformException(:final message) => message ?? error.code,
      _ => error.toString(),
    };
    final firstLine = text.split('\n').first.trim();
    return firstLine.length > 160
        ? '${firstLine.substring(0, 160)}…'
        : firstLine;
  }
}
