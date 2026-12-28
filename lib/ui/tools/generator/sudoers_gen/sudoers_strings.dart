import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../ops_l10n.dart';
import 'sudoers_core.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  'sudoers 配置生成器': <String>[
    'sudoers 設定產生器',
    'sudoers config generator',
    'sudoers 設定生成',
    'Generador de configuración sudoers',
  ],
  '按用户/组、主机与命令白名单生成 /etc/sudoers.d 片段，附风险检查与安全部署步骤': <String>[
    '按使用者/群組、主機與指令白名單產生 /etc/sudoers.d 片段，附風險檢查與安全部署步驟',
    'Generate /etc/sudoers.d snippets from user/group, hosts and command allowlists, with risk checks and safe deploy steps',
    'ユーザー/グループ・ホスト・コマンド許可リストから /etc/sudoers.d スニペットを生成。リスク検査と安全な適用手順付き',
    'Genera fragmentos de /etc/sudoers.d desde usuario/grupo, hosts y lista blanca de comandos, con riesgos y despliegue seguro',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シーンプリセット', 'Preajustes'],
  'Nginx 运维（需密码）': <String>[
    'Nginx 維運（需密碼）',
    'Nginx ops (password required)',
    'Nginx 運用（パスワード必要）',
    'Operación Nginx (con contraseña)',
  ],
  'deploy 用户对 web01/web02 的 nginx 状态查询与启停重载': <String>[
    'deploy 使用者對 web01/web02 的 nginx 狀態查詢與啟停重載',
    'deploy user queries, restarts and reloads nginx on web01/web02',
    'deploy ユーザーが web01/web02 で nginx の状態確認と起動・停止・再読み込みを実行',
    'El usuario deploy consulta, reinicia y recarga nginx en web01/web02',
  ],
  '应用重启（免密）': <String>[
    '應用重啟（免密）',
    'App restart (passwordless)',
    'アプリ再起動（パスワードなし）',
    'Reinicio de app (sin contraseña)',
  ],
  'deploy 用户免密重启与查看应用服务': <String>[
    'deploy 使用者免密重啟與查看應用服務',
    'deploy user restarts and checks the app service without a password',
    'deploy ユーザーがパスワードなしでアプリサービスを再起動・確認',
    'El usuario deploy reinicia y consulta el servicio de la app sin contraseña',
  ],
  '日志查看（用户组）': <String>[
    '日誌查看（使用者群組）',
    'Log viewing (group)',
    'ログ閲覧（グループ）',
    'Ver registros (grupo)',
  ],
  'ops 用户组只读查看 journal 与 Nginx 日志': <String>[
    'ops 使用者群組唯讀查看 journal 與 Nginx 日誌',
    'ops group reads journal and Nginx logs (read-only)',
    'ops グループが journal と Nginx ログを読み取り専用で閲覧',
    'El grupo ops lee journal y registros de Nginx (solo lectura)',
  ],
  '巡检脚本（免密）': <String>[
    '巡檢指令碼（免密）',
    'Check scripts (passwordless)',
    '点検スクリプト（パスワードなし）',
    'Scripts de chequeo (sin contraseña)',
  ],
  'monitor 用户免密执行 /usr/local/bin 下的巡检脚本': <String>[
    'monitor 使用者免密執行 /usr/local/bin 下的巡檢指令碼',
    'monitor user runs check scripts under /usr/local/bin without a password',
    'monitor ユーザーが /usr/local/bin の点検スクリプトをパスワードなしで実行',
    'El usuario monitor ejecuta scripts de chequeo en /usr/local/bin sin contraseña',
  ],
  '授权对象': <String>['授權對象', 'Grantee', '対象', 'Destinatario'],
  '用户': <String>['使用者', 'User', 'ユーザー', 'Usuario'],
  '用户组': <String>['使用者群組', 'Group', 'グループ', 'Grupo'],
  '名称（用户组无需带 %）': <String>[
    '名稱（使用者群組無需帶 %）',
    'Name (no % for groups)',
    '名前（グループは % 不要）',
    'Nombre (sin % para grupos)',
  ],
  'Runas 执行身份': <String>[
    'Runas 執行身分',
    'Runas user',
    'Runas 実行ユーザー',
    'Usuario Runas',
  ],
  '生效主机（逗号分隔，留空即 ALL）': <String>[
    '生效主機（逗號分隔，留空即 ALL）',
    'Hosts (comma separated, empty = ALL)',
    '対象ホスト（カンマ区切り、空なら ALL）',
    'Hosts (separados por comas; vacío = ALL)',
  ],
  '策略名称（sudoers.d 文件名）': <String>[
    '策略名稱（sudoers.d 檔名）',
    'Policy name (sudoers.d filename)',
    'ポリシー名（sudoers.d ファイル名）',
    'Nombre de política (archivo en sudoers.d)',
  ],
  '用途说明（注释）': <String>[
    '用途說明（註解）',
    'Purpose (comment)',
    '用途説明（コメント）',
    'Propósito (comentario)',
  ],
  '授权范围': <String>['授權範圍', 'Scope', '権限範囲', 'Alcance'],
  '命令白名单': <String>[
    '指令白名單',
    'Command allowlist',
    'コマンド許可リスト',
    'Lista blanca de comandos',
  ],
  '全部命令（ALL，不推荐）': <String>[
    '全部指令（ALL，不推薦）',
    'All commands (ALL, not recommended)',
    'すべてのコマンド（ALL、非推奨）',
    'Todos los comandos (ALL, no recomendado)',
  ],
  '每条命令一行，必须以 / 开头的绝对路径；# 开头为注释': <String>[
    '每條指令一行，必須以 / 開頭的絕對路徑；# 開頭為註解',
    'One command per line, absolute path starting with /; # lines are comments',
    '1 行に 1 コマンド、/ で始まる絶対パス必須。# 行はコメント',
    'Un comando por línea, ruta absoluta que empiece por /; # son comentarios',
  ],
  '命令白名单（每行一条绝对路径）': <String>[
    '指令白名單（每行一條絕對路徑）',
    'Command allowlist (one absolute path per line)',
    'コマンド許可リスト（1 行に 1 つの絶対パス）',
    'Lista blanca de comandos (una ruta absoluta por línea)',
  ],
  '安全选项': <String>[
    '安全選項',
    'Security options',
    'セキュリティオプション',
    'Opciones de seguridad',
  ],
  '免密执行（NOPASSWD）': <String>[
    '免密執行（NOPASSWD）',
    'Passwordless (NOPASSWD)',
    'パスワードなし（NOPASSWD）',
    'Sin contraseña (NOPASSWD)',
  ],
  '禁止子进程（NOEXEC）': <String>[
    '禁止子行程（NOEXEC）',
    'No child processes (NOEXEC)',
    '子プロセス禁止（NOEXEC）',
    'Sin subprocesos (NOEXEC)',
  ],
  '保留环境变量（SETENV）': <String>[
    '保留環境變數（SETENV）',
    'Preserve environment (SETENV)',
    '環境変数を保持（SETENV）',
    'Conservar entorno (SETENV)',
  ],
  '记录输入输出（LOG_INPUT / LOG_OUTPUT）': <String>[
    '記錄輸入輸出（LOG_INPUT / LOG_OUTPUT）',
    'Log I/O (LOG_INPUT / LOG_OUTPUT)',
    '入出力を記録（LOG_INPUT / LOG_OUTPUT）',
    'Registrar E/S (LOG_INPUT / LOG_OUTPUT)',
  ],
  '配置有误': <String>[
    '設定有誤',
    'Invalid configuration',
    '設定が不正です',
    'Configuración no válida',
  ],
  '生成的 sudoers 配置': <String>[
    '產生的 sudoers 設定',
    'Generated sudoers config',
    '生成された sudoers 設定',
    'Configuración sudoers generada',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '目标文件': <String>['目標檔案', 'Target file', '対象ファイル', 'Archivo de destino'],
  '授权对象摘要 {t}': <String>[
    '授權對象摘要 {t}',
    'Grantee {t}',
    '対象 {t}',
    'Destinatario {t}',
  ],
  '命令数 {n} 条': <String>[
    '指令數 {n} 條',
    '{n} commands',
    'コマンド {n} 件',
    '{n} comandos',
  ],
  '配置风险检查': <String>[
    '設定風險檢查',
    'Risk checks',
    '設定のリスク検査',
    'Comprobación de riesgos',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '未发现明显风险。仍建议保持最小权限原则，并在另一个终端测试 sudo -l 验证后再退出原有会话。': <String>[
    '未發現明顯風險。仍建議保持最小權限原則，並在另一個終端測試 sudo -l 驗證後再退出原有工作階段。',
    'No obvious risks. Still follow least privilege and verify with sudo -l in another terminal before closing your session.',
    '明らかなリスクはありません。最小権限を保ち、別ターミナルで sudo -l を確認してから元のセッションを閉じてください。',
    'Sin riesgos evidentes. Aplica el mínimo privilegio y verifica con sudo -l en otra terminal antes de cerrar la sesión.',
  ],
  '部署与校验命令': <String>[
    '部署與校驗指令',
    'Deploy & verify commands',
    '配置・検証コマンド',
    'Comandos de despliegue y verificación',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '安全部署提示': <String>[
    '安全部署提示',
    'Safe deploy tips',
    '安全な適用手順',
    'Consejos de despliegue seguro',
  ],
  '授权对象不能为空': <String>[
    '授權對象不能為空',
    'Grantee cannot be empty',
    '対象を空にできません',
    'El destinatario no puede estar vacío',
  ],
  '用户组名称无需带 % 前缀（生成时会自动添加）': <String>[
    '使用者群組名稱無需帶 % 前綴（產生時會自動加上）',
    'Group names should not include % (added automatically)',
    'グループ名に % は不要です（生成時に自動で付与）',
    'El nombre del grupo no debe llevar % (se añade automáticamente)',
  ],
  '授权对象名称格式无效（仅允许字母、数字、下划线、点号、连字符）': <String>[
    '授權對象名稱格式無效（僅允許字母、數字、底線、點號、連字號）',
    'Invalid grantee name (letters, digits, underscore, dot, hyphen only)',
    '対象名が無効です（英数字・アンダースコア・ピリオド・ハイフンのみ）',
    'Nombre de destinatario no válido (solo letras, dígitos, guion bajo, punto y guion)',
  ],
  'Runas 执行身份不能为空': <String>[
    'Runas 執行身分不能為空',
    'Runas user cannot be empty',
    'Runas 実行ユーザーを空にできません',
    'El usuario Runas no puede estar vacío',
  ],
  'Runas 执行身份格式无效': <String>[
    'Runas 執行身分格式無效',
    'Invalid Runas user',
    'Runas 実行ユーザーの形式が無効です',
    'Usuario Runas no válido',
  ],
  '策略名称不能为空': <String>[
    '策略名稱不能為空',
    'Policy name cannot be empty',
    'ポリシー名を空にできません',
    'El nombre de política no puede estar vacío',
  ],
  '策略名称只能包含字母、数字、下划线和连字符（不能含点号，也不能以 ~ 结尾）': <String>[
    '策略名稱只能包含字母、數字、底線和連字號（不能含點號，也不能以 ~ 結尾）',
    'Policy name allows letters, digits, underscores and hyphens only (no dots, no trailing ~)',
    'ポリシー名は英数字・アンダースコア・ハイフンのみ（ピリオド不可、末尾 ~ 不可）',
    'El nombre de política solo admite letras, dígitos, guion bajo y guion (sin puntos ni ~ final)',
  ],
  '生效主机格式无效（仅支持主机名、IP、通配符与 ALL，多个用逗号分隔）': <String>[
    '生效主機格式無效（僅支援主機名、IP、萬用字元與 ALL，多個以逗號分隔）',
    'Invalid hosts (hostnames, IPs, wildcards and ALL only; comma separated)',
    '対象ホストが無効です（ホスト名・IP・ワイルドカード・ALL のみ、カンマ区切り）',
    'Hosts no válidos (solo nombres, IP, comodines y ALL; separados por comas)',
  ],
  '命令白名单至少需要一条以 / 开头的绝对路径命令': <String>[
    '指令白名單至少需要一條以 / 開頭的絕對路徑指令',
    'Command allowlist needs at least one absolute-path command starting with /',
    'コマンド許可リストには / で始まる絶対パスが 1 件以上必要です',
    'La lista blanca necesita al menos un comando de ruta absoluta que empiece por /',
  ],
  '命令必须使用绝对路径（以 / 开头）': <String>[
    '指令必須使用絕對路徑（以 / 開頭）',
    'Commands must use absolute paths starting with /',
    'コマンドは / で始まる絶対パスが必要です',
    'Los comandos deben usar rutas absolutas que empiecen por /',
  ],
  '命令暂不支持英文逗号、# 与反斜杠': <String>[
    '指令暫不支援英文逗號、# 與反斜線',
    'Commands cannot contain commas, # or backslashes',
    'コマンドにカンマ・#・バックスラッシュは使えません',
    'Los comandos no pueden contener comas, # ni barras invertidas',
  ],
  '给 root 配置 sudo 规则没有意义，可能掩盖权限问题或扩大攻击面': <String>[
    '給 root 設定 sudo 規則沒有意義，可能掩蓋權限問題或擴大攻擊面',
    'sudo rules for root are pointless and may hide permission problems or widen the attack surface',
    'root に sudo ルールを設定しても意味がなく、権限問題を覆い隠したり攻撃面を広げる可能性があります',
    'Configurar sudo para root no tiene sentido y puede ocultar problemas de permisos o ampliar la superficie de ataque',
  ],
  '全部命令（ALL）加 NOPASSWD：任何获得该账号权限的人都可以免密取得 root 权限': <String>[
    '全部指令（ALL）加 NOPASSWD：任何取得該帳號權限的人都可以免密取得 root 權限',
    'ALL commands with NOPASSWD: anyone with this account gets passwordless root access',
    'すべてのコマンド（ALL）＋ NOPASSWD：このアカウントを得た人は誰でもパスワードなしで root になれます',
    'Todos los comandos (ALL) con NOPASSWD: cualquiera con esta cuenta obtiene root sin contraseña',
  ],
  '授权范围包含全部命令（ALL）：等价于该账号可直接以运行身份执行任意操作，建议改为命令白名单': <String>[
    '授權範圍包含全部指令（ALL）：等同於該帳號可直接以執行身分執行任意操作，建議改為指令白名單',
    'Scope covers ALL commands: the account can run anything as the runas user; use a command allowlist instead',
    '権限範囲がすべてのコマンド（ALL）：実行ユーザーとして任意の操作が可能です。コマンド許可リストに変更してください',
    'El alcance cubre todos los comandos (ALL): la cuenta puede ejecutar cualquier cosa como el usuario runas; usa una lista blanca',
  ],
  '授权目录或路径 {path}：授权范围过大，建议只授权具体可执行文件': <String>[
    '授權目錄或路徑 {path}：授權範圍過大，建議只授權具體可執行檔',
    'Directory or path {path} granted: scope is too broad; authorize specific executables instead',
    'ディレクトリまたはパス {path} を許可：範囲が広すぎます。具体的な実行ファイルのみ許可してください',
    'Se concede el directorio o ruta {path}: el alcance es demasiado amplio; autoriza ejecutables concretos',
  ],
  '命令位于 /home 或 /tmp 等普通用户可写目录：{path}，攻击者可替换脚本提权，建议移入 /usr/local/bin 并确保仅 root 可写':
      <String>[
        '指令位於 /home 或 /tmp 等一般使用者可寫目錄：{path}，攻擊者可替換指令碼提權，建議移入 /usr/local/bin 並確保僅 root 可寫',
        'Command lives in a user-writable dir (/home or /tmp): {path}; an attacker could swap it for privilege escalation — move it to /usr/local/bin, root-writable only',
        'コマンドが /home や /tmp など一般ユーザーが書き込める場所にあります：{path}。スクリプト差し替えで権限昇格できるため /usr/local/bin に移し root のみ書き込み可にしてください',
        'El comando está en un directorio escribible por usuarios (/home o /tmp): {path}; un atacante podría reemplazarlo para escalar privilegios. Muévelo a /usr/local/bin, solo escribible por root',
      ],
  '白名单包含高权限命令 {bin}：可借其执行子进程或修改系统文件，基本等价于 root 权限': <String>[
    '白名單包含高權限指令 {bin}：可借其執行子行程或修改系統檔案，基本等同於 root 權限',
    'Allowlist includes high-privilege command {bin}: it can spawn processes or modify system files — effectively root',
    '許可リストに高権限コマンド {bin} が含まれます：子プロセスの実行やシステムファイルの変更が可能で、実質 root 権限です',
    'La lista blanca incluye el comando de alto privilegio {bin}: puede lanzar procesos o modificar archivos del sistema, equivalente a root',
  ],
  '授权 systemctl edit 可修改 systemd unit 文件并影响其他服务，请改为具体服务与操作': <String>[
    '授權 systemctl edit 可修改 systemd unit 檔案並影響其他服務，請改為具體服務與操作',
    'Granting systemctl edit lets users modify systemd units and affect other services; authorize specific services and actions',
    'systemctl edit を許可すると systemd unit を変更して他のサービスに影響します。具体的なサービスと操作のみ許可してください',
    'Permitir systemctl edit deja modificar units de systemd y afectar otros servicios; autoriza servicios y acciones concretos',
  ],
  'journalctl 未加 --no-pager：分页器可能提供 shell 逃逸，建议追加 --no-pager': <String>[
    'journalctl 未加 --no-pager：分頁器可能提供 shell 逃逸，建議追加 --no-pager',
    'journalctl without --no-pager: the pager may allow shell escape; add --no-pager',
    'journalctl に --no-pager がありません：ページャーからシェルに抜けられる可能性があります。--no-pager を追加してください',
    'journalctl sin --no-pager: el paginador puede permitir escapar a shell; añade --no-pager',
  ],
  '命令包含通配符 *：{cmd}，可能匹配未预期参数或文件，建议写全参数': <String>[
    '指令包含萬用字元 *：{cmd}，可能匹配未預期參數或檔案，建議寫全參數',
    'Command contains wildcard *: {cmd} may match unexpected arguments or files; spell out the arguments',
    'コマンドにワイルドカード * が含まれます：{cmd} は予期しない引数やファイルに一致する可能性があります。引数を明示してください',
    'El comando contiene comodín *: {cmd} puede coincidir con argumentos o archivos inesperados; especifica los argumentos',
  ],
  'SETENV 允许保留环境变量（如 LD_PRELOAD），可能带来提权风险，非必要请关闭': <String>[
    'SETENV 允許保留環境變數（如 LD_PRELOAD），可能帶來提權風險，非必要請關閉',
    'SETENV preserves environment variables (e.g. LD_PRELOAD) and may enable privilege escalation; disable unless needed',
    'SETENV は環境変数（LD_PRELOAD など）を保持し権限昇格の恐れがあります。不要なら無効にしてください',
    'SETENV conserva variables de entorno (como LD_PRELOAD) y puede permitir escalada; desactívalo si no es necesario',
  ],
  '已启用 NOPASSWD：授权命令无需输入密码，请确保账号与授权命令范围最小化': <String>[
    '已啟用 NOPASSWD：授權指令無需輸入密碼，請確保帳號與授權指令範圍最小化',
    'NOPASSWD enabled: authorized commands need no password; keep the account and command scope minimal',
    'NOPASSWD が有効です：許可コマンドはパスワード不要になります。アカウントと許可コマンドを最小限にしてください',
    'NOPASSWD activado: los comandos autorizados no piden contraseña; mantén la cuenta y el alcance al mínimo',
  ],
  '已启用 NOEXEC：部分需要派生子进程的命令可能无法正常工作，请实测验证': <String>[
    '已啟用 NOEXEC：部分需要衍生子行程的指令可能無法正常運作，請實測驗證',
    'NOEXEC enabled: commands that spawn child processes may fail; test before rollout',
    'NOEXEC が有効です：子プロセスを起動するコマンドは動作しない場合があります。実機で確認してください',
    'NOEXEC activado: los comandos que lanzan subprocesos pueden fallar; pruébalo antes de aplicar',
  ],
  '已启用 LOG_INPUT / LOG_OUTPUT：需要系统启用 sudo I/O 日志（iolog_dir），否则命令可能报错': <String>[
    '已啟用 LOG_INPUT / LOG_OUTPUT：需要系統啟用 sudo I/O 日誌（iolog_dir），否則指令可能報錯',
    'LOG_INPUT / LOG_OUTPUT enabled: sudo I/O logging (iolog_dir) must be configured or commands may fail',
    'LOG_INPUT / LOG_OUTPUT が有効です：sudo の I/O ログ（iolog_dir）が未設定だとコマンドが失敗します',
    'LOG_INPUT / LOG_OUTPUT activados: sudo debe tener registro E/S (iolog_dir) configurado o los comandos pueden fallar',
  ],
  '以用户组授权：组内所有成员都会获得这些权限，请确认组成员范围': <String>[
    '以使用者群組授權：群組內所有成員都會取得這些權限，請確認群組成員範圍',
    'Group grant: every member of the group gets these permissions; confirm membership',
    'グループに付与：グループ全員がこの権限を得ます。メンバーを確認してください',
    'Concesión a grupo: todos los miembros obtienen estos permisos; confirma la pertenencia',
  ],
  '生效主机为 ALL：规则将在所有主机生效，建议按主机别名收敛范围': <String>[
    '生效主機為 ALL：規則將在所有主機生效，建議依主機別名收斂範圍',
    'Hosts is ALL: the rule applies everywhere; narrow it with host aliases',
    '対象ホストが ALL：すべてのホストで有効になります。ホスト別名で範囲を絞ってください',
    'Hosts es ALL: la regla aplica en todos los equipos; acótala con alias de host',
  ],
  '1. 安装前先校验语法，确认无误再写入 /etc/sudoers.d/：': <String>[
    '1. 安裝前先校驗語法，確認無誤再寫入 /etc/sudoers.d/：',
    '1. Validate syntax before installing into /etc/sudoers.d/:',
    '1. /etc/sudoers.d/ に書き込む前に構文を確認してください：',
    '1. Valida la sintaxis antes de escribir en /etc/sudoers.d/:',
  ],
  '2. 文件属主必须是 root、权限 0440，且文件名不能包含点号或以 ~ 结尾：': <String>[
    '2. 檔案屬主必須是 root、權限 0440，且檔名不能包含點號或以 ~ 結尾：',
    '2. The file must be owned by root with mode 0440, and the name must not contain dots or end with ~:',
    '2. ファイルは root 所有・権限 0440、名前にピリオドを含まず ~ で終わらないこと：',
    '2. El archivo debe ser de root con modo 0440 y el nombre sin puntos ni ~ final:',
  ],
  '3. 确认 /etc/sudoers 已包含 sudoers.d 目录：': <String>[
    '3. 確認 /etc/sudoers 已包含 sudoers.d 目錄：',
    '3. Confirm /etc/sudoers includes the sudoers.d directory:',
    '3. /etc/sudoers に sudoers.d ディレクトリの読み込みがあることを確認：',
    '3. Confirma que /etc/sudoers incluye el directorio sudoers.d:',
  ],
  '4. 修改 sudoers 时保持另一个 root 会话，并用 sudo -l 验证授权结果：': <String>[
    '4. 修改 sudoers 時保持另一個 root 工作階段，並用 sudo -l 驗證授權結果：',
    '4. Keep another root session open while editing sudoers, and verify grants with sudo -l:',
    '4. sudoers 編集時は別の root セッションを維持し、sudo -l で権限を確認：',
    '4. Mantén otra sesión root abierta al editar sudoers y verifica con sudo -l:',
  ],
  '5. NOPASSWD 只应授予低风险、参数固定的命令；避免授权解释器、编辑器与分页器（vi/bash/python/find/less 等）':
      <String>[
        '5. NOPASSWD 只應授予低風險、參數固定的指令；避免授權解譯器、編輯器與分頁器（vi/bash/python/find/less 等）',
        '5. Only grant NOPASSWD to low-risk commands with fixed arguments; avoid interpreters, editors and pagers (vi/bash/python/find/less etc.)',
        '5. NOPASSWD は低リスクで引数固定のコマンドのみに付与してください。インタプリタ・エディタ・ページャー（vi/bash/python/find/less など）は避けます',
        '5. Concede NOPASSWD solo a comandos de bajo riesgo con argumentos fijos; evita intérpretes, editores y paginadores (vi/bash/python/find/less, etc.)',
      ],
});

class SudoersStrings {
  const SudoersStrings(this.language);

  final AppLanguage language;

  static SudoersStrings of(AppLanguage language) => SudoersStrings(language);

  String _t(String zh) => _l.t(zh);
  String _tt(String zh, Map<String, String> vars) => _l.tt(zh, vars);

  String get banner => _t('按用户/组、主机与命令白名单生成 /etc/sudoers.d 片段，附风险检查与安全部署步骤');
  String get presetsTitle => _t('场景预设');
  String presetLabel(SudoersPreset p) => _t(p.label);
  String presetDesc(SudoersPreset p) => _t(p.desc);
  String get targetTitle => _t('授权对象');
  String get targetTypeLabel => _t('授权对象');
  String targetTypeOption(SudoTargetType t) =>
      t == SudoTargetType.user ? _t('用户') : _t('用户组');
  String get targetLabel => _t('名称（用户组无需带 %）');
  String get runasLabel => _t('Runas 执行身份');
  String get hostsLabel => _t('生效主机（逗号分隔，留空即 ALL）');
  String get policyLabel => _t('策略名称（sudoers.d 文件名）');
  String get commentLabel => _t('用途说明（注释）');
  String get scopeTitle => _t('授权范围');
  String get modeWhitelist => _t('命令白名单');
  String get modeAll => _t('全部命令（ALL，不推荐）');
  String get commandsDesc => _t('每条命令一行，必须以 / 开头的绝对路径；# 开头为注释');
  String get commandsLabel => _t('命令白名单（每行一条绝对路径）');
  String get optionsTitle => _t('安全选项');
  String get nopasswdLabel => _t('免密执行（NOPASSWD）');
  String get noexecLabel => _t('禁止子进程（NOEXEC）');
  String get setenvLabel => _t('保留环境变量（SETENV）');
  String get logIoLabel => _t('记录输入输出（LOG_INPUT / LOG_OUTPUT）');
  String get errorsTitle => _t('配置有误');
  String get resultTitle => _t('生成的 sudoers 配置');
  String get copyConfig => _t('复制配置');
  String get copyCommands => _t('复制命令');
  String get copied => _t('已复制');
  String get targetFile => _t('目标文件');
  String targetSummary(String t) => _tt('授权对象摘要 {t}', <String, String>{'t': t});
  String commandCount(int n) => _tt('命令数 {n} 条', <String, String>{'n': '$n'});
  String get riskTitle => _t('配置风险检查');
  String get riskLevelLabel => _t('风险等级');
  String get noRisk => _t('未发现明显风险。仍建议保持最小权限原则，并在另一个终端测试 sudo -l 验证后再退出原有会话。');
  String get commandsTitle => _t('部署与校验命令');
  String get tipsTitle => _t('安全部署提示');
  String riskText(SudoRisk r) => _tt(r.text, r.vars);
  String riskLabel(SudoRiskLevel level) => switch (level) {
    SudoRiskLevel.high => _t('高'),
    SudoRiskLevel.medium => _t('中'),
    SudoRiskLevel.low => _t('低'),
  };
  String errorText(String e) => _t(e);
  List<(String, String)> get tips => <(String, String)>[
    (
      _t('1. 安装前先校验语法，确认无误再写入 /etc/sudoers.d/：'),
      'visudo -cf ./<policy>.sudoers',
    ),
    (
      _t('2. 文件属主必须是 root、权限 0440，且文件名不能包含点号或以 ~ 结尾：'),
      'sudo install -o root -g root -m 0440 ./<policy>.sudoers /etc/sudoers.d/<policy>',
    ),
    (
      _t('3. 确认 /etc/sudoers 已包含 sudoers.d 目录：'),
      r'grep -E "^(@includedir|#includedir)[[:space:]]+/etc/sudoers.d" /etc/sudoers',
    ),
    (
      _t('4. 修改 sudoers 时保持另一个 root 会话，并用 sudo -l 验证授权结果：'),
      'sudo -l -U <user>',
    ),
    (
      _t(
        '5. NOPASSWD 只应授予低风险、参数固定的命令；避免授权解释器、编辑器与分页器（vi/bash/python/find/less 等）',
      ),
      '',
    ),
  ];
}

SudoersStrings get sudoersS => SudoersStrings.of(appLanguage);
