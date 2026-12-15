import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// KMAC 值计算工具的界面文案。
abstract class KmacStrings {
  const KmacStrings();

  static KmacStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get algoLabel;
  String get outLenLabel;
  String get bytesUnit;
  String get xofLabel;
  String get xofOption;
  String get formatLabel;
  String get utf8;
  String get hex;
  String get keyLabel;
  String get keyHintHex;
  String get keyHintText;
  String get messageLabel;
  String get messageHintHex;
  String get messageHintText;
  String get customLabel;
  String get customHint;
  String get compute;
  String get uppercase;
  String get clear;
  String get copy;
  String get copied;
  String get resultLabel;
  String resultHint(int bytes, int chars);
  String get keyRequired;
  String get outLenInvalid;
  String failed(String message);
}

/// 当前语言的 KMAC 文案。
KmacStrings get kmacT => KmacStrings.of(appLanguage);

class _ZhHans extends KmacStrings {
  const _ZhHans();
  @override
  String get algoLabel => '算法:';
  @override
  String get outLenLabel => '输出长度:';
  @override
  String get bytesUnit => '字节';
  @override
  String get xofLabel => 'XOF 模式:';
  @override
  String get xofOption => '可变长输出 (XOF)';
  @override
  String get formatLabel => '输入格式:';
  @override
  String get utf8 => 'UTF-8';
  @override
  String get hex => 'HEX';
  @override
  String get keyLabel => '密钥 K (SP 800-185 建议 ≥ 目标安全强度字节数):';
  @override
  String get keyHintHex =>
      '密钥十六进制, 如 404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f';
  @override
  String get keyHintText => '密钥 (任意文本)';
  @override
  String get messageLabel => '消息 X:';
  @override
  String get messageHintHex => '消息十六进制 (可空), 如 00010203';
  @override
  String get messageHintText => '消息内容 (可空)';
  @override
  String get customLabel => '自定义字符串 S (Customization, 可空):';
  @override
  String get customHint => '如 My Tagged Application (UTF-8 文本)';
  @override
  String get compute => '计算 KMAC';
  @override
  String get uppercase => '大写显示';
  @override
  String get clear => '清除';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get resultLabel => 'KMAC 输出';
  @override
  String resultHint(int bytes, int chars) =>
      'KMAC 输出 ($bytes 字节, $chars 个十六进制字符)';
  @override
  String get keyRequired => '密钥不能为空';
  @override
  String get outLenInvalid => '输出长度需在 1 - 8192 字节之间';
  @override
  String failed(String message) => '计算失败: $message';
}

class _ZhHant extends KmacStrings {
  const _ZhHant();
  @override
  String get algoLabel => '演算法:';
  @override
  String get outLenLabel => '輸出長度:';
  @override
  String get bytesUnit => '位元組';
  @override
  String get xofLabel => 'XOF 模式:';
  @override
  String get xofOption => '可變長輸出 (XOF)';
  @override
  String get formatLabel => '輸入格式:';
  @override
  String get utf8 => 'UTF-8';
  @override
  String get hex => 'HEX';
  @override
  String get keyLabel => '金鑰 K (SP 800-185 建議 ≥ 目標安全強度位元組數):';
  @override
  String get keyHintHex =>
      '金鑰十六進位, 如 404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f';
  @override
  String get keyHintText => '金鑰 (任意文字)';
  @override
  String get messageLabel => '訊息 X:';
  @override
  String get messageHintHex => '訊息十六進位 (可空), 如 00010203';
  @override
  String get messageHintText => '訊息內容 (可空)';
  @override
  String get customLabel => '自訂字串 S (Customization, 可空):';
  @override
  String get customHint => '如 My Tagged Application (UTF-8 文字)';
  @override
  String get compute => '計算 KMAC';
  @override
  String get uppercase => '大寫顯示';
  @override
  String get clear => '清除';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get resultLabel => 'KMAC 輸出';
  @override
  String resultHint(int bytes, int chars) =>
      'KMAC 輸出 ($bytes 位元組, $chars 個十六進位字元)';
  @override
  String get keyRequired => '金鑰不能為空';
  @override
  String get outLenInvalid => '輸出長度需在 1 - 8192 位元組之間';
  @override
  String failed(String message) => '計算失敗: $message';
}

