import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 格式化类工具共用的界面文案（按钮、输入框标题、选项名等）。
///
/// 工具自己的名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里放所有
/// 格式化工具共享的骨架文字与各自的选项标签。
abstract class FormatterStrings {
  const FormatterStrings();

  static FormatterStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  // ---- 通用 ----
  String get format;
  String get minify;
  String get clear;
  String get copy;
  String get copied;
  String get inputLabel;
  String get outputLabel;
  String get inputHint;
  String get outputHint;
  String get emptyInput;
  String failed(String message);

  // ---- 选项 ----
  String get indent;
  String get twoSpaces;
  String get fourSpaces;
  String get tab;
  String get keepBlankLines;
  String get removeComments;
  String get singleLine;

  // ---- JSON / JSON5 ----
  String get jsonInputHint;
  String get jsonCompact;
  String get json5InputHint;

  // ---- JavaScript ----
  String get jsInputHint;
  String get jsBeautifyTitle;
  String get jsMinifyTitle;
  String get jsObfuscateTitle;
  String get jsDeobfuscateTitle;
  String get jsBeautify;
  String get jsMinify;
  String get jsObfuscate;
  String get jsDeobfuscate;
  String get jsObfuscateMode;
  String get jsPackMode;
  String get jsEscapeMode;
  String get jsUnicodeMode;
  String get jsSignatureOk;
  String get jsSignatureWarn;
  String get jsNoObfuscation;
  String get jsKindPacker;
  String get jsKindClassicPacker;
  String get jsKindEval;
  String get jsKindEscape;
  String jsRestored(int layers, String kinds);
  String jsChars(int count);

  // ---- SQL ----
  String get sqlInputHint;
  String get sqlFormat;
  String get sqlDialect;
  String get sqlKeywordCase;
  String get sqlIndentStyle;
  String get sqlCasePreserve;
  String get sqlCaseUpper;
  String get sqlCaseLower;
  String get sqlStyleStandard;
  String get sqlStyleTabularLeft;
  String get sqlStyleTabularRight;

  // ---- XML ----
  String get xmlInputHint;
  String get xmlFormat;
  String get xmlMinify;

  // ---- HTML ----
  String get htmlInputHint;
  String get htmlFormat;

  // ---- SVG ----
  String get svgInputHint;
  String get svgPretty;
  String get svgMinify;
  String svgSize(int before, int after);
}

/// 当前语言的格式化通用文案。
FormatterStrings get fs => FormatterStrings.of(appLanguage);

class _ZhHans extends FormatterStrings {
  const _ZhHans();

  @override
  String get format => '格式化';
  @override
  String get minify => '压缩';
  @override
  String get clear => '清空';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get inputLabel => '输入';
  @override
  String get outputLabel => '输出';
  @override
  String get inputHint => '在这里粘贴要处理的文本';
  @override
  String get outputHint => '结果会显示在这里';
  @override
  String get emptyInput => '请先输入内容';
  @override
  String failed(String message) => '处理失败：$message';

  @override
  String get indent => '缩进';
  @override
  String get twoSpaces => '2 空格';
  @override
  String get fourSpaces => '4 空格';
  @override
  String get tab => 'Tab';
  @override
  String get keepBlankLines => '保留空行';
  @override
  String get removeComments => '移除注释';
  @override
  String get singleLine => '单行输出';

  @override
  String get jsonInputHint => '在这里粘贴 JSON 文本';
  @override
  String get jsonCompact => '压缩为一行';
  @override
  String get json5InputHint => '在这里粘贴 JSON5 文本';

