import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 加解密类工具共用的界面文案（内容、密钥、偏移量、模式……）。
///
/// 工具自己的名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里只放所有加解密
/// 工具长得一模一样的那部分骨架文字。
abstract class CryptoStrings {
  const CryptoStrings();

  static CryptoStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get encrypt;
  String get decrypt;

  String get contentLabel;
  String get contentHint;
  String get resultLabel;
  String get resultHint;

  String get keyLabel;
  String get ivLabel;
  String get modeLabel;
  String get paddingLabel;
  String get formatLabel;

  /// 密钥长度不限时的提示（RC4）。
  String get anyKeyHint;

  /// 密钥下方的小字：`需 16 / 24 / 32 字节`。
  String keyHint(String lengths);

  /// 偏移量下方的小字：`需 16 字节，ECB 模式不用`。
  String ivHint(int bytes);

  String get copy;
  String get copied;
  String get clear;

  /// 没填内容就点了按钮。
  String get noContent;

  /// 没填密钥就点了按钮。
  String get noKey;

  /// 密钥长度不对，`{0}` 是允许的长度（如 `16 / 24 / 32`），`{1}` 是当前长度。
  String badKey(String lengths, int actual);

  /// 偏移量长度不对，`{0}` 是需要的字节数，`{1}` 是当前字节数。
  String badIv(int expected, int actual);

  /// 密文 / 明文解析失败（HEX 或 Base64 不合法）。
  String get badInput;

  /// 处理失败，`{0}` 是具体原因。
  String failed(String message);
}

/// 当前语言的加解密通用文案。
CryptoStrings get cryptoT => CryptoStrings.of(appLanguage);

class _ZhHans extends CryptoStrings {
  const _ZhHans();

  @override
  String get encrypt => '加密';
  @override
  String get decrypt => '解密';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '要加密的明文，或要解密的密文';
  @override
  String get resultLabel => '结果';
  @override
  String get resultHint => '结果会显示在这里';
  @override
  String get keyLabel => '密钥';
  @override
  String get ivLabel => '偏移量';
  @override
  String get modeLabel => '模式';
  @override
  String get paddingLabel => '填充';
  @override
  String get formatLabel => '编码';
  @override
  String get anyKeyHint => '任意長度（1~256 位元組）';
  @override
  String keyHint(String lengths) => '需 $lengths 字节';
  @override
  String ivHint(int bytes) => '需 $bytes 字节，ECB 模式不用';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清空';
  @override
  String get noContent => '请先填写内容';
  @override
  String get noKey => '请先填写密钥';
  @override
  String badKey(String lengths, int actual) => '密钥需 $lengths 字节，当前 $actual 字节';
  @override
  String badIv(int expected, int actual) => '偏移量需 $expected 字节，当前 $actual 字节';
  @override
  String get badInput => '内容不是合法的 HEX / Base64';
  @override
  String failed(String message) => '处理失败：$message';
}

class _ZhHant extends CryptoStrings {
  const _ZhHant();

  @override
  String get encrypt => '加密';
  @override
  String get decrypt => '解密';
  @override
  String get contentLabel => '內容';
  @override
  String get contentHint => '要加密的明文，或要解密的密文';
  @override
  String get resultLabel => '結果';
  @override
  String get resultHint => '結果會顯示在這裡';
  @override
  String get keyLabel => '金鑰';
  @override
  String get ivLabel => '偏移量';
  @override
  String get modeLabel => '模式';
  @override
  String get paddingLabel => '填充';
  @override
  String get formatLabel => '編碼';
  @override
  String get anyKeyHint => 'Any length (1-256 bytes)';
  @override
  String keyHint(String lengths) => '需 $lengths 位元組';
  @override
  String ivHint(int bytes) => '需 $bytes 位元組，ECB 模式不用';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清空';
  @override
  String get noContent => '請先填寫內容';
  @override
  String get noKey => '請先填寫金鑰';
  @override
  String badKey(String lengths, int actual) => '金鑰需 $lengths 位元組，目前 $actual 位元組';
  @override
  String badIv(int expected, int actual) => '偏移量需 $expected 位元組，目前 $actual 位元組';
  @override
  String get badInput => '內容不是合法的 HEX / Base64';
  @override
  String failed(String message) => '處理失敗：$message';
}

