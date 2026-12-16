import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'number_convert_core.dart';

class NumberConvertStrings {
  const NumberConvertStrings(this.language);

  final AppLanguage language;

  static NumberConvertStrings of(AppLanguage language) =>
      NumberConvertStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '选择输入进制后输入整数，实时得到四种进制结果；可切换大写显示与按位分组，点击结果即可复制。',
    '選擇輸入進制後輸入整數，即時得到四種進制結果；可切換大寫顯示與按位分組，點擊結果即可複製。',
    'Pick the input base and type an integer to get all four bases live. Toggle uppercase or digit grouping; click a result to copy.',
    '入力の基数を選んで整数を入力すると、4 進数の結果をリアルタイム表示。大文字表示や桁区切りを切り替えられ、結果クリックでコピーできます。',
    'Elige la base de entrada y escribe un entero para ver las cuatro bases al instante. Activa mayúsculas o agrupación de dígitos; haz clic en un resultado para copiarlo.',
  );
  String get inputTitle =>
      _t('输入与选项', '輸入與選項', 'Input & options', '入力とオプション', 'Entrada y opciones');
  String get inputLabel =>
      _t('输入值', '輸入值', 'Input value', '入力値', 'Valor de entrada');
  String get clear => _t('清除', '清除', 'Clear', 'クリア', 'Limpiar');
  String get formatError => _t(
    '输入的数据格式错误，请检查是否符合所选进制',
    '輸入的資料格式錯誤，請檢查是否符合所選進制',
    'Invalid input format — check that it matches the selected base',
    '入力形式が正しくありません。選択した基数に合うか確認してください',
    'Formato no válido; comprueba que coincida con la base seleccionada',
  );
  String get upperLabel => _t(
    '大写字符显示',
    '大寫字元顯示',
    'Uppercase output',
    '大文字で表示',
    'Mostrar en mayúsculas',
  );
  String get groupedLabel =>
      _t('结果插入空格', '結果插入空格', 'Group digits', '結果にスペースを挿入', 'Agrupar dígitos');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get resultsTitle =>
      _t('转换结果', '轉換結果', 'Results', '変換結果', 'Resultados');

  String unitLabel(NumberInputType type) => switch (type) {
    NumberInputType.bin => _t('二进制', '二進位', 'Binary', '2進数', 'Binario'),
    NumberInputType.oct => _t('八进制', '八進位', 'Octal', '8進数', 'Octal'),
    NumberInputType.dec => _t('十进制', '十進位', 'Decimal', '10進数', 'Decimal'),
    NumberInputType.hex => _t(
      '十六进制',
      '十六進位',
      'Hexadecimal',
      '16進数',
      'Hexadecimal',
    ),
  };

  String placeholder(NumberInputType type) => switch (type) {
    NumberInputType.bin => _t(
      '输入只包含 0-1 的字符串',
      '請輸入只包含 0-1 的字串',
      'Enter a string containing only 0-1',
      '0 と 1 のみの文字列を入力',
      'Introduce una cadena que solo contenga 0-1',
    ),
    NumberInputType.oct => _t(
      '输入只包含 0-7 的字符串',
      '請輸入只包含 0-7 的字串',
      'Enter a string containing only 0-7',
      '0〜7 のみの文字列を入力',
      'Introduce una cadena que solo contenga 0-7',
    ),
    NumberInputType.dec => _t(
      '输入只包含 0-9 的字符串',
      '請輸入只包含 0-9 的字串',
      'Enter a string containing only 0-9',
      '0〜9 のみの文字列を入力',
      'Introduce una cadena que solo contenga 0-9',
    ),
    NumberInputType.hex => _t(
      '输入只包含 0-9 A-F 的字符串',
      '請輸入只包含 0-9 A-F 的字串',
      'Enter a string containing only 0-9 A-F',
      '0〜9 と A〜F のみの文字列を入力',
      'Introduce una cadena que solo contenga 0-9 A-F',
    ),
  };
}

NumberConvertStrings get numS => NumberConvertStrings.of(appLanguage);
