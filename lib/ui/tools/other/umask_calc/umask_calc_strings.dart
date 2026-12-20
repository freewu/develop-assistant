import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';
import 'umask_core.dart';

class UmaskCalcStrings {
  const UmaskCalcStrings(this.language);

  final AppLanguage language;

  static UmaskCalcStrings of(AppLanguage language) =>
      UmaskCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '输入 umask 查看新建文件 / 目录的默认权限，也可直接勾选权限位实时换算八进制、rwx 与 chmod 命令。',
    '輸入 umask 檢視新建檔案 / 目錄的預設權限，也可直接勾選權限位即時換算八進位、rwx 與 chmod 指令。',
    'Enter a umask to see default permissions for new files/dirs, or tick permission bits to build octal, rwx and chmod commands.',
    'umask を入力して新規ファイル / ディレクトリの既定権限を確認。権限ビットを選んで 8 進数・rwx・chmod も生成できます。',
    'Introduce un umask para ver los permisos por defecto, o marca los bits para generar octal, rwx y comandos chmod.',
  );
  String get umaskLabel =>
      _t('umask（八进制）', 'umask（八進位）', 'umask (octal)', 'umask（8 進数）', 'umask (octal)');
  String get umaskHint => _t(
    '输入 umask (如 022)',
    '輸入 umask（如 022）',
    'Enter umask (e.g. 022)',
    'umask を入力（例 022）',
    'Introduce umask (p. ej. 022)',
  );
  String get umaskInvalid => _t(
    'umask 格式不正确 (示例: 022 / 027 / 077)',
    'umask 格式不正確（範例: 022 / 027 / 077）',
    'Invalid umask (examples: 022 / 027 / 077)',
    'umask の形式が正しくありません（例 022 / 027 / 077）',
    'umask no válido (ejemplos: 022 / 027 / 077)',
  );
  String get presets =>
      _t('快速示例', '快速範例', 'Quick examples', 'クイック例', 'Ejemplos rápidos');
  String get defaultTitle => _t(
    '新建文件 / 目录默认权限',
    '新建檔案 / 目錄預設權限',
    'Default permissions',
    '新規ファイル / ディレクトリの既定権限',
    'Permisos por defecto',
  );
  String defaultDesc(String file, String fsym, String dir, String dsym) => _t(
    '新建文件为 $file（$fsym），新建目录为 $dir（$dsym）。umask 只影响新建对象，不会修改已有文件的权限。',
    '新建檔案為 $file（$fsym），新建目錄為 $dir（$dsym）。umask 只影響新建物件，不會修改既有檔案的權限。',
    'New files get $file ($fsym) and new directories get $dir ($dsym). umask only affects newly created objects.',
    '新規ファイルは $file（$fsym）、新規ディレクトリは $dir（$dsym）。umask は新規作成のみに影響します。',
    'Los archivos nuevos reciben $file ($fsym) y los directorios $dir ($dsym). umask solo afecta a objetos nuevos.',
  );
  String get bitsTitle =>
      _t('权限位计算', '權限位計算', 'Permission bits', '権限ビット計算', 'Bits de permiso');
  String get owner => _t('所有者', '擁有者', 'Owner (u)', '所有者 (u)', 'Propietario (u)');
  String get group => _t('所属组', '所屬群組', 'Group (g)', 'グループ (g)', 'Grupo (g)');
  String get others => _t('其他用户', '其他使用者', 'Others (o)', 'その他 (o)', 'Otros (o)');
  String get read => _t('读', '讀', 'Read', '読取', 'Lectura');
  String get write => _t('写', '寫', 'Write', '書込', 'Escritura');
  String get exec => _t('执行', '執行', 'Execute', '実行', 'Ejecución');
  String get special =>
      _t('特殊权限位', '特殊權限位', 'Special bits', '特殊権限ビット', 'Bits especiales');
  String get octalMode =>
      _t('八进制权限', '八進位權限', 'Octal mode', '8 進数権限', 'Modo octal');
  String get symbolicMode =>
      _t('符号权限', '符號權限', 'Symbolic mode', 'シンボル権限', 'Modo simbólico');
  String get file => _t('文件', '檔案', 'File', 'ファイル', 'Archivo');
  String get directory => _t('目录', '目錄', 'Directory', 'ディレクトリ', 'Directorio');
  String get commandTitle =>
      _t('常用 chmod', '常用 chmod', 'chmod command', 'chmod コマンド', 'Comando chmod');
  String get copyCommand => _t(
    '复制 chmod 命令',
    '複製 chmod 指令',
    'Copy chmod command',
    'chmod コマンドをコピー',
    'Copiar comando chmod',
  );
  String get copied => _t(
    '已复制',
    '已複製',
    'Copied',
    'コピーしました',
    'Copiado',
  );
  String get tableTitle => _t(
    '常见权限对照',
    '常見權限對照',
    'Common permission reference',
    'よく使う権限の一覧',
    'Referencia de permisos comunes',
  );
  String get mode => _t('权限', '權限', 'Mode', '権限', 'Modo');
  String get symbolic => _t('符号', '符號', 'Symbolic', '記号', 'Símbolo');
  String get usage => _t('典型用途', '典型用途', 'Typical use', '用途', 'Uso típico');
  String get note => _t('说明', '說明', 'Notes', '説明', 'Notas');
  String get preset022Desc => _t(
    '目录 755 / 文件 644，同组与其他用户只读',
    '目錄 755 / 檔案 644，同群組與其他使用者唯讀',
    'Dirs 755 / files 644, readable by group and others',
    'ディレクトリ 755 / ファイル 644、グループとその他は読取のみ',
    'Directorios 755 / archivos 644, legibles por grupo y otros',
  );
  String get preset027Desc => _t(
    '目录 750 / 文件 640，其他用户完全不可见',
    '目錄 750 / 檔案 640，其他使用者完全不可見',
    'Dirs 750 / files 640, no access for others',
    'ディレクトリ 750 / ファイル 640、その他はアクセス不可',
    'Directorios 750 / archivos 640, sin acceso para otros',
  );
  String get preset077Desc => _t(
    '目录 700 / 文件 600，仅所有者可访问',
    '目錄 700 / 檔案 600，僅擁有者可存取',
    'Dirs 700 / files 600, owner only',
    'ディレクトリ 700 / ファイル 600、所有者のみ',
    'Directorios 700 / archivos 600, solo propietario',
  );
  String get preset002Desc => _t(
    '目录 775 / 文件 664，同组成员可写',
    '目錄 775 / 檔案 664，同群組成員可寫',
    'Dirs 775 / files 664, group members can write',
    'ディレクトリ 775 / ファイル 664、グループ書き込み可',
    'Directorios 775 / archivos 664, el grupo puede escribir',
  );

  String rowUsage(UmaskPermRow row) => switch (row.octal) {
    '600' => _t('私钥、密码文件', '私鑰、密碼檔案', 'Private keys, password files', '秘密鍵・パスワードファイル', 'Claves privadas, archivos de contraseña'),
    '640' => _t('应用配置文件', '應用設定檔', 'Application configs', 'アプリ設定ファイル', 'Archivos de configuración'),
    '644' => _t('普通文件、网页资源', '一般檔案、網頁資源', 'Regular files, web assets', '通常ファイル・Web リソース', 'Archivos normales, recursos web'),
    '660' => _t('组内共享文件', '群組內共享檔案', 'Group-shared files', 'グループ共有ファイル', 'Archivos compartidos por grupo'),
    '664' => _t('协作目录内的文件', '協作目錄內的檔案', 'Files in shared dirs', '共有ディレクトリ内のファイル', 'Archivos en directorios compartidos'),
    '666' => _t('共享可写文件', '共享可寫檔案', 'Shared writable files', '共有書込ファイル', 'Archivos compartidos escribibles'),
    '700' => _t('私有目录、~/.ssh', '私有目錄、~/.ssh', 'Private dirs, ~/.ssh', '私有ディレクトリ・~/.ssh', 'Directorios privados, ~/.ssh'),
    '750' => _t('网站根目录、应用目录', '網站根目錄、應用目錄', 'Web roots, app dirs', 'Web ルート・アプリディレクトリ', 'Raíces web, directorios de apps'),
    '755' => _t('公共目录、可执行文件', '公共目錄、可執行檔', 'Public dirs, executables', '公開ディレクトリ・実行ファイル', 'Directorios públicos, ejecutables'),
    '775' => _t('协作目录', '協作目錄', 'Shared directories', '共有ディレクトリ', 'Directorios compartidos'),
    '777' => _t('临时目录、完全开放', '暫存目錄、完全開放', 'Temp dirs, fully open', '一時ディレクトリ・全開放', 'Directorios temporales, abiertos'),
    _ => _t('共享临时目录 (如 /tmp)', '共享暫存目錄（如 /tmp）', 'Shared temp dirs (e.g. /tmp)', '共有一時ディレクトリ（例 /tmp）', 'Directorios temporales (p. ej. /tmp)'),
  };

  String rowNote(UmaskPermRow row) => switch (row.octal) {
    '600' => _t('仅所有者可读写', '僅擁有者可讀寫', 'Owner read/write only', '所有者のみ読書き可', 'Solo el propietario lee/escribe'),
    '640' => _t('组内可读，其他用户无权限', '群組內可讀，其他使用者無權限', 'Group readable, no access for others', 'グループ読取可、その他は不可', 'Grupo puede leer, otros sin acceso'),
    '644' => _t('所有用户可读，仅所有者可写', '所有使用者可讀，僅擁有者可寫', 'World readable, owner writable', '全員読取可、所有者のみ書込可', 'Todos leen, solo propietario escribe'),
    '660' => _t('所有者与同组可读写，其他用户无权限', '擁有者與同群組可讀寫，其他使用者無權限', 'Owner and group read/write', '所有者とグループが読書き可', 'Propietario y grupo leen/escriben'),
    '664' => _t('同组可写，其他用户只读', '同群組可寫，其他使用者唯讀', 'Group writable, others read-only', 'グループ書込可、その他は読取のみ', 'Grupo escribe, otros solo leen'),
    '666' => _t('所有用户可读写 (慎用)', '所有使用者可讀寫（慎用）', 'World read/write (use with care)', '全員読書き可（要注意）', 'Todos leen/escriben (con cuidado)'),
    '700' => _t('仅所有者可访问', '僅擁有者可存取', 'Owner access only', '所有者のみアクセス可', 'Solo acceso del propietario'),
    '750' => _t('组内可进入，其他用户无权限', '群組內可進入，其他使用者無權限', 'Group can traverse, others none', 'グループは移動可、その他は不可', 'Grupo puede entrar, otros no'),
    '755' => _t('所有用户可读可执行，仅所有者可写', '所有使用者可讀可執行，僅擁有者可寫', 'World read/execute, owner writable', '全員読取実行可、所有者のみ書込可', 'Todos leen/ejecutan, propietario escribe'),
    '775' => _t('同组可读写执行，其他用户只读执行', '同群組可讀寫執行，其他使用者唯讀執行', 'Group rwx, others r-x', 'グループが rwx、その他は r-x', 'Grupo rwx, otros r-x'),
    '777' => _t('所有用户完全权限 (生产环境禁用)', '所有使用者完全權限（生產環境禁用）', 'Full access for everyone', '全員に完全権限（本番では禁止）', 'Acceso total para todos'),
    _ => _t('含 sticky 位，仅所有者可删除自己的文件', '含 sticky 位，僅擁有者可刪除自己的檔案', 'Sticky bit: owners delete their files', 'sticky ビット付き、所有者のみ削除可', 'Bit sticky: cada uno borra sus archivos'),
  };
}

UmaskCalcStrings get umaskS => UmaskCalcStrings.of(appLanguage);