  @override
  String get jsInputHint => '在这里粘贴 JavaScript 代码';
  @override
  String get jsBeautifyTitle => '代码美化';
  @override
  String get jsMinifyTitle => '代码压缩';
  @override
  String get jsObfuscateTitle => '混淆加密';
  @override
  String get jsDeobfuscateTitle => '解密还原';
  @override
  String get jsBeautify => '美化';
  @override
  String get jsMinify => '压缩';
  @override
  String get jsObfuscate => '加密';
  @override
  String get jsDeobfuscate => '解密';
  @override
  String get jsObfuscateMode => '混淆方式';
  @override
  String get jsPackMode => '词表打包 + 转义';
  @override
  String get jsEscapeMode => r'仅字符串转义 (\xNN)';
  @override
  String get jsUnicodeMode => r'仅字符串转义 (\uNNNN)';
  @override
  String get jsSignatureOk => '语义未变 (token 指纹一致)';
  @override
  String get jsSignatureWarn => '注意: 结果与原代码的 token 指纹不一致, 请检查后再使用';
  @override
  String get jsNoObfuscation => '未检测到可还原的混淆特征, 已原样返回';
  @override
  String get jsKindPacker => '词表打包';
  @override
  String get jsKindClassicPacker => '经典 packer';
  @override
  String get jsKindEval => 'eval 包裹';
  @override
  String get jsKindEscape => '字符串转义';
  @override
  String jsRestored(int layers, String kinds) => '已还原: $layers 层 ($kinds)';
  @override
  String jsChars(int count) => '字符数: $count';

  @override
  String get sqlInputHint => '输入需要格式化的 SQL 语句';
  @override
  String get sqlFormat => '格式化';
  @override
  String get sqlDialect => '语言类型';
  @override
  String get sqlKeywordCase => '关键字格式';
  @override
  String get sqlIndentStyle => '对齐方式';
  @override
  String get sqlCasePreserve => '保持原样';
  @override
  String get sqlCaseUpper => '大写';
  @override
  String get sqlCaseLower => '小写';
  @override
  String get sqlStyleStandard => '标准';
  @override
  String get sqlStyleTabularLeft => '表格左对齐';
  @override
  String get sqlStyleTabularRight => '表格右对齐';

  @override
  String get xmlInputHint => '在这里粘贴 XML 文本';
  @override
  String get xmlFormat => '格式化';
  @override
  String get xmlMinify => '压缩';

  @override
  String get htmlInputHint => '在这里粘贴 HTML 文本';
  @override
  String get htmlFormat => '格式化';

  @override
  String get svgInputHint => '在这里粘贴 SVG 代码';
  @override
  String get svgPretty => '美化 (多行)';
  @override
  String get svgMinify => '压缩 (单行)';
  @override
  String svgSize(int before, int after) {
    if (after == before) return '体积: $before B (无变化)';
    if (after < before) {
      final percent = ((before - after) * 100 / before).round();
      return '体积: $before B → $after B (节省 $percent%)';
    }
    return '体积: $before B → $after B';
  }
}

class _ZhHant extends FormatterStrings {
  const _ZhHant();

  @override
  String get format => '格式化';
  @override
  String get minify => '壓縮';
  @override
  String get clear => '清空';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get inputLabel => '輸入';
  @override
  String get outputLabel => '輸出';
  @override
  String get inputHint => '在這裡貼上要處理的文字';
  @override
  String get outputHint => '結果會顯示在這裡';
  @override
  String get emptyInput => '請先輸入內容';
  @override
  String failed(String message) => '處理失敗：$message';

  @override
  String get indent => '縮排';
  @override
  String get twoSpaces => '2 空格';
  @override
  String get fourSpaces => '4 空格';
  @override
  String get tab => 'Tab';
  @override
  String get keepBlankLines => '保留空行';
  @override
  String get removeComments => '移除註解';
  @override
  String get singleLine => '單行輸出';

  @override
  String get jsonInputHint => '在這裡貼上 JSON 文字';
  @override
  String get jsonCompact => '壓縮為一行';
  @override
  String get json5InputHint => '在這裡貼上 JSON5 文字';

