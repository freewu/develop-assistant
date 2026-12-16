import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'jsonl_convert.dart';

/// JSONL 转换页的五语言界面文案。
abstract class JsonlConvertStrings {
  const JsonlConvertStrings();

  static JsonlConvertStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get banner;
  String get loadSample;
  String get indent;
  String indentLabel(JsonlIndent indent);
  String get skipBlank;
  String get copy;
  String get copied;
  String get copyResult;
  String get clear;
  String get jsonHint;
  String get jsonlHint;
  String get footnote;
  String get jsonLabel;
  String get jsonlLabel;
  String get toJsonlLabel;
  String get toJsonLabel;

  String detectJsonArray(int count);
  String get detectJsonObject;
  String detectJsonl(int count);
  String get detectInvalid;

  String get errorEmptyInput;
  String errorEmpty();
  String errorEmptyArray();
  String errorJsonParse(String detail);
  String errorLineParse(int line, String detail);
  String errorBlankLine(int line);
  String get errorJsonArrayInput;

  String converted(int count, String direction);
  String convertedSingle(String direction);
  String autoDirection(String kind, String direction);
  String get kindJsonArray;
  String get kindJsonObject;
  String get kindJsonl;
}

/// 当前语言的 JSONL 转换文案。
JsonlConvertStrings get js => JsonlConvertStrings.of(appLanguage);

class _ZhHans extends JsonlConvertStrings {
  const _ZhHans();

  @override
  String get banner =>
      '上方是 JSON 框，下方是 JSONL 框，两个框都可以直接输入或粘贴内容；转换后结果写入目标格式的框，源内容会保留。';
  @override
  String get loadSample => '载入示例';
  @override
  String get indent => '缩进';
  @override
  String indentLabel(JsonlIndent indent) => switch (indent) {
    JsonlIndent.two => '2 空格',
    JsonlIndent.four => '4 空格',
    JsonlIndent.tab => 'Tab',
  };
  @override
  String get skipBlank => '忽略空行 (JSONL 输入)';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制到剪贴板';
  @override
  String get copyResult => '复制结果';
  @override
  String get clear => '清除';
  @override
  String get jsonHint => '输入或粘贴 JSON（数组 / 对象 / 单个值）';
  @override
  String get jsonlHint => '输入或粘贴 JSONL（每行一条 JSON）';
  @override
  String get footnote => '每行一条紧凑 JSON，便于流式读取与导入大数据平台。';
  @override
  String get jsonLabel => 'JSON';
  @override
  String get jsonlLabel => 'JSONL';
  @override
  String get toJsonlLabel => 'JSON → JSONL';
  @override
  String get toJsonLabel => 'JSONL → JSON';

  @override
  String detectJsonArray(int count) => '识别到: JSON 数组 ($count 条)';
  @override
  String get detectJsonObject => '识别到: JSON 对象 (单条记录)';
  @override
  String detectJsonl(int count) => '识别到: JSONL ($count 行)';
  @override
  String get detectInvalid => '无法识别: 内容既不是完整 JSON，也不是逐行合法的 JSONL';

  @override
  String get errorEmptyInput => '请先在输入框粘贴或输入内容';
  @override
  String errorEmpty() => '内容为空，请先输入 JSON 数组或 JSONL 文本';
  @override
  String errorEmptyArray() => 'JSON 数组为空，没有可转换的记录';
  @override
  String errorJsonParse(String detail) => 'JSON 解析失败: $detail';
  @override
  String errorLineParse(int line, String detail) =>
      '第 $line 行不是有效的 JSON: $detail';
  @override
  String errorBlankLine(int line) => '第 $line 行是空行（已关闭「忽略空行」）：空行不是合法的 JSONL';
  @override
  String get errorJsonArrayInput => '整段内容是一个 JSON 数组，请改用「JSON → JSONL」';

  @override
  String converted(int count, String direction) =>
      '已转换 $count 条记录 ($direction)';
  @override
  String convertedSingle(String direction) => '已转换 1 条记录 ($direction，顶层为单个值)';
  @override
  String autoDirection(String kind, String direction) =>
      '检测到输入是 $kind，已自动按「$direction」转换';
  @override
  String get kindJsonArray => 'JSON 数组';
  @override
  String get kindJsonObject => 'JSON 对象';
  @override
  String get kindJsonl => 'JSONL';
}

