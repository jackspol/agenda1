/// Configuração do app via --dart-define.
///
/// Planilha: --dart-define-from-file=data_config.json
///   ({"DATA_URL": "...", "DATA_SECRET": "..."}, fora do git).
///   App de teste: data_config.teste.json.
class AppConfig {
  AppConfig._();

  /// App de teste (--dart-define=APP_ENV=teste): mostra a faixa "TESTE".
  static const isTestApp = String.fromEnvironment('APP_ENV') == 'teste';

  /// Endereço do App da Web do script da planilha (apps_script/Code.gs).
  static const dataUrl = String.fromEnvironment('DATA_URL');

  /// Senha combinada com o script (Propriedades do script → SECRET).
  static const dataSecret = String.fromEnvironment('DATA_SECRET');

  static bool get dataConfigured => dataUrl.isNotEmpty && dataSecret.isNotEmpty;
}