  @override
  String get jsInputHint => '在這裡貼上 JavaScript 程式碼';
  @override
  String get jsBeautifyTitle => '程式碼美化';
  @override
  String get jsMinifyTitle => '程式碼壓縮';
  @override
  String get jsObfuscateTitle => '混淆加密';
  @override
  String get jsDeobfuscateTitle => '解密還原';
  @override
  String get jsBeautify => '美化';
  @override
  String get jsMinify => '壓縮';
  @override
  String get jsObfuscate => '加密';
  @override
  String get jsDeobfuscate => '解密';
  @override
  String get jsObfuscateMode => '混淆方式';
  @override
  String get jsPackMode => '詞表打包 + 轉義';
  @override
  String get jsEscapeMode => r'僅字串轉義 (\xNN)';
  @override
  String get jsUnicodeMode => r'僅字串轉義 (\uNNNN)';
  @override
  String get jsSignatureOk => '語意未變 (token 指紋一致)';
  @override
  String get jsSignatureWarn => '注意: 結果與原程式碼的 token 指紋不一致，請檢查後再使用';
  @override
  String get jsNoObfuscation => '未偵測到可還原的混淆特徵，已原樣返回';
  @override
  String get jsKindPacker => '詞表打包';
  @override
  String get jsKindClassicPacker => '經典 packer';
  @override
  String get jsKindEval => 'eval 包裹';
  @override
  String get jsKindEscape => '字串轉義';
  @override
  String jsRestored(int layers, String kinds) => '已還原: $layers 層 ($kinds)';
  @override
  String jsChars(int count) => '字元數: $count';

  @override
  String get sqlInputHint => '輸入需要格式化的 SQL 語句';
  @override
  String get sqlFormat => '格式化';
  @override
  String get sqlDialect => '語言類型';
  @override
  String get sqlKeywordCase => '關鍵字格式';
  @override
  String get sqlIndentStyle => '對齊方式';
  @override
  String get sqlCasePreserve => '保持原樣';
  @override
  String get sqlCaseUpper => '大寫';
  @override
  String get sqlCaseLower => '小寫';
  @override
  String get sqlStyleStandard => '標準';
  @override
  String get sqlStyleTabularLeft => '表格左對齊';
  @override
  String get sqlStyleTabularRight => '表格右對齊';

  @override
  String get xmlInputHint => '在這裡貼上 XML 文字';
  @override
  String get xmlFormat => '格式化';
  @override
  String get xmlMinify => '壓縮';

  @override
  String get htmlInputHint => '在這裡貼上 HTML 文字';
  @override
  String get htmlFormat => '格式化';

  @override
  String get svgInputHint => '在這裡貼上 SVG 原始碼';
  @override
  String get svgPretty => '美化 (多行)';
  @override
  String get svgMinify => '壓縮 (單行)';
  @override
  String svgSize(int before, int after) {
    if (after == before) return '體積: $before B (無變化)';
    if (after < before) {
      final percent = ((before - after) * 100 / before).round();
      return '體積: $before B → $after B (節省 $percent%)';
    }
    return '體積: $before B → $after B';
  }
}

class _En extends FormatterStrings {
  const _En();

  @override
  String get format => 'Format';
  @override
  String get minify => 'Minify';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get inputLabel => 'Input';
  @override
  String get outputLabel => 'Output';
  @override
  String get inputHint => 'Paste the text to process here';
  @override
  String get outputHint => 'The result shows up here';
  @override
  String get emptyInput => 'Enter something first';
  @override
  String failed(String message) => 'Failed: $message';

  @override
  String get indent => 'Indent';
  @override
  String get twoSpaces => '2 spaces';
  @override
  String get fourSpaces => '4 spaces';
  @override
  String get tab => 'Tab';
  @override
  String get keepBlankLines => 'Keep blank lines';
  @override
  String get removeComments => 'Remove comments';
  @override
  String get singleLine => 'Single line output';

  @override
  String get jsonInputHint => 'Paste JSON text here';
  @override
  String get jsonCompact => 'Compact to one line';
  @override
  String get json5InputHint => 'Paste JSON5 text here';

