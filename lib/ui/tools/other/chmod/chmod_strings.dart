import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class ChmodStrings {
  const ChmodStrings(this.language);

  final AppLanguage language;

  static ChmodStrings of(AppLanguage language) => ChmodStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '输入数字权限（755 / 4755）、ls 权限串（-rwxr-xr-x）或 chmod 命令即可解读；也可在下方勾选权限实时生成命令。',
    '輸入數字權限（755 / 4755）、ls 權限字串（-rwxr-xr-x）或 chmod 命令即可解讀；也可在下方勾選權限即時產生命令。',
    'Read 755 / 4755 / -rwxr-xr-x / chmod commands, or tick permissions below to build commands live.',
    '755 / 4755 / -rwxr-xr-x / chmod コマンドを読み取れます。下のチェックでコマンドも生成できます。',
    'Interpreta 755 / 4755 / -rwxr-xr-x / comandos chmod, o marca permisos abajo para generar comandos.',
  );
  String get parseHint => _t(
    '输入 755 / 4755 / -rwxr-xr-x / chmod 命令',
    '輸入 755 / 4755 / -rwxr-xr-x / chmod 命令',
    'Enter 755 / 4755 / -rwxr-xr-x / chmod command',
    '755 / 4755 / -rwxr-xr-x / chmod コマンドを入力',
    'Introduce 755 / 4755 / -rwxr-xr-x / comando chmod',
  );
  String get parseLabel =>
      _t('解读权限', '解讀權限', 'Parse mode', '権限を読み取る', 'Interpretar modo');
  String get parseButton => _t('解读', '解讀', 'Parse', '読み取る', 'Interpretar');
  String get parseSynced => _t(
    '解读结果会同步到下方勾选区',
    '解讀結果會同步到下方勾選區',
    'The parsed result is applied to the checkboxes below',
    '読み取り結果は下のチェック項目に反映されます',
    'El resultado se aplica a las casillas de abajo',
  );
  String parseOk(String digits, String ls) => _t(
    '已解读：$digits / $ls',
    '已解讀：$digits / $ls',
    'Parsed: $digits / $ls',
    '読み取り完了: $digits / $ls',
    'Interpretado: $digits / $ls',
  );
  String parseFailed(String message) => _t(
    '解读失败：$message',
    '解讀失敗：$message',
    'Parse failed: $message',
    '読み取り失敗: $message',
    'Error al interpretar: $message',
  );
  String get emptyError =>
      _t('输入为空', '輸入為空', 'Input is empty', '入力が空です', 'La entrada está vacía');
  String invalidError(String token) => _t(
    '无法识别的权限格式: "$token"（支持 755 / 4755 / -rwxr-xr-x 等）',
    '無法識別的權限格式: "$token"（支援 755 / 4755 / -rwxr-xr-x 等）',
    'Unrecognized permission format: "$token" (try 755 / 4755 / -rwxr-xr-x)',
    '認識できない権限形式: "$token"（755 / 4755 / -rwxr-xr-x など）',
    'Formato de permiso no reconocido: "$token" (prueba 755 / 4755 / -rwxr-xr-x)',
  );
  String get configTitle => _t(
    '配置权限（勾选后实时生成命令）',
    '設定權限（勾選後即時產生命令）',
    'Permissions (commands update live)',
    '権限の設定（チェックでコマンドを生成）',
    'Permisos (los comandos se actualizan al marcar)',
  );
  String get read => _t('读', '讀', 'Read', '読取', 'Lectura');
  String get write => _t('写', '寫', 'Write', '書込', 'Escritura');
  String get exec => _t('执行', '執行', 'Execute', '実行', 'Ejecución');
  String get targetUser =>
      _t('属主 (u)', '屬主 (u)', 'Owner (u)', '所有者 (u)', 'Propietario (u)');
  String get targetGroup =>
      _t('属组 (g)', '屬組 (g)', 'Group (g)', 'グループ (g)', 'Grupo (g)');
  String get targetOther =>
      _t('其它 (o)', '其它 (o)', 'Others (o)', 'その他 (o)', 'Otros (o)');
  String get special =>
      _t('特殊位', '特殊位', 'Special bits', '特殊ビット', 'Bits especiales');
  String get noPerm => _t('无权限', '無權限', 'none', '権限なし', 'ninguno');
  String get meaningTitle =>
      _t('权限说明', '權限說明', 'Breakdown', '権限の説明', 'Desglose');
  String get colTarget => _t('对象', '對象', 'Scope', '対象', 'Ámbito');
  String get colNumeric => _t('数值', '數值', 'Value', '値', 'Valor');
  String get colSymbol => _t('符号', '符號', 'Symbol', '記号', 'Símbolo');
  String get colMeaning => _t('权限含义', '權限含義', 'Meaning', '意味', 'Significado');
  String get colSpecial => _t('特殊位', '特殊位', 'Special', '特殊ビット', 'Especial');
  String get filename =>
      _t('文件名', '檔案名稱', 'Filename', 'ファイル名', 'Nombre de archivo');
  String get copyCommand =>
      _t('复制命令', '複製命令', 'Copy command', 'コマンドをコピー', 'Copiar comando');
  String get commandLabel =>
      _t('数字写法命令', '數字寫法命令', 'Numeric command', '数値コマンド', 'Comando numérico');
  String get symbolicCommandLabel => _t(
    '符号写法命令',
    '符號寫法命令',
    'Symbolic command',
    'シンボルコマンド',
    'Comando simbólico',
  );
  String get lsLabel => _t('ls 显示', 'ls 顯示', 'ls display', 'ls 表示', 'Vista ls');
  String get numericLabel => _t('数字', '數字', 'Numeric', '数値', 'Numérico');
  String get copied => _t(
    '复制到剪贴板成功',
    '複製到剪貼簿成功',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get tableTitle =>
      _t('数字对应含义', '數字對應含義', 'Bit values', '数値と意味', 'Valores y significado');
  String get specialNote => _t(
    '首位特殊位：4 = setuid（执行时以属主身份运行，如 passwd）、2 = setgid（目录内新建文件继承属组）、1 = sticky（仅属主可删除，如 /tmp）。ls 中 setuid/setgid 将 x 显示为 s/S，sticky 将末位执行显示为 t/T。',
    '首位特殊位：4 = setuid（執行時以屬主身分執行，如 passwd）、2 = setgid（目錄內新建檔案繼承屬組）、1 = sticky（僅屬主可刪除，如 /tmp）。ls 中 setuid/setgid 將 x 顯示為 s/S，sticky 將末位執行顯示為 t/T。',
    'Leading special digit: 4 = setuid (runs as owner, e.g. passwd), 2 = setgid (inherit group in directories), 1 = sticky (only owner can delete, e.g. /tmp). In ls, x becomes s/S for setuid/setgid and t/T for sticky.',
    '先頭の特殊ビット: 4 = setuid（所有者権限で実行、例 passwd）、2 = setgid（ディレクトリ内でグループ継承）、1 = sticky（所有者のみ削除可、例 /tmp）。ls では s/S、t/T で表示されます。',
    'Dígito especial inicial: 4 = setuid (ejecuta como propietario, p. ej. passwd), 2 = setgid (hereda grupo en directorios), 1 = sticky (solo el propietario borra, p. ej. /tmp). En ls, x pasa a s/S y t/T.',
  );
}

ChmodStrings get chmodS => ChmodStrings.of(appLanguage);
