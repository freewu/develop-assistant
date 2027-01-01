import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'ss_netstat_parser_core.dart';
import 'ss_netstat_parser_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '粘贴 ss 或 netstat 输出，解析监听端口、连接状态与进程归属，标出暴露风险与异常连接': <String>[
    '貼上 ss 或 netstat 輸出，解析監聽連接埠、連線狀態與行程歸屬，標出暴露風險與異常連線',
    'Paste ss or netstat output to parse listening ports, connection states and process ownership, highlighting exposure risks and abnormal connections',
    'ss または netstat の出力を貼り付けて、待ち受けポート・接続状態・プロセスを解析し、露出リスクと異常な接続を検出します',
    'Pega la salida de ss o netstat para analizar puertos en escucha, estados de conexión y procesos, y marcar riesgos de exposición y conexiones anómalas',
  ],
  '粘贴 ss / netstat 输出': <String>[
    '貼上 ss / netstat 輸出',
    'Paste ss / netstat output',
    'ss / netstat の出力を貼り付け',
    'Pega la salida de ss / netstat',
  ],
  'ss 示例': <String>['ss 範例', 'ss sample', 'ss のサンプル', 'Ejemplo ss'],
  'netstat 示例': <String>[
    'netstat 範例',
    'netstat sample',
    'netstat のサンプル',
    'Ejemplo netstat',
  ],
  '清空': <String>['清空', 'Clear', 'クリア', 'Limpiar'],
  '支持 ss -tulnp、ss -antp、netstat -tunlp、netstat -antup 与 Windows netstat -ano；采集时加 -n 保留数字地址与端口。':
      <String>[
        '支援 ss -tulnp、ss -antp、netstat -tunlp、netstat -antup 與 Windows netstat -ano；擷取時加 -n 保留數字位址與連接埠。',
        'Supports ss -tulnp, ss -antp, netstat -tunlp, netstat -antup and Windows netstat -ano; add -n when capturing to keep numeric addresses and ports.',
        'ss -tulnp、ss -antp、netstat -tunlp、netstat -antup、Windows netstat -ano に対応。取得時は -n を付けて数値のアドレスとポートを保持します。',
        'Admite ss -tulnp, ss -antp, netstat -tunlp, netstat -antup y Windows netstat -ano; añade -n al capturar para mantener direcciones y puertos numéricos.',
      ],
  '输入有误': <String>['輸入有誤', 'Invalid input', '入力エラー', 'Entrada no válida'],
  '解析概览': <String>['解析概覽', 'Parse overview', '解析概要', 'Resumen del análisis'],
  '空输入': <String>['空輸入', 'Empty input', '空の入力', 'Entrada vacía'],
  'ss 格式': <String>['ss 格式', 'ss format', 'ss 形式', 'Formato ss'],
  'netstat 格式': <String>[
    'netstat 格式',
    'netstat format',
    'netstat 形式',
    'Formato netstat',
  ],
  'Windows netstat 格式': <String>[
    'Windows netstat 格式',
    'Windows netstat format',
    'Windows netstat 形式',
    'Formato netstat de Windows',
  ],
  '未识别': <String>['未識別', 'Unrecognized', '判別不能', 'No reconocido'],
  '总连接数': <String>['總連線數', 'Total connections', '総接続数', 'Conexiones totales'],
  '监听端口数': <String>[
    '監聽連接埠數',
    'Listening ports',
    '待ち受けポート数',
    'Puertos en escucha',
  ],
  '已建立连接数': <String>[
    '已建立連線數',
    'Established connections',
    '確立済み接続数',
    'Conexiones establecidas',
  ],
  '独立进程数': <String>[
    '獨立行程數',
    'Unique processes',
    'ユニークプロセス数',
    'Procesos únicos',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '状态分布': <String>[
    '狀態分布',
    'State distribution',
    '状態の分布',
    'Distribución de estados',
  ],
  '风险与问题': <String>['風險與問題', 'Risks & issues', 'リスクと問題', 'Riesgos y problemas'],
  '未发现明显风险。仍建议结合防火墙、安全组与业务实际判断监听暴露面。': <String>[
    '未發現明顯風險。仍建議結合防火牆、安全群組與業務實際判斷監聽暴露面。',
    'No obvious risks found. Still judge listening exposure together with firewalls, security groups and your workload.',
    '明らかなリスクは見つかりませんでした。待ち受けの露出状況はファイアウォール・セキュリティグループ・業務内容と合わせて判断してください。',
    'No se encontraron riesgos evidentes. Aun así, evalúa la exposición de los puertos junto con cortafuegos, grupos de seguridad y tu carga real.',
  ],
  '连接明细': <String>[
    '連線明細',
    'Connection details',
    '接続の詳細',
    'Detalles de conexiones',
  ],
  '复制 TSV': <String>['複製 TSV', 'Copy TSV', 'TSV をコピー', 'Copiar TSV'],
  '全部状态': <String>['全部狀態', 'All states', 'すべての状態', 'Todos los estados'],
  'UDP（UNCONN）': <String>[
    'UDP（UNCONN）',
    'UDP (UNCONN)',
    'UDP（UNCONN）',
    'UDP (UNCONN)',
  ],
  '按端口、IP、进程名、PID 搜索': <String>[
    '按連接埠、IP、行程名稱、PID 搜尋',
    'Search by port, IP, process name or PID',
    'ポート・IP・プロセス名・PID で検索',
    'Buscar por puerto, IP, nombre de proceso o PID',
  ],
  '共 {n} 条连接': <String>[
    '共 {n} 條連線',
    '{n} connections',
    '接続 {n} 件',
    '{n} conexiones',
  ],
  '跳过 {n} 行无法识别的输出': <String>[
    '略過 {n} 行無法識別的輸出',
    'Skipped {n} unrecognized lines',
    '判別できない {n} 行をスキップ',
    '{n} líneas no reconocidas omitidas',
  ],
  '协议': <String>['協定', 'Proto', 'プロトコル', 'Protocolo'],
  '状态': <String>['狀態', 'State', '状態', 'Estado'],
  '本地地址': <String>['本地位址', 'Local address', 'ローカルアドレス', 'Dirección local'],
  '远端地址': <String>['遠端位址', 'Remote address', 'リモートアドレス', 'Dirección remota'],
  '进程': <String>['行程', 'Process', 'プロセス', 'Proceso'],
  '针对性排查命令': <String>[
    '針對性排查命令',
    'Troubleshooting commands',
    '対象別の調査コマンド',
    'Comandos de diagnóstico',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '当前连接': <String>['目前連線', 'Current connection', '現在の接続', 'Conexión actual'],
  '点击上方任意连接行可切换到对应排查命令；停止进程前请先确认业务影响。': <String>[
    '點擊上方任意連線列可切換至對應排查命令；停止行程前請先確認業務影響。',
    'Click any row above to switch troubleshooting commands; confirm business impact before stopping a process.',
    '上の接続行をクリックすると、その接続の調査コマンドに切り替わります。プロセスを停止する前に業務への影響を確認してください。',
    'Haz clic en cualquier fila de conexión para cambiar a sus comandos de diagnóstico; confirma el impacto antes de detener un proceso.',
  ],
  '暂无连接记录': <String>[
    '暫無連線記錄',
    'No connections',
    '接続記録がありません',
    'Sin conexiones',
  ],
  '解析说明与安全建议': <String>[
    '解析說明與安全建議',
    'Parsing notes & security tips',
    '解析の説明とセキュリティ推奨',
    'Notas de análisis y consejos de seguridad',
  ],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '支持 ss：ss -tulnp、ss -antp、ss -tanp、ss -tunlp，以及不带 Netid 的 -t / -u 输出；IPv4、IPv6（[::]、:::）、通配地址 * 都能解析。':
      <String>[
        '支援 ss：ss -tulnp、ss -antp、ss -tanp、ss -tunlp，以及不帶 Netid 的 -t / -u 輸出；IPv4、IPv6（[::]、:::）、萬用位址 * 都能解析。',
        'Supports ss: ss -tulnp, ss -antp, ss -tanp, ss -tunlp, and -t / -u output without Netid; IPv4, IPv6 ([::], :::) and wildcard * are all parsed.',
        'ss に対応：ss -tulnp、ss -antp、ss -tanp、ss -tunlp、および Netid なしの -t / -u 出力。IPv4、IPv6（[::]、:::）、ワイルドカード * も解析できます。',
        'Compatible con ss: ss -tulnp, ss -antp, ss -tanp, ss -tunlp y salidas -t / -u sin Netid; se analizan IPv4, IPv6 ([::], :::) y el comodín *.',
      ],
  '支持 netstat：Linux netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）与 Windows netstat -ano（Proto、Local、Foreign、State、PID）。':
      <String>[
        '支援 netstat：Linux netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）與 Windows netstat -ano（Proto、Local、Foreign、State、PID）。',
        'Supports netstat: Linux netstat -tunlp / -antup (Proto, Recv-Q, Send-Q, Local, Foreign, State, PID/Program) and Windows netstat -ano (Proto, Local, Foreign, State, PID).',
        'netstat に対応：Linux の netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）と Windows の netstat -ano（Proto、Local、Foreign、State、PID）。',
        'Compatible con netstat: Linux netstat -tunlp / -antup (Proto, Recv-Q, Send-Q, Local, Foreign, State, PID/Program) y Windows netstat -ano (Proto, Local, Foreign, State, PID).',
      ],
  'ss 的 Recv-Q 在 LISTEN 状态表示 accept 队列中待处理连接数，在已建立连接上表示接收缓冲中待读字节；Send-Q 在 LISTEN 是 backlog 上限，在已建立连接上是待发送字节。':
      <String>[
        'ss 的 Recv-Q 在 LISTEN 狀態表示 accept 佇列中待處理連線數，在已建立連線上表示接收緩衝中待讀位元組；Send-Q 在 LISTEN 是 backlog 上限，在已建立連線上是待傳送位元組。',
        'In ss, Recv-Q on LISTEN is the pending accept queue length, and on established connections is unread bytes in the receive buffer; Send-Q on LISTEN is the backlog limit, and on established connections is unsent bytes.',
        'ss の Recv-Q は LISTEN では accept キュー内の未処理接続数、確立済み接続では受信バッファ内の未読バイト数を表します。Send-Q は LISTEN では backlog の上限、確立済み接続では送信待ちのバイト数です。',
        'En ss, Recv-Q en LISTEN es el número de conexiones pendientes en la cola accept y en conexiones establecidas los bytes sin leer del búfer de recepción; Send-Q en LISTEN es el límite de backlog y en conexiones establecidas los bytes pendientes de envío.',
      ],
  '状态含义：LISTEN 监听中、ESTABLISHED 已建立、TIME-WAIT 等待关闭（短连接常见，过多需关注）、CLOSE-WAIT 本端未调用 close()（持续堆积会耗尽 fd）、UNCONN UDP 未连接。':
      <String>[
        '狀態含義：LISTEN 監聽中、ESTABLISHED 已建立、TIME-WAIT 等待關閉（短連線常見，過多需關注）、CLOSE-WAIT 本端未呼叫 close()（持續堆積會耗盡 fd）、UNCONN UDP 未連線。',
        'State meanings: LISTEN listening, ESTABLISHED connected, TIME-WAIT waiting to close (common for short connections; watch for excess), CLOSE-WAIT local side did not call close() (accumulation exhausts fds), UNCONN unconnected UDP.',
        '状態の意味：LISTEN 待ち受け中、ESTABLISHED 確立済み、TIME-WAIT クローズ待ち（短い接続でよく発生、多すぎる場合は注意）、CLOSE-WAIT ローカル側が close() 未呼び出し（蓄積すると fd が枯渇）、UNCONN UDP 未接続。',
        'Significado de estados: LISTEN en escucha, ESTABLISHED establecida, TIME-WAIT esperando cierre (habitual en conexiones cortas; vigila el exceso), CLOSE-WAIT el lado local no llamó a close() (la acumulación agota los fd), UNCONN UDP sin conectar.',
      ],
  '输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限；没有 Process 列时请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集。':
      <String>[
        '輸出行程名稱與 PID 需要 root 或 CAP_NET_ADMIN 權限；沒有 Process 欄時請用 sudo ss -tulnp 或 sudo netstat -tunlp 重新擷取。',
        'Showing process names and PIDs requires root or CAP_NET_ADMIN; if there is no Process column, recapture with sudo ss -tulnp or sudo netstat -tunlp.',
        'プロセス名と PID の出力には root または CAP_NET_ADMIN 権限が必要です。Process 列がない場合は sudo ss -tulnp または sudo netstat -tunlp で再取得してください。',
        'Mostrar nombre de proceso y PID requiere root o CAP_NET_ADMIN; si no hay columna Process, vuelve a capturar con sudo ss -tulnp o sudo netstat -tunlp.',
      ],
  '高危端口提醒只针对“监听在 0.0.0.0 / :: / * 且端口属于数据库、缓存、Docker API 等敏感服务”，请结合防火墙、安全组与业务实际判断。':
      <String>[
        '高危連接埠提醒只針對「監聽在 0.0.0.0 / :: / * 且連接埠屬於資料庫、快取、Docker API 等敏感服務」，請結合防火牆、安全群組與業務實際判斷。',
        'High-risk port alerts only cover sensitive services (databases, caches, Docker API, etc.) listening on 0.0.0.0 / :: / *; judge together with firewalls, security groups and your workload.',
        '高リスクポートの警告は「0.0.0.0 / :: / * で待ち受け、かつデータベース・キャッシュ・Docker API などの機密サービスに属するポート」のみが対象です。ファイアウォール・セキュリティグループ・業務内容と合わせて判断してください。',
        'Las alertas de puertos de alto riesgo solo cubren servicios sensibles (bases de datos, cachés, Docker API, etc.) que escuchan en 0.0.0.0 / :: / *; evalúalo junto con cortafuegos, grupos de seguridad y tu carga real.',
      ],
  '请粘贴 ss 或 netstat 输出': <String>[
    '請貼上 ss 或 netstat 輸出',
    'Please paste ss or netstat output',
    'ss または netstat の出力を貼り付けてください',
    'Pega la salida de ss o netstat',
  ],
  '未识别到有效的连接记录，请确认粘贴的是 ss 或 netstat 输出': <String>[
    '未識別到有效的連線記錄，請確認貼上的是 ss 或 netstat 輸出',
    'No valid connection records recognized; make sure you pasted ss or netstat output',
    '有効な接続レコードを認識できません。ss または netstat の出力を貼り付けたか確認してください',
    'No se reconocieron registros de conexión válidos; comprueba que pegaste la salida de ss o netstat',
  ],
  '端口 {port}（{service}）监听在通配地址 {addr}，对全网暴露；建议只绑定 127.0.0.1 或通过防火墙、安全组限制来源':
      <String>[
        '連接埠 {port}（{service}）監聽在萬用位址 {addr}，對全網暴露；建議只繫結 127.0.0.1 或透過防火牆、安全群組限制來源',
        'Port {port} ({service}) listens on wildcard address {addr}, exposed to the whole network; bind 127.0.0.1 or restrict sources with firewalls/security groups',
        'ポート {port}（{service}）がワイルドカードアドレス {addr} で待ち受けているため、ネットワーク全体に露出しています。127.0.0.1 にバインドするか、ファイアウォールやセキュリティグループで接続元を制限してください',
        'El puerto {port} ({service}) escucha en la dirección comodín {addr} y está expuesto a toda la red; enlaza solo 127.0.0.1 o restringe el origen con cortafuegos o grupos de seguridad',
      ],
  '检测到 {n} 个 LISTEN 连接 Recv-Q 非空（端口 {ports}）：accept 队列有积压，请检查对应服务是否阻塞或 worker 不足':
      <String>[
        '偵測到 {n} 個 LISTEN 連線 Recv-Q 非空（連接埠 {ports}）：accept 佇列有積壓，請檢查對應服務是否阻塞或 worker 不足',
        '{n} LISTEN connections have non-zero Recv-Q (port {ports}): accept queue backlog; check whether the service is blocked or short of workers',
        'Recv-Q がゼロでない LISTEN 接続が {n} 件あります（ポート {ports}）：accept キューに滞留があります。対応するサービスがブロックしていないか、ワーカーが不足していないか確認してください',
        'Se detectaron {n} conexiones LISTEN con Recv-Q distinto de cero (puertos {ports}): hay acumulación en la cola de accept; revisa si el servicio está bloqueado o le faltan workers',
      ],
  '检测到 {n} 个 CLOSE-WAIT 连接：本端未调用 close()，持续堆积会耗尽文件描述符，请定位进程并修复代码': <String>[
    '偵測到 {n} 個 CLOSE-WAIT 連線：本端未呼叫 close()，持續堆積會耗盡檔案描述符，請定位行程並修復程式碼',
    '{n} CLOSE-WAIT connections: the local side did not call close(); accumulation exhausts file descriptors — locate the process and fix the code',
    'CLOSE-WAIT 接続が {n} 件あります：ローカル側が close() を呼んでおらず、蓄積するとファイルディスクリプタが枯渇します。プロセスを特定してコードを修正してください',
    'Se detectaron {n} conexiones CLOSE-WAIT: el lado local no llamó a close() y la acumulación agotará los descriptores de archivo; localiza el proceso y corrige el código',
  ],
  '检测到 {n} 个 TIME-WAIT 连接：短连接过多可能耗尽本地端口，建议启用长连接复用或调整 tcp_tw_reuse': <String>[
    '偵測到 {n} 個 TIME-WAIT 連線：短連線過多可能耗盡本地連接埠，建議啟用長連線複用或調整 tcp_tw_reuse',
    '{n} TIME-WAIT connections: too many short connections may exhaust local ports; enable keep-alive reuse or tune tcp_tw_reuse',
    'TIME-WAIT 接続が {n} 件あります：短い接続が多いとローカルポートが枯渇する可能性があります。長接続の再利用を有効にするか tcp_tw_reuse を調整してください',
    'Se detectaron {n} conexiones TIME-WAIT: demasiadas conexiones cortas pueden agotar los puertos locales; activa la reutilización de conexiones largas o ajusta tcp_tw_reuse',
  ],
  '检测到 {n} 个连接队列积压（Recv-Q 或 Send-Q ≥ {threshold} 字节）：应用读取慢或网络拥塞，请结合 ss -ti 排查':
      <String>[
        '偵測到 {n} 個連線佇列積壓（Recv-Q 或 Send-Q ≥ {threshold} 位元組）：應用讀取慢或網路壅塞，請結合 ss -ti 排查',
        '{n} connections have queue backlog (Recv-Q or Send-Q >= {threshold} bytes): slow readers or network congestion; inspect with ss -ti',
        'キューが滞留している接続が {n} 件あります（Recv-Q または Send-Q ≥ {threshold} バイト）：アプリの読み取りが遅いかネットワークが輻輳しています。ss -ti で調査してください',
        'Se detectaron {n} conexiones con cola acumulada (Recv-Q o Send-Q ≥ {threshold} bytes): la aplicación lee lento o hay congestión de red; investiga con ss -ti',
      ],
  '有 {n} 条连接缺少进程信息：输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限，请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集':
      <String>[
        '有 {n} 條連線缺少行程資訊：輸出行程名稱與 PID 需要 root 或 CAP_NET_ADMIN 權限，請用 sudo ss -tulnp 或 sudo netstat -tunlp 重新擷取',
        '{n} connections lack process info: showing process names and PIDs requires root or CAP_NET_ADMIN; recapture with sudo ss -tulnp or sudo netstat -tunlp',
        'プロセス情報がない接続が {n} 件あります：プロセス名と PID の出力には root または CAP_NET_ADMIN 権限が必要です。sudo ss -tulnp または sudo netstat -tunlp で再取得してください',
        'Hay {n} conexiones sin información de proceso: mostrar nombre y PID requiere root o CAP_NET_ADMIN; vuelve a capturar con sudo ss -tulnp o sudo netstat -tunlp',
      ],
});