  @override
  String get jsInputHint => 'Paste JavaScript code here';
  @override
  String get jsBeautifyTitle => 'Beautify';
  @override
  String get jsMinifyTitle => 'Minify';
  @override
  String get jsObfuscateTitle => 'Obfuscate';
  @override
  String get jsDeobfuscateTitle => 'Deobfuscate';
  @override
  String get jsBeautify => 'Beautify';
  @override
  String get jsMinify => 'Minify';
  @override
  String get jsObfuscate => 'Encrypt';
  @override
  String get jsDeobfuscate => 'Decrypt';
  @override
  String get jsObfuscateMode => 'Obfuscation mode';
  @override
  String get jsPackMode => 'Dictionary packing + escaping';
  @override
  String get jsEscapeMode => r'String escaping only (\xNN)';
  @override
  String get jsUnicodeMode => r'String escaping only (\uNNNN)';
  @override
  String get jsSignatureOk => 'Semantics unchanged (token fingerprint matches)';
  @override
  String get jsSignatureWarn =>
      "Warning: the result's token fingerprint differs from the source — please review before use";
  @override
  String get jsNoObfuscation =>
      'No restorable obfuscation signature found — returned unchanged';
  @override
  String get jsKindPacker => 'Dictionary packing';
  @override
  String get jsKindClassicPacker => 'Classic packer';
  @override
  String get jsKindEval => 'eval wrapper';
  @override
  String get jsKindEscape => 'String escaping';
  @override
  String jsRestored(int layers, String kinds) =>
      'Restored: $layers layer(s) ($kinds)';
  @override
  String jsChars(int count) => 'Characters: $count';

  @override
  String get sqlInputHint => 'Enter the SQL statement to format';
  @override
  String get sqlFormat => 'Format';
  @override
  String get sqlDialect => 'Language';
  @override
  String get sqlKeywordCase => 'Keyword case';
  @override
  String get sqlIndentStyle => 'Indent style';
  @override
  String get sqlCasePreserve => 'Preserve';
  @override
  String get sqlCaseUpper => 'UPPER';
  @override
  String get sqlCaseLower => 'lower';
  @override
  String get sqlStyleStandard => 'Standard';
  @override
  String get sqlStyleTabularLeft => 'Tabular left';
  @override
  String get sqlStyleTabularRight => 'Tabular right';

  @override
  String get xmlInputHint => 'Paste XML text here';
  @override
  String get xmlFormat => 'Format';
  @override
  String get xmlMinify => 'Minify';

  @override
  String get htmlInputHint => 'Paste HTML text here';
  @override
  String get htmlFormat => 'Format';

  @override
  String get svgInputHint => 'Paste SVG source here';
  @override
  String get svgPretty => 'Pretty (multi-line)';
  @override
  String get svgMinify => 'Minify (one line)';
  @override
  String svgSize(int before, int after) {
    if (after == before) return 'Size: $before B (no change)';
    if (after < before) {
      final percent = ((before - after) * 100 / before).round();
      return 'Size: $before B → $after B (saved $percent%)';
    }
    return 'Size: $before B → $after B';
  }
}

class _Ja extends FormatterStrings {
  const _Ja();

  @override
  String get format => '整形';
  @override
  String get minify => '圧縮';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get inputLabel => '入力';
  @override
  String get outputLabel => '出力';
  @override
  String get inputHint => '処理するテキストを貼り付けてください';
  @override
  String get outputHint => '結果がここに表示されます';
  @override
  String get emptyInput => '先に入力してください';
  @override
  String failed(String message) => '処理に失敗しました: $message';

  @override
  String get indent => 'インデント';
  @override
  String get twoSpaces => '2 スペース';
  @override
  String get fourSpaces => '4 スペース';
  @override
  String get tab => 'タブ';
  @override
  String get keepBlankLines => '空行を保持';
  @override
  String get removeComments => 'コメントを削除';
  @override
  String get singleLine => '1 行に出力';

