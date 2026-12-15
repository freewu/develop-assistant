import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 哈希 / 摘要类工具共用的界面文案（内容框、大写开关、结果复制等）。
///
/// 工具自己的名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里只放所有哈希
/// 工具长得一模一样的那部分骨架文字。
abstract class HashStrings {
  const HashStrings();

  static HashStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get contentLabel;
  String get contentHint;
  String get clear;
  String get copy;
  String get copied;

  /// 「结果大写显示」开关。
  String get uppercase;

  /// 「常用弱口令」快捷填充区的标题。
  String get quickLabel;

  /// 结果框为空时的占位说明。
  String get emptyResult;

  /// MD5 截取中间 16 位的标签。
  String get md516Label;

  /// MD5 完整 32 位的标签。
  String get md532Label;

  /// HMAC 密钥输入框标签 / 提示。
  String get keyLabel;
  String get keyHint;

  /// SHAKE 可扩展输出长度（bit）标签、提示与非法错误。
  String get shakeLenLabel;
  String get shakeTip;
  String get shakeBitsInvalid;
}

/// 当前语言的哈希通用文案。
HashStrings get hashT => HashStrings.of(appLanguage);

class _ZhHans extends HashStrings {
  const _ZhHans();

  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '输入要计算摘要的内容，结果自动更新';
  @override
  String get clear => '清空';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get uppercase => '结果大写显示';
  @override
  String get quickLabel => '常用弱口令';
  @override
  String get emptyResult => '输入内容后自动算出全部摘要';
  @override
  String get md516Label => 'MD5 (16 位)';
  @override
  String get md532Label => 'MD5 (32 位)';
  @override
  String get keyLabel => '密钥';
  @override
  String get keyHint => '输入 HMAC 密钥（可为空）';
  @override
  String get shakeLenLabel => 'SHAKE 输出长度 (bit)';
  @override
  String get shakeTip => 'SHAKE128/256 的输出长度（bit），须为 8 的整数倍';
  @override
  String get shakeBitsInvalid => '输出长度须为 8 的整数倍（8 ~ 8192）';
}

class _ZhHant extends HashStrings {
  const _ZhHant();

  @override
  String get contentLabel => '內容';
  @override
  String get contentHint => '輸入要計算摘要的內容，結果自動更新';
  @override
  String get clear => '清空';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get uppercase => '結果以大寫顯示';
  @override
  String get quickLabel => '常用弱口令';
  @override
  String get emptyResult => '輸入內容後自動算出全部摘要';
  @override
  String get md516Label => 'MD5 (16 位)';
  @override
  String get md532Label => 'MD5 (32 位)';
  @override
  String get keyLabel => '密鑰';
  @override
  String get keyHint => '輸入 HMAC 密鑰（可為空）';
  @override
  String get shakeLenLabel => 'SHAKE 輸出長度 (bit)';
  @override
  String get shakeTip => 'SHAKE128/256 的輸出長度（bit），須為 8 的整數倍';
  @override
  String get shakeBitsInvalid => '輸出長度須為 8 的整數倍（8 ~ 8192）';
}

class _En extends HashStrings {
  const _En();

  @override
  String get contentLabel => 'Content';
  @override
  String get contentHint => 'Enter the text to hash; digests update live';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get uppercase => 'Show results in uppercase';
  @override
  String get quickLabel => 'Common passwords';
  @override
  String get emptyResult => 'Digests appear here as you type';
  @override
  String get md516Label => 'MD5 (16-digit)';
  @override
  String get md532Label => 'MD5 (32-digit)';
  @override
  String get keyLabel => 'Key';
  @override
  String get keyHint => 'Enter the HMAC key (may be empty)';
  @override
  String get shakeLenLabel => 'SHAKE output length (bit)';
  @override
  String get shakeTip =>
      'SHAKE128/256 output length in bits; must be a multiple of 8';
  @override
  String get shakeBitsInvalid =>
      'Output length must be a multiple of 8 (8 ~ 8192)';
}

class _Ja extends HashStrings {
  const _Ja();

  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => 'ハッシュ値を計算する内容を入力（結果は自動更新）';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get uppercase => '結果を大文字で表示';
  @override
  String get quickLabel => 'よく使う弱いパスワード';
  @override
  String get emptyResult => '入力するとすべてのハッシュ値が表示されます';
  @override
  String get md516Label => 'MD5 (16 桁)';
  @override
  String get md532Label => 'MD5 (32 桁)';
  @override
  String get keyLabel => '鍵';
  @override
  String get keyHint => 'HMAC の鍵を入力（空でも可）';
  @override
  String get shakeLenLabel => 'SHAKE 出力長 (bit)';
  @override
  String get shakeTip => 'SHAKE128/256 の出力長（bit）。8 の倍数である必要があります';
  @override
  String get shakeBitsInvalid => '出力長は 8 の倍数で入力してください（8 ~ 8192）';
}

class _Es extends HashStrings {
  const _Es();

  @override
  String get contentLabel => 'Contenido';
  @override
  String get contentHint =>
      'Introduce el texto a resumir; los hashes se actualizan al escribir';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get uppercase => 'Mostrar resultados en mayúsculas';
  @override
  String get quickLabel => 'Contraseñas comunes';
  @override
  String get emptyResult => 'Los hashes aparecen aquí al escribir';
  @override
  String get md516Label => 'MD5 (16 dígitos)';
  @override
  String get md532Label => 'MD5 (32 dígitos)';
  @override
  String get keyLabel => 'Clave';
  @override
  String get keyHint => 'Introduce la clave HMAC (puede estar vacía)';
  @override
  String get shakeLenLabel => 'Longitud de salida SHAKE (bit)';
  @override
  String get shakeTip =>
      'Longitud de salida SHAKE128/256 en bits; debe ser múltiplo de 8';
  @override
  String get shakeBitsInvalid =>
      'La longitud debe ser múltiplo de 8 (8 ~ 8192)';
}
