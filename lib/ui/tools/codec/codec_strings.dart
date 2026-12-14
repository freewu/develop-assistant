import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 编解码类工具共用的界面文案（输入框、按钮、复制提示等）。
///
/// 工具自己的名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里只放
/// 所有编解码工具长得一模一样的那部分骨架文字。
abstract class CodecStrings {
  const CodecStrings();

  static CodecStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  /// 「编码」按钮。
  String get encode;

  /// 「解码」按钮。
  String get decode;

  String get inputLabel;
  String get outputLabel;
  String get inputHint;
  String get outputHint;

  /// 复制结果。
  String get copy;
  String get copied;

  /// 清空两侧内容。
  String get clear;

  /// 没填内容就点了按钮。
  String get emptyInput;

  /// 处理失败，`{0}` 是具体原因。
  String failed(String message);
}

/// 当前语言的编解码通用文案。
CodecStrings get cs => CodecStrings.of(appLanguage);

class _ZhHans extends CodecStrings {
  const _ZhHans();

  @override
  String get encode => '编码';
  @override
  String get decode => '解码';
  @override
  String get inputLabel => '输入';
  @override
  String get outputLabel => '输出';
  @override
  String get inputHint => '在这里输入要编码的内容';
  @override
  String get outputHint => '结果会显示在这里';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清空';
  @override
  String get emptyInput => '请先输入内容';
  @override
  String failed(String message) => '处理失败：$message';
}

class _ZhHant extends CodecStrings {
  const _ZhHant();

  @override
  String get encode => '編碼';
  @override
  String get decode => '解碼';
  @override
  String get inputLabel => '輸入';
  @override
  String get outputLabel => '輸出';
  @override
  String get inputHint => '在這裡輸入要編碼的內容';
  @override
  String get outputHint => '結果會顯示在這裡';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清空';
  @override
  String get emptyInput => '請先輸入內容';
  @override
  String failed(String message) => '處理失敗：$message';
}

class _En extends CodecStrings {
  const _En();

  @override
  String get encode => 'Encode';
  @override
  String get decode => 'Decode';
  @override
  String get inputLabel => 'Input';
  @override
  String get outputLabel => 'Output';
  @override
  String get inputHint => 'Type or paste the text to encode';
  @override
  String get outputHint => 'The result shows up here';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String get emptyInput => 'Enter something first';
  @override
  String failed(String message) => 'Failed: $message';
}

class _Ja extends CodecStrings {
  const _Ja();

  @override
  String get encode => 'エンコード';
  @override
  String get decode => 'デコード';
  @override
  String get inputLabel => '入力';
  @override
  String get outputLabel => '出力';
  @override
  String get inputHint => 'エンコードする内容を入力してください';
  @override
  String get outputHint => '結果がここに表示されます';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String get emptyInput => '先に入力してください';
  @override
  String failed(String message) => '処理に失敗しました: $message';
}

class _Es extends CodecStrings {
  const _Es();

  @override
  String get encode => 'Codificar';
  @override
  String get decode => 'Decodificar';
  @override
  String get inputLabel => 'Entrada';
  @override
  String get outputLabel => 'Salida';
  @override
  String get inputHint => 'Escribe o pega el texto que quieres codificar';
  @override
  String get outputHint => 'El resultado aparece aquí';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String get emptyInput => 'Introduce algo primero';
  @override
  String failed(String message) => 'Error: $message';
}
