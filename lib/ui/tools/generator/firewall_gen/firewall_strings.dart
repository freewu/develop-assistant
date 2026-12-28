import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../ops_l10n.dart';
import 'firewall_core.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '开启': <String>['開啟', 'On', 'オン', 'Activado'],
  '防火墙规则生成器（iptables / nftables）': <String>[
    '防火牆規則產生器（iptables / nftables）',
    'Firewall rule generator (iptables / nftables)',
    'ファイアウォールルール生成（iptables / nftables）',
    'Generador de reglas de firewall (iptables / nftables)',
  ],
  '按默认策略、SSH 限速与放行规则生成可直接执行的防火墙脚本，附风险检查与持久化命令': <String>[
    '按預設策略、SSH 限速與放行規則產生可直接執行的防火牆腳本，附風險檢查與持久化指令',
    'Generate ready-to-run firewall scripts from default policy, SSH rate limiting and allow rules, with risk checks and persistence commands',
    '既定ポリシー、SSH レート制限、許可ルールから実行可能なファイアウォールスクリプトを生成。リスク検査と永続化コマンド付き',
    'Genera scripts de firewall listos para ejecutar según la política por defecto, límite SSH y reglas de permiso, con riesgos y persistencia',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シーンプリセット', 'Preajustes'],
  '基础 Web 服务器': <String>[
    '基礎 Web 伺服器',
    'Basic web server',
    '基本 Web サーバー',
    'Servidor web básico',
  ],
  'DROP 默认策略，放行 SSH + HTTP/HTTPS，开启 SSH 限速与丢弃日志': <String>[
    'DROP 預設策略，放行 SSH + HTTP/HTTPS，開啟 SSH 限速與丟棄日誌',
    'DROP default policy, allow SSH + HTTP/HTTPS, SSH rate limit and drop logging',
    'DROP 既定ポリシー、SSH + HTTP/HTTPS 許可、SSH 制限と破棄ログ有効',
    'Política DROP, permite SSH + HTTP/HTTPS, límite SSH y registro de descartes',
  ],
  '数据库服务器（仅内网访问）': <String>[
    '資料庫伺服器（僅內網存取）',
    'Database server (internal only)',
    'データベースサーバー（社内のみ）',
    'Servidor de base de datos (solo red interna)',
  ],
  'SSH + 3306 仅放行内网网段，不开 ICMP': <String>[
    'SSH + 3306 僅放行內網網段，不開 ICMP',
    'SSH + 3306 from internal ranges only, no ICMP',
    'SSH + 3306 は社内ネットワークのみ許可、ICMP 無効',
    'SSH + 3306 solo desde rangos internos, sin ICMP',
  ],
  '仅 SSH 管理': <String>['僅 SSH 管理', 'SSH management only', 'SSH 管理のみ', 'Solo gestión SSH'],
  '最小暴露面：只放行 SSH 与回环，开启限速': <String>[
    '最小暴露面：只放行 SSH 與回環，開啟限速',
    'Minimal exposure: only SSH and loopback, rate limited',
    '最小露出：SSH とループバックのみ許可、レート制限有効',
    'Exposición mínima: solo SSH y loopback, con límite',
  ],
  '宽松策略（不建议生产使用）': <String>[
    '寬鬆策略（不建議生產使用）',
    'Permissive policy (not for production)',
    '緩いポリシー（本番非推奨）',
    'Política permisiva (no para producción)',
  ],
  '默认 ACCEPT、关闭 SSH 限速，用于对比或临时排障': <String>[
    '預設 ACCEPT、關閉 SSH 限速，用於對比或臨時排障',
    'Default ACCEPT, SSH rate limit off — for comparison or temporary debugging',
    '既定 ACCEPT、SSH 制限オフ。比較や一時的な調査用',
    'ACCEPT por defecto, límite SSH desactivado, para comparar o depurar',
  ],
  '防火墙类型与默认策略': <String>[
    '防火牆類型與預設策略',
    'Firewall type & default policy',
    'ファイアウォール種別と既定ポリシー',
    'Tipo de firewall y política por defecto',
  ],
  '防火墙后端': <String>['防火牆後端', 'Firewall backend', 'ファイアウォールバックエンド', 'Backend de firewall'],
  '默认入站策略': <String>['預設入站策略', 'Default inbound policy', '既定の受信ポリシー', 'Política de entrada por defecto'],
  'DROP（默认拒绝，推荐）': <String>[
    'DROP（預設拒絕，推薦）',
    'DROP (deny by default, recommended)',
    'DROP（既定で拒否、推奨）',
    'DROP (denegar por defecto, recomendado)',
  ],
  'ACCEPT（默认放行，风险高）': <String>[
    'ACCEPT（預設放行，風險高）',
    'ACCEPT (allow by default, risky)',
    'ACCEPT（既定で許可、高リスク）',
    'ACCEPT (permitir por defecto, riesgoso)',
  ],
  'SSH 端口': <String>['SSH 連接埠', 'SSH port', 'SSH ポート', 'Puerto SSH'],
  'SSH 防爆破限速（次/分钟/单 IP）': <String>[
    'SSH 防爆破限速（次/分鐘/單一 IP）',
    'SSH brute-force rate limit (per minute per IP)',
    'SSH ブルートフォース制限（回/分/IP）',
    'Límite anti fuerza bruta SSH (por minuto por IP)',
  ],
  '允许 ICMP（ping）': <String>['允許 ICMP（ping）', 'Allow ICMP (ping)', 'ICMP（ping）を許可', 'Permitir ICMP (ping)'],
  '记录被丢弃的包（LOG）': <String>[
    '記錄被丟棄的封包（LOG）',
    'Log dropped packets (LOG)',
    '破棄パケットを記録（LOG）',
    'Registrar paquetes descartados (LOG)',
  ],
  '放行回环流量（lo）': <String>['放行回環流量（lo）', 'Allow loopback (lo)', 'ループバックを許可（lo）', 'Permitir loopback (lo)'],
  '放行已建立连接（ESTABLISHED,RELATED）': <String>[
    '放行已建立連線（ESTABLISHED,RELATED）',
    'Allow established connections (ESTABLISHED,RELATED)',
    '確立済み接続を許可（ESTABLISHED,RELATED）',
    'Permitir conexiones establecidas (ESTABLISHED,RELATED)',
  ],
  '放行规则': <String>['放行規則', 'Allow rules', '許可ルール', 'Reglas de permiso'],
  '新增规则': <String>['新增規則', 'Add rule', 'ルールを追加', 'Añadir regla'],
  '暂无放行规则（仅保留 SSH）': <String>[
    '暫無放行規則（僅保留 SSH）',
    'No allow rules (SSH only)',
    '許可ルールなし（SSH のみ）',
    'Sin reglas de permiso (solo SSH)',
  ],
  '端口 / 范围': <String>['連接埠 / 範圍', 'Port / range', 'ポート / 範囲', 'Puerto / rango'],
  '如 80 或 8000-8100,8080': <String>[
    '如 80 或 8000-8100,8080',
    'e.g. 80 or 8000-8100,8080',
    '例：80 または 8000-8100,8080',
    'p. ej. 80 o 8000-8100,8080',
  ],
  '协议': <String>['協定', 'Protocol', 'プロトコル', 'Protocolo'],
  '来源（留空=任意）': <String>['來源（留空=任意）', 'Source (empty = any)', '送信元（空=任意）', 'Origen (vacío = cualquiera)'],
  '来源地址': <String>['來源位址', 'Source address', '送信元アドレス', 'Dirección de origen'],
  '备注': <String>['備註', 'Note', 'メモ', 'Nota'],
  '如 HTTP / 内网数据库': <String>[
    '如 HTTP / 內網資料庫',
    'e.g. HTTP / internal database',
    '例：HTTP / 社内データベース',
    'p. ej. HTTP / base de datos interna',
  ],
  '操作': <String>['操作', 'Actions', '操作', 'Acciones'],
  '删除': <String>['刪除', 'Delete', '削除', 'Eliminar'],
  '参数有误': <String>['參數有誤', 'Invalid parameters', 'パラメータが不正です', 'Parámetros no válidos'],
  '生成的 {b} 脚本': <String>['產生的 {b} 腳本', 'Generated {b} script', '生成された {b} スクリプト', 'Script {b} generado'],
  '复制脚本': <String>['複製腳本', 'Copy script', 'スクリプトをコピー', 'Copiar script'],
  '默认策略': <String>['預設策略', 'Default policy', '既定ポリシー', 'Política por defecto'],
  '放行规则 {n} 条 + SSH {p}': <String>[
    '放行規則 {n} 條 + SSH {p}',
    '{n} allow rules + SSH {p}',
    '許可ルール {n} 件 + SSH {p}',
    '{n} reglas de permiso + SSH {p}',
  ],
  'SSH 限速 {r} 次/分钟': <String>[
    'SSH 限速 {r} 次/分鐘',
    'SSH limit {r}/min',
    'SSH 制限 {r} 回/分',
    'Límite SSH {r}/min',
  ],
  'SSH 未限速': <String>['SSH 未限速', 'SSH not rate limited', 'SSH 制限なし', 'SSH sin límite'],
  '验证与持久化命令': <String>[
    '驗證與持久化指令',
    'Verify & persistence commands',
    '検証と永続化コマンド',
    'Comandos de verificación y persistencia',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '规则风险检查': <String>['規則風險檢查', 'Rule risk checks', 'ルールのリスク検査', 'Comprobación de riesgos'],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '未发现明显风险。': <String>[
    '未發現明顯風險。',
    'No obvious risks.',
    '明らかなリスクは見つかりません。',
    'Sin riesgos evidentes.',
  ],
  '部署与使用提示': <String>['部署與使用提示', 'Deployment tips', '配置のヒント', 'Consejos de despliegue'],
  'TCP + UDP': <String>['TCP + UDP', 'TCP + UDP', 'TCP + UDP', 'TCP + UDP'],
  'ICMP': <String>['ICMP', 'ICMP', 'ICMP', 'ICMP'],
  '全部协议': <String>['全部協定', 'All protocols', 'すべてのプロトコル', 'Todos los protocolos'],
  '规则顺序会影响匹配结果：默认策略 DROP 时先放行回环与已建立连接，再放行 SSH 与业务端口，最后丢弃其余流量': <String>[
    '規則順序會影響匹配結果：預設策略 DROP 時先放行回環與已建立連線，再放行 SSH 與業務連接埠，最後丟棄其餘流量',
    'Rule order matters: with DROP, loopback and established connections are allowed first, then SSH and service ports, then everything else dropped',
    'ルール順序で結果が変わります：DROP ではループバックと確立済み接続、SSH と業務ポートを許可し、最後に残りを破棄します',
    'El orden importa: con DROP se permite loopback y conexiones establecidas, luego SSH y puertos de servicio, y se descarta el resto',
  ],
  '执行前请确认当前会话有控制台 / VNC 兜底，避免规则误阻断 SSH 后无法登录': <String>[
    '執行前請確認目前工作階段有主控台 / VNC 備援，避免規則誤阻斷 SSH 後無法登入',
    'Ensure console/VNC access before running, so a mistaken rule cannot lock you out of SSH',
    '実行前にコンソール / VNC の予備経路を確保し、SSH を誤って遮断しないようにしてください',
    'Asegúrate de tener consola / VNC antes de ejecutar para no quedarte sin SSH',
  ],
  'iptables 脚本需保存为 firewall.sh 并 chmod +x 后以 sudo 执行；nftables 脚本需保存为 ruleset.nft 并用 sudo nft -f 加载': <String>[
    'iptables 腳本需存為 firewall.sh 並 chmod +x 後以 sudo 執行；nftables 腳本需存為 ruleset.nft 並用 sudo nft -f 載入',
    'Save the iptables script as firewall.sh, chmod +x and run with sudo; save the nftables script as ruleset.nft and load with sudo nft -f',
    'iptables は firewall.sh に保存し chmod +x して sudo で実行。nftables は ruleset.nft に保存し sudo nft -f で読み込みます',
    'Guarda el script iptables como firewall.sh, chmod +x y ejecuta con sudo; el de nftables como ruleset.nft y carga con sudo nft -f',
  ],
  'iptables 的 multiport 单条规则最多支持 15 个端口，超过请拆分规则': <String>[
    'iptables 的 multiport 單條規則最多支援 15 個連接埠，超過請拆分規則',
    'iptables multiport supports at most 15 ports per rule — split rules if you have more',
    'iptables multiport は 1 ルール最大 15 ポートまで。超える場合は分割してください',
    'iptables multiport admite como máximo 15 puertos por regla; divide la regla si son más',
  ],
  'SSH 限速基于源地址计数（60 秒窗口），生产环境可配合 fail2ban 做长期封禁': <String>[
    'SSH 限速基於來源位址計數（60 秒視窗），生產環境可搭配 fail2ban 做長期封禁',
    'SSH rate limiting counts per source address over 60s; combine with fail2ban for longer bans in production',
    'SSH 制限は送信元ごとに 60 秒窓で計数。本番では fail2ban と併用して長期ブロックを',
    'El límite SSH cuenta por origen en ventanas de 60 s; combina con fail2ban para bloqueos largos en producción',
  ],
  '规则未包含 forward 链细节（nftables 默认丢弃转发，iptables 仅设置默认策略 DROP），路由/容器场景请另行评估': <String>[
    '規則未包含 forward 鏈細節（nftables 預設丟棄轉發，iptables 僅設定預設策略 DROP），路由/容器情境請另行評估',
    'Forward chain is only given a default DROP policy — review separately for routing/container hosts',
    'forward チェーンの詳細は含みません（nftables は転送を既定で破棄、iptables は既定ポリシー DROP のみ）。ルーティング / コンテナでは別途検討してください',
    'La cadena forward solo tiene política DROP por defecto; revísala aparte en hosts con enrutamiento o contenedores',
  ],
  '默认策略为 ACCEPT：未匹配流量全部放行，防火墙几乎不起拦截作用': <String>[
    '預設策略為 ACCEPT：未匹配流量全部放行，防火牆幾乎不起攔截作用',
    'Default policy is ACCEPT: unmatched traffic is allowed — the firewall barely blocks anything',
    '既定ポリシーが ACCEPT：未一致の通信はすべて許可され、ファイアウォールはほとんど機能しません',
    'Política ACCEPT: todo el tráfico no coincidente se permite, el firewall casi no bloquea',
  ],
  '未开启 SSH 限速：SSH 端口暴露时更容易被暴力破解': <String>[
    '未開啟 SSH 限速：SSH 連接埠暴露時更容易被暴力破解',
    'SSH rate limiting is off: exposed SSH is easier to brute-force',
    'SSH 制限が無効：SSH ポートが公開されていると総当たり攻撃を受けやすくなります',
    'Límite SSH desactivado: un SSH expuesto es más fácil de atacar por fuerza bruta',
  ],
  'SSH 限速阈值较宽松，防爆破效果有限': <String>[
    'SSH 限速閾值較寬鬆，防爆破效果有限',
    'SSH rate limit is loose; brute-force protection is limited',
    'SSH 制限の閾値が緩く、ブルートフォース対策の効果は限定的です',
    'El límite SSH es permisivo; la protección contra fuerza bruta es limitada',
  ],
  '未开启丢弃包日志，排障时看不到被拦截的流量': <String>[
    '未開啟丟棄封包日誌，排障時看不到被攔截的流量',
    'Drop logging is off: you cannot see blocked traffic when troubleshooting',
    '破棄ログが無効：障害調査時に遮断された通信を確認できません',
    'Sin registro de descartes: no verás el tráfico bloqueado al depurar',
  ],
  '未放行回环流量可能导致本机服务访问 127.0.0.1 失败': <String>[
    '未放行回環流量可能導致本機服務存取 127.0.0.1 失敗',
    'Without loopback allowed, local services may fail to reach 127.0.0.1',
    'ループバックを許可しないと、ローカルサービスが 127.0.0.1 に接続できない場合があります',
    'Sin loopback permitido, los servicios locales pueden fallar al acceder a 127.0.0.1',
  ],
  '未放行已建立连接可能导致响应包被拦截、业务异常': <String>[
    '未放行已建立連線可能導致回應封包被攔截、業務異常',
    'Without established connections allowed, return packets may be dropped',
    '確立済み接続を許可しないと、応答パケットが遮断され業務に影響する可能性があります',
    'Sin conexiones establecidas permitidas, los paquetes de respuesta pueden descartarse',
  ],
  '放行规则中包含 SSH 端口且对任意来源开放，建议限制来源网段': <String>[
    '放行規則中包含 SSH 連接埠且對任意來源開放，建議限制來源網段',
    'An allow rule opens the SSH port to any source — consider restricting source ranges',
    '許可ルールで SSH ポートが任意の送信元に開放されています。送信元範囲を制限してください',
    'Una regla abre el puerto SSH a cualquier origen; restringe los rangos de origen',
  ],
  '数据库端口 3306 对任意来源开放，建议限制为内网网段': <String>[
    '資料庫連接埠 3306 對任意來源開放，建議限制為內網網段',
    'Database port 3306 is open to any source — restrict it to internal ranges',
    'データベースポート 3306 が任意の送信元に開放されています。社内範囲に制限してください',
    'El puerto de base de datos 3306 está abierto a cualquier origen; restringe a rangos internos',
  ],
  '除 SSH 外未配置其他放行规则，请确认业务端口是否需要放行': <String>[
    '除 SSH 外未設定其他放行規則，請確認業務連接埠是否需要放行',
    'No allow rules besides SSH — check whether service ports need opening',
    'SSH 以外の許可ルールがありません。業務ポートの開放が必要か確認してください',
    'No hay reglas aparte de SSH; comprueba si los puertos de servicio necesitan abrirse',
  ],
  '未允许 ICMP：ping 不可达可能影响网络连通性排查': <String>[
    '未允許 ICMP：ping 不可達可能影響網路連通性排查',
    'ICMP is not allowed: ping being unreachable may hamper network troubleshooting',
    'ICMP を許可していません。ping 不通だと疎通調査に支障が出る場合があります',
    'ICMP no permitido: que ping no responda puede dificultar el diagnóstico de red',
  ],
  'SSH 端口必须是 1-65535 的整数': <String>[
    'SSH 連接埠必須是 1-65535 的整數',
    'SSH port must be an integer between 1 and 65535',
    'SSH ポートは 1〜65535 の整数である必要があります',
    'El puerto SSH debe ser un entero entre 1 y 65535',
  ],
  'SSH 限速需在 1-600 次/分钟之间': <String>[
    'SSH 限速需在 1-600 次/分鐘之間',
    'SSH rate limit must be between 1 and 600 per minute',
    'SSH 制限は 1〜600 回/分の範囲である必要があります',
    'El límite SSH debe estar entre 1 y 600 por minuto',
  ],
  '端口格式无效（需 1-65535，可用逗号分隔或 start-end 范围）': <String>[
    '連接埠格式無效（需 1-65535，可用逗號分隔或 start-end 範圍）',
    'Invalid port (1-65535; use commas or start-end ranges)',
    'ポート形式が不正です（1〜65535、カンマ区切りまたは start-end 範囲）',
    'Puerto no válido (1-65535; usa comas o rangos inicio-fin)',
  ],
  '来源地址格式无效（留空或 any 表示任意来源，支持 IP / CIDR）': <String>[
    '來源位址格式無效（留空或 any 表示任意來源，支援 IP / CIDR）',
    'Invalid source address (empty or any means all; IP / CIDR supported)',
    '送信元アドレスの形式が不正です（空または any で任意、IP / CIDR 対応）',
    'Dirección de origen no válida (vacío o any = cualquiera; admite IP / CIDR)',
  ],
  '备注不能包含换行': <String>[
    '備註不能包含換行',
    'Note cannot contain newlines',
    'メモに改行は使えません',
    'La nota no puede contener saltos de línea',
  ],
});