class _ZhHant extends JsonlConvertStrings {
  const _ZhHant();

  @override
  String get banner =>
      '上方是 JSON 框，下方是 JSONL 框，兩個框都可以直接輸入或貼上內容；轉換後結果寫入目標格式的框，來源內容會保留。';
  @override
  String get loadSample => '載入範例';
  @override
  String get indent => '縮排';
  @override
  String indentLabel(JsonlIndent indent) => switch (indent) {
    JsonlIndent.two => '2 空格',
    JsonlIndent.four => '4 空格',
    JsonlIndent.tab => 'Tab',
  };
  @override
  String get skipBlank => '忽略空行 (JSONL 輸入)';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製到剪貼簿';
  @override
  String get copyResult => '複製結果';
  @override
  String get clear => '清除';
  @override
  String get jsonHint => '輸入或貼上 JSON（陣列 / 物件 / 單一值）';
  @override
  String get jsonlHint => '輸入或貼上 JSONL（每列一筆 JSON）';
  @override
  String get footnote => '每列一筆緊湊 JSON，便於串流讀取與匯入大資料平台。';
  @override
  String get jsonLabel => 'JSON';
  @override
  String get jsonlLabel => 'JSONL';
  @override
  String get toJsonlLabel => 'JSON → JSONL';
  @override
  String get toJsonLabel => 'JSONL → JSON';

  @override
  String detectJsonArray(int count) => '識別到: JSON 陣列 ($count 筆)';
  @override
  String get detectJsonObject => '識別到: JSON 物件 (單筆記錄)';
  @override
  String detectJsonl(int count) => '識別到: JSONL ($count 列)';
  @override
  String get detectInvalid => '無法識別: 內容既不是完整 JSON，也不是逐列合法的 JSONL';

  @override
  String get errorEmptyInput => '請先在輸入框貼上或輸入內容';
  @override
  String errorEmpty() => '內容為空，請先輸入 JSON 陣列或 JSONL 文字';
  @override
  String errorEmptyArray() => 'JSON 陣列為空，沒有可轉換的記錄';
  @override
  String errorJsonParse(String detail) => 'JSON 解析失敗: $detail';
  @override
  String errorLineParse(int line, String detail) =>
      '第 $line 列不是有效的 JSON: $detail';
  @override
  String errorBlankLine(int line) => '第 $line 列是空行（已關閉「忽略空行」）：空行不是合法的 JSONL';
  @override
  String get errorJsonArrayInput => '整段內容是一個 JSON 陣列，請改用「JSON → JSONL」';

  @override
  String converted(int count, String direction) =>
      '已轉換 $count 筆記錄 ($direction)';
  @override
  String convertedSingle(String direction) => '已轉換 1 筆記錄 ($direction，頂層為單一值)';
  @override
  String autoDirection(String kind, String direction) =>
      '偵測到輸入是 $kind，已自動依「$direction」轉換';
  @override
  String get kindJsonArray => 'JSON 陣列';
  @override
  String get kindJsonObject => 'JSON 物件';
  @override
  String get kindJsonl => 'JSONL';
}

class _En extends JsonlConvertStrings {
  const _En();

  @override
  String get banner =>
      'The top box is JSON and the bottom box is JSONL. Both accept typing or pasting; the result is written to the box matching its format while the source stays untouched.';
  @override
  String get loadSample => 'Load sample';
  @override
  String get indent => 'Indent';
  @override
  String indentLabel(JsonlIndent indent) => switch (indent) {
    JsonlIndent.two => '2 spaces',
    JsonlIndent.four => '4 spaces',
    JsonlIndent.tab => 'Tab',
  };
  @override
  String get skipBlank => 'Skip blank lines (JSONL input)';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied to clipboard';
  @override
  String get copyResult => 'Copy result';
  @override
  String get clear => 'Clear';
  @override
  String get jsonHint => 'Paste JSON (array / object / single value)';
  @override
  String get jsonlHint => 'Paste JSONL (one JSON per line)';
  @override
  String get footnote =>
      'One compact JSON per line — ideal for streaming and big-data pipelines.';
  @override
  String get jsonLabel => 'JSON';
  @override
  String get jsonlLabel => 'JSONL';
  @override
  String get toJsonlLabel => 'JSON → JSONL';
  @override
  String get toJsonLabel => 'JSONL → JSON';

