import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'server_concurrency_calc_core.dart';
import 'server_concurrency_calc_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '按日均 PV、峰值系数、响应时间与响应大小估算 QPS、并发连接与带宽，给出服务器台数及 Nginx/Tomcat 配置建议': <String>[
    '按日均 PV、峰值係數、回應時間與回應大小估算 QPS、並發連線與頻寬，給出伺服器台數及 Nginx/Tomcat 設定建議',
    'Estimate QPS, concurrent connections and bandwidth from daily PV, peak factor, response time and size, with server count and Nginx/Tomcat suggestions',
    '日次 PV・ピーク係数・応答時間・応答サイズから QPS、同時接続数、帯域を見積もり、サーバー台数と Nginx / Tomcat 設定を提案',
    'Estima QPS, conexiones concurrentes y ancho de banda a partir de PV diarios, factor pico, tiempo de respuesta y tamaño, con número de servidores y sugerencias de Nginx/Tomcat',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Ajustes predefinidos'],
  '中小型 Web 站点': <String>[
    '中小型 Web 網站',
    'Small/medium website',
    '中小規模 Web サイト',
    'Sitio web pequeño/mediano',
  ],
  '100 万 PV/天 · 1Gbps 网卡 · 单机 2000 并发': <String>[
    '100 萬 PV/天 · 1Gbps 網卡 · 單機 2000 並發',
    '1M PV/day · 1Gbps NIC · 2000 connections per instance',
    '100 万 PV/日 · 1Gbps 网卡 · 単機 2000 並列接続',
    '1M PV/día · NIC 1Gbps · 2000 conexiones por instancia',
  ],
  '高并发电商 / 秒杀': <String>[
    '高並發電商 / 秒殺',
    'High-concurrency e-commerce / flash sale',
    '高並列 EC / フラッシュセール',
    'E-commerce de alta concurrencia / flash sale',
  ],
  '5000 万 PV/天 · 峰值系数 10 · 10Gbps 网卡': <String>[
    '5000 萬 PV/天 · 峰值係數 10 · 10Gbps 網卡',
    '50M PV/day · peak factor 10 · 10Gbps NIC',
    '5000 万 PV/日 · ピーク係数 10 · 10Gbps 网卡',
    '50M PV/día · factor pico 10 · NIC 10Gbps',
  ],
  'API 微服务': <String>[
    'API 微服務',
    'API microservice',
    'API マイクロサービス',
    'Microservicio de API',
  ],
  '1 亿 PV/天 · 50ms 响应 · 小包高频': <String>[
    '1 億 PV/天 · 50ms 回應 · 小封包高頻',
    '100M PV/day · 50ms response · small packets, high frequency',
    '1 億 PV/日 · 50ms 応答 · 小パケット高頻度',
    '100M PV/día · respuesta 50ms · paquetes pequeños y alta frecuencia',
  ],
  '视频 / 文件下载服务': <String>[
    '影片 / 檔案下載服務',
    'Video / file download service',
    '動画 / ファイルダウンロードサービス',
    'Servicio de vídeo / descarga de archivos',
  ],
  '1000 万 PV/天 · 单响应 5MB · 带宽瓶颈': <String>[
    '1000 萬 PV/天 · 單一回應 5MB · 頻寬瓶頸',
    '10M PV/day · 5MB response · bandwidth-bound',
    '1000 万 PV/日 · 1 応答 5MB · 帯域ボトルネック',
    '10M PV/día · respuesta 5MB · cuello de botella de ancho de banda',
  ],
  '内部低并发系统': <String>[
    '內部低並發系統',
    'Internal low-concurrency system',
    '社内低並列システム',
    'Sistema interno de baja concurrencia',
  ],
  '10 万 PV/天 · 4 核 · 高可用至少 2 台': <String>[
    '10 萬 PV/天 · 4 核心 · 高可用至少 2 台',
    '100K PV/day · 4 cores · HA with at least 2 nodes',
    '10 万 PV/日 · 4 コア · 高可用 2 台以上',
    '100K PV/día · 4 núcleos · HA con al menos 2 nodos',
  ],
  '流量与请求模型': <String>[
    '流量與請求模型',
    'Traffic & request model',
    'トラフィックとリクエストモデル',
    'Modelo de tráfico y peticiones',
  ],
  '日均请求量（PV/天）': <String>[
    '日均請求量（PV/天）',
    'Daily requests (PV/day)',
    '日次リクエスト数（PV/日）',
    'Peticiones diarias (PV/día)',
  ],
  '峰值系数（峰值 QPS ÷ 平均 QPS）': <String>[
    '峰值係數（峰值 QPS ÷ 平均 QPS）',
    'Peak factor (peak QPS ÷ average QPS)',
    'ピーク係数（ピーク QPS ÷ 平均 QPS）',
    'Factor pico (QPS pico ÷ QPS medio)',
  ],
  '单请求平均响应时间（ms）': <String>[
    '單一請求平均回應時間（ms）',
    'Average response time (ms)',
    '1 リクエストの平均応答時間（ms）',
    'Tiempo medio de respuesta (ms)',
  ],
  '单请求响应大小（KB）': <String>[
    '單一請求回應大小（KB）',
    'Response size per request (KB)',
    '1 リクエストの応答サイズ（KB）',
    'Tamaño de respuesta por petición (KB)',
  ],
  '单请求请求体大小（KB）': <String>[
    '單一請求請求主體大小（KB）',
    'Request body size (KB)',
    '1 リクエストのリクエストボディサイズ（KB）',
    'Tamaño del cuerpo de la petición (KB)',
  ],
  '启用 Keep-Alive 并计入空闲连接': <String>[
    '啟用 Keep-Alive 並計入閒置連線',
    'Enable Keep-Alive and include idle connections',
    'Keep-Alive を有効にしてアイドル接続を計上',
    'Activar Keep-Alive e incluir conexiones inactivas',
  ],
  'Keep-Alive 空闲超时（秒）': <String>[
    'Keep-Alive 閒置逾時（秒）',
    'Keep-Alive idle timeout (s)',
    'Keep-Alive アイドルタイムアウト（秒）',
    'Tiempo de inactividad Keep-Alive (s)',
  ],
  '平均每连接请求数': <String>[
    '平均每連線請求數',
    'Average requests per connection',
    '1 接続あたりの平均リクエスト数',
    'Peticiones medias por conexión',
  ],
  "平均 QPS = 日均 PV ÷ 86400，峰值 QPS = 平均 QPS × 峰值系数；活跃请求并发采用 Little's Law：峰值 QPS × 平均响应时间（秒）。开启 Keep-Alive 时，空闲连接约等于（峰值 QPS ÷ 每连接请求数）× 空闲超时。":
      <String>[
        "平均 QPS = 日均 PV ÷ 86400，峰值 QPS = 平均 QPS × 峰值係數；活躍請求並發採用 Little's Law：峰值 QPS × 平均回應時間（秒）。開啟 Keep-Alive 時，閒置連線約等於（峰值 QPS ÷ 每連線請求數）× 閒置逾時。",
        "Average QPS = daily PV ÷ 86400; peak QPS = average QPS × peak factor. Active concurrency uses Little's Law: peak QPS × response time (s). With Keep-Alive, idle connections ≈ (peak QPS ÷ requests per connection) × idle timeout.",
        "平均 QPS = 日次 PV ÷ 86400、ピーク QPS = 平均 QPS × ピーク係数。アクティブ並列数は Little's Law（ピーク QPS × 平均応答時間（秒））で算出します。Keep-Alive 有効時、アイドル接続数は（ピーク QPS ÷ 1 接続あたりのリクエスト数）× アイドルタイムアウトにほぼ等しくなります。",
        "QPS medio = PV diarios ÷ 86400; QPS pico = QPS medio × factor pico. La concurrencia activa usa la ley de Little: QPS pico × tiempo de respuesta (s). Con Keep-Alive, las conexiones inactivas ≈ (QPS pico ÷ peticiones por conexión) × tiempo de inactividad.",
      ],
  '单机容量与冗余规划': <String>[
    '單機容量與冗餘規劃',
    'Per-instance capacity & redundancy',
    '単機容量と冗長化計画',
    'Capacidad por instancia y redundancia',
  ],
  '安全余量（%）': <String>[
    '安全餘量（%）',
    'Safety margin (%)',
    '安全余裕（%）',
    'Margen de seguridad (%)',
  ],
  '单实例最大并发连接数': <String>[
    '單一實例最大並發連線數',
    'Max concurrent connections per instance',
    '1 インスタンスの最大並列接続数',
    'Conexiones concurrentes máximas por instancia',
  ],
  '单机网卡带宽（Mbps）': <String>[
    '單機網卡頻寬（Mbps）',
    'NIC bandwidth per instance (Mbps)',
    '単機ネットワーク帯域（Mbps）',
    'Ancho de banda de NIC por instancia (Mbps)',
  ],
  '目标带宽利用率（%）': <String>[
    '目標頻寬利用率（%）',
    'Target bandwidth utilization (%)',
    '目標帯域使用率（%）',
    'Utilización objetivo del ancho de banda (%)',
  ],
  '单机 CPU 核数（Nginx worker 估算）': <String>[
    '單機 CPU 核心數（Nginx worker 估算）',
    'CPU cores per instance (Nginx worker estimate)',
    '単機 CPU コア数（Nginx worker 推定用）',
    'Núcleos de CPU por instancia (estimación de workers de Nginx)',
  ],
  '高可用要求至少 2 台（推荐生产开启）': <String>[
    '高可用要求至少 2 台（建議生產開啟）',
    'Require at least 2 instances for HA (recommended in production)',
    '高可用のため 2 台以上を要求（本番では有効を推奨）',
    'Exigir al menos 2 instancias para HA (recomendado en producción)',
  ],
  '服务器台数同时按连接并发与带宽两条线计算并取较大值，再叠加安全余量：单机有效带宽 = 网卡带宽 × 目标利用率；单实例可承载 QPS ≈ 单实例并发连接数 ÷ 平均响应时间。':
      <String>[
        '伺服器台數同時按連線並發與頻寬兩條線計算並取較大值，再疊加安全餘量：單機有效頻寬 = 網卡頻寬 × 目標利用率；單一實例可承載 QPS ≈ 單一實例並發連線數 ÷ 平均回應時間。',
        'Server count takes the larger requirement from connections and bandwidth, with safety margin: effective bandwidth = NIC bandwidth × target utilization; max QPS per instance ≈ max connections ÷ average response time.',
        'サーバー台数は接続並列数と帯域の両方から算出した必要台数の大きい方を採用し、安全余裕を加算します。単機の有効帯域 = ネットワーク帯域 × 目標使用率、1 インスタンスの処理可能 QPS ≈ 最大並列接続数 ÷ 平均応答時間。',
        'El número de servidores toma el mayor requisito entre conexiones y ancho de banda, con margen de seguridad: ancho de banda efectivo = ancho de banda de NIC × utilización objetivo; QPS máx. por instancia ≈ conexiones máximas ÷ tiempo medio de respuesta.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '估算结果': <String>['估算結果', 'Estimate results', '推定結果', 'Resultados estimados'],
  '复制估算结果': <String>['複製估算結果', 'Copy results', '推定結果をコピー', 'Copiar resultados'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '峰值 QPS': <String>['峰值 QPS', 'Peak QPS', 'ピーク QPS', 'QPS pico'],
  '平均 {n} QPS': <String>[
    '平均 {n} QPS',
    'Avg {n} QPS',
    '平均 {n} QPS',
    'QPS medio {n}',
  ],
  '活跃请求并发': <String>[
    '活躍請求並發',
    'Active concurrency',
    'アクティブ並列数',
    'Concurrencia activa',
  ],
  '响应时间 {n} ms': <String>[
    '回應時間 {n} ms',
    'Response time {n} ms',
    '応答時間 {n} ms',
    'Tiempo de respuesta {n} ms',
  ],
  '峰值总连接数': <String>[
    '峰值總連線數',
    'Peak total connections',
    'ピーク時の総接続数',
    'Conexiones totales máximas',
  ],
  '空闲 Keep-Alive {n}': <String>[
    '閒置 Keep-Alive {n}',
    'Idle Keep-Alive {n}',
    'アイドル Keep-Alive {n}',
    'Keep-Alive inactivas {n}',
  ],
  '峰值带宽（双向）': <String>[
    '峰值頻寬（雙向）',
    'Peak bandwidth (both directions)',
    'ピーク帯域（双方向）',
    'Ancho de banda pico (bidireccional)',
  ],
  '出 {out} / 入 {in}': <String>[
    '出 {out} / 入 {in}',
    'Out {out} / In {in}',
    '上り {out} / 下り {in}',
    'Sal {out} / Ent {in}',
  ],
  '推荐服务器台数': <String>[
    '建議伺服器台數',
    'Recommended servers',
    '推奨サーバー台数',
    'Servidores recomendados',
  ],
  '台': <String>['台', 'servers', '台', 'servidores'],
  '计算最少 {n} 台 · 瓶颈：{b}': <String>[
    '計算最少 {n} 台 · 瓶頸：{b}',
    'Minimum {n} servers · bottleneck: {b}',
    '最小 {n} 台 · ボトルネック：{b}',
    'Mínimo {n} servidores · cuello de botella: {b}',
  ],
  '并发与带宽均衡': <String>[
    '並發與頻寬均衡',
    'Balanced connections and bandwidth',
    '並列数と帯域のバランス',
    'Conexiones y ancho de banda equilibrados',
  ],
  '并发连接/响应时间': <String>[
    '並發連線/回應時間',
    'Connections / response time',
    '並列接続 / 応答時間',
    'Conexiones / tiempo de respuesta',
  ],
  '带宽': <String>['頻寬', 'Bandwidth', '帯域', 'Ancho de banda'],
  '单机分摊连接 / 带宽': <String>[
    '單機分攤連線 / 頻寬',
    'Per-server connections / bandwidth',
    '単機あたり接続 / 帯域',
    'Conexiones / ancho de banda por servidor',
  ],
  '峰值 QPS 约 {n}': <String>[
    '峰值 QPS 約 {n}',
    'Peak QPS ≈ {n}',
    'ピーク QPS 約 {n}',
    'QPS pico ≈ {n}',
  ],
  '单机可承载 QPS': <String>[
    '單機可承載 QPS',
    'Max QPS per instance',
    '単機の処理可能 QPS',
    'QPS máx. por instancia',
  ],
  '单实例 {c} 并发 ÷ {ms}ms': <String>[
    '單一實例 {c} 並發 ÷ {ms}ms',
    'Instance max {c} connections ÷ {ms}ms',
    '1 インスタンス {c} 並列 ÷ {ms}ms',
    'Instancia máx. {c} conexiones ÷ {ms}ms',
  ],
  '月流量估算': <String>[
    '月流量估算',
    'Monthly traffic',
    '月次トラフィック推定',
    'Estimación de tráfico mensual',
  ],
  '出 {out} / 入 {in} TB': <String>[
    '出 {out} / 入 {in} TB',
    'Out {out} / In {in} TB',
    '上り {out} / 下り {in} TB',
    'Sal {out} / Ent {in} TB',
  ],
  '单机利用率（含安全余量分摊）': <String>[
    '單機利用率（含安全餘量分攤）',
    'Per-server utilization (with safety margin)',
    '単機使用率（安全余裕を含む）',
    'Utilización por servidor (con margen de seguridad)',
  ],
  '连接利用率': <String>[
    '連線利用率',
    'Connection utilization',
    '接続使用率',
    'Utilización de conexiones',
  ],
  '带宽利用率': <String>[
    '頻寬利用率',
    'Bandwidth utilization',
    '帯域使用率',
    'Utilización de ancho de banda',
  ],
  '目标 ≤ {n}%': <String>[
    '目標 ≤ {n}%',
    'target ≤ {n}%',
    '目標 ≤ {n}%',
    'objetivo ≤ {n}%',
  ],
  '日流量约 {gb} GB（双向）；含 {margin}% 冗余后规划连接 {conn}，规划带宽 {bw} Mbps。': <String>[
    '日流量約 {gb} GB（雙向）；含 {margin}% 冗餘後規劃連線 {conn}，規劃頻寬 {bw} Mbps。',
    'Daily traffic ≈ {gb} GB (both directions); with {margin}% margin: planned connections {conn}, planned bandwidth {bw} Mbps.',
    '日次トラフィック約 {gb} GB（双方向）。{margin}% の冗長を含めると計画接続数 {conn}、計画帯域 {bw} Mbps。',
    'Tráfico diario ≈ {gb} GB (bidireccional); con {margin}% de margen: conexiones planificadas {conn}, ancho de banda planificado {bw} Mbps.',
  ],
  '计算过程摘要': <String>[
    '計算過程摘要',
    'Calculation summary',
    '計算過程の概要',
    'Resumen del cálculo',
  ],
  '平均 QPS / 峰值 QPS': <String>[
    '平均 QPS / 峰值 QPS',
    'Average QPS / peak QPS',
    '平均 QPS / ピーク QPS',
    'QPS medio / QPS pico',
  ],
  '活跃并发 = 峰值 QPS × 响应时间': <String>[
    '活躍並發 = 峰值 QPS × 回應時間',
    'Active concurrency = peak QPS × response time',
    'アクティブ並列数 = ピーク QPS × 応答時間',
    'Concurrencia activa = QPS pico × tiempo de respuesta',
  ],
  '并发线需要 / 带宽线需要': <String>[
    '並發線需要 / 頻寬線需要',
    'Servers for connections / bandwidth',
    '接続線の必要台数 / 帯域線の必要台数',
    'Servidores por conexiones / por ancho de banda',
  ],
  '{a} 台 / {b} 台': <String>[
    '{a} 台 / {b} 台',
    '{a} / {b} servers',
    '{a} 台 / {b} 台',
    '{a} / {b} servidores',
  ],
  '单机有效带宽（网卡 × 目标利用率）': <String>[
    '單機有效頻寬（網卡 × 目標利用率）',
    'Effective bandwidth (NIC × target utilization)',
    '単機の有効帯域（ネットワーク帯域 × 目標使用率）',
    'Ancho de banda efectivo (NIC × utilización objetivo)',
  ],
  '高可用至少 2 台': <String>[
    '高可用至少 2 台',
    'HA at least 2 servers',
    '高可用の 2 台以上',
    'HA al menos 2 servidores',
  ],
  '是': <String>['是', 'Yes', 'はい', 'Sí'],
  '否': <String>['否', 'No', 'いいえ', 'No'],
  '风险与优化建议': <String>[
    '風險與最佳化建議',
    'Risks & recommendations',
    'リスクと最適化の提案',
    'Riesgos y recomendaciones',
  ],
  '未发现明显风险。仍建议结合线上监控与压测结果持续校准容量规划。': <String>[
    '未發現明顯風險。仍建議結合線上監控與壓測結果持續校準容量規劃。',
    'No obvious risks. Still validate capacity plans with production monitoring and load tests.',
    '目立ったリスクは見つかりませんでした。ただし本番監視と負荷試験の結果で容量計画を継続的に見直すことを推奨します。',
    'No se detectaron riesgos evidentes. Aún así, valida los planes de capacidad con monitorización y pruebas de carga.',
  ],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  'Keep-Alive 空闲连接约 {idle}，已超过活跃请求并发 {active}；注意连接数与文件描述符消耗，可适当降低 keepalive_timeout 或增加每连接请求数。':
      <String>[
        'Keep-Alive 閒置連線約 {idle}，已超過活躍請求並發 {active}；注意連線數與檔案描述符消耗，可適當降低 keepalive_timeout 或增加每連線請求數。',
        'Idle Keep-Alive connections ≈ {idle}, exceeding active concurrency {active}; watch connection and file descriptor usage and lower keepalive_timeout or raise requests per connection.',
        'Keep-Alive のアイドル接続が約 {idle} で、アクティブなリクエスト並列数 {active} を超えています。接続数とファイルディスクリプタの消費に注意し、keepalive_timeout を下げるか 1 接続あたりのリクエスト数を増やしてください。',
        'Conexiones Keep-Alive inactivas ≈ {idle}, por encima de la concurrencia activa {active}; vigila el consumo de conexiones y descriptores de archivo y reduce keepalive_timeout o aumenta las peticiones por conexión.',
      ],
  '按当前流量计算最少 {min} 台即可承载，但已启用高可用至少 2 台；可接受冗余成本以换取故障切换能力。': <String>[
    '按目前流量計算最少 {min} 台即可承載，但已啟用高可用至少 2 台；可接受冗餘成本以換取故障切換能力。',
    'Traffic needs at least {min} server(s), but HA requires 2; accept the redundancy cost for failover.',
    '現在のトラフィックでは最小 {min} 台で処理できますが、高可用のため 2 台以上が有効になっています。フェイルオーバー能力のために冗長コストを受け入れましょう。',
    'El tráfico necesita al menos {min} servidor(es), pero HA exige 2; acepta el coste de redundancia a cambio de la capacidad de conmutación por error.',
  ],
  '未启用高可用至少 2 台：单台故障会导致服务中断，生产环境建议开启。': <String>[
    '未啟用高可用至少 2 台：單台故障會導致服務中斷，生產環境建議開啟。',
    'HA (2+ servers) is off: a single failure causes downtime — enable it in production.',
    '高可用（2 台以上）が無効です。1 台の障害でサービスが停止するため、本番環境では有効にすることを推奨します。',
    'HA (2+ servidores) desactivado: un solo fallo provoca una caída; actívalo en producción.',
  ],
  '安全余量仅 {v}%，建议至少保留 20% 到 30% 余量应对流量突发与发布抖动。': <String>[
    '安全餘量僅 {v}%，建議至少保留 20% 到 30% 餘量應對流量突發與部署抖動。',
    'Safety margin is only {v}%; keep 20–30% for traffic spikes and deployments.',
    '安全余裕が {v}% しかありません。トラフィックの急増やデプロイの変動に備えて 20%〜30% の余裕を確保してください。',
    'El margen de seguridad es solo {v}%; mantén un 20–30% para picos de tráfico y despliegues.',
  ],
  '目标带宽利用率 {v}% 偏高，建议控制在 70% 以内，避免突发流量打满网卡。': <String>[
    '目標頻寬利用率 {v}% 偏高，建議控制在 70% 以內，避免突發流量打滿網卡。',
    'Target bandwidth utilization {v}% is high; keep it within 70% to avoid saturating the NIC.',
    '目標帯域使用率 {v}% は高めです。急なトラフィックでネットワークが飽和しないよう 70% 以内に抑えてください。',
    'La utilización objetivo del ancho de banda {v}% es alta; mantenla dentro del 70% para no saturar la NIC.',
  ],
  '单请求响应时间 {v} ms 偏长，慢接口会显著放大并发与线程占用，建议排查慢查询或增加缓存。': <String>[
    '單一請求回應時間 {v} ms 偏長，慢介面會顯著放大並發與執行緒佔用，建議排查慢查詢或增加快取。',
    'Response time {v} ms is long; slow endpoints amplify concurrency and thread usage — check slow queries or add caching.',
    '応答時間 {v} ms は長めです。遅いエンドポイントは並列数とスレッド消費を大きく増やすため、遅いクエリの調査やキャッシュ追加を検討してください。',
    'El tiempo de respuesta {v} ms es elevado; los endpoints lentos amplifican la concurrencia y el uso de hilos — revisa consultas lentas o añade caché.',
  ],
  '单请求响应大小约 {v} KB（≥1MB），大响应体容易成为带宽瓶颈，建议启用压缩、CDN 或对象存储分片下载。': <String>[
    '單一請求回應大小約 {v} KB（≥1MB），大回應主體容易成為頻寬瓶頸，建議啟用壓縮、CDN 或物件儲存分段下載。',
    'Response size ≈ {v} KB (≥1MB) can become a bandwidth bottleneck; enable compression, CDN or object-storage range downloads.',
    '1 リクエストの応答サイズが約 {v} KB（≥1MB）あります。大きなレスポンスは帯域のボトルネックになりやすいため、圧縮、CDN、オブジェクトストレージの分割ダウンロードの活用を推奨します。',
    'El tamaño de respuesta ≈ {v} KB (≥1MB) puede convertirse en un cuello de botella de ancho de banda; activa compresión, CDN o descargas por rangos desde almacenamiento de objetos.',
  ],
  '峰值系数 {v} 偏高，请结合活动或秒杀流量曲线预留足够余量并提前压测。': <String>[
    '峰值係數 {v} 偏高，請結合活動或秒殺流量曲線預留足夠餘量並提前壓測。',
    'Peak factor {v} is high; reserve enough headroom for campaigns and load test early.',
    'ピーク係数 {v} は高めです。キャンペーンやフラッシュセールのトラフィック曲線を踏まえて十分な余裕を確保し、事前に負荷試験を実施してください。',
    'El factor pico {v} es alto; reserva suficiente margen para campañas o flash sales y realiza pruebas de carga con antelación.',
  ],
  '单机连接利用率约 {v}%，接近单实例并发上限，建议增加服务器或提升单实例最大连接数。': <String>[
    '單機連線利用率約 {v}%，接近單一實例並發上限，建議增加伺服器或提升單一實例最大連線數。',
    'Per-server connection utilization ≈ {v}%, close to the instance limit; add servers or raise max connections.',
    '単機の接続使用率が約 {v}% で、1 インスタンスの並列上限に近づいています。サーバーを増やすか、1 インスタンスの最大接続数を引き上げてください。',
    'La utilización de conexiones por servidor ≈ {v}%, cerca del límite de la instancia; añade servidores o aumenta las conexiones máximas.',
  ],
  '当前瓶颈为并发连接与响应时间：连接需求高于带宽需求，优先优化响应时间、减少空闲连接或增加服务器。': <String>[
    '目前瓶頸為並發連線與回應時間：連線需求高於頻寬需求，優先最佳化回應時間、減少閒置連線或增加伺服器。',
    'Connection/response time is the bottleneck: optimize response time, reduce idle connections or add servers.',
    '現在のボトルネックは並列接続と応答時間です。接続需要が帯域需要を上回っているため、応答時間の短縮、アイドル接続の削減、サーバー追加を優先してください。',
    'El cuello de botella son las conexiones y el tiempo de respuesta: optimiza el tiempo de respuesta, reduce las conexiones inactivas o añade servidores.',
  ],
  '当前瓶颈为带宽：建议启用 gzip/brotli 压缩、静态资源 CDN，或升级网卡/出口带宽。': <String>[
    '目前瓶頸為頻寬：建議啟用 gzip/brotli 壓縮、靜態資源 CDN，或升級網卡/出口頻寬。',
    'Bandwidth is the bottleneck: enable gzip/brotli, use a CDN for static assets, or upgrade the NIC/egress bandwidth.',
    '現在のボトルネックは帯域です。gzip/brotli 圧縮の有効化、静的リソースの CDN 利用、またはネットワーク / 出口帯域の増強を検討してください。',
    'El cuello de botella es el ancho de banda: activa gzip/brotli, usa un CDN para recursos estáticos o mejora la NIC / el ancho de banda de salida.',
  ],
  '未启用 Keep-Alive：短连接会增加 TCP 握手开销，但可避免空闲连接占用，请结合业务实测取舍。': <String>[
    '未啟用 Keep-Alive：短連線會增加 TCP 握手開銷，但可避免閒置連線佔用，請結合業務實測取捨。',
    'Keep-Alive is off: short connections add TCP handshake overhead but avoid idle connection usage — test with your workload.',
    'Keep-Alive が無効です。短い接続は TCP ハンドシェイクのオーバーヘッドを増やしますが、アイドル接続の消費を避けられます。業務に合わせて実測し判断してください。',
    'Keep-Alive desactivado: las conexiones cortas añaden coste de handshake TCP pero evitan el uso de conexiones inactivas — pruébalo con tu carga real.',
  ],
  '配置建议与压测命令': <String>[
    '設定建議與壓測命令',
    'Configuration & load-test commands',
    '設定提案と負荷試験コマンド',
    'Configuración y comandos de prueba de carga',
  ],
  'Nginx 建议': <String>[
    'Nginx 建議',
    'Nginx suggestions',
    'Nginx の提案',
    'Sugerencias para Nginx',
  ],
  'Tomcat / Java 建议': <String>[
    'Tomcat / Java 建議',
    'Tomcat / Java suggestions',
    'Tomcat / Java の提案',
    'Sugerencias para Tomcat / Java',
  ],
  '压测与观测命令': <String>[
    '壓測與觀測命令',
    'Load-test & monitoring commands',
    '負荷試験と監視コマンド',
    'Comandos de prueba de carga y monitorización',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '配置建议与压测连接数基于当前估算，实际容量请以压测结果与线上监控（QPS、P99 延迟、连接数、带宽、CPU/内存）持续校准；变更 Nginx/Tomcat 配置后逐步放量并观察错误率与尾延迟。':
      <String>[
        '設定建議與壓測連線數基於目前估算，實際容量請以壓測結果與線上監控（QPS、P99 延遲、連線數、頻寬、CPU/記憶體）持續校準；變更 Nginx/Tomcat 設定後逐步放量並觀察錯誤率與尾延遲。',
        'Config and load-test concurrency are based on current estimates; calibrate with load tests and monitoring (QPS, P99, connections, bandwidth, CPU/memory), and roll out Nginx/Tomcat changes gradually while watching errors and tail latency.',
        '設定提案と負荷試験の並列数は現在の推定に基づくものです。実際の容量は負荷試験結果と本番監視（QPS、P99 レイテンシ、接続数、帯域、CPU / メモリ）で継続的に調整してください。Nginx / Tomcat 設定の変更後は段階的にトラフィックを流し、エラー率とテールレイテンシを観察します。',
        'La configuración y la concurrencia de prueba se basan en la estimación actual; calibra con pruebas de carga y monitorización (QPS, P99, conexiones, ancho de banda, CPU/memoria) y despliega los cambios de Nginx/Tomcat gradualmente vigilando errores y latencia de cola.',
      ],
  '估算说明': <String>[
    '估算說明',
    'Estimate notes',
    '見積もりの説明',
    'Notas de la estimación',
  ],
  '平均 QPS = 日均 PV ÷ 86400；峰值 QPS = 平均 QPS × 峰值系数（峰值系数需结合业务曲线，如活动/秒杀可能达到 5–10 倍以上）。':
      <String>[
        '平均 QPS = 日均 PV ÷ 86400；峰值 QPS = 平均 QPS × 峰值係數（峰值係數需結合業務曲線，如活動/秒殺可能達到 5–10 倍以上）。',
        'Average QPS = daily PV ÷ 86400; peak QPS = average QPS × peak factor (campaigns/flash sales may reach 5–10× or more).',
        '平均 QPS = 日次 PV ÷ 86400、ピーク QPS = 平均 QPS × ピーク係数（キャンペーンやフラッシュセールでは 5〜10 倍以上に達することもあります）。',
        'QPS medio = PV diarios ÷ 86400; QPS pico = QPS medio × factor pico (campañas o flash sales pueden alcanzar 5–10× o más).',
      ],
  "活跃请求并发按 Little's Law 估算：并发 = 峰值 QPS × 平均响应时间（秒）；响应时间应按服务端处理与响应耗时取值，慢接口会显著放大并发与线程需求。":
      <String>[
        "活躍請求並發按 Little's Law 估算：並發 = 峰值 QPS × 平均回應時間（秒）；回應時間應按伺服器處理與回應耗時取值，慢介面會顯著放大並發與執行緒需求。",
        "Active concurrency uses Little's Law: concurrency = peak QPS × average response time (s); slow endpoints greatly amplify concurrency and thread needs.",
        "アクティブ並列数は Little's Law で推定します：並列数 = ピーク QPS × 平均応答時間（秒）。応答時間はサーバー処理と応答の実測値を用い、遅いエンドポイントは並列数とスレッド需要を大きく増やします。",
        "La concurrencia activa usa la ley de Little: concurrencia = QPS pico × tiempo medio de respuesta (s); los endpoints lentos amplifican mucho la concurrencia y los hilos.",
      ],
  '峰值总连接数 = 活跃请求并发 + Keep-Alive 空闲连接；空闲连接约等于（峰值 QPS ÷ 每连接请求数）× Keep-Alive 空闲超时，短连接可关闭 Keep-Alive 或把超时设为 0。':
      <String>[
        '峰值總連線數 = 活躍請求並發 + Keep-Alive 閒置連線；閒置連線約等於（峰值 QPS ÷ 每連線請求數）× Keep-Alive 閒置逾時，短連線可關閉 Keep-Alive 或把逾時設為 0。',
        'Peak total connections = active concurrency + idle Keep-Alive connections; idle ≈ (peak QPS ÷ requests per connection) × idle timeout. For short connections, disable Keep-Alive or set timeout to 0.',
        'ピーク時の総接続数 = アクティブ並列数 + Keep-Alive アイドル接続数。アイドル接続数はほぼ（ピーク QPS ÷ 1 接続あたりのリクエスト数）× Keep-Alive アイドルタイムアウトです。短い接続では Keep-Alive を無効にするかタイムアウトを 0 にしてください。',
        'Conexiones totales máximas = concurrencia activa + conexiones Keep-Alive inactivas; las inactivas ≈ (QPS pico ÷ peticiones por conexión) × tiempo de inactividad. Para conexiones cortas, desactiva Keep-Alive o pon el tiempo a 0.',
      ],
  '带宽按双向合计估算：峰值 QPS ×（响应大小 + 请求体大小）× 1024 × 8 ÷ 10⁶ Mbps；月流量按 30 天估算（1 TB = 10¹² 字节、1 GB = 10⁹ 字节）。':
      <String>[
        '頻寬按雙向合計估算：峰值 QPS ×（回應大小 + 請求主體大小）× 1024 × 8 ÷ 10⁶ Mbps；月流量按 30 天估算（1 TB = 10¹² 位元組、1 GB = 10⁹ 位元組）。',
        'Bandwidth is bidirectional: peak QPS × (response size + request body size) × 1024 × 8 ÷ 10⁶ Mbps; monthly traffic assumes 30 days (1 TB = 10¹² bytes, 1 GB = 10⁹ bytes).',
        '帯域は双方向合計で推定します：ピーク QPS ×（応答サイズ + リクエストボディサイズ）× 1024 × 8 ÷ 10⁶ Mbps。月次トラフィックは 30 日で計算します（1 TB = 10¹² バイト、1 GB = 10⁹ バイト）。',
        'El ancho de banda es bidireccional: QPS pico × (tamaño de respuesta + cuerpo de petición) × 1024 × 8 ÷ 10⁶ Mbps; el tráfico mensual asume 30 días (1 TB = 10¹² bytes, 1 GB = 10⁹ bytes).',
      ],
  '服务器台数分别按连接并发（规划连接 ÷ 单实例最大并发）与带宽（规划带宽 ÷（网卡带宽 × 目标利用率））计算并取较大值，再叠加安全余量与高可用下限；真实瓶颈还可能来自 CPU、数据库连接池、下游依赖与 GC。':
      <String>[
        '伺服器台數分別按連線並發（規劃連線 ÷ 單一實例最大並發）與頻寬（規劃頻寬 ÷（網卡頻寬 × 目標利用率））計算並取較大值，再疊加安全餘量與高可用下限；真實瓶頸還可能來自 CPU、資料庫連線池、下游相依與 GC。',
        'Server count is the larger of connection-based (planned connections ÷ max per instance) and bandwidth-based (planned bandwidth ÷ (NIC × target utilization)) requirements, with safety margin and HA floor; real bottlenecks may also come from CPU, DB pools, downstream dependencies and GC.',
        'サーバー台数は接続並列（計画接続数 ÷ 1 インスタンスの最大並列数）と帯域（計画帯域 ÷（ネットワーク帯域 × 目標使用率））からそれぞれ算出した値の大きい方を採用し、安全余裕と高可用の下限を加えます。実際のボトルネックは CPU、DB 接続プール、下流依存、GC などからも生じます。',
        'El número de servidores es el mayor entre el requisito por conexiones (conexiones planificadas ÷ máx. por instancia) y por ancho de banda (ancho de banda planificado ÷ (NIC × utilización objetivo)), con margen de seguridad y mínimo de HA; cuellos de botella reales también pueden venir de CPU, pools de BD, dependencias y GC.',
      ],
  '单机可承载 QPS = 单实例最大并发连接数 ÷ 平均响应时间（秒），该值忽略 CPU/下游限制，仅作理论上限参考；Tomcat 的线程数与 Nginx 的 worker_connections 需结合压测验证。':
      <String>[
        '單機可承載 QPS = 單一實例最大並發連線數 ÷ 平均回應時間（秒），該值忽略 CPU/下游限制，僅作理論上限參考；Tomcat 的執行緒數與 Nginx 的 worker_connections 需結合壓測驗證。',
        'Max QPS per instance = max connections ÷ average response time (s); CPU/downstream limits are ignored, so treat it as a theoretical ceiling. Validate Tomcat threads and Nginx worker_connections with load tests.',
        '単機の処理可能 QPS = 1 インスタンスの最大並列接続数 ÷ 平均応答時間（秒）。CPU や下流の制限は考慮していないため理論上の上限とし、Tomcat のスレッド数と Nginx の worker_connections は負荷試験で検証してください。',
        'QPS máx. por instancia = conexiones máximas ÷ tiempo medio de respuesta (s); ignora límites de CPU/dependencias, así que es un techo teórico. Valida los hilos de Tomcat y worker_connections de Nginx con pruebas de carga.',
      ],
  'Nginx 建议按反向代理每客户端连接约占 2 个连接槽估算，worker_rlimit_nofile 还需与 systemd LimitNOFILE、ulimit -n、fs.file-max 配合；纯静态场景可适当调低。':
      <String>[
        'Nginx 建議按反向代理每用戶端連線約佔 2 個連線槽估算，worker_rlimit_nofile 還需與 systemd LimitNOFILE、ulimit -n、fs.file-max 配合；純靜態情境可適當調低。',
        'Nginx assumes ~2 connection slots per client for reverse proxying; worker_rlimit_nofile must align with systemd LimitNOFILE, ulimit -n and fs.file-max. Pure static sites can lower it.',
        'Nginx の提案は、リバースプロキシで 1 クライアント接続が約 2 つの接続スロットを使うと仮定しています。worker_rlimit_nofile は systemd の LimitNOFILE、ulimit -n、fs.file-max と合わせて調整してください。純粋な静的サイトでは下げてもかまいません。',
        'Nginx asume ~2 slots de conexión por cliente al hacer proxy inverso; worker_rlimit_nofile debe coordinarse con systemd LimitNOFILE, ulimit -n y fs.file-max. Los sitios puramente estáticos pueden reducirlo.',
      ],
  '上云时出向流量通常单独计费，请重点关注月出向流量估算；启用压缩、HTTP/2、CDN、对象存储与图片处理可显著降低带宽与连接开销。': <String>[
    '上雲時出向流量通常單獨計費，請重點關注月出向流量估算；啟用壓縮、HTTP/2、CDN、物件儲存與圖片處理可顯著降低頻寬與連線開銷。',
    'Cloud egress is usually billed separately — watch monthly outbound traffic. Compression, HTTP/2, CDN, object storage and image processing can greatly reduce bandwidth and connection overhead.',
    'クラウドではアウトバウンドトラフィックが別課金になることが多いため、月間のアウトバウンド流量に注目してください。圧縮、HTTP/2、CDN、オブジェクトストレージ、画像処理を活用すると帯域と接続のコストを大幅に減らせます。',
    'En la nube la salida suele facturarse aparte — vigila el tráfico mensual de salida. La compresión, HTTP/2, CDN, el almacenamiento de objetos y el procesamiento de imágenes reducen mucho el ancho de banda y el uso de conexiones.',
  ],
  '日均请求量（PV/天）必须大于 0': <String>[
    '日均請求量（PV/天）必須大於 0',
    'Daily requests (PV/day) must be greater than 0',
    '日次リクエスト数（PV/日）は 0 より大きい必要があります',
    'Las peticiones diarias (PV/día) deben ser mayores que 0',
  ],
  '峰值系数必须大于等于 1': <String>[
    '峰值係數必須大於等於 1',
    'Peak factor must be at least 1',
    'ピーク係数は 1 以上である必要があります',
    'El factor pico debe ser al menos 1',
  ],
  '单请求平均响应时间必须大于 0': <String>[
    '單一請求平均回應時間必須大於 0',
    'Average response time must be greater than 0',
    '1 リクエストの平均応答時間は 0 より大きい必要があります',
    'El tiempo medio de respuesta debe ser mayor que 0',
  ],
  '单请求响应大小必须大于 0': <String>[
    '單一請求回應大小必須大於 0',
    'Response size must be greater than 0',
    '1 リクエストの応答サイズは 0 より大きい必要があります',
    'El tamaño de respuesta debe ser mayor que 0',
  ],
  '单请求请求体大小不能小于 0': <String>[
    '單一請求請求主體大小不能小於 0',
    'Request body size cannot be negative',
    '1 リクエストのリクエストボディサイズは 0 未満にできません',
    'El tamaño del cuerpo de la petición no puede ser negativo',
  ],
  '安全余量需在 0% 到 90% 之间': <String>[
    '安全餘量需在 0% 到 90% 之間',
    'Safety margin must be between 0% and 90%',
    '安全余裕は 0%〜90% の範囲で指定してください',
    'El margen de seguridad debe estar entre 0% y 90%',
  ],
  '单实例最大并发连接数必须大于 0': <String>[
    '單一實例最大並發連線數必須大於 0',
    'Max connections per instance must be greater than 0',
    '1 インスタンスの最大並列接続数は 0 より大きい必要があります',
    'Las conexiones máximas por instancia deben ser mayores que 0',
  ],
  '单机网卡带宽必须大于 0': <String>[
    '單機網卡頻寬必須大於 0',
    'NIC bandwidth must be greater than 0',
    '単機ネットワーク帯域は 0 より大きい必要があります',
    'El ancho de banda de la NIC debe ser mayor que 0',
  ],
  '目标带宽利用率需在 0% 到 100% 之间': <String>[
    '目標頻寬利用率需在 0% 到 100% 之間',
    'Target bandwidth utilization must be between 0% and 100%',
    '目標帯域使用率は 0%〜100% の範囲で指定してください',
    'La utilización objetivo del ancho de banda debe estar entre 0% y 100%',
  ],
  '单机 CPU 核数必须为大于等于 1 的整数': <String>[
    '單機 CPU 核心數必須為大於等於 1 的整數',
    'CPU cores must be an integer of at least 1',
    '単機 CPU コア数は 1 以上の整数である必要があります',
    'Los núcleos de CPU deben ser un entero de al menos 1',
  ],
  'Keep-Alive 空闲超时必须大于 0': <String>[
    'Keep-Alive 閒置逾時必須大於 0',
    'Keep-Alive idle timeout must be greater than 0',
    'Keep-Alive のアイドルタイムアウトは 0 より大きい必要があります',
    'El tiempo de inactividad Keep-Alive debe ser mayor que 0',
  ],
  '平均每连接请求数必须大于等于 1': <String>[
    '平均每連線請求數必須大於等於 1',
    'Average requests per connection must be at least 1',
    '1 接続あたりの平均リクエスト数は 1 以上である必要があります',
    'Las peticiones medias por conexión deben ser al menos 1',
  ],
});

enum _CapacityTab { nginx, tomcat, benchmark }

class ServerConcurrencyCalcPage extends StatefulWidget {
  const ServerConcurrencyCalcPage({super.key});

  @override
  State<ServerConcurrencyCalcPage> createState() =>
      _ServerConcurrencyCalcPageState();
}

class _ServerConcurrencyCalcPageState extends State<ServerConcurrencyCalcPage> {
  final TextEditingController _pvCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.dailyPv),
  );
  final TextEditingController _peakCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.peakFactor),
  );
  final TextEditingController _respTimeCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.responseTimeMs),
  );
  final TextEditingController _respSizeCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.responseSizeKb),
  );
  final TextEditingController _reqBodyCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.requestBodyKb),
  );
  final TextEditingController _kaTimeoutCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.keepAliveTimeoutSec),
  );
  final TextEditingController _kaRpsCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.requestsPerConnection),
  );
  final TextEditingController _marginCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.safetyMarginPct),
  );
  final TextEditingController _maxConnCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.instanceMaxConnections),
  );
  final TextEditingController _nicBwCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.nicBandwidthMbps),
  );
  final TextEditingController _targetUtilCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.targetUtilizationPct),
  );
  final TextEditingController _cpuCtrl = TextEditingController(
    text: opsFmtNum(kDefaultCapacityInput.cpuCores),
  );

  CapacityInput _input = kDefaultCapacityInput;
  _CapacityTab _tab = _CapacityTab.nginx;

  @override
  void dispose() {
    _pvCtrl.dispose();
    _peakCtrl.dispose();
    _respTimeCtrl.dispose();
    _respSizeCtrl.dispose();
    _reqBodyCtrl.dispose();
    _kaTimeoutCtrl.dispose();
    _kaRpsCtrl.dispose();
    _marginCtrl.dispose();
    _maxConnCtrl.dispose();
    _nicBwCtrl.dispose();
    _targetUtilCtrl.dispose();
    _cpuCtrl.dispose();
    super.dispose();
  }

  double _num(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 0;
    return double.tryParse(s) ?? double.nan;
  }

  CapacityInput _readInput() => CapacityInput(
    dailyPv: _num(_pvCtrl.text),
    peakFactor: _num(_peakCtrl.text),
    responseTimeMs: _num(_respTimeCtrl.text),
    responseSizeKb: _num(_respSizeCtrl.text),
    requestBodyKb: _num(_reqBodyCtrl.text),
    keepAlive: _input.keepAlive,
    keepAliveTimeoutSec: _num(_kaTimeoutCtrl.text),
    requestsPerConnection: _num(_kaRpsCtrl.text),
    safetyMarginPct: _num(_marginCtrl.text),
    instanceMaxConnections: _num(_maxConnCtrl.text),
    nicBandwidthMbps: _num(_nicBwCtrl.text),
    targetUtilizationPct: _num(_targetUtilCtrl.text),
    cpuCores: _num(_cpuCtrl.text),
    highAvailability: _input.highAvailability,
  );

  void _syncControllers(CapacityInput v) {
    _pvCtrl.text = opsFmtNum(v.dailyPv);
    _peakCtrl.text = opsFmtNum(v.peakFactor);
    _respTimeCtrl.text = opsFmtNum(v.responseTimeMs);
    _respSizeCtrl.text = opsFmtNum(v.responseSizeKb);
    _reqBodyCtrl.text = opsFmtNum(v.requestBodyKb);
    _kaTimeoutCtrl.text = opsFmtNum(v.keepAliveTimeoutSec);
    _kaRpsCtrl.text = opsFmtNum(v.requestsPerConnection);
    _marginCtrl.text = opsFmtNum(v.safetyMarginPct);
    _maxConnCtrl.text = opsFmtNum(v.instanceMaxConnections);
    _nicBwCtrl.text = opsFmtNum(v.nicBandwidthMbps);
    _targetUtilCtrl.text = opsFmtNum(v.targetUtilizationPct);
    _cpuCtrl.text = opsFmtNum(v.cpuCores);
  }

  void _update() {
    setState(() => _input = _readInput());
  }

  void _applyPreset(CapacityPreset preset) {
    setState(() {
      _input = preset.patch;
      _syncControllers(preset.patch);
    });
  }

  void _setKeepAlive(bool v) =>
      setState(() => _input = _input.copyWith(keepAlive: v));

  void _setHa(bool v) =>
      setState(() => _input = _input.copyWith(highAvailability: v));

  Widget _numField({
    required String label,
    required Key key,
    required TextEditingController controller,
    double width = 180,
  }) {
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: opsNumberField(
          key: key,
          controller: controller,
          onChanged: (_) => _update(),
        ),
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required Key valueKey,
    String? sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            key: valueKey,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          if (sub != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _meter({
    required String title,
    required double value,
    required String desc,
    Key? barKey,
  }) {
    final pct = value.isFinite ? value.clamp(0.0, 100.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            '$title  $desc',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            key: barKey,
            value: pct / 100,
            minHeight: 6,
            backgroundColor: AppColors.surfaceHigher,
            color: value > 80 ? AppColors.error : AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _riskTag(CapacityRiskLevel level) {
    final color = switch (level) {
      CapacityRiskLevel.high => AppColors.error,
      CapacityRiskLevel.medium => AppColors.warning,
      CapacityRiskLevel.low => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        _l.t(kCapacityRiskLabel[level]!),
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _riskText(CapacityRisk r) {
    final vars = <String, String>{
      for (final e in (r.vars ?? const <String, Object?>{}).entries)
        e.key: formatCapacityVar(e.value),
    };
    return _l.tt(r.text, vars);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kServerConcurrencyCalcLang);
    final inp = _input;
    final errors = validateInput(inp);
    final result = calculate(inp);
    final risks = checkRisks(inp, result);
    final nginx = buildNginxConfig(inp, result);
    final tomcat = buildTomcatConfig(inp, result);
    final benchmark = buildBenchmarkCommands(inp, result);
    final summary = buildResultSummary(inp, result);
    final activeConfig = switch (_tab) {
      _CapacityTab.nginx => nginx,
      _CapacityTab.tomcat => tomcat,
      _CapacityTab.benchmark => benchmark,
    };
    final bottleneckText = switch (result.bottleneck) {
      Bottleneck.balanced => l.t('并发与带宽均衡'),
      Bottleneck.connections => l.t('并发连接/响应时间'),
      Bottleneck.bandwidth => l.t('带宽'),
    };
    final noteStyle = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 11.5,
      height: 1.55,
    );
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '按日均 PV、峰值系数、响应时间与响应大小估算 QPS、并发连接与带宽，给出服务器台数及 Nginx/Tomcat 配置建议',
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('场景预设')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kCapacityPresets)
                      _PresetButton(
                        key: Key('capacity-preset-${p.key}'),
                        title: l.t(p.label),
                        desc: l.t(p.desc),
                        onTap: () => _applyPreset(p),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('流量与请求模型')),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    _numField(
                      label: l.t('日均请求量（PV/天）'),
                      key: const Key('capacity-pv'),
                      controller: _pvCtrl,
                    ),
                    _numField(
                      label: l.t('峰值系数（峰值 QPS ÷ 平均 QPS）'),
                      key: const Key('capacity-peak-factor'),
                      controller: _peakCtrl,
                    ),
                    _numField(
                      label: l.t('单请求平均响应时间（ms）'),
                      key: const Key('capacity-response-time'),
                      controller: _respTimeCtrl,
                    ),
                    _numField(
                      label: l.t('单请求响应大小（KB）'),
                      key: const Key('capacity-response-size'),
                      controller: _respSizeCtrl,
                    ),
                    _numField(
                      label: l.t('单请求请求体大小（KB）'),
                      key: const Key('capacity-request-body'),
                      controller: _reqBodyCtrl,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OpsCheckTile(
                    key: const Key('capacity-keepalive'),
                    label: l.t('启用 Keep-Alive 并计入空闲连接'),
                    checked: inp.keepAlive,
                    onChanged: _setKeepAlive,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    IgnorePointer(
                      ignoring: !inp.keepAlive,
                      child: Opacity(
                        opacity: inp.keepAlive ? 1 : 0.5,
                        child: _numField(
                          label: l.t('Keep-Alive 空闲超时（秒）'),
                          key: const Key('capacity-ka-timeout'),
                          controller: _kaTimeoutCtrl,
                        ),
                      ),
                    ),
                    IgnorePointer(
                      ignoring: !inp.keepAlive,
                      child: Opacity(
                        opacity: inp.keepAlive ? 1 : 0.5,
                        child: _numField(
                          label: l.t('平均每连接请求数'),
                          key: const Key('capacity-ka-rps'),
                          controller: _kaRpsCtrl,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    "平均 QPS = 日均 PV ÷ 86400，峰值 QPS = 平均 QPS × 峰值系数；活跃请求并发采用 Little's Law：峰值 QPS × 平均响应时间（秒）。开启 Keep-Alive 时，空闲连接约等于（峰值 QPS ÷ 每连接请求数）× 空闲超时。",
                  ),
                  style: noteStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('单机容量与冗余规划')),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    _numField(
                      label: l.t('安全余量（%）'),
                      key: const Key('capacity-margin'),
                      controller: _marginCtrl,
                      width: 150,
                    ),
                    _numField(
                      label: l.t('单实例最大并发连接数'),
                      key: const Key('capacity-max-conn'),
                      controller: _maxConnCtrl,
                    ),
                    _numField(
                      label: l.t('单机网卡带宽（Mbps）'),
                      key: const Key('capacity-nic-bw'),
                      controller: _nicBwCtrl,
                    ),
                    _numField(
                      label: l.t('目标带宽利用率（%）'),
                      key: const Key('capacity-target-util'),
                      controller: _targetUtilCtrl,
                      width: 170,
                    ),
                    _numField(
                      label: l.t('单机 CPU 核数（Nginx worker 估算）'),
                      key: const Key('capacity-cpu'),
                      controller: _cpuCtrl,
                      width: 210,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OpsCheckTile(
                    key: const Key('capacity-ha'),
                    label: l.t('高可用要求至少 2 台（推荐生产开启）'),
                    checked: inp.highAvailability,
                    onChanged: _setHa,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    '服务器台数同时按连接并发与带宽两条线计算并取较大值，再叠加安全余量：单机有效带宽 = 网卡带宽 × 目标利用率；单实例可承载 QPS ≈ 单实例并发连接数 ÷ 平均响应时间。',
                  ),
                  style: noteStyle,
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('参数有误')}\n${errors.map(l.t).join('\n')}',
              isError: true,
              lineKey: const Key('capacity-errors'),
            ),
          ],
          if (errors.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(
                    l.t('估算结果'),
                    trailing: OpsSmallButton(
                      key: const Key('capacity-copy-summary'),
                      label: l.t('复制估算结果'),
                      filled: true,
                      onTap: () => copyOtherText(context, summary, l.t('已复制')),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth >= 560
                          ? (constraints.maxWidth - 10) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('峰值 QPS'),
                              value: fmtNum(result.peakQps, 1),
                              valueKey: const Key('capacity-result-peak-qps'),
                              sub: l.tt('平均 {n} QPS', <String, String>{
                                'n': fmtNum(result.avgQps, 1),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('活跃请求并发'),
                              value: fmtNum(result.activeConcurrency, 1),
                              valueKey: const Key('capacity-result-active'),
                              sub: l.tt('响应时间 {n} ms', <String, String>{
                                'n': fmtNum(inp.responseTimeMs, 0),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('峰值总连接数'),
                              value: fmtInt(result.totalConnections),
                              valueKey: const Key('capacity-result-total-conn'),
                              sub: l.tt('空闲 Keep-Alive {n}', <String, String>{
                                'n': fmtInt(result.idleConnections),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('峰值带宽（双向）'),
                              value: '${fmtNum(result.totalMbps, 1)} Mbps',
                              valueKey: const Key('capacity-result-bandwidth'),
                              sub: l.tt('出 {out} / 入 {in}', <String, String>{
                                'out': fmtNum(result.outboundMbps, 1),
                                'in': fmtNum(result.inboundMbps, 1),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('推荐服务器台数'),
                              value: '${result.servers} ${l.t('台')}',
                              valueKey: const Key('capacity-result-servers'),
                              sub: l.tt('计算最少 {n} 台 · 瓶颈：{b}', <String, String>{
                                'n': '${result.minServers}',
                                'b': bottleneckText,
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('单机分摊连接 / 带宽'),
                              value:
                                  '${fmtInt(result.perServerConnections)} / '
                                  '${fmtNum(result.perServerMbps, 1)} Mbps',
                              valueKey: const Key('capacity-result-per-server'),
                              sub: l.tt('峰值 QPS 约 {n}', <String, String>{
                                'n': fmtNum(result.perServerPeakQps, 1),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('单机可承载 QPS'),
                              value: fmtInt(result.maxQpsPerInstance),
                              valueKey: const Key('capacity-result-max-qps'),
                              sub: l.tt('单实例 {c} 并发 ÷ {ms}ms', <String, String>{
                                'c': fmtInt(inp.instanceMaxConnections),
                                'ms': fmtNum(inp.responseTimeMs, 0),
                              }),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('月流量估算'),
                              value: '${fmtNum(result.monthlyTotalTb, 2)} TB',
                              valueKey: const Key('capacity-result-monthly'),
                              sub: l.tt('出 {out} / 入 {in} TB', <String, String>{
                                'out': fmtNum(result.monthlyOutTb, 2),
                                'in': fmtNum(result.monthlyInTb, 2),
                              }),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.t('单机利用率（含安全余量分摊）'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _meter(
                    title: l.t('连接利用率'),
                    value: result.connUtilPct,
                    desc:
                        '${fmtInt(result.perServerConnections)} / '
                        '${fmtInt(inp.instanceMaxConnections)}'
                        '（${fmtNum(result.connUtilPct, 1)}%）',
                    barKey: const Key('capacity-util-conn'),
                  ),
                  _meter(
                    title: l.t('带宽利用率'),
                    value: result.bwUtilPct,
                    desc:
                        '${fmtNum(result.perServerMbps, 1)} / '
                        '${fmtInt(inp.nicBandwidthMbps)} Mbps'
                        '（${fmtNum(result.bwUtilPct, 1)}%，'
                        '${l.tt('目标 ≤ {n}%', <String, String>{'n': fmtNum(inp.targetUtilizationPct, 0)})}）',
                    barKey: const Key('capacity-util-bw'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.tt(
                      '日流量约 {gb} GB（双向）；含 {margin}% 冗余后规划连接 {conn}，规划带宽 {bw} Mbps。',
                      <String, String>{
                        'gb': fmtNum(result.dailyTotalGb, 1),
                        'margin': fmtNum(inp.safetyMarginPct, 0),
                        'conn': fmtNum(result.plannedConnections, 0),
                        'bw': fmtNum(result.plannedMbps, 1),
                      },
                    ),
                    style: noteStyle,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('计算过程摘要')),
                  OpsValueRow(
                    label: l.t('平均 QPS / 峰值 QPS'),
                    value:
                        '${fmtNum(result.avgQps, 2)} / '
                        '${fmtNum(result.peakQps, 2)}',
                    valueKey: const Key('capacity-summary-qps'),
                  ),
                  OpsValueRow(
                    label: l.t('活跃并发 = 峰值 QPS × 响应时间'),
                    value:
                        '${fmtNum(result.peakQps, 2)} × '
                        '${fmtNum(inp.responseTimeMs / 1000, 2)} s = '
                        '${fmtNum(result.activeConcurrency, 2)}',
                    valueKey: const Key('capacity-summary-active'),
                  ),
                  OpsValueRow(
                    label: l.t('并发线需要 / 带宽线需要'),
                    value: l.tt('{a} 台 / {b} 台', <String, String>{
                      'a': '${result.connServers}',
                      'b': '${result.bwServers}',
                    }),
                    valueKey: const Key('capacity-summary-servers'),
                  ),
                  OpsValueRow(
                    label: l.t('单机有效带宽（网卡 × 目标利用率）'),
                    value: '${fmtNum(result.effectiveBandwidthMbps, 1)} Mbps',
                    valueKey: const Key('capacity-summary-effective-bw'),
                  ),
                  OpsValueRow(
                    label: l.t('高可用至少 2 台'),
                    value: inp.highAvailability ? l.t('是') : l.t('否'),
                    valueKey: const Key('capacity-summary-ha'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('风险与优化建议')),
                  if (risks.isEmpty)
                    Text(
                      l.t('未发现明显风险。仍建议结合线上监控与压测结果持续校准容量规划。'),
                      style: noteStyle,
                    )
                  else
                    for (var i = 0; i < risks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _riskTag(risks[i].level),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _riskText(risks[i]),
                                key: Key('capacity-risk-$i'),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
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
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('配置建议与压测命令')),
                  opsChoiceBar<_CapacityTab>(
                    value: _tab,
                    keyPrefix: 'capacity-tab',
                    options: <(_CapacityTab, String)>[
                      (_CapacityTab.nginx, l.t('Nginx 建议')),
                      (_CapacityTab.tomcat, l.t('Tomcat / Java 建议')),
                      (_CapacityTab.benchmark, l.t('压测与观测命令')),
                    ],
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  const SizedBox(height: 10),
                  OpsCodeBlock(
                    text: activeConfig,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('capacity-output'),
                  ),
                  const SizedBox(height: 10),
                  OpsNotice(
                    message: l.t(
                      '配置建议与压测连接数基于当前估算，实际容量请以压测结果与线上监控（QPS、P99 延迟、连接数、带宽、CPU/内存）持续校准；变更 Nginx/Tomcat 配置后逐步放量并观察错误率与尾延迟。',
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('估算说明')),
                for (final line in const <String>[
                  '平均 QPS = 日均 PV ÷ 86400；峰值 QPS = 平均 QPS × 峰值系数（峰值系数需结合业务曲线，如活动/秒杀可能达到 5–10 倍以上）。',
                  "活跃请求并发按 Little's Law 估算：并发 = 峰值 QPS × 平均响应时间（秒）；响应时间应按服务端处理与响应耗时取值，慢接口会显著放大并发与线程需求。",
                  '峰值总连接数 = 活跃请求并发 + Keep-Alive 空闲连接；空闲连接约等于（峰值 QPS ÷ 每连接请求数）× Keep-Alive 空闲超时，短连接可关闭 Keep-Alive 或把超时设为 0。',
                  '带宽按双向合计估算：峰值 QPS ×（响应大小 + 请求体大小）× 1024 × 8 ÷ 10⁶ Mbps；月流量按 30 天估算（1 TB = 10¹² 字节、1 GB = 10⁹ 字节）。',
                  '服务器台数分别按连接并发（规划连接 ÷ 单实例最大并发）与带宽（规划带宽 ÷（网卡带宽 × 目标利用率））计算并取较大值，再叠加安全余量与高可用下限；真实瓶颈还可能来自 CPU、数据库连接池、下游依赖与 GC。',
                  '单机可承载 QPS = 单实例最大并发连接数 ÷ 平均响应时间（秒），该值忽略 CPU/下游限制，仅作理论上限参考；Tomcat 的线程数与 Nginx 的 worker_connections 需结合压测验证。',
                  'Nginx 建议按反向代理每客户端连接约占 2 个连接槽估算，worker_rlimit_nofile 还需与 systemd LimitNOFILE、ulimit -n、fs.file-max 配合；纯静态场景可适当调低。',
                  '上云时出向流量通常单独计费，请重点关注月出向流量估算；启用压缩、HTTP/2、CDN、对象存储与图片处理可显著降低带宽与连接开销。',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text('· ${l.t(line)}', style: noteStyle),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    super.key,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final String title;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