class FirewallStrings {
  const FirewallStrings(this.language);

  final AppLanguage language;

  static FirewallStrings of(AppLanguage language) => FirewallStrings(language);

  String _t(String zh) => _l.t(zh);
  String _tt(String zh, Map<String, String> vars) => _l.tt(zh, vars);

  String get banner => _t('按默认策略、SSH 限速与放行规则生成可直接执行的防火墙脚本，附风险检查与持久化命令');
  String get presetsTitle => _t('场景预设');
  String presetLabel(FirewallPreset p) => _t(p.label);
  String presetDesc(FirewallPreset p) => _t(p.desc);
  String get backendTitle => _t('防火墙类型与默认策略');
  String get backendLabel => _t('防火墙后端');
  String get defaultPolicy => _t('默认入站策略');
  String policyLabel(DefaultPolicy p) =>
      p == DefaultPolicy.drop ? _t('DROP（默认拒绝，推荐）') : _t('ACCEPT（默认放行，风险高）');
  String get sshPort => _t('SSH 端口');
  String get sshRate => _t('SSH 防爆破限速（次/分钟/单 IP）');
  String get enable => _t('开启');
  String get allowIcmp => _t('允许 ICMP（ping）');
  String get logDropped => _t('记录被丢弃的包（LOG）');
  String get loopback => _t('放行回环流量（lo）');
  String get established => _t('放行已建立连接（ESTABLISHED,RELATED）');
  String get rulesTitle => _t('放行规则');
  String get addRule => _t('新增规则');
  String get noRules => _t('暂无放行规则（仅保留 SSH）');
  String get colPort => _t('端口 / 范围');
  String get portHint => _t('如 80 或 8000-8100,8080');
  String get colProtocol => _t('协议');
  String get colSource => _t('来源（留空=任意）');
  String get colNote => _t('备注');
  String get noteHint => _t('如 HTTP / 内网数据库');
  String get colAction => _t('操作');
  String get delete => _t('删除');
  String get errorsTitle => _t('参数有误');
  String resultTitle(String backend) => _tt('生成的 {b} 脚本', <String, String>{'b': backend});
  String get copyScript => _t('复制脚本');
  String get copied => _t('已复制');
  String get copyCommands => _t('复制命令');
  String get summaryDefaultPolicy => _t('默认策略');
  String summaryRules(int n, String ssh) =>
      _tt('放行规则 {n} 条 + SSH {p}', <String, String>{'n': '$n', 'p': ssh});
  String summaryRate(double r) =>
      _tt('SSH 限速 {r} 次/分钟', <String, String>{'r': '${r.round()}'});
  String get summaryNoRate => _t('SSH 未限速');
  String get persistTitle => _t('验证与持久化命令');
  String get riskTitle => _t('规则风险检查');
  String get riskLevel => _t('风险等级');
  String get noRisk => _t('未发现明显风险。');
  String get tipsTitle => _t('部署与使用提示');
  String protocolLabel(RuleProtocol p) => _t(kProtocolLabels[p] ?? '全部协议');
  String riskLabel(FirewallRiskLevel level) => switch (level) {
    FirewallRiskLevel.high => _t('高'),
    FirewallRiskLevel.medium => _t('中'),
    FirewallRiskLevel.low => _t('低'),
  };
  String riskText(FirewallRisk r) => r.text.contains('「') ? _tDynamic(r.text) : _t(r.text);
  String _tDynamic(String text) {
    if (language == AppLanguage.zhHans) return text;
    final m = RegExp(r'^放行规则「(.+)」允许任意来源的全部协议，等于开放所有端口$').firstMatch(text);
    if (m != null) {
      final name = m.group(1)!;
      return switch (language) {
        AppLanguage.zhHant => '放行規則「$name」允許任意來源的全部協定，等於開放所有連接埠',
        AppLanguage.en => 'Rule "$name" allows all protocols from any source — equivalent to opening every port',
        AppLanguage.ja => 'ルール「$name」は任意の送信元にすべてのプロトコルを許可しており、全ポート開放と同等です',
        AppLanguage.es => 'La regla "$name" permite todos los protocolos desde cualquier origen, equivale a abrir todos los puertos',
        _ => text,
      };
    }
    return _t(text);
  }

