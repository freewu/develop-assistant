import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'sysctl_core.dart';
import 'sysctl_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '场景预设': <String>['情境預設', 'Scenario presets', 'シナリオプリセット', 'Preajustes'],
  '清空全部': <String>['清除全部', 'Clear all', 'すべてクリア', 'Borrar todo'],
  '预设只是追加建议值，不会取消你已选的参数；不同场景可以叠加，例如先选「高并发 Web」再叠加「安全加固」。': <String>[
    '預設只是追加建議值，不會取消你已選的參數；不同情境可以疊加，例如先選「高併發 Web」再疊加「安全加固」。',
    'Presets only add suggested values and never remove selected ones; combine scenarios, e.g. High-traffic Web then Security hardening.',
    'プリセットは推奨値の追加のみで選択済みの項目は消しません。「高負荷 Web」に「セキュリティ強化」を重ねるなど組み合わせ可能です。',
    'Los preajustes solo añaden valores sugeridos y nunca quitan los seleccionados; combina escenarios, p. ej. Web de alta concurrencia y Seguridad.',
  ],
  '参数列表': <String>['參數列表', 'Parameters', 'パラメータ一覧', 'Parámetros'],
  '已选 {n} 项': <String>[
    '已選 {n} 項',
    '{n} selected',
    '{n} 件選択',
    '{n} seleccionados',
  ],
  '参数值有误': <String>[
    '參數值有誤',
    'Invalid parameter values',
    'パラメータ値が不正です',
    'Valores de parámetro no válidos',
  ],
  'sysctl.d 配置': <String>[
    'sysctl.d 設定',
    'sysctl.d config',
    'sysctl.d 設定',
    'Configuración sysctl.d',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '临时生效命令': <String>[
    '暫時生效指令',
    'Apply command',
    '一時適用コマンド',
    'Comando de aplicación',
  ],
  '复制命令': <String>['複製指令', 'Copy command', 'コマンドをコピー', 'Copiar comando'],
  '基础通用': <String>['基礎通用', 'Basic general', '基本共通', 'Básico general'],
  '高并发 Web': <String>[
    '高併發 Web',
    'High-traffic Web',
    '高負荷 Web',
    'Web de alta concurrencia',
  ],
  '数据库服务器': <String>[
    '資料庫伺服器',
    'Database server',
    'データベースサーバー',
    'Servidor de base de datos',
  ],
  'K8s 节点': <String>['K8s 節點', 'K8s node', 'K8s ノード', 'Nodo K8s'],
  '安全加固': <String>[
    '安全加固',
    'Security hardening',
    'セキュリティ強化',
    'Refuerzo de seguridad',
  ],
  '所有服务器都建议复核的一组参数': <String>[
    '所有伺服器都建議複核的一組參數',
    'A baseline set worth reviewing on every server',
    'すべてのサーバーで確認したい基本パラメータ',
    'Un conjunto base recomendable en cualquier servidor',
  ],
  'Nginx / 网关，抗大量短连接': <String>[
    'Nginx / 閘道，抗大量短連線',
    'Nginx / gateway handling many short connections',
    'Nginx / ゲートウェイ向け、大量の短命接続に対応',
    'Nginx / pasarela para muchas conexiones cortas',
  ],
  'MySQL / PostgreSQL / Redis': <String>[
    'MySQL / PostgreSQL / Redis',
    'MySQL / PostgreSQL / Redis',
    'MySQL / PostgreSQL / Redis',
    'MySQL / PostgreSQL / Redis',
  ],
  '需要转发与 br_netfilter': <String>[
    '需要轉發與 br_netfilter',
    'Needs forwarding and br_netfilter',
    '転送と br_netfilter が必要',
    'Requiere reenvío y br_netfilter',
  ],
  '关闭重定向、开启反向路径过滤': <String>[
    '關閉重定向、開啟反向路徑過濾',
    'Disable redirects and enable reverse path filtering',
    'リダイレクトを無効化し逆経路フィルタを有効化',
    'Desactiva redirecciones y activa el filtrado de ruta inversa',
  ],
  '网络': <String>['網路', 'Network', 'ネットワーク', 'Red'],
  '内存': <String>['記憶體', 'Memory', 'メモリ', 'Memoria'],
  '文件系统': <String>['檔案系統', 'Filesystem', 'ファイルシステム', 'Sistema de archivos'],
  '内核': <String>['核心', 'Kernel', 'カーネル', 'Núcleo'],
  '安全': <String>['安全', 'Security', 'セキュリティ', 'Seguridad'],
  '按场景挑选内核参数，实时预览 sysctl.d 配置与 sysctl -w 命令': <String>[
    '依情境挑選核心參數，即時預覽 sysctl.d 設定與 sysctl -w 指令',
    'Pick kernel parameters by scenario and preview sysctl.d config and sysctl -w commands in real time',
    'シナリオ別にカーネルパラメータを選び、sysctl.d 設定と sysctl -w コマンドを即時プレビュー',
    'Elige parámetros del núcleo por escenario y previsualiza la configuración sysctl.d y los comandos sysctl -w',
  ],
  '已完成三次握手的连接等待队列上限，高并发服务需调大': <String>[
    '已完成三次握手的連線等待佇列上限，高併發服務需調大',
    'Accept queue limit for established connections; raise for high concurrency',
    '確立済み接続の待ち受けキュー上限。高負荷サービスでは大きくします',
    'Límite de cola de conexiones establecidas; auméntalo con alta concurrencia',
  ],
  '网卡收包队列长度，万兆网卡与高 PPS 场景需调大': <String>[
    '網卡收包佇列長度，萬兆網卡與高 PPS 情境需調大',
    'NIC receive backlog length; raise for 10GbE and high PPS workloads',
    'NIC 受信キューの長さ。10GbE や高 PPS で大きくします',
    'Longitud de la cola de recepción de la NIC; súbela para 10GbE y alto PPS',
  ],
  'SYN 半连接队列上限，抗 SYN Flood 与高并发建连': <String>[
    'SYN 半連線佇列上限，抗 SYN Flood 與高併發建連',
    'SYN backlog limit against SYN floods and bursty connections',
    'SYN 半接続キューの上限。SYN Flood や大量接続に対応',
    'Límite de cola SYN contra inundaciones SYN y conexiones masivas',
  ],
  '客户端可用临时端口范围，作为反向代理或大量外连时扩大': <String>[
    '用戶端可用臨時埠範圍，作為反向代理或大量外連時擴大',
    'Ephemeral port range for clients; widen for proxies or many outbound connections',
    'クライアントの一時ポート範囲。リバースプロキシや大量の外向き接続で拡大',
    'Rango de puertos efímeros; amplíalo para proxies o muchas conexiones salientes',
  ],
  '允许复用 TIME_WAIT 连接，缓解主动关闭方端口耗尽': <String>[
    '允許複用 TIME_WAIT 連線，緩解主動關閉方埠耗盡',
    'Reuse TIME_WAIT connections to avoid ephemeral port exhaustion',
    'TIME_WAIT 接続を再利用し、能動側のポート枯渇を緩和',
    'Reutiliza conexiones TIME_WAIT para evitar agotar puertos efímeros',
  ],
  'FIN_WAIT2 状态的超时秒数，默认 60': <String>[
    'FIN_WAIT2 狀態的逾時秒數，預設 60',
    'FIN_WAIT2 timeout in seconds (default 60)',
    'FIN_WAIT2 のタイムアウト秒数（既定 60）',
    'Tiempo de espera FIN_WAIT2 en segundos (por defecto 60)',
  ],
  '连接空闲多久后开始探活，默认 7200 秒': <String>[
    '連線閒置多久後開始探活，預設 7200 秒',
    'Idle time before keepalive probes (default 7200s)',
    '接続がアイドルになってから keepalive を始めるまでの秒数（既定 7200）',
    'Tiempo de inactividad antes de sondas keepalive (por defecto 7200 s)',
  ],
  '拥塞控制算法，bbr 在高延迟丢包链路更稳（需模块支持）': <String>[
    '壅塞控制演算法，bbr 在高延遲丟包鏈路更穩（需模組支援）',
    'Congestion control; bbr performs better on lossy high-latency links (module required)',
    '輻輳制御。bbr は高遅延・損失リンクで安定（モジュールが必要）',
    'Control de congestión; bbr va mejor en enlaces con pérdida y alta latencia (requiere módulo)',
  ],
  '单个 socket 接收缓冲区上限，大带宽长肥管道需要': <String>[
    '單一 socket 接收緩衝區上限，大頻寬長肥管道需要',
    'Max socket receive buffer; needed for high-bandwidth long-fat pipes',
    'ソケットの受信バッファ上限。大帯域・長遅延回線で必要',
    'Máximo búfer de recepción por socket; necesario en enlaces de gran ancho de banda',
  ],
  '单个 socket 发送缓冲区上限': <String>[
    '單一 socket 傳送緩衝區上限',
    'Max socket send buffer',
    'ソケットの送信バッファ上限',
    'Máximo búfer de envío por socket',
  ],
  'TCP 接收缓冲区 最小/默认/最大 三档取值': <String>[
    'TCP 接收緩衝區 最小/預設/最大 三檔取值',
    'TCP receive buffer min/default/max',
    'TCP 受信バッファ 最小/既定/最大',
    'Búfer TCP de recepción mínimo/por defecto/máximo',
  ],
  'TCP 发送缓冲区 最小/默认/最大 三档取值': <String>[
    'TCP 傳送緩衝區 最小/預設/最大 三檔取值',
    'TCP send buffer min/default/max',
    'TCP 送信バッファ 最小/既定/最大',
    'Búfer TCP de envío mínimo/por defecto/máximo',
  ],
  '开启 IPv4 转发，做路由、NAT 网关、K8s 节点必须打开': <String>[
    '開啟 IPv4 轉發，做路由、NAT 閘道、K8s 節點必須打開',
    'Enable IPv4 forwarding for routing, NAT gateways and K8s nodes',
    'IPv4 転送を有効化。ルーティング、NAT ゲートウェイ、K8s ノードで必須',
    'Activa el reenvío IPv4 para enrutamiento, pasarelas NAT y nodos K8s',
  ],
  '网桥流量交给 iptables 处理，K8s 与 Docker 网络必需（依赖 br_netfilter）': <String>[
    '網橋流量交給 iptables 處理，K8s 與 Docker 網路必需（依賴 br_netfilter）',
    'Send bridged traffic through iptables; required by K8s and Docker (needs br_netfilter)',
    'ブリッジ通信を iptables で処理。K8s と Docker で必須（br_netfilter に依存）',
    'Envía tráfico de puente por iptables; necesario para K8s y Docker (requiere br_netfilter)',
  ],
  '交换分区使用倾向，数据库类服务建议 1，0 会禁用匿名页换出': <String>[
    '交換分區使用傾向，資料庫類服務建議 1，0 會停用匿名頁換出',
    'Swap tendency; use 1 for databases, 0 disables anonymous page swapping',
    'スワップ傾向。DB 向けは 1、0 で匿名ページのスワップを無効化',
    'Tendencia de swap; usa 1 para bases de datos, 0 desactiva el intercambio de páginas anónimas',
  ],
  '内存分配策略，1 表示总是允许 overcommit（Redis 等场景常用）': <String>[
    '記憶體分配策略，1 表示總是允許 overcommit（Redis 等情境常用）',
    'Memory overcommit policy; 1 always allows (common for Redis)',
    'メモリ割り当て方針。1 は常に overcommit を許可（Redis などで常用）',
    'Política de overcommit; 1 siempre permite (común en Redis)',
  ],
  '单进程最大内存映射区域数，Elasticsearch、K8s 必需': <String>[
    '單一程序最大記憶體映射區域數，Elasticsearch、K8s 必需',
    'Max memory map areas per process; required by Elasticsearch and K8s',
    'プロセスあたりの最大メモリマップ領域数。Elasticsearch と K8s で必須',
    'Máximo de áreas mmap por proceso; necesario para Elasticsearch y K8s',
  ],
  '脏页占内存上限比例，超过后写操作同步阻塞': <String>[
    '髒頁佔記憶體上限比例，超過後寫入操作同步阻塞',
    'Dirty page ratio limit; exceeding it blocks writes synchronously',
    'ダーティページ比率上限。超えると書き込みが同期ブロック',
    'Límite de páginas sucias; superarlo bloquea las escrituras',
  ],
  '脏页占内存比例达到后触发后台回写': <String>[
    '髒頁佔記憶體比例達到後觸發背景回寫',
    'Dirty page ratio that starts background writeback',
    'ダーティページ比率がこの値に達するとバックグラウンド書き戻しを開始',
    'Ratio de páginas sucias que inicia la escritura diferida',
  ],
  '系统全局文件句柄上限': <String>[
    '系統全域檔案句柄上限',
    'System-wide open file limit',
    'システム全体のファイル記述子上限',
    'Límite global de descriptores de archivo',
  ],
  '单用户 inotify 监听数量上限，前端构建与日志采集常需调大': <String>[
    '單一使用者 inotify 監聽數量上限，前端建置與日誌採集常需調大',
    'Per-user inotify watch limit; raise for frontend builds and log collectors',
    'ユーザーごとの inotify 監視上限。フロントエンドビルドやログ収集で拡大が必要',
    'Límite de watches inotify por usuario; súbelo para builds y recolección de logs',
  ],
  '单用户 inotify 实例数上限': <String>[
    '單一使用者 inotify 實例數上限',
    'Per-user inotify instance limit',
    'ユーザーごとの inotify インスタンス上限',
    'Límite de instancias inotify por usuario',
  ],
  '系统最大进程号，容器密集场景避免 PID 回绕': <String>[
    '系統最大行程號，容器密集情境避免 PID 回繞',
    'Maximum PID; avoid PID wrap-around in container-heavy hosts',
    '最大 PID。コンテナが多いホストで PID の回り込みを防止',
    'PID máximo; evita el desbordamiento de PID en hosts con muchos contenedores',
  ],
  '内核 panic 后多少秒自动重启，0 表示不重启': <String>[
    '核心 panic 後多少秒自動重啟，0 表示不重啟',
    'Seconds to wait before reboot after panic; 0 disables reboot',
    'panic 後の自動再起動までの秒数。0 は再起動なし',
    'Segundos antes de reiniciar tras panic; 0 desactiva el reinicio',
  ],
  '发生 oops 时立即 panic，便于故障快速暴露': <String>[
    '發生 oops 時立即 panic，便於故障快速暴露',
    'Panic immediately on oops so failures surface quickly',
    'oops 時に即座に panic し、障害を早く顕在化',
    'Hace panic inmediato ante oops para exponer fallos rápido',
  ],
  '开启反向路径过滤，防止 IP 欺骗': <String>[
    '開啟反向路徑過濾，防止 IP 欺騙',
    'Enable reverse path filtering against IP spoofing',
    '逆経路フィルタを有効化し IP スプーフィングを防止',
    'Activa filtrado de ruta inversa contra suplantación IP',
  ],
  '拒绝接收 ICMP 重定向，防止路由被篡改': <String>[
    '拒絕接收 ICMP 重定向，防止路由被篡改',
    'Drop ICMP redirects to prevent route tampering',
    'ICMP リダイレクトを拒否しルート改ざんを防止',
    'Rechaza redirecciones ICMP para evitar manipular rutas',
  ],
  '禁止发送 ICMP 重定向': <String>[
    '禁止傳送 ICMP 重定向',
    'Disable sending ICMP redirects',
    'ICMP リダイレクトの送信を禁止',
    'Desactiva el envío de redirecciones ICMP',
  ],
  '拒绝源路由数据包': <String>[
    '拒絕來源路由封包',
    'Drop source-routed packets',
    'ソースルーティングパケットを拒否',
    'Descarta paquetes con enrutamiento de origen',
  ],
  '忽略广播 ICMP 请求，防 Smurf 放大': <String>[
    '忽略廣播 ICMP 請求，防 Smurf 放大',
    'Ignore broadcast ICMP requests to prevent Smurf amplification',
    'ブロードキャスト ICMP を無視し Smurf 増幅を防止',
    'Ignora ICMP de difusión para evitar amplificación Smurf',
  ],
  '开启 SYN Cookie，缓解 SYN Flood': <String>[
    '開啟 SYN Cookie，緩解 SYN Flood',
    'Enable SYN cookies to mitigate SYN floods',
    'SYN Cookie を有効化し SYN Flood を緩和',
    'Activa SYN cookies para mitigar inundaciones SYN',
  ],
  '仅 root 可读取内核日志': <String>[
    '僅 root 可讀取核心日誌',
    'Restrict kernel logs to root',
    'カーネルログは root のみ閲覧可能',
    'Restringe los logs del núcleo a root',
  ],
  '隐藏内核指针地址，降低内核漏洞利用面': <String>[
    '隱藏核心指標位址，降低核心漏洞利用面',
    'Hide kernel pointers to reduce exploit surface',
    'カーネルポインタを隠し攻撃面を縮小',
    'Oculta punteros del núcleo para reducir superficie de ataque',
  ],
});