  @override
  String get jsonInputHint => 'JSON テキストを貼り付けてください';
  @override
  String get jsonCompact => '1 行に圧縮';
  @override
  String get json5InputHint => 'JSON5 テキストを貼り付けてください';

  @override
  String get jsInputHint => 'JavaScript コードを貼り付けてください';
  @override
  String get jsBeautifyTitle => 'コード整形';
  @override
  String get jsMinifyTitle => 'コード圧縮';
  @override
  String get jsObfuscateTitle => '難読化';
  @override
  String get jsDeobfuscateTitle => '復元';
  @override
  String get jsBeautify => '整形';
  @override
  String get jsMinify => '圧縮';
  @override
  String get jsObfuscate => '暗号化';
  @override
  String get jsDeobfuscate => '復元';
  @override
  String get jsObfuscateMode => '難読化方式';
  @override
  String get jsPackMode => '辞書パック + エスケープ';
  @override
  String get jsEscapeMode => r'文字列エスケープのみ (\xNN)';
  @override
  String get jsUnicodeMode => r'文字列エスケープのみ (\uNNNN)';
  @override
  String get jsSignatureOk => '意味は変わっていません (トークン指紋一致)';
  @override
  String get jsSignatureWarn => '注意: 結果のトークン指紋が元のコードと一致しません。使用前に確認してください';
  @override
  String get jsNoObfuscation => '復元できる難読化の特徴は見つかりませんでした（そのまま返します）';
  @override
  String get jsKindPacker => '辞書パック';
  @override
  String get jsKindClassicPacker => 'クラシック packer';
  @override
  String get jsKindEval => 'eval ラップ';
  @override
  String get jsKindEscape => '文字列エスケープ';
  @override
  String jsRestored(int layers, String kinds) => '復元: $layers 層 ($kinds)';
  @override
  String jsChars(int count) => '文字数: $count';

  @override
  String get sqlInputHint => '整形する SQL 文を入力してください';
  @override
  String get sqlFormat => '整形';
  @override
  String get sqlDialect => '言語';
  @override
  String get sqlKeywordCase => 'キーワードの大文字小文字';
  @override
  String get sqlIndentStyle => 'インデント方式';
  @override
  String get sqlCasePreserve => 'そのまま';
  @override
  String get sqlCaseUpper => '大文字';
  @override
  String get sqlCaseLower => '小文字';
  @override
  String get sqlStyleStandard => '標準';
  @override
  String get sqlStyleTabularLeft => '表形式 (左揃え)';
  @override
  String get sqlStyleTabularRight => '表形式 (右揃え)';

  @override
  String get xmlInputHint => 'XML テキストを貼り付けてください';
  @override
  String get xmlFormat => '整形';
  @override
  String get xmlMinify => '圧縮';

  @override
  String get htmlInputHint => 'HTML テキストを貼り付けてください';
  @override
  String get htmlFormat => '整形';

  @override
  String get svgInputHint => 'SVG ソースを貼り付けてください';
  @override
  String get svgPretty => '整形 (複数行)';
  @override
  String get svgMinify => '圧縮 (1 行)';
  @override
  String svgSize(int before, int after) {
    if (after == before) return 'サイズ: $before B (変化なし)';
    if (after < before) {
      final percent = ((before - after) * 100 / before).round();
      return 'サイズ: $before B → $after B ($percent% 削減)';
    }
    return 'サイズ: $before B → $after B';
  }
}

class _Es extends FormatterStrings {
  const _Es();

  @override
  String get format => 'Formatear';
  @override
  String get minify => 'Minificar';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get inputLabel => 'Entrada';
  @override
  String get outputLabel => 'Salida';
  @override
  String get inputHint => 'Pega aquí el texto a procesar';
  @override
  String get outputHint => 'El resultado aparece aquí';
  @override
  String get emptyInput => 'Introduce algo primero';
  @override
  String failed(String message) => 'Error: $message';