  String errorText(String e) {
    final m = RegExp(r'^第 (\d+) 条规则(.*)$').firstMatch(e);
    if (m == null) return _t(e);
    final n = m.group(1)!;
    final rest = _t(m.group(2)!);
    return switch (language) {
      AppLanguage.zhHans => '第 $n 条规则$rest',
      AppLanguage.zhHant => '第 $n 條規則$rest',
      AppLanguage.en => 'Rule $n: $rest',
      AppLanguage.ja => 'ルール $n：$rest',
      AppLanguage.es => 'Regla $n: $rest',
    };
  }

  List<String> get tips => <String>[
    _t('规则顺序会影响匹配结果：默认策略 DROP 时先放行回环与已建立连接，再放行 SSH 与业务端口，最后丢弃其余流量'),
    _t('执行前请确认当前会话有控制台 / VNC 兜底，避免规则误阻断 SSH 后无法登录'),
    _t('iptables 脚本需保存为 firewall.sh 并 chmod +x 后以 sudo 执行；nftables 脚本需保存为 ruleset.nft 并用 sudo nft -f 加载'),
    _t('iptables 的 multiport 单条规则最多支持 15 个端口，超过请拆分规则'),
    _t('SSH 限速基于源地址计数（60 秒窗口），生产环境可配合 fail2ban 做长期封禁'),
    _t('规则未包含 forward 链细节（nftables 默认丢弃转发，iptables 仅设置默认策略 DROP），路由/容器场景请另行评估'),
  ];
}

FirewallStrings get firewallS => FirewallStrings.of(appLanguage);