class SsNetstatParserPage extends StatefulWidget {
  const SsNetstatParserPage({super.key});

  @override
  State<SsNetstatParserPage> createState() => _SsNetstatParserPageState();
}

class _SsNetstatParserPageState extends State<SsNetstatParserPage> {
  final _inputCtrl = TextEditingController(text: kDefaultInput);
  final _queryCtrl = TextEditingController();
  String _stateFilter = 'ALL';
  int? _selectedLine;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  void _setInput(String text) {
    setState(() {
      _inputCtrl.text = text;
      _selectedLine = null;
    });
  }

  Color _riskColor(RiskLevel level) => switch (level) {
    RiskLevel.high => AppColors.error,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.low => AppColors.primary,
  };

  Color _stateColor(String state) => switch (state) {
    'LISTEN' => AppColors.primary,
    'ESTABLISHED' => AppColors.secondary,
    'TIME-WAIT' => AppColors.warning,
    'CLOSE-WAIT' => AppColors.orange,
    'UNCONN' => AppColors.violet,
    _ => AppColors.textSecondary,
  };

  String _formatLabel(OutputFormat f) => switch (f) {
    OutputFormat.empty => _l.t('空输入'),
    OutputFormat.ss => _l.t('ss 格式'),
    OutputFormat.netstat => _l.t('netstat 格式'),
    OutputFormat.windows => _l.t('Windows netstat 格式'),
    OutputFormat.unknown => _l.t('未识别'),
  };

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSsNetstatParserLang);
    final input = _inputCtrl.text;
    final errors = validateInput(input);
    final parsed = parseOutput(input);
    final stats = computeStats(parsed.connections);
    final risks = analyzeRisks(parsed.connections, stats);
    final level = overallRiskLevel(risks);
    final visible = filterConnections(
      parsed.connections,
      _stateFilter,
      _queryCtrl.text,
    );
    SsConnection? current;
    if (parsed.connections.isNotEmpty) {
      current = parsed.connections.first;
      if (_selectedLine != null) {
        for (final c in parsed.connections) {
          if (c.line == _selectedLine) {
            current = c;
            break;
          }
        }
      }
    }
    final commands = current == null ? '' : buildTroubleshootCommands(current);
    final tsv = buildTsv(visible);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t('粘贴 ss 或 netstat 输出，解析监听端口、连接状态与进程归属，标出暴露风险与异常连接'),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('粘贴 ss / netstat 输出')),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kPresets)
                      OpsSmallButton(
                        key: Key(
                          p.key == 'ss'
                              ? 'ssnetstat-sample'
                              : 'ssnetstat-preset-${p.key}',
                        ),
                        label: l.t(p.label),
                        onTap: () => _setInput(p.input),
                      ),
                    OpsSmallButton(
                      key: const Key('ssnetstat-clear'),
                      label: l.t('清空'),
                      onTap: () => _setInput(''),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OpsTextArea(
                  controller: _inputCtrl,
                  hint: 'Netid State Recv-Q Send-Q Local Address:Port Peer Address:Port Process',
                  onChanged: (_) => setState(() => _selectedLine = null),
                  fieldKey: const Key('ssnetstat-input'),
                  maxLines: 10,
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '支持 ss -tulnp、ss -antp、netstat -tunlp、netstat -antup 与 Windows netstat -ano；采集时加 -n 保留数字地址与端口。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('输入有误')}: ${errors.map(l.t).join('；')}',
              isError: true,
              lineKey: const Key('ssnetstat-errors'),
            ),
          ],
          if (errors.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(
                    l.t('解析概览'),
                    trailing: _tag(
                      _formatLabel(parsed.format),
                      AppColors.primary,
                      const Key('ssnetstat-format'),
                    ),
                  ),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: <Widget>[
                      _stat(
                        l.t('总连接数'),
                        '${stats.total}',
                        const Key('ssnetstat-stat-total'),
                      ),
                      _stat(
                        l.t('监听端口数'),
                        '${stats.listenPorts}',
                        const Key('ssnetstat-stat-listen'),
                      ),
                      _stat(
                        l.t('已建立连接数'),
                        '${stats.established}',
                        const Key('ssnetstat-stat-established'),
                      ),
                      _stat(
                        l.t('独立进程数'),
                        '${stats.uniqueProcesses}',
                        const Key('ssnetstat-stat-processes'),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '${l.t('风险等级')}: ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          _tag(
                            l.t(kRiskLabel[level]!),
                            _riskColor(level),
                            const Key('ssnetstat-stat-risk'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        '${l.t('状态分布')}: ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (stats.stateCounts.isEmpty)
                        Text(
                          '-',
                          style: TextStyle(color: AppColors.textPrimary),
                        )
                      else
                        for (final e in stats.stateCounts.entries)
                          _tag(
                            '${e.key} ${e.value}',
                            _stateColor(e.key),
                            Key('ssnetstat-state-${e.key}'),
                          ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.t('风险与问题'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (risks.isEmpty)
                    Text(
                      l.t('未发现明显风险。仍建议结合防火墙、安全组与业务实际判断监听暴露面。'),
                      key: const Key('ssnetstat-no-risks'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    )
                  else
                    for (var i = 0; i < risks.length; i++)
                      Padding(
                        key: Key('ssnetstat-risk-$i'),
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _tag(
                              l.t(kRiskLabel[risks[i].level]!),
                              _riskColor(risks[i].level),
                              null,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l.tt(risks[i].text, _vars(risks[i].vars)),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('连接明细')),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 180,
                        child: ToolDropdown<String>(
                          key: const Key('ssnetstat-state-filter'),
                          value: _stateFilter,
                          width: 180,
                          options: <(String, String)>[
                            for (final s in const <String>[
                              'ALL',
                              'LISTEN',
                              'ESTABLISHED',
                              'TIME-WAIT',
                              'CLOSE-WAIT',
                              'UDP',
                            ])
                              (
                                s == 'ALL'
                                    ? l.t('全部状态')
                                    : s == 'UDP'
                                    ? l.t('UDP（UNCONN）')
                                    : s,
                                s,
                              ),
                          ],
                          onChanged: (v) => setState(() => _stateFilter = v),
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: ToolField(
                          fieldKey: const Key('ssnetstat-query'),
                          controller: _queryCtrl,
                          hint: l.t('按端口、IP、进程名、PID 搜索'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Text(
                        l.tt('共 {n} 条连接', <String, String>{
                          'n': '${visible.length}',
                        }),
                        key: const Key('ssnetstat-visible-count'),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      if (parsed.skippedLines > 0)
                        Text(
                          l.tt('跳过 {n} 行无法识别的输出', <String, String>{
                            'n': '${parsed.skippedLines}',
                          }),
                          key: const Key('ssnetstat-skipped'),
                          style: TextStyle(
                            color: AppColors.warning,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          color: AppColors.surfaceHigh,
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: <Widget>[
                              _cell(l.t('协议'), 60, header: true),
                              _cell(l.t('状态'), 110, header: true),
                              _cell(l.t('本地地址'), 150, header: true),
                              _cell(l.t('远端地址'), 150, header: true),
                              _cell('Recv-Q', 60, header: true),
                              _cell('Send-Q', 60, header: true),
                              _cell(l.t('进程'), 130, header: true),
                              _cell('PID', 90, header: true),
                            ],
                          ),
                        ),
                        for (final c in visible)
                          InkWell(
                            key: Key('ssnetstat-row-${c.line}'),
                            onTap: () => setState(() => _selectedLine = c.line),
                            child: Container(
                              color: current != null && c.line == current.line
                                  ? AppColors.primaryContainer
                                  : Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                vertical: 5,
                                horizontal: 4,
                              ),
                              child: Row(
                                children: <Widget>[
                                  _cell(c.proto, 60, mono: true),
                                  SizedBox(
                                    width: 110,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: c.state.isEmpty
                                          ? _cell('-', 110)
                                          : _tag(
                                              c.state,
                                              _stateColor(c.state),
                                              null,
                                            ),
                                    ),
                                  ),
                                  _cell(
                                    '${c.localAddress}:${c.localPort ?? '*'}',
                                    150,
                                    mono: true,
                                  ),
                                  _cell(
                                    '${c.remoteAddress}:${c.remotePort ?? '*'}',
                                    150,
                                    mono: true,
                                  ),
                                  _cell('${c.recvQ}', 60),
                                  _cell('${c.sendQ}', 60),
                                  _cell(
                                    c.process.isEmpty ? '-' : c.process,
                                    130,
                                  ),
                                  _cell(
                                    c.pidList.isNotEmpty
                                        ? c.pidList.join(', ')
                                        : '-',
                                    90,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  OpsCodeBlock(
                    text: tsv,
                    copyLabel: l.t('复制 TSV'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('ssnetstat-output'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('针对性排查命令')),
                  if (current == null)
                    Text(
                      l.t('暂无连接记录'),
                      key: const Key('ssnetstat-no-connections'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  else ...<Widget>[
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: <Widget>[
                        _info(
                          l.t('当前连接'),
                          '${current.proto} ${current.state} ${current.localAddress}:${current.localPort ?? '*'}',
                          const Key('ssnetstat-current'),
                        ),
                        _info(
                          l.t('进程'),
                          current.process.isEmpty ? '-' : current.process,
                          const Key('ssnetstat-current-process'),
                        ),
                        _info(
                          'PID',
                          current.pidList.isNotEmpty
                              ? current.pidList.join(', ')
                              : '-',
                          const Key('ssnetstat-current-pid'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OpsCodeBlock(
                      text: commands,
                      copyLabel: l.t('复制命令'),
                      copiedLabel: l.t('已复制'),
                      textKey: const Key('ssnetstat-commands'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.t('点击上方任意连接行可切换到对应排查命令；停止进程前请先确认业务影响。'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('解析说明与安全建议')),
                for (final line in const <String>[
                  '支持 ss：ss -tulnp、ss -antp、ss -tanp、ss -tunlp，以及不带 Netid 的 -t / -u 输出；IPv4、IPv6（[::]、:::）、通配地址 * 都能解析。',
                  '支持 netstat：Linux netstat -tunlp / -antup（Proto、Recv-Q、Send-Q、Local、Foreign、State、PID/Program）与 Windows netstat -ano（Proto、Local、Foreign、State、PID）。',
                  'ss 的 Recv-Q 在 LISTEN 状态表示 accept 队列中待处理连接数，在已建立连接上表示接收缓冲中待读字节；Send-Q 在 LISTEN 是 backlog 上限，在已建立连接上是待发送字节。',
                  '状态含义：LISTEN 监听中、ESTABLISHED 已建立、TIME-WAIT 等待关闭（短连接常见，过多需关注）、CLOSE-WAIT 本端未调用 close()（持续堆积会耗尽 fd）、UNCONN UDP 未连接。',
                  '输出进程名与 PID 需要 root 或 CAP_NET_ADMIN 权限；没有 Process 列时请用 sudo ss -tulnp 或 sudo netstat -tunlp 重新采集。',
                  '高危端口提醒只针对“监听在 0.0.0.0 / :: / * 且端口属于数据库、缓存、Docker API 等敏感服务”，请结合防火墙、安全组与业务实际判断。',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '· ${l.t(line)}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, String> _vars(Map<String, Object?>? vars) => <String, String>{
    if (vars != null)
      for (final e in vars.entries) e.key: '${e.value}',
  };

  Widget _stat(String label, String value, Key key) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(
        '$label: ',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      Text(
        value,
        key: key,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );

  Widget _info(String label, String value, Key key) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(
        '$label: ',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      Text(
        value,
        key: key,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontFamily: 'monospace',
        ),
      ),
    ],
  );

  Widget _tag(String label, Color color, Key? key) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      key: key,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );

  Widget _cell(
    String text,
    double width, {
    bool mono = false,
    bool header = false,
  }) => SizedBox(
    width: width,
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: mono || header ? 'monospace' : null,
        fontSize: header ? 10.5 : 11.5,
        fontWeight: header ? FontWeight.w600 : FontWeight.normal,
        color: header ? AppColors.textSecondary : AppColors.textPrimary,
      ),
    ),
  );
}
