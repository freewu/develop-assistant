import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// CMAC 值计算工具的界面文案。
abstract class CmacStrings {
  const CmacStrings();

  static CmacStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get formatLabel;
  String get utf8;
  String get hex;
  String get messageLabel;
  String get messageHintHex;
  String get messageHintText;
  String get keyBitsLabel;
  String get keyLabel;
  String keyHintHex(int chars);
  String keyHintText(int bytes);
  String get compute;
  String get uppercase;
  String get clear;
  String get copy;
  String get copied;
  String get resultLabel;
  String get resultHint;
  String get keyRequired;
  String get messageRequired;
  String keyHexInvalid(int chars, int bytes);
  String keyTextInvalid(int bytes, int current);
  String failed(String message);
}

/// 当前语言的 CMAC 文案。
CmacStrings get cmacT => CmacStrings.of(appLanguage);

class _ZhHans extends CmacStrings {
  const _ZhHans();
  @override
  String get formatLabel => '输入格式:';
  @override
  String get utf8 => 'UTF-8 文本';
  @override
  String get hex => 'HEX (十六进制)';
  @override
  String get messageLabel => '消息 (M):';
  @override
  String get messageHintHex => '消息的十六进制, 如 6bc1bee22e409f96e93d7e117393172a';
  @override
  String get messageHintText => '需要计算 CMAC 的消息内容 (空消息也合法)';
  @override
  String get keyBitsLabel => '密钥位数:';
  @override
  String get keyLabel => '密钥 (K):';
  @override
  String keyHintHex(int chars) =>
      '密钥的十六进制 ($chars 个字符), 如 2b7e151628aed2a6abf7158809cf4f3c';
  @override
  String keyHintText(int bytes) => '密钥 $bytes 字节 (ASCII 即 $bytes 个字符)';
  @override
  String get compute => '计算 CMAC';
  @override
  String get uppercase => '大写显示';
  @override
  String get clear => '清除';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get resultLabel => 'CMAC 标签';
  @override
  String get resultHint => 'CMAC 标签 (16 字节 / 32 个十六进制字符)';
  @override
  String get keyRequired => '密钥不能为空';
  @override
  String get messageRequired => '消息内容不能为空';
  @override
  String keyHexInvalid(int chars, int bytes) =>
      'HEX 密钥应为 $chars 个十六进制字符 ($bytes 字节)';
  @override
  String keyTextInvalid(int bytes, int current) =>
      '密钥需为 $bytes 个字符/字节 (当前 $current 字节, 中文等多字节字符按 UTF-8 计算)';
  @override
  String failed(String message) => '计算失败: $message';
}

class _ZhHant extends CmacStrings {
  const _ZhHant();
  @override
  String get formatLabel => '輸入格式:';
  @override
  String get utf8 => 'UTF-8 文字';
  @override
  String get hex => 'HEX (十六進位)';
  @override
  String get messageLabel => '訊息 (M):';
  @override
  String get messageHintHex => '訊息的十六進位, 如 6bc1bee22e409f96e93d7e117393172a';
  @override
  String get messageHintText => '需要計算 CMAC 的訊息內容 (空訊息也合法)';
  @override
  String get keyBitsLabel => '金鑰位數:';
  @override
  String get keyLabel => '金鑰 (K):';
  @override
  String keyHintHex(int chars) =>
      '金鑰的十六進位 ($chars 個字元), 如 2b7e151628aed2a6abf7158809cf4f3c';
  @override
  String keyHintText(int bytes) => '金鑰 $bytes 位元組 (ASCII 即 $bytes 個字元)';
  @override
  String get compute => '計算 CMAC';
  @override
  String get uppercase => '大寫顯示';
  @override
  String get clear => '清除';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get resultLabel => 'CMAC 標籤';
  @override
  String get resultHint => 'CMAC 標籤 (16 位元組 / 32 個十六進位字元)';
  @override
  String get keyRequired => '金鑰不能為空';
  @override
  String get messageRequired => '訊息內容不能為空';
  @override
  String keyHexInvalid(int chars, int bytes) =>
      'HEX 金鑰應為 $chars 個十六進位字元 ($bytes 位元組)';
  @override
  String keyTextInvalid(int bytes, int current) =>
      '金鑰需為 $bytes 個字元/位元組 (目前 $current 位元組, 中文等多位元組字元按 UTF-8 計算)';
  @override
  String failed(String message) => '計算失敗: $message';
}

