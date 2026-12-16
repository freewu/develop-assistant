import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';

class IptablesStrings {
  IptablesStrings(this.language);

  final AppLanguage language;

  static IptablesStrings of(AppLanguage language) => IptablesStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '生成的命令仅作参考，请确认无误后在目标机器上执行（通常需要 root）。',
    '產生的命令僅作參考，請確認無誤後在目標機器上執行（通常需要 root）。',
    'Generated commands are for reference only — verify them before running on the target host (usually as root).',
    '生成されたコマンドは参考用です。実行前に必ず確認してください（通常 root が必要です）。',
    'Los comandos generados son solo de referencia; verifícalos antes de ejecutarlos (normalmente como root).',
  );

  String get tabSimple => _t('简单配置', '簡單設定', 'Simple', '簡単設定', 'Simple');
  String get tabGenerate => _t('生成', '產生', 'Generate', '生成', 'Generar');
  String get tabParse => _t('解析', '解析', 'Parse', '解析', 'Analizar');

  String get scene => _t('使用场景', '使用情境', 'Scenario', 'ユースケース', 'Escenario');
  String get sceneOpen =>
      _t('开放端口', '開放連接埠', 'Open port', 'ポート開放', 'Abrir puerto');
  String get sceneBlockIp =>
      _t('封禁 IP', '封鎖 IP', 'Block IP', 'IP ブロック', 'Bloquear IP');
  String get sceneBlockNet =>
      _t('封禁网段', '封鎖網段', 'Block subnet', 'サブネットブロック', 'Bloquear subred');
  String get sceneForward =>
      _t('端口转发', '連接埠轉發', 'Port forward', 'ポート転送', 'Redirigir puerto');

  String sceneHint(String scene) => switch (scene) {
    'open' => _t(
      '放行本机某个端口的入站访问（Web / SSH / 数据库等）',
      '放行本機某個連接埠的入站存取（Web / SSH / 資料庫等）',
      'Allow inbound traffic to one port on this host (web / SSH / database …)',
      'このホストの指定ポートへの受信を許可します（Web / SSH / データベースなど）',
      'Permite tráfico entrante a un puerto de este host (web / SSH / base de datos…)',
    ),
    'blockIp' => _t(
      '丢弃来自指定 IP 的入站流量，常用于封锁攻击源',
      '丟棄來自指定 IP 的入站流量，常用於封鎖攻擊來源',
      'Drop inbound traffic from one IP — useful to block an attacker',
      '指定 IP からの受信トラフィックを破棄します（攻撃元の遮断に便利）',
      'Descarta el tráfico entrante de una IP (útil para bloquear atacantes)',
    ),
    'blockNet' => _t(
      '丢弃来自指定网段（CIDR）的入站流量',
      '丟棄來自指定網段（CIDR）的入站流量',
      'Drop inbound traffic from a CIDR block',
      '指定 CIDR からの受信トラフィックを破棄します',
      'Descarta el tráfico entrante de un bloque CIDR',
    ),
    _ => _t(
      '把本机端口的流量转发到内网另一台机器（DNAT + 内核转发）',
      '把本機連接埠的流量轉發到內網另一台機器（DNAT + 核心轉發）',
      'Forward a local port to another internal host (DNAT + IP forwarding)',
      'ローカルポートのトラフィックを内部の別ホストへ転送します（DNAT + IP 転送）',
      'Redirige un puerto local a otro host interno (DNAT + reenvío IP)',
    ),
  };

  String get protocol => _t('协议', '協定', 'Protocol', 'プロトコル', 'Protocolo');
  String get port => _t('端口', '連接埠', 'Port', 'ポート', 'Puerto');
  String get sourceIp =>
      _t('来源 IP', '來源 IP', 'Source IP', '送信元 IP', 'IP de origen');
  String get sourceNet =>
      _t('来源网段', '來源網段', 'Source CIDR', '送信元 CIDR', 'CIDR de origen');
  String get targetIp =>
      _t('目标 IP', '目標 IP', 'Target IP', '転送先 IP', 'IP de destino');
  String get targetPort =>
      _t('目标端口', '目標連接埠', 'Target port', '転送先ポート', 'Puerto de destino');
  String get outIface =>
      _t('出口网卡', '出口網路卡', 'Out interface', '出力 IF', 'Interfaz de salida');
  String get comment => _t('备注', '備註', 'Comment', 'コメント', 'Comentario');
  String get reset => _t('重置', '重設', 'Reset', 'リセット', 'Restablecer');
  String get copy => _t('复制', '複製', 'Copy', 'コピー', 'Copiar');
  String get copyScript =>
      _t('复制脚本', '複製腳本', 'Copy script', 'スクリプトをコピー', 'Copiar script');
  String get applyCommands =>
      _t('生效指令', '生效指令', 'Apply commands', '適用コマンド', 'Comandos de aplicación');
  String get extraCommands => _t(
    '附加系统指令',
    '附加系統指令',
    'Extra system commands',
    '追加システムコマンド',
    'Comandos extra',
  );
  String get restoreLines => _t(
    'iptables-save 规则行',
    'iptables-save 規則行',
    'iptables-save rule lines',
    'iptables-save ルール行',
    'Líneas iptables-save',
  );
  String get viewCommands => _t(
    '查看与验证',
    '查看與驗證',
    'Inspect & verify',
    '確認コマンド',
    'Inspeccionar y verificar',
  );
  String get removeCommands => _t(
    '删除指令',
    '刪除指令',
    'Remove commands',
    '削除コマンド',
    'Comandos de eliminación',
  );
  String get persistCommands =>
      _t('保存与持久化', '儲存與持久化', 'Save & persist', '保存と永続化', 'Guardar y persistir');
  String get shellScript => _t(
    'Shell 脚本',
    'Shell 指令碼',
    'Shell script',
    'シェルスクリプト',
    'Script de shell',
  );

  String get table => _t('表', '表', 'Table', 'テーブル', 'Tabla');
  String get chain => _t('链', '鏈', 'Chain', 'チェーン', 'Cadena');
  String get operation => _t('操作', '操作', 'Operation', '操作', 'Operación');
  String get position => _t('插入位置', '插入位置', 'Position', '挿入位置', 'Posición');
  String get sourceAddr =>
      _t('源地址', '來源位址', 'Source address', '送信元アドレス', 'Dirección de origen');
  String get destAddr => _t(
    '目的地址',
    '目的位址',
    'Destination address',
    '宛先アドレス',
    'Dirección de destino',
  );
  String get inIface =>
      _t('入接口', '入介面', 'In interface', '入力 IF', 'Interfaz de entrada');
  String get sourcePort =>
      _t('源端口', '來源連接埠', 'Source port', '送信元ポート', 'Puerto de origen');
  String get destPort =>
      _t('目的端口', '目的連接埠', 'Destination port', '宛先ポート', 'Puerto de destino');
  String get states =>
      _t('连接状态', '連線狀態', 'Connection state', '接続状態', 'Estado de conexión');
  String get target => _t('动作', '動作', 'Target', 'ターゲット', 'Destino');
  String get limit => _t('限速', '限速', 'Rate limit', 'レート制限', 'Límite de tasa');
  String get limitBurst => _t('突发包数', '突發封包數', 'Burst', 'バースト', 'Ráfaga');
  String get icmpType =>
      _t('ICMP 类型', 'ICMP 類型', 'ICMP type', 'ICMP タイプ', 'Tipo ICMP');
  String get extraOptions =>
      _t('追加参数', '追加參數', 'Extra options', '追加オプション', 'Opciones extra');
  String get extraHint => _t(
    '附加的原样参数，会插在 -j 之前',
    '附加的原樣參數，會插在 -j 之前',
    'Raw options inserted before -j',
    '-j の前に挿入される生オプション',
    'Opciones sin procesar insertadas antes de -j',
  );
  String get targetArgs =>
      _t('动作参数', '動作參數', 'Target options', 'ターゲットオプション', 'Opciones de destino');
  String get logPrefix =>
      _t('日志前缀', '日誌前綴', 'Log prefix', 'ログ接頭辞', 'Prefijo de log');
  String get logLevel =>
      _t('日志级别', '日誌級別', 'Log level', 'ログレベル', 'Nivel de log');
  String get toDestination =>
      _t('转发到', '轉發到', 'To destination', '転送先', 'Destino');
  String get toSource => _t('源地址转换为', '來源位址轉換為', 'To source', '変換元', 'Origen');
  String get toPorts => _t('重定向端口', '重定向連接埠', 'To ports', '変換ポート', 'Puertos');
  String get setMark => _t('标记值', '標記值', 'Mark', 'マーク', 'Marca');
  String get rejectWith =>
      _t('拒绝方式', '拒絕方式', 'Reject with', '拒否方法', 'Rechazar con');
  String get generateCommand => _t('生成指令', '產生指令', 'Generate', '生成', 'Generar');

  String get ruleText =>
      _t('规则文本', '規則文字', 'Rule text', 'ルールテキスト', 'Texto de reglas');
  String get ruleTextHint => _t(
    '粘贴 iptables 命令或 iptables-save 输出，每行一条，例如:\niptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]',
    '貼上 iptables 命令或 iptables-save 輸出，每行一條，例如:\niptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]',
    'Paste iptables commands or iptables-save output, one rule per line, e.g.:\niptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]',
    'iptables コマンドまたは iptables-save の出力を 1 行 1 ルールで貼り付けてください。例:\niptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]',
    'Pega comandos iptables o salida de iptables-save, una regla por línea, p. ej.:\niptables -t nat -A PREROUTING -p tcp --dport 8080 -j REDIRECT --to-ports 80\n:INPUT DROP [0:0]',
  );
  String get sample => _t('示例', '範例', 'Sample', 'サンプル', 'Ejemplo');
  String get clear => _t('清空', '清空', 'Clear', 'クリア', 'Limpiar');
  String get parse => _t('解析', '解析', 'Parse', '解析', 'Analizar');
  String get copyTable =>
      _t('复制表格', '複製表格', 'Copy table', '表をコピー', 'Copiar tabla');
  String get parsedEmpty => _t(
    '解析后的规则会显示在这里',
    '解析後的規則會顯示在這裡',
    'Parsed rules will be shown here',
    '解析結果がここに表示されます',
    'Las reglas analizadas se mostrarán aquí',
  );
  String ruleCount(int n) =>
      _t('共 $n 条规则', '共 $n 條規則', '$n rule(s)', '$n 件のルール', '$n regla(s)');
  String unrecognized(int n) => _t(
    '以下 $n 行无法识别为 iptables 规则:',
    '以下 $n 行無法識別為 iptables 規則:',
    '$n line(s) could not be recognized as iptables rules:',
    '次の $n 行は iptables ルールとして認識できません:',
    '$n línea(s) no reconocidas como reglas iptables:',
  );
  String unknownOptions(int n) => _t(
    '$n 个未识别参数',
    '$n 個未識別參數',
    '$n unrecognized option(s)',
    '$n 個の未認識オプション',
    '$n opción(es) no reconocida(s)',
  );
  String get loadToGenerate => _t(
    '载入到生成',
    '載入到產生',
    'Load into Generate',
    '生成へ読み込み',
    'Cargar en Generar',
  );
  String get loaded => _t(
    '已载入到「生成」页签',
    '已載入到「產生」頁籤',
    'Loaded into the Generate tab',
    '「生成」タブに読み込みました',
    'Cargado en la pestaña Generar',
  );
  String get enterText => _t(
    '请先输入 iptables 规则文本',
    '請先輸入 iptables 規則文字',
    'Please enter iptables rule text first',
    '先に iptables ルールテキストを入力してください',
    'Introduce primero el texto de reglas iptables',
  );
  String get rawRule =>
      _t('原始规则', '原始規則', 'Raw rule', '元のルール', 'Regla original');
  String get index => _t('序号', '序號', '#', '番号', '#');
  String get matches => _t('匹配条件', '匹配條件', 'Matches', 'マッチ条件', 'Coincidencias');
  String get policyLabel => _t(
    '默认策略',
    '預設策略',
    'Default policy',
    'デフォルトポリシー',
    'Política predeterminada',
  );

  List<String> opNames() => <String>[
    _t('追加 (-A)', '附加 (-A)', 'Append (-A)', '追加 (-A)', 'Añadir (-A)'),
    _t('插入 (-I)', '插入 (-I)', 'Insert (-I)', '挿入 (-I)', 'Insertar (-I)'),
    _t('删除 (-D)', '刪除 (-D)', 'Delete (-D)', '削除 (-D)', 'Eliminar (-D)'),
    _t('策略 (-P)', '策略 (-P)', 'Policy (-P)', 'ポリシー (-P)', 'Política (-P)'),
    _t(
      '新建链 (-N)',
      '新建鏈 (-N)',
      'New chain (-N)',
      '新規チェーン (-N)',
      'Nueva cadena (-N)',
    ),
    _t('清空 (-F)', '清空 (-F)', 'Flush (-F)', 'フラッシュ (-F)', 'Vaciar (-F)'),
    _t(
      '删链 (-X)',
      '刪鏈 (-X)',
      'Delete chain (-X)',
      'チェーン削除 (-X)',
      'Borrar cadena (-X)',
    ),
    _t(
      '清零计数 (-Z)',
      '清零計數 (-Z)',
      'Zero (-Z)',
      'カウンタゼロ (-Z)',
      'Reiniciar contadores (-Z)',
    ),
  ];

  String error(String code) => switch (code) {
    'simple-port-required' => _t(
      '请输入端口',
      '請輸入連接埠',
      'Port is required',
      'ポートを入力してください',
      'El puerto es obligatorio',
    ),
    'simple-port-format' => _t(
      '端口格式不正确',
      '連接埠格式不正確',
      'Invalid port format',
      'ポート形式が不正です',
      'Formato de puerto no válido',
    ),
    'simple-ip-required' => _t(
      '请输入 IP 地址',
      '請輸入 IP 位址',
      'IP address is required',
      'IP アドレスを入力してください',
      'La dirección IP es obligatoria',
    ),
    'simple-ip-format' => _t(
      'IP 地址格式不正确',
      'IP 位址格式不正確',
      'Invalid IP address',
      'IP アドレスの形式が不正です',
      'Dirección IP no válida',
    ),
    'simple-net-required' => _t(
      '请输入网段',
      '請輸入網段',
      'CIDR block is required',
      'CIDR を入力してください',
      'El bloque CIDR es obligatorio',
    ),
    'simple-net-format' => _t(
      '网段格式不正确（如 192.168.1.0/24）',
      '網段格式不正確（如 192.168.1.0/24）',
      'Invalid CIDR block (e.g. 192.168.1.0/24)',
      'CIDR の形式が不正です（例: 192.168.1.0/24）',
      'Bloque CIDR no válido (p. ej. 192.168.1.0/24)',
    ),
    'simple-target-ip-required' => _t(
      '请输入目标 IP',
      '請輸入目標 IP',
      'Target IP is required',
      '転送先 IP を入力してください',
      'La IP de destino es obligatoria',
    ),
    'simple-target-ip-format' => _t(
      '目标 IP 格式不正确',
      '目標 IP 格式不正確',
      'Invalid target IP',
      '転送先 IP の形式が不正です',
      'IP de destino no válida',
    ),
    'simple-target-port-required' => _t(
      '请输入目标端口',
      '請輸入目標連接埠',
      'Target port is required',
      '転送先ポートを入力してください',
      'El puerto de destino es obligatorio',
    ),
    'simple-target-port-format' => _t(
      '目标端口格式不正确',
      '目標連接埠格式不正確',
      'Invalid target port',
      '転送先ポートの形式が不正です',
      'Puerto de destino no válido',
    ),
    'table' => _t(
      '表不能为空',
      '表不能為空',
      'Table is required',
      'テーブルは必須です',
      'La tabla es obligatoria',
    ),
    'chain' => _t(
      '链不能为空',
      '鏈不能為空',
      'Chain is required',
      'チェーンは必須です',
      'La cadena es obligatoria',
    ),
    'position' => _t(
      '插入 / 删除位置必须是数字',
      '插入 / 刪除位置必須是數字',
      'Insert/delete position must be a number',
      '挿入/削除位置は数字で指定してください',
      'La posición debe ser un número',
    ),
    'source' => _t(
      '源地址格式不正确',
      '來源位址格式不正確',
      'Invalid source address',
      '送信元アドレスの形式が不正です',
      'Dirección de origen no válida',
    ),
    'destination' => _t(
      '目的地址格式不正确',
      '目的位址格式不正確',
      'Invalid destination address',
      '宛先アドレスの形式が不正です',
      'Dirección de destino no válida',
    ),
    'sport' => _t(
      '源端口格式不正确',
      '來源連接埠格式不正確',
      'Invalid source port',
      '送信元ポートの形式が不正です',
      'Puerto de origen no válido',
    ),
    'dport' => _t(
      '目的端口格式不正确',
      '目的連接埠格式不正確',
      'Invalid destination port',
      '宛先ポートの形式が不正です',
      'Puerto de destino no válido',
    ),
    'port-proto' => _t(
      '端口匹配需要协议为 tcp / udp / sctp，或使用逗号列表（multiport）',
      '連接埠匹配需要協定為 tcp / udp / sctp，或使用逗號列表（multiport）',
      'Port matching needs protocol tcp/udp/sctp, or a comma list (multiport)',
      'ポート指定には tcp/udp/sctp プロトコル、またはカンマ区切り（multiport）が必要です',
      'La coincidencia de puertos requiere protocolo tcp/udp/sctp o una lista separada por comas (multiport)',
    ),
    'target' => _t(
      '请填写动作 (-j)',
      '請填寫動作 (-j)',
      'Target (-j) is required',
      'ターゲット (-j) を入力してください',
      'El destino (-j) es obligatorio',
    ),
    'policy' => _t(
      '默认策略只能是 ACCEPT 或 DROP',
      '預設策略只能是 ACCEPT 或 DROP',
      'Default policy must be ACCEPT or DROP',
      'デフォルトポリシーは ACCEPT または DROP のみです',
      'La política predeterminada debe ser ACCEPT o DROP',
    ),
    'reject-with' => _t(
      '拒绝方式取值不正确（如 icmp-port-unreachable / tcp-reset）',
      '拒絕方式取值不正確（如 icmp-port-unreachable / tcp-reset）',
      'Invalid reject-with value (e.g. icmp-port-unreachable / tcp-reset)',
      'reject-with の値が不正です（例: icmp-port-unreachable / tcp-reset）',
      'Valor reject-with no válido (p. ej. icmp-port-unreachable / tcp-reset)',
    ),
    'log-level' => _t(
      '日志级别必须是 0-7',
      '日誌級別必須是 0-7',
      'Log level must be 0-7',
      'ログレベルは 0〜7 で指定してください',
      'El nivel de log debe ser 0-7',
    ),
    'set-mark' => _t(
      '标记值格式不正确（如 0x1 或 1）',
      '標記值格式不正確（如 0x1 或 1）',
      'Invalid mark value (e.g. 0x1 or 1)',
      'マーク値の形式が不正です（例: 0x1 または 1）',
      'Valor de marca no válido (p. ej. 0x1 o 1)',
    ),
    'to-destination' => _t(
      '转发到地址格式不正确',
      '轉發到位址格式不正確',
      'Invalid to-destination address',
      '転送先アドレスの形式が不正です',
      'Dirección to-destination no válida',
    ),
    'to-source' => _t(
      '源地址转换格式不正确',
      '來源位址轉換格式不正確',
      'Invalid to-source address',
      '変換元アドレスの形式が不正です',
      'Dirección to-source no válida',
    ),
    'to-ports' => _t(
      '重定向端口必须是端口或端口区间',
      '重定向連接埠必須是連接埠或連接埠區間',
      'To-ports must be a port or port range',
      '変換ポートはポートまたは範囲で指定してください',
      'to-ports debe ser un puerto o un rango',
    ),
    'limit' => _t(
      '限速格式不正确（如 10/min）',
      '限速格式不正確（如 10/min）',
      'Invalid rate limit format (e.g. 10/min)',
      'レート制限の形式が不正です（例: 10/min）',
      'Formato de límite de tasa no válido (p. ej. 10/min)',
    ),
    'limit-burst' => _t(
      '突发包数必须是数字',
      '突發封包數必須是數字',
      'Burst must be a number',
      'バーストは数字で指定してください',
      'La ráfaga debe ser un número',
    ),
    'comment' => _t(
      '备注不能超过 256 个字符',
      '備註不能超過 256 個字元',
      'Comment cannot exceed 256 characters',
      'コメントは 256 文字以内で入力してください',
      'El comentario no puede superar 256 caracteres',
    ),
    'log-prefix' => _t(
      '日志前缀不能超过 29 个字符',
      '日誌前綴不能超過 29 個字元',
      'Log prefix cannot exceed 29 characters',
      'ログ接頭辞は 29 文字以内で入力してください',
      'El prefijo de log no puede superar 29 caracteres',
    ),
    _ => code,
  };

  String warning(String code) => switch (code) {
    'insert-first' => _t(
      '未填插入位置，将插入到链首（位置 1）',
      '未填插入位置，將插入到鏈首（位置 1）',
      'No position given — the rule is inserted at the top of the chain (position 1)',
      '位置未指定のためチェーン先頭（位置 1）に挿入されます',
      'Sin posición: la regla se inserta al inicio de la cadena (posición 1)',
    ),
    'append-last' => _t(
      '追加规则会放在链末尾，若前面已有 DROP 规则可能不生效',
      '附加規則會放在鏈末尾，若前面已有 DROP 規則可能不生效',
      'Appended rules go to the end of the chain and may be shadowed by an earlier DROP',
      '追加ルールはチェーン末尾に置かれるため、前の DROP に隠れる場合があります',
      'Las reglas añadidas van al final de la cadena y pueden quedar ocultas por un DROP anterior',
    ),
    'forward' => _t(
      'NAT 转发需要开启内核转发（net.ipv4.ip_forward=1）',
      'NAT 轉發需要開啟核心轉發（net.ipv4.ip_forward=1）',
      'NAT forwarding requires net.ipv4.ip_forward=1',
      'NAT 転送には net.ipv4.ip_forward=1 が必要です',
      'El reenvío NAT requiere net.ipv4.ip_forward=1',
    ),
    'custom-chain-table' => _t(
      '清空 / 删除链只在对应表内生效，请确认表名',
      '清空 / 刪除鏈只在對應表內生效，請確認表名',
      'Flushing/deleting chains only affects the selected table — double-check the table name',
      'チェーンのフラッシュ/削除は選択したテーブル内でのみ有効です。テーブル名を確認してください',
      'Vaciar/eliminar cadenas solo afecta a la tabla seleccionada; verifica el nombre de la tabla',
    ),
    'simple-open-established' => _t(
      '若 INPUT 默认策略为 DROP，还需放行 ESTABLISHED,RELATED 连接，否则现有连接会中断',
      '若 INPUT 預設策略為 DROP，還需放行 ESTABLISHED,RELATED 連線，否則現有連線會中斷',
      'If INPUT defaults to DROP, also allow ESTABLISHED,RELATED or existing connections will drop',
      'INPUT の既定が DROP の場合、ESTABLISHED,RELATED も許可しないと既存接続が切れます',
      'Si INPUT es DROP por defecto, permite también ESTABLISHED,RELATED o se cortarán las conexiones',
    ),
    'simple-open-ssh' => _t(
      '放行 22 端口时请先确认规则已生效再断开当前连接（可用 screen / nohup 执行）',
      '放行 22 連接埠時請先確認規則已生效再斷開目前連線（可用 screen / nohup 執行）',
      'Before disconnecting, confirm the SSH allow rule took effect (run via screen / nohup)',
      '22 番ポート許可時は、ルール適用を確認してから切断してください（screen / nohup を推奨）',
      'Antes de desconectar, confirma que la regla SSH surtió efecto (usa screen / nohup)',
    ),
    'simple-block-existing' => _t(
      '追加到链末尾，若前面已有 ACCEPT 规则可能不生效',
      '附加到鏈末尾，若前面已有 ACCEPT 規則可能不生效',
      'Appended rule may be shadowed by an earlier ACCEPT',
      '末尾追加のため、前の ACCEPT に隠れる場合があります',
      'La regla añadida puede quedar oculta por un ACCEPT anterior',
    ),
    'simple-block-inbound' => _t(
      '本工具只封禁入方向（INPUT），需要限制出方向请用「生成」页签',
      '本工具只封鎖入方向（INPUT），需要限制出方向請用「產生」頁籤',
      'Only blocks inbound (INPUT); use the Generate tab to restrict outbound traffic',
      '受信方向（INPUT）のみをブロックします。送信の制限は「生成」タブを使用してください',
      'Solo bloquea entrante (INPUT); usa la pestaña Generar para restringir saliente',
    ),
    'simple-forward-iface' => _t(
      '出口网卡为空，MASQUERADE 仍会生成但可能无法工作',
      '出口網路卡為空，MASQUERADE 仍會產生但可能無法工作',
      'Out interface is empty; MASQUERADE is still generated but may not work',
      '出力 IF が空です。MASQUERADE は生成されますが動作しない可能性があります',
      'La interfaz de salida está vacía; MASQUERADE se genera pero puede no funcionar',
    ),
    _ => code,
  };
}

IptablesStrings get ips => IptablesStrings.of(appLanguage);
