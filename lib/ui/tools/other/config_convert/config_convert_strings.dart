import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';

/// 配置转换页的五语言界面文案。
abstract class ConfigConvertStrings {
  const ConfigConvertStrings();

  static ConfigConvertStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get banner;
  String get inputFormat;
  String get outputFormat;
  String get inputLabel;
  String get outputLabel;
  String get inputHint;
  String get outputHint;
  String get copy;
  String get copied;
  String get clear;
  String parseError(String message);
  String failed(String message);
}

/// 当前语言的配置转换文案。
ConfigConvertStrings get cs => ConfigConvertStrings.of(appLanguage);

class _ZhHans extends ConfigConvertStrings {
  const _ZhHans();

  @override
  String get banner =>
      '输入配置内容后自动解析并转换为目标格式，支持 JSON / YAML / TOML / INI / XML / Properties 互转。';
  @override
  String get inputFormat => '输入格式';
  @override
  String get outputFormat => '输出格式';
  @override
  String get inputLabel => '输入配置';
  @override
  String get outputLabel => '转换结果';
  @override
  String get inputHint => '在这里输入或粘贴配置内容';
  @override
  String get outputHint => '转换结果会显示在这里';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清空';
  @override
  String parseError(String message) => '解析输入内容出错：$message';
  @override
  String failed(String message) => '转换失败：$message';
}

class _ZhHant extends ConfigConvertStrings {
  const _ZhHant();

  @override
  String get banner =>
      '輸入設定內容後自動解析並轉換為目標格式，支援 JSON / YAML / TOML / INI / XML / Properties 互轉。';
  @override
  String get inputFormat => '輸入格式';
  @override
  String get outputFormat => '輸出格式';
  @override
  String get inputLabel => '輸入設定';
  @override
  String get outputLabel => '轉換結果';
  @override
  String get inputHint => '在此輸入或貼上設定內容';
  @override
  String get outputHint => '轉換結果會顯示在此';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清除';
  @override
  String parseError(String message) => '解析輸入內容出錯：$message';
  @override
  String failed(String message) => '轉換失敗：$message';
}

class _En extends ConfigConvertStrings {
  const _En();

  @override
  String get banner =>
      'Paste config content to parse and convert it live between JSON, YAML, TOML, INI, XML and Properties.';
  @override
  String get inputFormat => 'Input format';
  @override
  String get outputFormat => 'Output format';
  @override
  String get inputLabel => 'Input config';
  @override
  String get outputLabel => 'Result';
  @override
  String get inputHint => 'Type or paste config content here';
  @override
  String get outputHint => 'The conversion result appears here';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String parseError(String message) => 'Failed to parse input: $message';
  @override
  String failed(String message) => 'Conversion failed: $message';
}

class _Ja extends ConfigConvertStrings {
  const _Ja();

  @override
  String get banner =>
      '設定内容を入力すると自動で解析し、JSON / YAML / TOML / INI / XML / Properties 間で相互変換します。';
  @override
  String get inputFormat => '入力形式';
  @override
  String get outputFormat => '出力形式';
  @override
  String get inputLabel => '設定入力';
  @override
  String get outputLabel => '変換結果';
  @override
  String get inputHint => '変換する設定内容を入力または貼り付けてください';
  @override
  String get outputHint => '変換結果がここに表示されます';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String parseError(String message) => '入力の解析に失敗しました：$message';
  @override
  String failed(String message) => '変換に失敗しました：$message';
}

class _Es extends ConfigConvertStrings {
  const _Es();

  @override
  String get banner =>
      'Pega contenido de configuración para analizarlo y convertirlo entre JSON, YAML, TOML, INI, XML y Properties.';
  @override
  String get inputFormat => 'Formato de entrada';
  @override
  String get outputFormat => 'Formato de salida';
  @override
  String get inputLabel => 'Configuración de entrada';
  @override
  String get outputLabel => 'Resultado';
  @override
  String get inputHint => 'Escribe o pega aquí el contenido de configuración';
  @override
  String get outputHint => 'El resultado de la conversión aparecerá aquí';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String parseError(String message) => 'Error al analizar la entrada: $message';
  @override
  String failed(String message) => 'Error de conversión: $message';
}