class _En extends CmacStrings {
  const _En();
  @override
  String get formatLabel => 'Input format:';
  @override
  String get utf8 => 'UTF-8 text';
  @override
  String get hex => 'HEX (hexadecimal)';
  @override
  String get messageLabel => 'Message (M):';
  @override
  String get messageHintHex =>
      'Message hex, e.g. 6bc1bee22e409f96e93d7e117393172a';
  @override
  String get messageHintText =>
      'Message to compute CMAC for (an empty message is valid)';
  @override
  String get keyBitsLabel => 'Key size:';
  @override
  String get keyLabel => 'Key (K):';
  @override
  String keyHintHex(int chars) =>
      'Key hex ($chars chars), e.g. 2b7e151628aed2a6abf7158809cf4f3c';
  @override
  String keyHintText(int bytes) => 'Key of $bytes bytes ($bytes ASCII chars)';
  @override
  String get compute => 'Compute CMAC';
  @override
  String get uppercase => 'Uppercase output';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get resultLabel => 'CMAC tag';
  @override
  String get resultHint => 'CMAC tag (16 bytes / 32 hex chars)';
  @override
  String get keyRequired => 'Key must not be empty';
  @override
  String get messageRequired => 'Message must not be empty';
  @override
  String keyHexInvalid(int chars, int bytes) =>
      'HEX key must be $chars hex characters ($bytes bytes)';
  @override
  String keyTextInvalid(int bytes, int current) =>
      'Key must be $bytes characters/bytes (currently $current bytes; multi-byte chars such as CJK are counted as UTF-8)';
  @override
  String failed(String message) => 'Computation failed: $message';
}

class _Ja extends CmacStrings {
  const _Ja();
  @override
  String get formatLabel => '入力形式:';
  @override
  String get utf8 => 'UTF-8 テキスト';
  @override
  String get hex => 'HEX (16 進数)';
  @override
  String get messageLabel => 'メッセージ (M):';
  @override
  String get messageHintHex =>
      'メッセージの 16 進数, 例: 6bc1bee22e409f96e93d7e117393172a';
  @override
  String get messageHintText => 'CMAC を計算するメッセージ (空メッセージも有効)';
  @override
  String get keyBitsLabel => '鍵長:';
  @override
  String get keyLabel => '鍵 (K):';
  @override
  String keyHintHex(int chars) =>
      '鍵の 16 進数 ($chars 文字), 例: 2b7e151628aed2a6abf7158809cf4f3c';
  @override
  String keyHintText(int bytes) => '鍵 $bytes バイト (ASCII では $bytes 文字)';
  @override
  String get compute => 'CMAC を計算';
  @override
  String get uppercase => '大文字で表示';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get resultLabel => 'CMAC タグ';
  @override
  String get resultHint => 'CMAC タグ (16 バイト / 16 進数 32 文字)';
  @override
  String get keyRequired => '鍵を入力してください';
  @override
  String get messageRequired => 'メッセージを入力してください';
  @override
  String keyHexInvalid(int chars, int bytes) =>
      'HEX 鍵は $chars 文字 ($bytes バイト) にしてください';
  @override
  String keyTextInvalid(int bytes, int current) =>
      '鍵は $bytes 文字/バイトにしてください (現在 $current バイト。日本語などのマルチバイト文字は UTF-8 で計算)';
  @override
  String failed(String message) => '計算失敗: $message';
}

class _Es extends CmacStrings {
  const _Es();
  @override
  String get formatLabel => 'Formato de entrada:';
  @override
  String get utf8 => 'Texto UTF-8';
  @override
  String get hex => 'HEX (hexadecimal)';
  @override
  String get messageLabel => 'Mensaje (M):';
  @override
  String get messageHintHex =>
      'Mensaje en hexadecimal, p. ej. 6bc1bee22e409f96e93d7e117393172a';
  @override
  String get messageHintText =>
      'Mensaje para calcular CMAC (el mensaje vacío es válido)';
  @override
  String get keyBitsLabel => 'Tamaño de la clave:';
  @override
  String get keyLabel => 'Clave (K):';
  @override
  String keyHintHex(int chars) =>
      'Clave en hexadecimal ($chars caracteres), p. ej. 2b7e151628aed2a6abf7158809cf4f3c';
  @override
  String keyHintText(int bytes) =>
      'Clave de $bytes bytes ($bytes caracteres ASCII)';
  @override
  String get compute => 'Calcular CMAC';
  @override
  String get uppercase => 'Mostrar en mayúsculas';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get resultLabel => 'Etiqueta CMAC';
  @override
  String get resultHint => 'Etiqueta CMAC (16 bytes / 32 caracteres hex)';
  @override
  String get keyRequired => 'La clave no puede estar vacía';
  @override
  String get messageRequired => 'El mensaje no puede estar vacío';
  @override
  String keyHexInvalid(int chars, int bytes) =>
      'La clave HEX debe tener $chars caracteres ($bytes bytes)';
  @override
  String keyTextInvalid(int bytes, int current) =>
      'La clave debe tener $bytes caracteres/bytes (actualmente $current bytes; los caracteres multibyte como CJK se cuentan como UTF-8)';
  @override
  String failed(String message) => 'Error al calcular: $message';
}
