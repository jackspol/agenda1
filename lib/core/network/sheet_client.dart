import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logging/app_logger.dart';

/// Erro vindo da planilha (senha errada, compromisso não encontrado…) ou da
/// rede.
class SheetException implements Exception {
  const SheetException(this.message, {this.offline = false});

  final String message;

  /// Sem conexão / tempo esgotado: dá para tentar de novo depois.
  final bool offline;

  @override
  String toString() => message;
}

/// Fala com o script publicado na planilha (apps_script/Code.gs).
///
/// O Apps Script responde o POST com um redirecionamento (302) para a
/// resposta; o http não segue redirecionamento de POST, então seguimos com GET.
class SheetClient {
  SheetClient({
    required this.url,
    required this.secret,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  final String url;
  final String secret;
  final Duration timeout;
  final http.Client _client;

  Future<Map<String, dynamic>> call(
    String action, [
    Map<String, Object?> payload = const {},
  ]) async {
    final http.Response response;
    try {
      final request = http.Request('POST', Uri.parse(url))
        ..followRedirects = false
        ..headers['Content-Type'] = 'text/plain; charset=utf-8'
        ..body = jsonEncode({'secret': secret, 'action': action, ...payload});
      var res = await http.Response.fromStream(
        await _client.send(request).timeout(timeout),
      );
      final location = res.headers['location'];
      if (res.statusCode >= 300 && res.statusCode < 400 && location != null) {
        res = await _client.get(Uri.parse(location)).timeout(timeout);
      }
      response = res;
    } catch (e) {
      AppLogger.error('planilha ($action)', e);
      throw const SheetException('Sem conexão com a planilha', offline: true);
    }

    if (response.statusCode != 200) {
      throw SheetException(
        'Planilha respondeu ${response.statusCode}',
        offline: response.statusCode >= 500,
      );
    }
    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      // O Google devolve uma página de erro quando o script quebra fora do
      // tratamento (ex.: tempo esgotado). O motivo está no texto dela.
      final reason = errorPageText(text);
      AppLogger.info('planilha ($action) respondeu sem JSON: $reason');
      throw SheetException(
        reason.isEmpty
            ? 'Resposta inesperada da planilha (o script está publicado?)'
            : 'Erro no script da planilha: $reason',
      );
    }
    if (body['ok'] != true) {
      throw SheetException(body['error'] as String? ?? 'Erro na planilha');
    }
    return body;
  }
}

/// Texto legível de uma página de erro HTML do Google (sem tags, estilos e
/// scripts), limitado a [max] caracteres.
String errorPageText(String html, {int max = 300}) {
  var t = html
      .replaceAll(RegExp(r'<(style|script)[^>]*>.*?</\1>', dotAll: true), ' ')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (t.length > max) t = '${t.substring(0, max)}…';
  return t;
}