  @override
  String detectJsonArray(int count) => 'Detected: JSON array ($count items)';
  @override
  String get detectJsonObject => 'Detected: JSON object (a single record)';
  @override
  String detectJsonl(int count) => 'Detected: JSONL ($count lines)';
  @override
  String get detectInvalid =>
      'Not recognized: neither valid JSON nor line-by-line valid JSONL';

  @override
  String get errorEmptyInput => 'Paste or type something into a box first';
  @override
  String errorEmpty() =>
      'The content is empty — paste a JSON array or JSONL text first';
  @override
  String errorEmptyArray() =>
      'The JSON array is empty — there is nothing to convert';
  @override
  String errorJsonParse(String detail) => 'JSON parse failed: $detail';
  @override
  String errorLineParse(int line, String detail) =>
      'Line $line is not valid JSON: $detail';
  @override
  String errorBlankLine(int line) =>
      'Line $line is blank (Skipping blank lines is off): blank lines are not valid JSONL';
  @override
  String get errorJsonArrayInput =>
      'The whole input is a JSON array — use "JSON → JSONL" instead';

  @override
  String converted(int count, String direction) =>
      'Converted $count records ($direction)';
  @override
  String convertedSingle(String direction) =>
      'Converted 1 record ($direction; the top level is a single value)';
  @override
  String autoDirection(String kind, String direction) =>
      'Input detected as $kind — converted with "$direction" instead';
  @override
  String get kindJsonArray => 'a JSON array';
  @override
  String get kindJsonObject => 'a JSON object';
  @override
  String get kindJsonl => 'JSONL';
}

class _Ja extends JsonlConvertStrings {
  const _Ja();

  @override
  String get banner =>
      '上のボックスが JSON、下のボックスが JSONL です。どちらにも直接入力・貼り付けでき、変換結果は対象形式のボックスに書き込まれ、元の内容は保持されます。';
  @override
  String get loadSample => 'サンプルを読み込む';
  @override
  String get indent => 'インデント';
  @override
  String indentLabel(JsonlIndent indent) => switch (indent) {
    JsonlIndent.two => '2 スペース',
    JsonlIndent.four => '4 スペース',
    JsonlIndent.tab => 'タブ',
  };
  @override
  String get skipBlank => '空行を無視 (JSONL 入力)';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'クリップボードにコピーしました';
  @override
  String get copyResult => '結果をコピー';
  @override
  String get clear => 'クリア';
  @override
  String get jsonHint => 'JSON（配列 / オブジェクト / 単一値）を入力または貼り付け';
  @override
  String get jsonlHint => 'JSONL（1 行 1 JSON）を入力または貼り付け';
  @override
  String get footnote =>
      '1 行に 1 つのコンパクトな JSON。ストリーミング処理や大規模データ基盤への取り込みに適しています。';
  @override
  String get jsonLabel => 'JSON';
  @override
  String get jsonlLabel => 'JSONL';
  @override
  String get toJsonlLabel => 'JSON → JSONL';
  @override
  String get toJsonLabel => 'JSONL → JSON';

  @override
  String detectJsonArray(int count) => '検出: JSON 配列（$count 件）';
  @override
  String get detectJsonObject => '検出: JSON オブジェクト（単一レコード）';
  @override
  String detectJsonl(int count) => '検出: JSONL（$count 行）';
  @override
  String get detectInvalid => '認識できません: 完全な JSON でも、行ごとに有効な JSONL でもありません';