  @override
  String get indent => 'Sangría';
  @override
  String get twoSpaces => '2 espacios';
  @override
  String get fourSpaces => '4 espacios';
  @override
  String get tab => 'Tab';
  @override
  String get keepBlankLines => 'Conservar líneas en blanco';
  @override
  String get removeComments => 'Eliminar comentarios';
  @override
  String get singleLine => 'Salida en una línea';

  @override
  String get jsonInputHint => 'Pega aquí el texto JSON';
  @override
  String get jsonCompact => 'Compactar en una línea';
  @override
  String get json5InputHint => 'Pega aquí el texto JSON5';

  @override
  String get jsInputHint => 'Pega aquí el código JavaScript';
  @override
  String get jsBeautifyTitle => 'Formatear código';
  @override
  String get jsMinifyTitle => 'Comprimir código';
  @override
  String get jsObfuscateTitle => 'Ofuscar';
  @override
  String get jsDeobfuscateTitle => 'Desofuscar';
  @override
  String get jsBeautify => 'Formatear';
  @override
  String get jsMinify => 'Comprimir';
  @override
  String get jsObfuscate => 'Cifrar';
  @override
  String get jsDeobfuscate => 'Descifrar';
  @override
  String get jsObfuscateMode => 'Modo de ofuscación';
  @override
  String get jsPackMode => 'Diccionario + escape';
  @override
  String get jsEscapeMode => r'Solo escape de cadenas (\xNN)';
  @override
  String get jsUnicodeMode => r'Solo escape de cadenas (\uNNNN)';
  @override
  String get jsSignatureOk =>
      'Semántica sin cambios (huella de tokens coincide)';
  @override
  String get jsSignatureWarn =>
      'Aviso: la huella de tokens del resultado difiere del original, revísalo antes de usarlo';
  @override
  String get jsNoObfuscation =>
      'No se detectó ofuscación reversible; se devuelve sin cambios';
  @override
  String get jsKindPacker => 'Diccionario';
  @override
  String get jsKindClassicPacker => 'Packer clásico';
  @override
  String get jsKindEval => 'Envoltorio eval';
  @override
  String get jsKindEscape => 'Escape de cadenas';
  @override
  String jsRestored(int layers, String kinds) =>
      'Restaurado: $layers capa(s) ($kinds)';
  @override
  String jsChars(int count) => 'Caracteres: $count';

  @override
  String get sqlInputHint => 'Introduce la sentencia SQL a formatear';
  @override
  String get sqlFormat => 'Formatear';
  @override
  String get sqlDialect => 'Lenguaje';
  @override
  String get sqlKeywordCase => 'Mayúsculas en palabras clave';
  @override
  String get sqlIndentStyle => 'Estilo de sangría';
  @override
  String get sqlCasePreserve => 'Mantener';
  @override
  String get sqlCaseUpper => 'MAYÚSCULAS';
  @override
  String get sqlCaseLower => 'minúsculas';
  @override
  String get sqlStyleStandard => 'Estándar';
  @override
  String get sqlStyleTabularLeft => 'Tabular izquierda';
  @override
  String get sqlStyleTabularRight => 'Tabular derecha';

  @override
  String get xmlInputHint => 'Pega aquí el texto XML';
  @override
  String get xmlFormat => 'Formatear';
  @override
  String get xmlMinify => 'Minificar';

  @override
  String get htmlInputHint => 'Pega aquí el texto HTML';
  @override
  String get htmlFormat => 'Formatear';

  @override
  String get svgInputHint => 'Pega aquí el código SVG';
  @override
  String get svgPretty => 'Formatear (varias líneas)';
  @override
  String get svgMinify => 'Minificar (una línea)';
  @override
  String svgSize(int before, int after) {
    if (after == before) return 'Tamaño: $before B (sin cambios)';
    if (after < before) {
      final percent = ((before - after) * 100 / before).round();
      return 'Tamaño: $before B → $after B (ahorro $percent%)';
    }
    return 'Tamaño: $before B → $after B';
  }
}