class _En extends CryptoStrings {
  const _En();

  @override
  String get encrypt => 'Encrypt';
  @override
  String get decrypt => 'Decrypt';
  @override
  String get contentLabel => 'Content';
  @override
  String get contentHint => 'Plain text to encrypt, or cipher text to decrypt';
  @override
  String get resultLabel => 'Result';
  @override
  String get resultHint => 'The result shows up here';
  @override
  String get keyLabel => 'Key';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'Mode';
  @override
  String get paddingLabel => 'Padding';
  @override
  String get formatLabel => 'Format';
  @override
  String get anyKeyHint => '任意の長さ（1〜256 バイト）';
  @override
  String keyHint(String lengths) => 'Needs $lengths bytes';
  @override
  String ivHint(int bytes) => 'Needs $bytes bytes, unused in ECB';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String get noContent => 'Enter the content first';
  @override
  String get noKey => 'Enter the key first';
  @override
  String badKey(String lengths, int actual) =>
      'Key must be $lengths bytes, got $actual';
  @override
  String badIv(int expected, int actual) =>
      'IV must be $expected bytes, got $actual';
  @override
  String get badInput => 'Content is not valid HEX / Base64';
  @override
  String failed(String message) => 'Failed: $message';
}

class _Ja extends CryptoStrings {
  const _Ja();

  @override
  String get encrypt => '暗号化';
  @override
  String get decrypt => '復号';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '暗号化する平文、または復号する暗号文';
  @override
  String get resultLabel => '結果';
  @override
  String get resultHint => '結果はここに表示されます';
  @override
  String get keyLabel => '鍵';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'モード';
  @override
  String get paddingLabel => 'パディング';
  @override
  String get formatLabel => 'エンコード';
  @override
  String get anyKeyHint => 'Cualquier longitud (1-256 bytes)';
  @override
  String keyHint(String lengths) => '$lengths バイト必要';
  @override
  String ivHint(int bytes) => '$bytes バイト必要、ECB では不要';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String get noContent => '内容を入力してください';
  @override
  String get noKey => '鍵を入力してください';
  @override
  String badKey(String lengths, int actual) =>
      '鍵は $lengths バイト必要です（現在 $actual バイト）';
  @override
  String badIv(int expected, int actual) =>
      'IV は $expected バイト必要です（現在 $actual バイト）';
  @override
  String get badInput => '内容が HEX / Base64 として不正です';
  @override
  String failed(String message) => '失敗しました：$message';
}

class _Es extends CryptoStrings {
  const _Es();

  @override
  String get encrypt => 'Cifrar';
  @override
  String get decrypt => 'Descifrar';
  @override
  String get contentLabel => 'Contenido';
  @override
  String get contentHint =>
      'Texto plano para cifrar o texto cifrado para descifrar';
  @override
  String get resultLabel => 'Resultado';
  @override
  String get resultHint => 'El resultado aparece aquí';
  @override
  String get keyLabel => 'Clave';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'Modo';
  @override
  String get paddingLabel => 'Relleno';
  @override
  String get formatLabel => 'Formato';
  @override
  String get anyKeyHint => 'Cualquier longitud (1-256 bytes)';
  @override
  String keyHint(String lengths) => 'Necesita $lengths bytes';
  @override
  String ivHint(int bytes) => 'Necesita $bytes bytes, no se usa en ECB';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String get noContent => 'Introduce el contenido primero';
  @override
  String get noKey => 'Introduce la clave primero';
  @override
  String badKey(String lengths, int actual) =>
      'La clave debe tener $lengths bytes, tiene $actual';
  @override
  String badIv(int expected, int actual) =>
      'El IV debe tener $expected bytes, tiene $actual';
  @override
  String get badInput => 'El contenido no es HEX / Base64 válido';
  @override
  String failed(String message) => 'Fallo: $message';
}
