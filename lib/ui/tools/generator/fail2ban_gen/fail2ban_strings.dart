import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../ops_l10n.dart';
import 'fail2ban_core.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '秒': <String>['秒', 'seconds', '秒', 'segundos'],
  '分钟': <String>['分鐘', 'minutes', '分', 'minutos'],
  '小时': <String>['小時', 'hours', '時間', 'horas'],
  '天': <String>['天', 'days', '日', 'días'],
  '周': <String>['週', 'weeks', '週', 'semanas'],
  'fail2ban 配置生成器': <String>[
    'fail2ban 設定產生器',
    'fail2ban config generator',
    'fail2ban 設定生成',
    'Generador de configuración fail2ban',
  ],
  '按 sshd / Nginx 等 Jail 与封禁策略生成 jail.local，附风险检查、验证与解封命令': <String>[
    '按 sshd / Nginx 等 Jail 與封禁策略產生 jail.local，附風險檢查、驗證與解封指令',
    'Generate jail.local from sshd / Nginx jails and ban policy, with risk checks, verification and unban commands',
    'sshd / Nginx などの Jail とブロック方針から jail.local を生成。リスク検査・検証・解除コマンド付き',
    'Genera jail.local a partir de jails sshd / Nginx y política de bloqueo, con riesgos, verificación y desbloqueo',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シーンプリセット', 'Preajustes'],
  'SSH 防爆破（推荐）': <String>[
    'SSH 防爆破（推薦）',
    'SSH brute-force protection (recommended)',
    'SSH ブルートフォース対策（推奨）',
    'Protección SSH contra fuerza bruta (recomendado)',
  ],
  '只开 sshd，1 小时封禁 / 10 分钟窗口 / 5 次失败': <String>[
    '只開 sshd，1 小時封禁 / 10 分鐘視窗 / 5 次失敗',
    'sshd only: 1h ban / 10m window / 5 failures',
    'sshd のみ：1 時間ブロック / 10 分窓 / 5 回失敗',
    'Solo sshd: bloqueo 1 h / ventana 10 min / 5 fallos',
  ],
  'SSH + Nginx 全防护': <String>[
    'SSH + Nginx 全防護',
    'SSH + Nginx full protection',
    'SSH + Nginx フル保護',
    'Protección completa SSH + Nginx',
  ],
  'sshd + Nginx HTTP 认证 / 限流 / 恶意扫描': <String>[
    'sshd + Nginx HTTP 認證 / 限流 / 惡意掃描',
    'sshd + Nginx HTTP auth / rate limit / bot search',
    'sshd + Nginx HTTP 認証 / レート制限 / ボットスキャン',
    'sshd + Nginx autenticación HTTP / límite / escaneo malicioso',
  ],
  'CentOS + firewalld': <String>[
    'CentOS + firewalld',
    'CentOS + firewalld',
    'CentOS + firewalld',
    'CentOS + firewalld',
  ],
  'RHEL 系日志路径与 firewallcmd-rich-rules': <String>[
    'RHEL 系日誌路徑與 firewallcmd-rich-rules',
    'RHEL log path and firewallcmd-rich-rules',
    'RHEL 系のログパスと firewallcmd-rich-rules',
    'Ruta de log RHEL y firewallcmd-rich-rules',
  ],
  '严格模式（长封禁+累进）': <String>[
    '嚴格模式（長封禁+累進）',
    'Strict mode (long ban + incremental)',
    '厳格モード（長期ブロック＋累進）',
    'Modo estricto (bloqueo largo + incremental)',
  ],
  '1 天封禁 / 5 分钟窗口 / 3 次失败 / 累进封禁': <String>[
    '1 天封禁 / 5 分鐘視窗 / 3 次失敗 / 累進封禁',
    '1d ban / 5m window / 3 failures / incremental banning',
    '1 日ブロック / 5 分窓 / 3 回失敗 / 累進ブロック',
    'Bloqueo 1 d / ventana 5 min / 3 fallos / bloqueo incremental',
  ],
  '全局封禁策略': <String>[
    '全域封禁策略',
    'Global ban policy',
    'グローバルブロック方針',
    'Política global de bloqueo',
  ],
  '白名单 ignoreip（多个用空格或逗号分隔，支持 IP / CIDR）': <String>[
    '白名單 ignoreip（多個用空格或逗號分隔，支援 IP / CIDR）',
    'ignoreip whitelist (space or comma separated, IP / CIDR)',
    'ignoreip ホワイトリスト（空白またはカンマ区切り、IP / CIDR 対応）',
    'Lista blanca ignoreip (separado por espacios o comas, IP / CIDR)',
  ],
  '封禁时长 bantime': <String>[
    '封禁時長 bantime',
    'Ban time bantime',
    'ブロック時間 bantime',
    'Tiempo de bloqueo bantime',
  ],
  '检测窗口 findtime': <String>[
    '偵測視窗 findtime',
    'Detection window findtime',
    '検出ウィンドウ findtime',
    'Ventana de detección findtime',
  ],
  '最大失败次数 maxretry': <String>[
    '最大失敗次數 maxretry',
    'Max retries maxretry',
    '最大失敗回数 maxretry',
    'Reintentos máximos maxretry',
  ],
  '封禁动作 banaction': <String>[
    '封禁動作 banaction',
    'Ban action banaction',
    'ブロック動作 banaction',
    'Acción de bloqueo banaction',
  ],
  '累进封禁（bantime.increment）': <String>[
    '累進封禁（bantime.increment）',
    'Incremental banning (bantime.increment)',
    '累進ブロック（bantime.increment）',
    'Bloqueo incremental (bantime.increment)',
  ],
  '同一 IP 反复触发时自动递增封禁时长，需要 fail2ban ≥ 0.10': <String>[
    '同一 IP 反覆觸發時自動遞增封禁時長，需要 fail2ban ≥ 0.10',
    'Increase ban time for repeat offenders; requires fail2ban ≥ 0.10',
    '同じ IP の再発時にブロック時間を自動延長。fail2ban ≥ 0.10 が必要',
    'Aumenta el bloqueo si la IP reincide; requiere fail2ban ≥ 0.10',
  ],
  '系统与端口': <String>[
    '系統與連接埠',
    'System & ports',
    'システムとポート',
    'Sistema y puertos',
  ],
  'SSH 日志路径（按发行版）': <String>[
    'SSH 日誌路徑（依發行版）',
    'SSH log path (by distro)',
    'SSH ログパス（ディストリビューション別）',
    'Ruta de log SSH (según distro)',
  ],
  'Debian / Ubuntu（/var/log/auth.log）': <String>[
    'Debian / Ubuntu（/var/log/auth.log）',
    'Debian / Ubuntu (/var/log/auth.log)',
    'Debian / Ubuntu（/var/log/auth.log）',
    'Debian / Ubuntu (/var/log/auth.log)',
  ],
  'RHEL / CentOS / Rocky（/var/log/secure）': <String>[
    'RHEL / CentOS / Rocky（/var/log/secure）',
    'RHEL / CentOS / Rocky (/var/log/secure)',
    'RHEL / CentOS / Rocky（/var/log/secure）',
    'RHEL / CentOS / Rocky (/var/log/secure)',
  ],
  'systemd journal（无日志文件，backend=systemd）': <String>[
    'systemd journal（無日誌檔，backend=systemd）',
    'systemd journal (no log file, backend=systemd)',
    'systemd journal（ログファイルなし、backend=systemd）',
    'systemd journal (sin archivo de log, backend=systemd)',
  ],
  'SSH 端口（ssh 或 22，自定义端口请填写实际端口）': <String>[
    'SSH 連接埠（ssh 或 22，自訂連接埠請填實際連接埠）',
    'SSH port (ssh or 22; enter the real port if customized)',
    'SSH ポート（ssh または 22、カスタム時は実際のポート）',
    'Puerto SSH (ssh o 22; indica el real si es personalizado)',
  ],
  'Web 端口（Nginx Jail 使用）': <String>[
    'Web 連接埠（Nginx Jail 使用）',
    'Web port (for Nginx jails)',
    'Web ポート（Nginx Jail 用）',
    'Puerto web (para jails de Nginx)',
  ],
  '启用 Jail': <String>[
    '啟用 Jail',
    'Enabled jails',
    '有効な Jail',
    'Jails activados',
  ],
  'SSH 防爆破': <String>[
    'SSH 防爆破',
    'SSH brute-force protection',
    'SSH ブルートフォース対策',
    'Protección SSH contra fuerza bruta',
  ],
  '监控 SSH 认证失败日志，多次失败后封禁来源 IP（推荐开启）': <String>[
    '監控 SSH 認證失敗日誌，多次失敗後封禁來源 IP（推薦開啟）',
    'Watch SSH authentication failures and ban the source IP after repeated failures (recommended)',
    'SSH 認証失敗ログを監視し、複数回失敗で送信元 IP をブロック（推奨）',
    'Vigila fallos de autenticación SSH y bloquea la IP tras varios fallos (recomendado)',
  ],
  'Nginx HTTP 认证失败': <String>[
    'Nginx HTTP 認證失敗',
    'Nginx HTTP auth failures',
    'Nginx HTTP 認証失敗',
    'Fallos de autenticación HTTP de Nginx',
  ],
  '检测 Basic Auth 多次失败，读取 /var/log/nginx/error.log': <String>[
    '偵測 Basic Auth 多次失敗，讀取 /var/log/nginx/error.log',
    'Detect repeated Basic Auth failures from /var/log/nginx/error.log',
    '/var/log/nginx/error.log から Basic 認証の複数失敗を検出',
    'Detecta fallos repetidos de Basic Auth en /var/log/nginx/error.log',
  ],
  'Nginx 限流触发': <String>[
    'Nginx 限流觸發',
    'Nginx limit_req triggers',
    'Nginx レート制限トリガー',
    'Disparos de límite de Nginx',
  ],
  '封禁频繁触发 limit_req 的 IP，需要 Nginx 配置限流并记录日志': <String>[
    '封禁頻繁觸發 limit_req 的 IP，需要 Nginx 設定限流並記錄日誌',
    'Ban IPs hitting limit_req repeatedly; requires Nginx rate limiting with logging',
    'limit_req を頻繁に発動する IP をブロック。Nginx のレート制限とログ出力が必要',
    'Bloquea IP que disparan limit_req; requiere límites y registro en Nginx',
  ],
  'Nginx 恶意扫描': <String>[
    'Nginx 惡意掃描',
    'Nginx malicious scans',
    'Nginx 悪意スキャン',
    'Escaneos maliciosos Nginx',
  ],
  '识别常见敏感路径扫描与恶意请求，读取 /var/log/nginx/access.log': <String>[
    '識別常見敏感路徑掃描與惡意請求，讀取 /var/log/nginx/access.log',
    'Detect common sensitive-path scans and malicious requests from /var/log/nginx/access.log',
    '/var/log/nginx/access.log から典型的な機密パススキャンと悪意あるリクエストを検出',
    'Detecta escaneos de rutas sensibles y peticiones maliciosas en /var/log/nginx/access.log',
  ],
  '自定义 Jail': <String>[
    '自訂 Jail',
    'Custom jails',
    'カスタム Jail',
    'Jails personalizados',
  ],
  '需提前在 /etc/fail2ban/filter.d/ 下创建对应 filter，并确保日志文件存在': <String>[
    '需提前在 /etc/fail2ban/filter.d/ 下建立對應 filter，並確保日誌檔存在',
    'Create the matching filter under /etc/fail2ban/filter.d/ first and make sure the log file exists',
    '対応する filter を /etc/fail2ban/filter.d/ に事前に作成し、ログファイルの存在を確認してください',
    'Crea primero el filtro en /etc/fail2ban/filter.d/ y asegura que exista el archivo de log',
  ],
  '每行一个 Jail 名称（可用 # 注释）': <String>[
    '每行一個 Jail 名稱（可用 # 註解）',
    'One jail name per line (# comments allowed)',
    '1 行に 1 つの Jail 名（# コメント可）',
    'Un nombre de jail por línea (# comentarios permitidos)',
  ],
  '配置有误': <String>[
    '設定有誤',
    'Invalid configuration',
    '設定が不正です',
    'Configuración no válida',
  ],
  '生成的 fail2ban 配置': <String>[
    '產生的 fail2ban 設定',
    'Generated fail2ban config',
    '生成された fail2ban 設定',
    'Configuración fail2ban generada',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '目标文件': <String>['目標檔案', 'Target file', '対象ファイル', 'Archivo de destino'],
  '启用 Jail {n} 个': <String>[
    '啟用 Jail {n} 個',
    '{n} jails enabled',
    '有効な Jail {n} 個',
    '{n} jails activados',
  ],
  '封禁时长 {v}': <String>[
    '封禁時長 {v}',
    'Ban time {v}',
    'ブロック時間 {v}',
    'Tiempo de bloqueo {v}',
  ],
  '检测窗口 / 失败次数 {f} / {r} 次': <String>[
    '偵測視窗 / 失敗次數 {f} / {r} 次',
    'Window / retries {f} / {r}',
    'ウィンドウ / 失敗回数 {f} / {r} 回',
    'Ventana / reintentos {f} / {r}',
  ],
  '封禁动作 {a}': <String>[
    '封禁動作 {a}',
    'Ban action {a}',
    'ブロック動作 {a}',
    'Acción de bloqueo {a}',
  ],
  '配置风险检查': <String>[
    '設定風險檢查',
    'Risk checks',
    '設定のリスク検査',
    'Comprobación de riesgos',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '未发现明显风险。仍建议结合业务日志量观察误封情况，定期检查封禁列表，并保留可信管理网段白名单。': <String>[
    '未發現明顯風險。仍建議結合業務日誌量觀察誤封情況，定期檢查封禁清單，並保留可信管理網段白名單。',
    'No obvious risks. Still watch for false positives in line with log volume, review bans regularly and keep trusted admin ranges whitelisted.',
    '明らかなリスクはありません。ログ量に応じて誤ブロックを確認し、定期的にブロック一覧を点検し、信頼できる管理網をホワイトリストに保ってください。',
    'Sin riesgos evidentes. Aún conviene vigilar falsos positivos según el volumen de logs, revisar bloqueos y mantener en lista blanca las redes de administración.',
  ],
  '部署、验证与解封命令': <String>[
    '部署、驗證與解封指令',
    'Deploy, verify & unban commands',
    '配置・検証・解除コマンド',
    'Comandos de despliegue, verificación y desbloqueo',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '内置 Jail 参考': <String>[
    '內建 Jail 參考',
    'Built-in jail reference',
    '組み込み Jail リファレンス',
    'Referencia de jails integrados',
  ],
  'Jail': <String>['Jail', 'Jail', 'Jail', 'Jail'],
  '日志文件': <String>['日誌檔', 'Log file', 'ログファイル', 'Archivo de log'],
  '监测行为': <String>['監測行為', 'Monitors', '監視対象', 'Monitoriza'],
  '注意事项': <String>['注意事項', 'Notes', '注意事項', 'Notas'],
  '传统 iptables 环境，最通用': <String>[
    '傳統 iptables 環境，最通用',
    'Classic iptables setup, most universal',
    '従来の iptables 環境で最も汎用的',
    'Entorno iptables clásico, el más universal',
  ],
  '系统使用 nftables 防火墙': <String>[
    '系統使用 nftables 防火牆',
    'System uses nftables',
    'システムが nftables を使用',
    'El sistema usa nftables',
  ],
  'RHEL/CentOS 使用 firewalld': <String>[
    'RHEL/CentOS 使用 firewalld',
    'RHEL/CentOS with firewalld',
    'RHEL/CentOS で firewalld を使用',
    'RHEL/CentOS con firewalld',
  ],
  'Ubuntu/Debian 使用 ufw（需 action.d/ufw.conf 存在）': <String>[
    'Ubuntu/Debian 使用 ufw（需 action.d/ufw.conf 存在）',
    'Ubuntu/Debian with ufw (requires action.d/ufw.conf)',
    'Ubuntu/Debian で ufw を使用（action.d/ufw.conf が必要）',
    'Ubuntu/Debian con ufw (requiere action.d/ufw.conf)',
  ],
  'SSH 密码/密钥认证失败': <String>[
    'SSH 密碼/金鑰認證失敗',
    'SSH password/key auth failures',
    'SSH パスワード / 鍵認証の失敗',
    'Fallos de autenticación SSH por contraseña/clave',
  ],
  'HTTP Basic 认证失败': <String>[
    'HTTP Basic 認證失敗',
    'HTTP Basic auth failures',
    'HTTP Basic 認証の失敗',
    'Fallos de autenticación HTTP Basic',
  ],
  '触发 Nginx limit_req 限流': <String>[
    '觸發 Nginx limit_req 限流',
    'Nginx limit_req triggers',
    'Nginx limit_req のレート制限発動',
    'Disparos de límite limit_req de Nginx',
  ],
  '敏感路径扫描、恶意探测': <String>[
    '敏感路徑掃描、惡意探測',
    'Sensitive path scans and probes',
    '機密パスのスキャンや悪意ある探索',
    'Escaneo de rutas sensibles y sondas maliciosas',
  ],
  'Debian/Ubuntu 与 RHEL 系日志路径不同；修改 SSH 端口需同步配置 port': <String>[
    'Debian/Ubuntu 與 RHEL 系日誌路徑不同；修改 SSH 連接埠需同步設定 port',
    'Debian/Ubuntu and RHEL use different log paths; update port when changing SSH port',
    'Debian/Ubuntu と RHEL でログパスが異なります。SSH ポート変更時は port も更新してください',
    'Debian/Ubuntu y RHEL usan rutas de log distintas; actualiza port si cambias el puerto SSH',
  ],
  '仅对开启 auth_basic 的站点生效': <String>[
    '僅對開啟 auth_basic 的站點生效',
    'Only applies to sites with auth_basic enabled',
    'auth_basic を有効にしたサイトでのみ有効',
    'Solo aplica a sitios con auth_basic activado',
  ],
  '需配置 limit_req 并记录限流日志，且 fail2ban 含该 filter': <String>[
    '需設定 limit_req 並記錄限流日誌，且 fail2ban 含該 filter',
    'Requires limit_req with logging and a matching fail2ban filter',
    'limit_req の設定とログ出力、および対応する fail2ban filter が必要',
    'Requiere limit_req con registro y un filtro de fail2ban correspondiente',
  ],
  '依赖默认访问日志格式与内置 filter 规则': <String>[
    '依賴預設存取日誌格式與內建 filter 規則',
    'Relies on the default access log format and built-in filter',
    '既定のアクセスログ形式と組み込み filter に依存',
    'Depende del formato de log de acceso por defecto y del filtro integrado',
  ],
  '封禁时长必须大于 0': <String>[
    '封禁時長必須大於 0',
    'Ban time must be greater than 0',
    'ブロック時間は 0 より大きくする必要があります',
    'El tiempo de bloqueo debe ser mayor que 0',
  ],
  '检测窗口必须大于 0': <String>[
    '偵測視窗必須大於 0',
    'Find time must be greater than 0',
    '検出ウィンドウは 0 より大きくする必要があります',
    'La ventana de detección debe ser mayor que 0',
  ],
  '最大失败次数必须大于 0': <String>[
    '最大失敗次數必須大於 0',
    'Max retries must be greater than 0',
    '最大失敗回数は 0 より大きくする必要があります',
    'Reintentos máximos debe ser mayor que 0',
  ],
  '至少需要启用一个 Jail': <String>[
    '至少需要啟用一個 Jail',
    'Enable at least one jail',
    '少なくとも 1 つの Jail を有効にしてください',
    'Activa al menos un jail',
  ],
  '启用 sshd Jail 时 SSH 端口不能为空': <String>[
    '啟用 sshd Jail 時 SSH 連接埠不能為空',
    'SSH port cannot be empty when sshd jail is enabled',
    'sshd Jail を有効にする場合 SSH ポートは空にできません',
    'El puerto SSH no puede estar vacío con el jail sshd activado',
  ],
  'SSH 端口不能包含换行': <String>[
    'SSH 連接埠不能包含換行',
    'SSH port cannot contain newlines',
    'SSH ポートに改行は使えません',
    'El puerto SSH no puede contener saltos de línea',
  ],
  '启用 Nginx 相关 Jail 时 Web 端口不能为空': <String>[
    '啟用 Nginx 相關 Jail 時 Web 連接埠不能為空',
    'Web port cannot be empty when Nginx jails are enabled',
    'Nginx 系 Jail を有効にする場合 Web ポートは空にできません',
    'El puerto web no puede estar vacío con jails de Nginx activados',
  ],
  '未启用任何 Jail，配置不会产生防护效果': <String>[
    '未啟用任何 Jail，設定不會產生防護效果',
    'No jails enabled — the config provides no protection',
    'Jail が無効のため保護効果がありません',
    'Sin jails activados, la configuración no protege',
  ],
  '已启用 sshd Jail 但 SSH 端口为空，规则可能无法匹配': <String>[
    '已啟用 sshd Jail 但 SSH 連接埠為空，規則可能無法匹配',
    'sshd jail enabled with an empty SSH port — rules may not match',
    'sshd Jail は有効ですが SSH ポートが空のため一致しない可能性があります',
    'Jail sshd activado con puerto SSH vacío; las reglas pueden no coincidir',
  ],
  'ignoreip 为空：请至少保留 127.0.0.1/8 ::1，避免误封管理地址': <String>[
    'ignoreip 為空：請至少保留 127.0.0.1/8 ::1，避免誤封管理位址',
    'ignoreip is empty: keep at least 127.0.0.1/8 ::1 to avoid banning admins',
    'ignoreip が空です。管理アドレスの誤ブロック防止のため 127.0.0.1/8 ::1 を残してください',
    'ignoreip está vacío: conserva al menos 127.0.0.1/8 ::1 para no bloquear a administradores',
  ],
  'ignoreip 包含全部地址（0.0.0.0/0 或 *），封禁规则将完全失效': <String>[
    'ignoreip 包含全部位址（0.0.0.0/0 或 *），封禁規則將完全失效',
    'ignoreip covers all addresses (0.0.0.0/0 or *) — bans become ineffective',
    'ignoreip に全アドレス（0.0.0.0/0 または *）が含まれ、ブロックが無効になります',
    'ignoreip cubre todas las direcciones (0.0.0.0/0 o *); el bloqueo deja de funcionar',
  ],
  '封禁时长不足 10 分钟，攻击者可快速重试爆破': <String>[
    '封禁時長不足 10 分鐘，攻擊者可快速重試爆破',
    'Ban time under 10 minutes lets attackers retry quickly',
    'ブロック時間が 10 分未満だと、攻撃者がすぐ再試行できます',
    'Menos de 10 minutos de bloqueo permite reintentos rápidos al atacante',
  ],
  '检测窗口远大于封禁时长，低频慢速爆破不易被拦截': <String>[
    '偵測視窗遠大於封禁時長，低頻慢速爆破不易被攔截',
    'Find time far exceeds ban time — slow attacks are hard to catch',
    '検出ウィンドウがブロック時間より大幅に長く、低速攻撃を捉えにくくなります',
    'La ventana supera mucho al bloqueo; los ataques lentos son difíciles de detectar',
  ],
  'banaction=ufw 依赖 action.d/ufw.conf 且需 ufw 正常运行，请先在目标机验证': <String>[
    'banaction=ufw 依賴 action.d/ufw.conf 且需 ufw 正常運作，請先在目標機驗證',
    'banaction=ufw needs action.d/ufw.conf and a working ufw — verify on the target host',
    'banaction=ufw は action.d/ufw.conf と ufw の正常動作が必要です。対象ホストで確認してください',
    'banaction=ufw requiere action.d/ufw.conf y ufw operativo; verifícalo en el host destino',
  ],
  'firewallcmd-rich-rules 常见于 RHEL 系，Debian 日志路径可能不匹配，请确认发行版': <String>[
    'firewallcmd-rich-rules 常見於 RHEL 系，Debian 日誌路徑可能不匹配，請確認發行版',
    'firewallcmd-rich-rules is typical on RHEL; Debian log paths may not match — check the distro',
    'firewallcmd-rich-rules は RHEL 系で一般的です。Debian ではログパスが合わない可能性があるため確認してください',
    'firewallcmd-rich-rules es típico de RHEL; en Debian la ruta de log puede no coincidir',
  ],
  '初始封禁时长很短时累进封禁效果有限，建议初始 ≥ 10 分钟': <String>[
    '初始封禁時長很短時累進封禁效果有限，建議初始 ≥ 10 分鐘',
    'Incremental banning is weak with a very short initial ban; start with ≥ 10 minutes',
    '初期ブロック時間が短いと累進ブロックの効果が限定的です。初期は 10 分以上を推奨',
    'Con un bloqueo inicial muy corto el bloqueo incremental aporta poco; usa ≥ 10 minutos',
  ],
  'Nginx 相关 Jail 依赖 /var/log/nginx 日志路径与内置 filter 规则，请确认日志格式一致': <String>[
    'Nginx 相關 Jail 依賴 /var/log/nginx 日誌路徑與內建 filter 規則，請確認日誌格式一致',
    'Nginx jails rely on /var/log/nginx paths and built-in filters — confirm log formats',
    'Nginx 系 Jail は /var/log/nginx のパスと組み込み filter に依存します。ログ形式を確認してください',
    'Los jails de Nginx dependen de /var/log/nginx y filtros integrados; confirma los formatos de log',
  ],
  'banaction 需与系统实际防火墙一致：iptables 用 iptables -L -n 验证，nftables 用 nft list ruleset，firewalld 用 firewall-cmd --list-all，ufw 用 ufw status':
      <String>[
        'banaction 需與系統實際防火牆一致：iptables 用 iptables -L -n 驗證，nftables 用 nft list ruleset，firewalld 用 firewall-cmd --list-all，ufw 用 ufw status',
        'banaction must match the actual firewall: iptables -L -n, nft list ruleset, firewall-cmd --list-all, or ufw status',
        'banaction は実際のファイアウォールに合わせてください：iptables は iptables -L -n、nftables は nft list ruleset、firewalld は firewall-cmd --list-all、ufw は ufw status',
        'banaction debe coincidir con el firewall real: iptables -L -n, nft list ruleset, firewall-cmd --list-all o ufw status',
      ],
  '若系统只有 systemd journal 而没有 /var/log/auth.log 或 /var/log/secure，可将 sshd 段改为 backend = systemd 并移除 logpath（需要 fail2ban 支持 systemd backend）':
      <String>[
        '若系統只有 systemd journal 而沒有 /var/log/auth.log 或 /var/log/secure，可將 sshd 段改為 backend = systemd 並移除 logpath（需要 fail2ban 支援 systemd backend）',
        'If the system only has systemd journal without /var/log/auth.log or /var/log/secure, switch sshd to backend = systemd and drop logpath (needs fail2ban systemd support)',
        'systemd journal のみで /var/log/auth.log や /var/log/secure がない場合、sshd を backend = systemd にして logpath を外します（systemd backend 対応の fail2ban が必要）',
        'Si el sistema solo tiene systemd journal sin /var/log/auth.log ni /var/log/secure, usa backend = systemd y quita logpath (requiere soporte systemd en fail2ban)',
      ],
  'Nginx 相关 Jail 需要 Nginx 日志位于 /var/log/nginx/error.log 与 /var/log/nginx/access.log，若自定义过路径请同步修改 logpath':
      <String>[
        'Nginx 相關 Jail 需要 Nginx 日誌位於 /var/log/nginx/error.log 與 /var/log/nginx/access.log，若自訂過路徑請同步修改 logpath',
        'Nginx jails expect logs at /var/log/nginx/error.log and access.log — adjust logpath if customized',
        'Nginx 系 Jail は /var/log/nginx/error.log と access.log を前提とします。カスタム時は logpath も変更してください',
        'Los jails de Nginx esperan logs en /var/log/nginx/error.log y access.log; ajusta logpath si los cambiaste',
      ],
  'filter 能否匹配取决于日志格式，建议先用 fail2ban-regex 测试，再重启 fail2ban，避免规则写了却不生效': <String>[
    'filter 能否匹配取決於日誌格式，建議先用 fail2ban-regex 測試，再重啟 fail2ban，避免規則寫了卻不生效',
    'Filter matching depends on log format — test with fail2ban-regex before restarting fail2ban',
    'filter の一致可否はログ形式次第です。fail2ban-regex で確認してから再起動してください',
    'Que el filtro coincida depende del formato de log; prueba con fail2ban-regex antes de reiniciar fail2ban',
  ],
  '部署前先校验语法再重启，使用测试 IP 验证封禁动作，避免误封自己': <String>[
    '部署前先校驗語法再重啟，使用測試 IP 驗證封禁動作，避免誤封自己',
    'Validate syntax before restarting and test with a dummy IP to avoid locking yourself out',
    '再起動前に構文を検証し、テスト IP でブロック動作を確認して自分を誤ブロックしないようにしてください',
    'Valida la sintaxis antes de reiniciar y prueba con una IP de prueba para no bloquearte a ti mismo',
  ],
  '最大失败次数 maxretry 偏低，正常用户输错密码也可能被误封': <String>[
    '最大失敗次數 maxretry 偏低，正常使用者輸錯密碼也可能被誤封',
    'maxretry is low — normal users may be banned for typos',
    'maxretry が低く、通常ユーザーでも入力ミスでブロックされる可能性があります',
    'maxretry es bajo; usuarios normales pueden ser bloqueados por un error de tecleo',
  ],
});

class Fail2banStrings {
  const Fail2banStrings(this.language);

  final AppLanguage language;

  static Fail2banStrings of(AppLanguage language) => Fail2banStrings(language);

  String _t(String zh) => _l.t(zh);
  String _tt(String zh, Map<String, String> vars) => _l.tt(zh, vars);

  String get banner =>
      _t('按 sshd / Nginx 等 Jail 与封禁策略生成 jail.local，附风险检查、验证与解封命令');
  String get presetsTitle => _t('场景预设');
  String presetLabel(Fail2banPreset p) => _t(p.label);
  String presetDesc(Fail2banPreset p) => _t(p.desc);
  String get globalTitle => _t('全局封禁策略');
  String get ignoreipLabel => _t('白名单 ignoreip（多个用空格或逗号分隔，支持 IP / CIDR）');
  String get bantimeLabel => _t('封禁时长 bantime');
  String get findtimeLabel => _t('检测窗口 findtime');
  String get maxretryLabel => _t('最大失败次数 maxretry');
  String get banactionLabel => _t('封禁动作 banaction');
  String get incrementLabel => _t('累进封禁（bantime.increment）');
  String get incrementDesc => _t('同一 IP 反复触发时自动递增封禁时长，需要 fail2ban ≥ 0.10');
  String get systemTitle => _t('系统与端口');
  String get sshLogLabel => _t('SSH 日志路径（按发行版）');
  String sshLogPresetLabel(SshLogPreset p) =>
      _t(kSshLogPresets.firstWhere((x) => x.value == p).label);
  String get sshPortLabel => _t('SSH 端口（ssh 或 22，自定义端口请填写实际端口）');
  String get webPortLabel => _t('Web 端口（Nginx Jail 使用）');
  String get jailsTitle => _t('启用 Jail');
  String get customJailsTitle => _t('自定义 Jail');
  String get customJailsDesc =>
      _t('需提前在 /etc/fail2ban/filter.d/ 下创建对应 filter，并确保日志文件存在');
  String get customJailsHint => _t('每行一个 Jail 名称（可用 # 注释）');
  String get errorsTitle => _t('配置有误');
  String get resultTitle => _t('生成的 fail2ban 配置');
  String get copyConfig => _t('复制配置');
  String get copyCommands => _t('复制命令');
  String get copied => _t('已复制');
  String get targetFile => _t('目标文件');
  String jailCount(int n) => _tt('启用 Jail {n} 个', <String, String>{'n': '$n'});
  String banTime(String v) => _tt('封禁时长 {v}', <String, String>{'v': v});
  String findRetry(String f, String r) =>
      _tt('检测窗口 / 失败次数 {f} / {r} 次', <String, String>{'f': f, 'r': r});
  String banAction(String a) => _tt('封禁动作 {a}', <String, String>{'a': a});
  String get riskTitle => _t('配置风险检查');
  String get riskLevelLabel => _t('风险等级');
  String get noRisk => _t('未发现明显风险。仍建议结合业务日志量观察误封情况，定期检查封禁列表，并保留可信管理网段白名单。');
  String get commandsTitle => _t('部署、验证与解封命令');
  String get jailRefTitle => _t('内置 Jail 参考');
  String get colJail => _t('Jail');
  String get colLogFile => _t('日志文件');
  String get colBehavior => _t('监测行为');
  String get colNote => _t('注意事项');
  String get tipsTitle => _t('部署与使用提示');
  String unitLabel(BreakTimeUnit u) => _t(u.localizedKey);
  String banActionDesc(BanAction a) =>
      _t(kBanActions.firstWhere((x) => x.value == a).desc);
  String banActionOptionLabel(BanAction a) => '${a.value}（${banActionDesc(a)}）';
  String jailLabel(JailDef j) => _t(j.label);
  String jailDesc(JailDef j) => _t(j.desc);
  String jailBehavior(JailDef j) => _t(j.behavior);
  String jailNote(JailDef j) => _t(j.note);
  String riskLabel(F2bRiskLevel level) => switch (level) {
    F2bRiskLevel.high => _t('高'),
    F2bRiskLevel.medium => _t('中'),
    F2bRiskLevel.low => _t('低'),
  };
  String errorText(String e) => _t(e);
  List<String> get tips => <String>[
    _t(
      'banaction 需与系统实际防火墙一致：iptables 用 iptables -L -n 验证，nftables 用 nft list ruleset，firewalld 用 firewall-cmd --list-all，ufw 用 ufw status',
    ),
    _t(
      '若系统只有 systemd journal 而没有 /var/log/auth.log 或 /var/log/secure，可将 sshd 段改为 backend = systemd 并移除 logpath（需要 fail2ban 支持 systemd backend）',
    ),
    _t(
      'Nginx 相关 Jail 需要 Nginx 日志位于 /var/log/nginx/error.log 与 /var/log/nginx/access.log，若自定义过路径请同步修改 logpath',
    ),
    _t('filter 能否匹配取决于日志格式，建议先用 fail2ban-regex 测试，再重启 fail2ban，避免规则写了却不生效'),
    _t('部署前先校验语法再重启，使用测试 IP 验证封禁动作，避免误封自己'),
  ];
}

Fail2banStrings get fail2banS => Fail2banStrings.of(appLanguage);