class SysctlGenPage extends StatefulWidget {
  const SysctlGenPage({super.key});

  @override
  State<SysctlGenPage> createState() => _SysctlGenPageState();
}

class _SysctlGenPageState extends State<SysctlGenPage> {
  final Map<String, String> _selected = <String, String>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  SysctlGroup _group = SysctlGroup.net;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggle(SysctlParam p, bool on) {
    setState(() {
      if (on) {
        _selected[p.key] = p.value;
        _controllers[p.key] = TextEditingController(text: p.value);
      } else {
        _selected.remove(p.key);
        _controllers.remove(p.key)?.dispose();
      }
    });
  }

  void _applyPreset(SysctlPreset preset) {
    setState(() {
      final next = applySysctlPreset(_selected, preset);
      for (final e in preset.params.entries) {
        final c = _controllers[e.key];
        if (c == null) {
          _controllers[e.key] = TextEditingController(text: next[e.key]!);
        } else {
          c.text = next[e.key]!;
        }
      }
      _selected
        ..clear()
        ..addAll(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSysctlGenLang);
    final config = buildSysctlConfig(_selected);
    final command = buildSysctlCommand(_selected);
    final errors = validateSysctlSelection(_selected);
    final params = kSysctlParams.where((p) => p.group == _group).toList();
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: l.t('按场景挑选内核参数，实时预览 sysctl.d 配置与 sysctl -w 命令')),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: OtherSectionTitle(l.t('场景预设'))),
                    OpsSmallButton(
                      key: const Key('sysctl-clear'),
                      label: l.t('清空全部'),
                      onTap: () => setState(() {
                        for (final c in _controllers.values) {
                          c.dispose();
                        }
                        _controllers.clear();
                        _selected.clear();
                      }),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kSysctlPresets)
                      OpsSmallButton(
                        key: Key('sysctl-preset-${p.key}'),
                        label: '${l.t(p.label)} (${p.params.length})',
                        onTap: () => _applyPreset(p),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.t('预设只是追加建议值，不会取消你已选的参数；不同场景可以叠加，例如先选「高并发 Web」再叠加「安全加固」。'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(
                  '${l.t('参数列表')} · ${l.tt('已选 {n} 项', <String, String>{'n': '${_selected.length}'})}',
                ),
                opsChoiceBar<SysctlGroup>(
                  value: _group,
                  keyPrefix: 'sysctl-group',
                  options: <(SysctlGroup, String)>[
                    for (final g in kSysctlGroupOrder)
                      (
                        g,
                        '${l.t(kSysctlGroupLabels[g]!)} (${kSysctlParams.where((p) => p.group == g).length})',
                      ),
                  ],
                  onChanged: (v) => setState(() => _group = v),
                ),
                const SizedBox(height: 10),
                for (final p in params)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        OpsCheckTile(
                          key: Key('sysctl-toggle-${p.key}'),
                          label: p.key,
                          checked: _selected.containsKey(p.key),
                          onChanged: (v) => _toggle(p, v),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 210,
                          child: _selected.containsKey(p.key)
                              ? ToolField(
                                  fieldKey: Key('sysctl-value-${p.key}'),
                                  controller: _controllers[p.key]!,
                                  hint: p.value,
                                  onChanged: (v) =>
                                      setState(() => _selected[p.key] = v),
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  child: Text(
                                    p.value,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              l.t(p.desc),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('参数值有误')}\n${errors.join('\n')}',
              isError: true,
              lineKey: const Key('sysctl-errors'),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('sysctl.d 配置')),
                OpsCodeBlock(
                  text: config,
                  copyLabel: l.t('复制配置'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('sysctl-config'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('临时生效命令')),
                OpsCodeBlock(
                  text: command,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('sysctl-command'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