class _En extends KmacStrings {
  const _En();
  @override
  String get algoLabel => 'Algorithm:';
  @override
  String get outLenLabel => 'Output length:';
  @override
  String get bytesUnit => 'bytes';
  @override
  String get xofLabel => 'XOF mode:';
  @override
  String get xofOption => 'Variable-length output (XOF)';
  @override
  String get formatLabel => 'Input format:';
  @override
  String get utf8 => 'UTF-8';
  @override
  String get hex => 'HEX';
  @override
  String get keyLabel =>
      'Key K (SP 800-185 recommends ≥ the target security strength in bytes):';
  @override
  String get keyHintHex =>
      'Key hex, e.g. 404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f';
  @override
  String get keyHintText => 'Key (any text)';
  @override
  String get messageLabel => 'Message X:';
  @override
  String get messageHintHex => 'Message hex (optional), e.g. 00010203';
  @override
  String get messageHintText => 'Message (optional)';
  @override
  String get customLabel => 'Custom string S (Customization, optional):';
  @override
  String get customHint => 'e.g. My Tagged Application (UTF-8 text)';
  @override
  String get compute => 'Compute KMAC';
  @override
  String get uppercase => 'Uppercase output';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get resultLabel => 'KMAC output';
  @override
  String resultHint(int bytes, int chars) =>
      'KMAC output ($bytes bytes, $chars hex chars)';
  @override
  String get keyRequired => 'Key must not be empty';
  @override
  String get outLenInvalid => 'Output length must be between 1 and 8192 bytes';
  @override
  String failed(String message) => 'Computation failed: $message';
}

class _Ja extends KmacStrings {
  const _Ja();
  @override
  String get algoLabel => 'アルゴリズム:';
  @override
  String get outLenLabel => '出力長:';
  @override
  String get bytesUnit => 'バイト';
  @override
  String get xofLabel => 'XOF モード:';
  @override
  String get xofOption => '可変長出力 (XOF)';
  @override
  String get formatLabel => '入力形式:';
  @override
  String get utf8 => 'UTF-8';
  @override
  String get hex => 'HEX';
  @override
  String get keyLabel => '鍵 K (SP 800-185 は対象セキュリティ強度のバイト数以上を推奨):';
  @override
  String get keyHintHex =>
      '鍵の 16 進数, 例: 404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f';
  @override
  String get keyHintText => '鍵 (任意のテキスト)';
  @override
  String get messageLabel => 'メッセージ X:';
  @override
  String get messageHintHex => 'メッセージの 16 進数 (省略可), 例: 00010203';
  @override
  String get messageHintText => 'メッセージ内容 (省略可)';
  @override
  String get customLabel => 'カスタム文字列 S (Customization, 省略可):';
  @override
  String get customHint => '例: My Tagged Application (UTF-8 テキスト)';
  @override
  String get compute => 'KMAC を計算';
  @override
  String get uppercase => '大文字で表示';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get resultLabel => 'KMAC 出力';
  @override
  String resultHint(int bytes, int chars) =>
      'KMAC 出力 ($bytes バイト, 16 進数 $chars 文字)';
  @override
  String get keyRequired => '鍵を入力してください';
  @override
  String get outLenInvalid => '出力長は 1 - 8192 バイトにしてください';
  @override
  String failed(String message) => '計算失敗: $message';
}

class _Es extends KmacStrings {
  const _Es();
  @override
  String get algoLabel => 'Algoritmo:';
  @override
  String get outLenLabel => 'Longitud de salida:';
  @override
  String get bytesUnit => 'bytes';
  @override
  String get xofLabel => 'Modo XOF:';
  @override
  String get xofOption => 'Salida de longitud variable (XOF)';
  @override
  String get formatLabel => 'Formato de entrada:';
  @override
  String get utf8 => 'UTF-8';
  @override
  String get hex => 'HEX';
  @override
  String get keyLabel =>
      'Clave K (SP 800-185 recomienda ≥ la fuerza de seguridad objetivo en bytes):';
  @override
  String get keyHintHex =>
      'Clave en hexadecimal, p. ej. 404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f';
  @override
  String get keyHintText => 'Clave (cualquier texto)';
  @override
  String get messageLabel => 'Mensaje X:';
  @override
  String get messageHintHex =>
      'Mensaje en hexadecimal (opcional), p. ej. 00010203';
  @override
  String get messageHintText => 'Contenido del mensaje (opcional)';
  @override
  String get customLabel => 'Cadena personalizada S (Customization, opcional):';
  @override
  String get customHint => 'p. ej. My Tagged Application (texto UTF-8)';
  @override
  String get compute => 'Calcular KMAC';
  @override
  String get uppercase => 'Mostrar en mayúsculas';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get resultLabel => 'Salida KMAC';
  @override
  String resultHint(int bytes, int chars) =>
      'Salida KMAC ($bytes bytes, $chars caracteres hex)';
  @override
  String get keyRequired => 'La clave no puede estar vacía';
  @override
  String get outLenInvalid =>
      'La longitud de salida debe estar entre 1 y 8192 bytes';
  @override
  String failed(String message) => 'Error al calcular: $message';
}