  @override
  String get errorEmptyInput => '先に入力ボックスへ内容を入力または貼り付けてください';
  @override
  String errorEmpty() => '内容が空です。先に JSON 配列または JSONL テキストを入力してください';
  @override
  String errorEmptyArray() => 'JSON 配列が空です。変換するレコードがありません';
  @override
  String errorJsonParse(String detail) => 'JSON の解析に失敗しました: $detail';
  @override
  String errorLineParse(int line, String detail) =>
      '$line 行目は有効な JSON ではありません: $detail';
  @override
  String errorBlankLine(int line) =>
      '$line 行目は空行です（「空行を無視」がオフ）：空行は有効な JSONL ではありません';
  @override
  String get errorJsonArrayInput => '入力全体が JSON 配列です。「JSON → JSONL」を使用してください';

  @override
  String converted(int count, String direction) =>
      '$count 件のレコードを変換しました ($direction)';
  @override
  String convertedSingle(String direction) =>
      '1 件のレコードを変換しました ($direction、最上位は単一値)';
  @override
  String autoDirection(String kind, String direction) =>
      '入力を $kind と検出したため、自動的に「$direction」で変換しました';
  @override
  String get kindJsonArray => 'JSON 配列';
  @override
  String get kindJsonObject => 'JSON オブジェクト';
  @override
  String get kindJsonl => 'JSONL';
}

class _Es extends JsonlConvertStrings {
  const _Es();

  @override
  String get banner =>
      'El cuadro superior es JSON y el inferior es JSONL. Ambos admiten escritura o pegado; el resultado se escribe en el cuadro de su formato y la fuente se conserva.';
  @override
  String get loadSample => 'Cargar ejemplo';
  @override
  String get indent => 'Sangría';
  @override
  String indentLabel(JsonlIndent indent) => switch (indent) {
    JsonlIndent.two => '2 espacios',
    JsonlIndent.four => '4 espacios',
    JsonlIndent.tab => 'Tabulador',
  };
  @override
  String get skipBlank => 'Omitir líneas en blanco (entrada JSONL)';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado al portapapeles';
  @override
  String get copyResult => 'Copiar resultado';
  @override
  String get clear => 'Limpiar';
  @override
  String get jsonHint => 'Pega JSON (arreglo / objeto / valor único)';
  @override
  String get jsonlHint => 'Pega JSONL (un JSON por línea)';
  @override
  String get footnote =>
      'Un JSON compacto por línea: ideal para streaming y plataformas de big data.';
  @override
  String get jsonLabel => 'JSON';
  @override
  String get jsonlLabel => 'JSONL';
  @override
  String get toJsonlLabel => 'JSON → JSONL';
  @override
  String get toJsonLabel => 'JSONL → JSON';

  @override
  String detectJsonArray(int count) =>
      'Detectado: arreglo JSON ($count elementos)';
  @override
  String get detectJsonObject => 'Detectado: objeto JSON (un solo registro)';
  @override
  String detectJsonl(int count) => 'Detectado: JSONL ($count líneas)';
  @override
  String get detectInvalid =>
      'No reconocido: ni JSON completo ni JSONL válido línea por línea';

  @override
  String get errorEmptyInput => 'Primero pega o escribe algo en un cuadro';
  @override
  String errorEmpty() =>
      'El contenido está vacío: pega primero un arreglo JSON o texto JSONL';
  @override
  String errorEmptyArray() =>
      'El arreglo JSON está vacío: no hay nada que convertir';
  @override
  String errorJsonParse(String detail) => 'Error al analizar JSON: $detail';
  @override
  String errorLineParse(int line, String detail) =>
      'La línea $line no es JSON válido: $detail';
  @override
  String errorBlankLine(int line) =>
      'La línea $line está en blanco (Omitir líneas en blanco está desactivado): las líneas en blanco no son JSONL válido';
  @override
  String get errorJsonArrayInput =>
      'Todo el contenido es un arreglo JSON: usa "JSON → JSONL" en su lugar';

  @override
  String converted(int count, String direction) =>
      'Se convirtieron $count registros ($direction)';
  @override
  String convertedSingle(String direction) =>
      'Se convirtió 1 registro ($direction; el nivel superior es un valor único)';
  @override
  String autoDirection(String kind, String direction) =>
      'Entrada detectada como $kind: se convirtió con "$direction"';
  @override
  String get kindJsonArray => 'un arreglo JSON';
  @override
  String get kindJsonObject => 'un objeto JSON';
  @override
  String get kindJsonl => 'JSONL';
}
