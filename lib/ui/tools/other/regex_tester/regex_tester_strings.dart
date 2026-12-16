import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class RegexTesterStrings {
  const RegexTesterStrings(this.language);

  final AppLanguage language;

  static RegexTesterStrings of(AppLanguage language) =>
      RegexTesterStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '输入正则表达式与多行文本，逐行显示匹配结果（绿色匹配、红色不匹配）；勾选 g 时统计全文匹配次数。',
    '輸入正規表示式與多行文字，逐行顯示比對結果（綠色符合、紅色不符合）；勾選 g 時統計全文比對次數。',
    'Enter a pattern and multi-line text to test each line (green matches, red does not). Enabling g counts all matches in the text.',
    '正規表現と複数行テキストを入力し、行ごとに一致を判定（緑＝一致、赤＝不一致）。g を有効にすると全体の一致数を数えます。',
    'Introduce una expresión y texto multilínea para probar cada línea (verde coincide, rojo no). Con g se cuentan todas las coincidencias.',
  );
  String get presets =>
      _t('常用正则', '常用正規表現', 'Common presets', 'よく使う正規表現', 'Presets comunes');
  String get presetPlaceholder =>
      _t('选择预设', '選擇預設', 'Choose a preset', 'プリセットを選択', 'Elegir preset');
  String get patternLabel =>
      _t('正则表达式', '正規表示式', 'Pattern', '正規表現', 'Expresión regular');
  String get patternHint => r'^1[3-9]\d{9}$';
  String get flagsLabel => _t('标志位', '旗標', 'Flags', 'フラグ', 'Flags');
  String get flagI => _t(
    'i 忽略大小写',
    'i 忽略大小寫',
    'i ignore case',
    'i 大文字小文字無視',
    'i ignorar mayúsculas',
  );
  String get flagG => _t('g 全局', 'g 全域', 'g global', 'g グローバル', 'g global');
  String get flagM =>
      _t('m 多行', 'm 多行', 'm multiline', 'm 複数行', 'm multilínea');
  String get flagS => _t(
    's 点匹配换行',
    's 點符合換行',
    's dot matches newline',
    's ドットが改行に一致',
    's punto coincide con salto',
  );
  String get copyRule =>
      _t('复制规则', '複製規則', 'Copy pattern', 'パターンをコピー', 'Copiar patrón');
  String get ruleRequired => _t(
    '请先输入正则表达式',
    '請先輸入正規表示式',
    'Enter a pattern first',
    '先に正規表現を入力してください',
    'Introduce primero una expresión',
  );
  String get copied => _t(
    '复制到粘贴板成功',
    '已複製到剪貼簿',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get noMatched => _t(
    '没有匹配的行',
    '沒有符合的行',
    'No matching lines',
    '一致する行がありません',
    'No hay líneas coincidentes',
  );
  String get invalidPrefix => _t(
    '正则表达式无效:',
    '正規表示式無效:',
    'Invalid pattern:',
    '正規表現が無効:',
    'Expresión no válida:',
  );
  String get contentLabel =>
      _t('待测试文本', '待測試文字', 'Text to test', 'テスト対象テキスト', 'Texto de prueba');
  String get contentHint => _t(
    '在此输入多行内容，逐行与正则匹配',
    '在此輸入多行內容，逐行與正規表示式比對',
    'Enter multi-line text to match line by line',
    '複数行のテキストを入力すると行ごとに判定します',
    'Introduce texto multilínea para probar línea por línea',
  );
  String get fillSample =>
      _t('填入示例', '填入範例', 'Fill sample', 'サンプルを入力', 'Rellenar ejemplo');
  String get clearContent =>
      _t('清空内容', '清空內容', 'Clear text', 'テキストを消去', 'Borrar texto');
  String get clearRegex =>
      _t('清空正则', '清空正規', 'Clear regex', '正規表現を消去', 'Borrar expresión');
  String get copyMatched => _t(
    '复制匹配行',
    '複製符合行',
    'Copy matching lines',
    '一致行をコピー',
    'Copiar líneas coincidentes',
  );
  String matchedSummary(int a, int b) => _t(
    '匹配 $a / $b 行',
    '符合 $a / $b 行',
    '$a / $b lines matched',
    '$a / $b 行が一致',
    '$a / $b líneas coinciden',
  );
  String matchCount(int n) => _t(
    '，共 $n 处',
    '，共 $n 處',
    ', $n matches total',
    '、合計 $n 箇所',
    ', $n coincidencias en total',
  );
  String matchBadge(int a, int b, int? times) => times == null
      ? matchedSummary(a, b)
      : '${matchedSummary(a, b)}${matchCount(times)}';
  String get linesTitle => _t('匹配结果', '比對結果', 'Results', '一致結果', 'Resultados');
  String get emptyLines => _t(
    '输入文本后此处逐行显示匹配结果',
    '輸入文字後此處逐行顯示比對結果',
    'Matching results appear here line by line',
    'テキストを入力すると行ごとの結果が表示されます',
    'Los resultados aparecen aquí línea por línea',
  );

  String flagLabel(String flag) => switch (flag) {
    'i' => flagI,
    'g' => flagG,
    'm' => flagM,
    _ => flagS,
  };

  String presetName(String key) => switch (key) {
    'email' => _t('邮箱', '電子郵件', 'Email', 'メール', 'Correo'),
    'url' => _t('URL', 'URL', 'URL', 'URL', 'URL'),
    'ipv4' => _t('IPv4', 'IPv4', 'IPv4', 'IPv4', 'IPv4'),
    'phone' => _t('手机号', '手機號碼', 'Mobile phone', '携帯番号', 'Móvil'),
    'idcard' => _t(
      '身份证号',
      '身分證號',
      'ID number',
      'ID 番号',
      'Documento de identidad',
    ),
    'date' => _t(
      '日期 yyyy-mm-dd',
      '日期 yyyy-mm-dd',
      'Date yyyy-mm-dd',
      '日付 yyyy-mm-dd',
      'Fecha aaaa-mm-dd',
    ),
    'time' => _t(
      '时间 HH:mm',
      '時間 HH:mm',
      'Time HH:mm',
      '時刻 HH:mm',
      'Hora HH:mm',
    ),
    'chinese' => _t('纯中文', '純中文', 'Chinese only', '中国語のみ', 'Solo chino'),
    'latin' => _t('英文字母', '英文字母', 'Latin letters', '英字のみ', 'Letras latinas'),
    'digits' => _t('纯数字', '純數字', 'Digits only', '数字のみ', 'Solo dígitos'),
    'amount' => _t(
      '金额 (≤2 位小数)',
      '金額 (≤2 位小數)',
      'Amount (≤2 decimals)',
      '金額 (小数 2 桁まで)',
      'Importe (≤2 decimales)',
    ),
    'blank' => _t('空白行', '空白行', 'Blank line', '空行', 'Línea en blanco'),
    'cnchar' => _t(
      '中文字符',
      '中文字元',
      'Chinese character',
      '中国語の文字',
      'Carácter chino',
    ),
    'doublebyte' => _t(
      '双字节字符',
      '雙位元組字元',
      'Double-byte character',
      'ダブルバイト文字',
      'Carácter de doble byte',
    ),
    'website' => _t('网址', '網址', 'Website', 'ウェブ URL', 'Sitio web'),
    'postcode' => _t('邮编', '郵遞區號', 'Postal code', '郵便番号', 'Código postal'),
    _ => _t('QQ 号码', 'QQ 號碼', 'QQ number', 'QQ 番号', 'Número QQ'),
  };
}

RegexTesterStrings get regexS => RegexTesterStrings.of(appLanguage);
