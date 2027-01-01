import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'port_planning_generator_core.dart';
import 'port_planning_generator_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '未命名': <String>['未命名', 'Unnamed', '名称未設定', 'Sin nombre'],
  '至少需要保留一条端口规划记录': <String>[
    '至少需要保留一筆連接埠規劃記錄',
    'Keep at least one port plan entry',
    '少なくとも 1 件のポート計画レコードを保持してください',
    'Debe conservar al menos una entrada de plan de puertos',
  ],
  '第 {row} 行：服务 / 组件名称不能为空': <String>[
    '第 {row} 列：服務 / 元件名稱不能為空',
    'Row {row}: service/component name is required',
    '第 {row} 行：サービス / コンポーネント名は必須です',
    'Fila {row}: el nombre del servicio / componente es obligatorio',
  ],
  '第 {row} 行（{svc}）：端口不能为空': <String>[
    '第 {row} 列（{svc}）：連接埠不能為空',
    'Row {row} ({svc}): port is required',
    '第 {row} 行（{svc}）：ポートは必須です',
    'Fila {row} ({svc}): el puerto es obligatorio',
  ],
  '第 {row} 行（{svc}）：端口格式无效，仅支持单端口（如 8080）或范围（如 30000-32767）': <String>[
    '第 {row} 列（{svc}）：連接埠格式無效，僅支援單一連接埠（如 8080）或範圍（如 30000-32767）',
    'Row {row} ({svc}): invalid port format; use a single port (8080) or range (30000-32767)',
    '第 {row} 行（{svc}）：ポート形式が無効です。単一ポート（8080 など）または範囲（30000-32767 など）のみ対応します',
    'Fila {row} ({svc}): formato de puerto no válido; use un puerto único (8080) o un rango (30000-32767)',
  ],
  '第 {row} 行（{svc}）：端口范围必须在 1–65535 之间': <String>[
    '第 {row} 列（{svc}）：連接埠範圍必須在 1–65535 之間',
    'Row {row} ({svc}): port must be within 1–65535',
    '第 {row} 行（{svc}）：ポート範囲は 1–65535 の間である必要があります',
    'Fila {row} ({svc}): el puerto debe estar entre 1 y 65535',
  ],
  '第 {row} 行（{svc}）：起始端口不能大于结束端口': <String>[
    '第 {row} 列（{svc}）：起始連接埠不能大於結束連接埠',
    'Row {row} ({svc}): start port cannot exceed end port',
    '第 {row} 行（{svc}）：開始ポートは終了ポートより大きくできません',
    'Fila {row} ({svc}): el puerto inicial no puede ser mayor que el final',
  ],
  '端口冲突：节点 {node} 上的 {proto} 端口 {portA} 与 {portB} 重叠（{svcA} 与 {svcB}）':
      <String>[
        '連接埠衝突：節點 {node} 上的 {proto} 連接埠 {portA} 與 {portB} 重疊（{svcA} 與 {svcB}）',
        'Port conflict: {proto} ports {portA} and {portB} overlap on node {node} ({svcA} vs {svcB})',
        'ポート競合：ノード {node} の {proto} ポート {portA} と {portB} が重複しています（{svcA} と {svcB}）',
        'Conflicto de puertos: los puertos {proto} {portA} y {portB} se solapan en el nodo {node} ({svcA} y {svcB})',
      ],
  '包含 1–1023 特权端口：{list}；非 root 或未授予 CAP_NET_BIND_SERVICE 的进程无法监听。': <String>[
    '包含 1–1023 特權連接埠：{list}；非 root 或未授予 CAP_NET_BIND_SERVICE 的程序無法監聽。',
    'Includes privileged ports 1–1023: {list}; non-root processes without CAP_NET_BIND_SERVICE cannot listen.',
    '1–1023 の特権ポートを含みます：{list}。root でなく CAP_NET_BIND_SERVICE も付与されていないプロセスは待ち受けできません。',
    'Incluye puertos privilegiados 1–1023: {list}; los procesos no root sin CAP_NET_BIND_SERVICE no pueden escuchar.',
  ],
  '端口范围与 Linux 默认临时端口范围 32768–60999 重叠：{list}；服务监听端口尽量避开该区间，或调整 net.ipv4.ip_local_port_range。':
      <String>[
        '連接埠範圍與 Linux 預設臨時連接埠範圍 32768–60999 重疊：{list}；服務監聽連接埠盡量避開該區間，或調整 net.ipv4.ip_local_port_range。',
        'Port range overlaps Linux ephemeral range 32768–60999: {list}; avoid listening in this range or tune net.ipv4.ip_local_port_range.',
        'ポート範囲が Linux の既定エフェメラルポート範囲 32768–60999 と重複しています：{list}。待ち受けポートはこの範囲を避けるか、net.ipv4.ip_local_port_range を調整してください。',
        'El rango de puertos se solapa con el rango efímero de Linux 32768–60999: {list}; evite escuchar en ese rango o ajuste net.ipv4.ip_local_port_range.',
      ],
  '{svc}（{port}）覆盖 {count} 个端口，端口范围过大，建议按实际需要缩小范围。': <String>[
    '{svc}（{port}）涵蓋 {count} 個連接埠，連接埠範圍過大，建議依實際需要縮小範圍。',
    '{svc} ({port}) covers {count} ports — range too large; narrow it to actual needs.',
    '{svc}（{port}）は {count} 個のポートを網羅しており範囲が広すぎます。実際の必要に応じて範囲を絞ってください。',
    '{svc} ({port}) cubre {count} puertos: el rango es demasiado amplio; redúcelo a lo necesario.',
  ],
  '公网暴露高危端口：{list}；生产建议仅暴露必要的 80/443 等入口，数据面与管理端口收敛到内网或通过 VPN/跳板机访问。': <String>[
    '公網暴露高危連接埠：{list}；生產建議僅暴露必要的 80/443 等入口，資料面與管理連接埠收斂到內網或透過 VPN/跳板機存取。',
    'Publicly exposed high-risk ports: {list}; expose only necessary 80/443 and keep data/management ports internal or behind VPN/bastion.',
    '高危ポートが公網に公開されています：{list}。本番では必要な 80/443 などの入口のみを公開し、データ面と管理ポートは内部ネットワークまたは VPN / 踏み台経由に限定してください。',
    'Puertos de alto riesgo expuestos a Internet: {list}; exponga solo los 80/443 necesarios y mantenga los puertos de datos/gestión en la red interna o tras VPN/bastión.',
  ],
  '公网暴露 SSH（22）：{list}；建议限制来源 IP 或改用堡垒机登录。': <String>[
    '公網暴露 SSH（22）：{list}；建議限制來源 IP 或改用跳板機登入。',
    'Public SSH (22): {list}; restrict source IPs or use a bastion host.',
    'SSH（22）が公網に公開されています：{list}。接続元 IP を制限するか、踏み台サーバー経由でのログインに切り替えてください。',
    'SSH (22) expuesto a Internet: {list}; restrinja las IP de origen o use un host bastión.',
  ],
  '公网暴露大范围端口：{svc}（{port}，共 {count} 个端口），建议仅放行必要端口。': <String>[
    '公網暴露大範圍連接埠：{svc}（{port}，共 {count} 個連接埠），建議僅放行必要連接埠。',
    'Publicly exposed wide port range: {svc} ({port}, {count} ports); allow only necessary ports.',
    '広範囲のポートが公網に公開されています：{svc}（{port}、計 {count} ポート）。必要なポートのみ許可してください。',
    'Rango amplio de puertos expuesto a Internet: {svc} ({port}, {count} puertos); permita solo los puertos necesarios.',
  ],
  '端口规划表生成器': <String>[
    '端口規劃表產生器',
    'Port planning table generator',
    'ポート計画表ジェネレーター',
    'Generador de plan de puertos',
  ],
  '按服务、协议、端口范围、节点与暴露范围整理端口规划，自动检测端口冲突与公网高危暴露，导出 Markdown / CSV': <String>[
    '按服務、協定、連接埠範圍、節點與暴露範圍整理連接埠規劃，自動偵測連接埠衝突與公網高危暴露，匯出 Markdown / CSV',
    'Organize port plans by service, protocol, port range, node and exposure scope; detect conflicts and public high-risk exposure; export Markdown / CSV',
    'サービス・プロトコル・ポート範囲・ノード・公開範囲でポート計画を整理し、ポート競合と公網への高危暴露を自動検出して Markdown / CSV に出力します',
    'Organiza el plan de puertos por servicio, protocolo, rango de puertos, nodo y ámbito de exposición; detecta conflictos y exposición pública de alto riesgo; exporta Markdown / CSV',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Preajustes'],
  'Web 应用基础': <String>[
    'Web 應用基礎',
    'Web app basics',
    'Web アプリの基本',
    'Web básico',
  ],
  '数据库服务器': <String>[
    '資料庫伺服器',
    'Database server',
    'データベースサーバー',
    'Servidor de base de datos',
  ],
  'Kubernetes 节点': <String>[
    'Kubernetes 節點',
    'Kubernetes node',
    'Kubernetes ノード',
    'Nodo Kubernetes',
  ],
  '中间件集群': <String>[
    '中介軟體叢集',
    'Middleware cluster',
    'ミドルウェアクラスター',
    'Clúster de middleware',
  ],
  '监控与运维': <String>[
    '監控與維運',
    'Monitoring & ops',
    '監視と運用',
    'Monitorización y operación',
  ],
  'Nginx 80/443 + SSH + 应用 8080': <String>[
    'Nginx 80/443 + SSH + 應用 8080',
    'Nginx 80/443 + SSH + app 8080',
    'Nginx 80/443 + SSH + アプリ 8080',
    'Nginx 80/443 + SSH + app 8080',
  ],
  'MySQL / Redis / PostgreSQL + 监控端口': <String>[
    'MySQL / Redis / PostgreSQL + 監控連接埠',
    'MySQL / Redis / PostgreSQL + monitoring ports',
    'MySQL / Redis / PostgreSQL + 監視ポート',
    'MySQL / Redis / PostgreSQL + puertos de monitorización',
  ],
  'apiserver / etcd / kubelet / NodePort': <String>[
    'apiserver / etcd / kubelet / NodePort',
    'apiserver / etcd / kubelet / NodePort',
    'apiserver / etcd / kubelet / NodePort',
    'apiserver / etcd / kubelet / NodePort',
  ],
  'RabbitMQ / Kafka / ZooKeeper / Elasticsearch': <String>[
    'RabbitMQ / Kafka / ZooKeeper / Elasticsearch',
    'RabbitMQ / Kafka / ZooKeeper / Elasticsearch',
    'RabbitMQ / Kafka / ZooKeeper / Elasticsearch',
    'RabbitMQ / Kafka / ZooKeeper / Elasticsearch',
  ],
  'Prometheus / Grafana / Loki / Exporters': <String>[
    'Prometheus / Grafana / Loki / Exporters',
    'Prometheus / Grafana / Loki / Exporters',
    'Prometheus / Grafana / Loki / Exporters',
    'Prometheus / Grafana / Loki / Exporters',
  ],
  '端口规划明细': <String>[
    '連接埠規劃明細',
    'Port plan details',
    'ポート計画の明細',
    'Detalle del plan de puertos',
  ],
  '共 {n} 条': <String>['共 {n} 條', '{n} entries', '{n} 件', '{n} entradas'],
  '添加端口': <String>['新增連接埠', 'Add port', 'ポートを追加', 'Añadir puerto'],
  '服务 / 组件': <String>[
    '服務 / 元件',
    'Service / component',
    'サービス / コンポーネント',
    'Servicio / componente',
  ],
  '协议': <String>['協定', 'Protocol', 'プロトコル', 'Protocolo'],
  '端口 / 范围': <String>['連接埠 / 範圍', 'Port / range', 'ポート / 範囲', 'Puerto / rango'],
  '节点 / 主机': <String>['節點 / 主機', 'Node / host', 'ノード / ホスト', 'Nodo / host'],
  '暴露范围': <String>['暴露範圍', 'Exposure', '公開範囲', 'Exposición'],
  '用途说明': <String>['用途說明', 'Purpose', '用途', 'Uso'],
  '删除': <String>['刪除', 'Delete', '削除', 'Eliminar'],
  'TCP': <String>['TCP', 'TCP', 'TCP', 'TCP'],
  'UDP': <String>['UDP', 'UDP', 'UDP', 'UDP'],
  'TCP+UDP': <String>['TCP+UDP', 'TCP+UDP', 'TCP+UDP', 'TCP+UDP'],
  '仅本机': <String>['僅本機', 'Localhost only', 'ローカルのみ', 'Solo localhost'],
  '内网': <String>['內網', 'Intranet', '社内ネットワーク', 'Intranet'],
  '公网': <String>['公網', 'Public', '公網', 'Internet'],
  '端口支持单端口（如 8080）与范围（如 30000-32767）。节点留空或填 * 表示所有节点（全局）；不同节点/主机可复用同一端口，同一节点内同协议端口重叠会判定为冲突；TCP 与 UDP 使用相同端口不冲突。':
      <String>[
        '連接埠支援單一連接埠（如 8080）與範圍（如 30000-32767）。節點留空或填 * 表示所有節點（全域）；不同節點/主機可重複使用同一連接埠，同一節點內同協定連接埠重疊會判定為衝突；TCP 與 UDP 使用相同連接埠不衝突。',
        'Ports accept a single port (e.g. 8080) or a range (e.g. 30000-32767). Blank or * means all nodes (global); different nodes/hosts may reuse a port, overlapping same-protocol ports on the same node conflict; TCP and UDP on the same port do not conflict.',
        'ポートは単一ポート（8080 など）と範囲（30000-32767 など）に対応します。ノードを空欄または * にすると全ノード（グローバル）を意味します。異なるノード / ホストでは同じポートを再利用できますが、同一ノード内で同プロトコルのポートが重複すると競合と判定されます。TCP と UDP が同じポートを使う場合は競合しません。',
        'Los puertos admiten un puerto único (p. ej. 8080) o un rango (p. ej. 30000-32767). Dejar el nodo vacío o con * significa todos los nodos (global); distintos nodos/hosts pueden reutilizar un puerto, mientras que puertos del mismo protocolo solapados en el mismo nodo se consideran conflicto; TCP y UDP en el mismo puerto no entran en conflicto.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '规划概览与校验': <String>[
    '規劃概覽與校驗',
    'Plan overview & validation',
    '計画概要と検証',
    'Resumen y validación del plan',
  ],
  '服务条目': <String>['服務條目', 'Service entries', 'サービス項目', 'Entradas de servicio'],
  '规划端口总数': <String>[
    '規劃連接埠總數',
    'Total planned ports',
    '計画ポート総数',
    'Total de puertos planificados',
  ],
  '公网暴露条目': <String>['公網暴露條目', 'Public entries', '公網公開項目', 'Entradas públicas'],
  '错误 / 警告': <String>[
    '錯誤 / 警告',
    'Errors / warnings',
    'エラー / 警告',
    'Errores / avisos',
  ],
  '{n} 条': <String>['{n} 條', '{n} entries', '{n} 件', '{n} entradas'],
  '{n} 个': <String>['{n} 個', '{n} ports', '{n} 個', '{n} puertos'],
  '有 {n} 条安全或规划提醒': <String>[
    '有 {n} 條安全或規劃提醒',
    '{n} security or planning reminders',
    '{n} 件のセキュリティまたは計画の注意事項',
    '{n} avisos de seguridad o planificación',
  ],
  '未发现端口冲突或明显风险。': <String>[
    '未發現連接埠衝突或明顯風險。',
    'No port conflicts or obvious risks found.',
    'ポート競合や明らかなリスクは見つかりませんでした。',
    'No se encontraron conflictos de puertos ni riesgos evidentes.',
  ],
  '导出与核对': <String>[
    '匯出與核對',
    'Export & verification',
    '出力と確認',
    'Exportar y verificar',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  'Markdown 表格': <String>[
    'Markdown 表格',
    'Markdown table',
    'Markdown テーブル',
    'Tabla Markdown',
  ],
  'CSV': <String>['CSV', 'CSV', 'CSV', 'CSV'],
  '核对命令': <String>[
    '核對命令',
    'Verification commands',
    '確認コマンド',
    'Comandos de verificación',
  ],
  'Markdown 可直接粘贴到 Wiki / 工单 / 设计文档；CSV 可导入 Excel（含逗号字段已加引号转义）；核对命令需在目标主机和目标网络环境中按最小权限执行。':
      <String>[
        'Markdown 可直接貼到 Wiki / 工單 / 設計文件；CSV 可匯入 Excel（含逗號欄位已加引號轉義）；核對命令需在目標主機與目標網路環境中按最小權限執行。',
        'Markdown can be pasted into wiki/tickets/design docs; CSV imports into Excel (comma fields are quoted); run verification commands on the target host/network with least privilege.',
        'Markdown は Wiki / チケット / 設計書にそのまま貼り付け可能。CSV は Excel にインポートできます（カンマを含む項目は引用符でエスケープ済み）。確認コマンドは対象ホストとネットワーク環境で最小権限で実行してください。',
        'Markdown se puede pegar en Wiki / tickets / documentos de diseño; CSV se importa en Excel (los campos con comas van entre comillas); ejecute los comandos de verificación en el host/red de destino con privilegios mínimos.',
      ],
  '规划说明': <String>['規劃說明', 'Planning notes', '計画の説明', 'Notas de planificación'],
  '端口范围必须在 1–65535 之间；1–1023 为特权端口，非 root 进程需要 CAP_NET_BIND_SERVICE 才能监听。':
      <String>[
        '連接埠範圍必須在 1–65535 之間；1–1023 為特權連接埠，非 root 程序需要 CAP_NET_BIND_SERVICE 才能監聽。',
        'Ports must be between 1–65535; 1–1023 are privileged and require root or CAP_NET_BIND_SERVICE.',
        'ポート範囲は 1–65535 の間である必要があります。1–1023 は特権ポートで、非 root プロセスは CAP_NET_BIND_SERVICE が必要です。',
        'Los puertos deben estar entre 1 y 65535; 1–1023 son privilegiados y requieren root o CAP_NET_BIND_SERVICE.',
      ],
  'Linux 默认临时端口范围通常为 32768–60999，服务监听端口尽量避开该区间，避免与客户端出站连接随机端口冲突；如确实需要可调整 net.ipv4.ip_local_port_range。':
      <String>[
        'Linux 預設臨時連接埠範圍通常為 32768–60999，服務監聽連接埠盡量避開該區間，避免與用戶端出站連線隨機連接埠衝突；如確實需要可調整 net.ipv4.ip_local_port_range。',
        'Linux ephemeral ports are usually 32768–60999; avoid listening in this range to prevent clashes with outbound connections, or tune net.ipv4.ip_local_port_range.',
        'Linux の既定のエフェメラルポート範囲は通常 32768–60999 です。待ち受けポートはこの範囲を避けて、クライアントの送信接続のランダムポートとの衝突を防いでください。必要なら net.ipv4.ip_local_port_range を調整します。',
        'El rango efímero predeterminado de Linux suele ser 32768–60999; evite escuchar en ese rango para no chocar con los puertos aleatorios de conexiones salientes; si es necesario ajuste net.ipv4.ip_local_port_range.',
      ],
  '冲突判定按「节点 + 协议 + 端口区间」进行：同一节点内同协议端口重叠为错误，TCP 与 UDP 同端口互不冲突，不同节点/主机可复用同一端口；节点留空或 * 表示所有节点（与指定节点重叠也会视为冲突）。':
      <String>[
        '衝突判定按「節點 + 協定 + 連接埠區間」進行：同一節點內同協定連接埠重疊為錯誤，TCP 與 UDP 同連接埠互不衝突，不同節點/主機可重複使用同一連接埠；節點留空或 * 表示所有節點（與指定節點重疊也會視為衝突）。',
        'Conflicts are checked by node + protocol + port range: overlapping same-protocol ports on one node are errors, TCP and UDP do not conflict, different nodes may reuse ports; blank or * means all nodes (overlapping named nodes also conflict).',
        '競合判定は「ノード + プロトコル + ポート範囲」で行います。同一ノード内で同プロトコルのポートが重複するとエラー、TCP と UDP は同じポートでも競合せず、異なるノード / ホストでは同じポートを再利用できます。ノードが空欄または * は全ノードを意味し、特定ノードとの重複も競合とみなします。',
        'Los conflictos se comprueban por nodo + protocolo + rango: los puertos solapados del mismo protocolo en un nodo son error, TCP y UDP no entran en conflicto, y distintos nodos/hosts pueden reutilizar un puerto; vacío o * significa todos los nodos (también entra en conflicto con nodos concretos).',
      ],
  '公网暴露的高危端口（如 MySQL 3306、Redis 6379、Elasticsearch 9200、Docker 2375、etcd 2379、Kubelet 10250 等）以及公网 SSH 会被重点提示；生产建议仅暴露必要的 80/443 等入口，数据面与管理端口收敛到内网或通过 VPN/跳板机访问。':
      <String>[
        '公網暴露的高危連接埠（如 MySQL 3306、Redis 6379、Elasticsearch 9200、Docker 2375、etcd 2379、Kubelet 10250 等）以及公網 SSH 會被重點提示；生產建議僅暴露必要的 80/443 等入口，資料面與管理連接埠收斂到內網或透過 VPN/跳板機存取。',
        'Publicly exposed high-risk ports (MySQL 3306, Redis 6379, Elasticsearch 9200, Docker 2375, etcd 2379, Kubelet 10250, etc.) and public SSH are highlighted; expose only necessary 80/443 in production and keep data/management ports internal or behind VPN/bastion.',
        '公網に公開された高危ポート（MySQL 3306、Redis 6379、Elasticsearch 9200、Docker 2375、etcd 2379、Kubelet 10250 など）と公網 SSH は重点的に警告されます。本番では必要な 80/443 などの入口のみを公開し、データ面と管理ポートは内部ネットワークまたは VPN / 踏み台経由に限定してください。',
        'Los puertos de alto riesgo expuestos a Internet (MySQL 3306, Redis 6379, Elasticsearch 9200, Docker 2375, etcd 2379, Kubelet 10250, etc.) y el SSH público se resaltan; en producción exponga solo los 80/443 necesarios y mantenga datos y gestión en la red interna o tras VPN/bastión.',
      ],
  '防火墙与服务实际监听需以目标主机为准：可用 ss -tulnp 查看实际监听，firewall-cmd --list-all、ufw status、nft list ruleset 核对防火墙放行范围。':
      <String>[
        '防火牆與服務實際監聽需以目標主機為準：可用 ss -tulnp 查看實際監聽，firewall-cmd --list-all、ufw status、nft list ruleset 核對防火牆放行範圍。',
        'Verify actual listeners and firewall rules on the target host: use ss -tulnp, firewall-cmd --list-all, ufw status and nft list ruleset.',
        'ファイアウォールと実際の待ち受け状況は対象ホストで確認します。ss -tulnp で実際の待ち受けを確認し、firewall-cmd --list-all、ufw status、nft list ruleset で許可ルールを確認してください。',
        'El firewall y los puertos en escucha reales deben verificarse en el host de destino: use ss -tulnp para ver los listeners y firewall-cmd --list-all, ufw status, nft list ruleset para revisar las reglas.',
      ],
  '云服务器还需同时核对安全组 / 网络 ACL 规则，Kubernetes 环境需同步核对 Service、NodePort、NetworkPolicy 与云负载均衡监听配置。':
      <String>[
        '雲端伺服器還需同時核對安全群組 / 網路 ACL 規則，Kubernetes 環境需同步核對 Service、NodePort、NetworkPolicy 與雲端負載平衡監聽設定。',
        'On cloud servers also check security groups/network ACLs; in Kubernetes also check Services, NodePorts, NetworkPolicies and load balancer listeners.',
        'クラウドサーバーではセキュリティグループ / ネットワーク ACL も確認し、Kubernetes 環境では Service、NodePort、NetworkPolicy、クラウドロードバランサのリスナー設定も確認してください。',
        'En servidores en la nube revise también los grupos de seguridad / ACL de red; en Kubernetes compruebe además Services, NodePorts, NetworkPolicies y los listeners del balanceador de carga.',
      ],
});

class PortPlanningGeneratorPage extends StatefulWidget {
  const PortPlanningGeneratorPage({super.key});

  @override
  State<PortPlanningGeneratorPage> createState() =>
      _PortPlanningGeneratorPageState();
}

enum _ExportTab { markdown, csv, commands }

class _RowModel {
  _RowModel(PortRow row)
    : id = row.id,
      protocol = row.protocol,
      expose = row.expose,
      service = TextEditingController(text: row.service),
      port = TextEditingController(text: row.port),
      node = TextEditingController(text: row.node),
      note = TextEditingController(text: row.note);

  final String id;
  PortProtocol protocol;
  PortExpose expose;
  final TextEditingController service;
  final TextEditingController port;
  final TextEditingController node;
  final TextEditingController note;

  PortRow get row => PortRow(
    id: id,
    service: service.text,
    protocol: protocol,
    port: port.text,
    node: node.text,
    expose: expose,
    note: note.text,
  );

  void dispose() {
    service.dispose();
    port.dispose();
    node.dispose();
    note.dispose();
  }
}

class _PortPlanningGeneratorPageState extends State<PortPlanningGeneratorPage> {
  late List<_RowModel> _rows;
  _ExportTab _tab = _ExportTab.markdown;

  @override
  void initState() {
    super.initState();
    _rows = kDefaultPortRows.map(_RowModel.new).toList();
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _setRows(List<PortRow> rows) {
    for (final r in _rows) {
      r.dispose();
    }
    setState(() => _rows = rows.map(_RowModel.new).toList());
  }

  void _add() {
    setState(() => _rows.add(_RowModel(createEmptyRow())));
  }

  void _remove(int i) {
    final removed = _rows.removeAt(i);
    removed.dispose();
    setState(() {});
  }

  String _issueText(OpsL10n l, PortIssue issue) {
    final vars = issue.vars;
    if (vars == null || vars.isEmpty) return l.t(issue.text);
    return l.tt(issue.text, <String, String>{
      for (final e in vars.entries) e.key: '${e.value}',
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kPortPlanningGeneratorLang);
    final rows = _rows.map((m) => m.row).toList();
    final errors = validatePortPlan(rows);
    final warnings = checkPortWarnings(rows);
    final summary = summarizePortPlan(rows);
    final markdown = buildMarkdownTable(rows);
    final csv = buildCsv(rows);
    final commands = buildCheckCommands(rows);
    final valid = errors.isEmpty;
    final activeContent = switch (_tab) {
      _ExportTab.markdown => markdown,
      _ExportTab.csv => csv,
      _ExportTab.commands => commands,
    };
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '按服务、协议、端口范围、节点与暴露范围整理端口规划，自动检测端口冲突与公网高危暴露，导出 Markdown / CSV',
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
                    for (final p in kPortPresets)
                      Tooltip(
                        message: l.t(p.desc),
                        child: OpsSmallButton(
                          key: Key('portplan-preset-${p.key}'),
                          label: l.t(p.label),
                          onTap: () => _setRows(rowsFromPreset(p.key)),
                        ),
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OtherSectionTitle(
                        '${l.t('端口规划明细')} · '
                        '${l.tt('共 {n} 条', <String, String>{'n': '${_rows.length}'})}',
                      ),
                    ),
                    OpsSmallButton(
                      key: const Key('portplan-add'),
                      label: l.t('添加端口'),
                      icon: Icons.add_rounded,
                      onTap: _add,
                    ),
                  ],
                ),
                for (var i = 0; i < _rows.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildRowCard(l, i),
                  ),
                Text(
                  l.t(
                    '端口支持单端口（如 8080）与范围（如 30000-32767）。节点留空或填 * 表示所有节点（全局）；不同节点/主机可复用同一端口，同一节点内同协议端口重叠会判定为冲突；TCP 与 UDP 使用相同端口不冲突。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (!valid) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('参数有误')),
                  OpsNotice(
                    isError: true,
                    lineKey: const Key('portplan-errors'),
                    message: errors.map((e) => _issueText(l, e)).join('\n'),
                  ),
                ],
              ),
            ),
          ],
          if (valid) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('规划概览与校验')),
                  OpsValueRow(
                    label: l.t('服务条目'),
                    value: l.tt('{n} 条', <String, String>{
                      'n': '${summary.entries}',
                    }),
                    valueKey: const Key('portplan-summary-entries'),
                  ),
                  OpsValueRow(
                    label: l.t('规划端口总数'),
                    value: l.tt('{n} 个', <String, String>{
                      'n': '${summary.totalPorts}',
                    }),
                    valueKey: const Key('portplan-summary-total-ports'),
                  ),
                  OpsValueRow(
                    label: l.t('公网暴露条目'),
                    value: l.tt('{n} 条', <String, String>{
                      'n': '${summary.publicEntries}',
                    }),
                    valueKey: const Key('portplan-summary-public'),
                  ),
                  OpsValueRow(
                    label: l.t('错误 / 警告'),
                    value: '${summary.errorCount} / ${summary.warningCount}',
                    valueKey: const Key('portplan-summary-errors'),
                  ),
                  const SizedBox(height: 8),
                  if (warnings.isNotEmpty)
                    OpsNotice(
                      lineKey: const Key('portplan-warnings'),
                      message:
                          '${l.tt('有 {n} 条安全或规划提醒', <String, String>{'n': '${warnings.length}'})}\n'
                          '${warnings.map((w) => _issueText(l, w)).join('\n')}',
                    )
                  else
                    Text(
                      l.t('未发现端口冲突或明显风险。'),
                      key: const Key('portplan-no-warnings'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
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
                  OtherSectionTitle(l.t('导出与核对')),
                  opsChoiceBar<_ExportTab>(
                    value: _tab,
                    keyPrefix: 'portplan-tab',
                    options: <(_ExportTab, String)>[
                      (_ExportTab.markdown, l.t('Markdown 表格')),
                      (_ExportTab.csv, l.t('CSV')),
                      (_ExportTab.commands, l.t('核对命令')),
                    ],
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  const SizedBox(height: 8),
                  OpsCodeBlock(
                    text: activeContent,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('portplan-output'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t(
                      'Markdown 可直接粘贴到 Wiki / 工单 / 设计文档；CSV 可导入 Excel（含逗号字段已加引号转义）；核对命令需在目标主机和目标网络环境中按最小权限执行。',
                    ),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.5,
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
                OtherSectionTitle(l.t('规划说明')),
                for (final tip in _kTips) _buildTip(l, tip),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowCard(OpsL10n l, int i) {
    final m = _rows[i];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: ToolField(
                  fieldKey: Key('portplan-service-$i'),
                  controller: m.service,
                  hint: l.t('服务 / 组件'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 96,
                child: ToolDropdown<PortProtocol>(
                  key: Key('portplan-protocol-$i'),
                  value: m.protocol,
                  width: 96,
                  options: <(String, PortProtocol)>[
                    for (final p in PortProtocol.values)
                      (l.t(kProtocolLabel[p]!), p),
                  ],
                  onChanged: (v) => setState(() => m.protocol = v),
                ),
              ),
              IconButton(
                key: Key('portplan-delete-$i'),
                tooltip: l.t('删除'),
                onPressed: () => _remove(i),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: AppColors.textSecondary,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: ToolField(
                  fieldKey: Key('portplan-port-$i'),
                  controller: m.port,
                  hint: '8080 或 30000-32767',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ToolField(
                  fieldKey: Key('portplan-node-$i'),
                  controller: m.node,
                  hint: '*',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 96,
                child: ToolDropdown<PortExpose>(
                  key: Key('portplan-expose-$i'),
                  value: m.expose,
                  width: 96,
                  options: <(String, PortExpose)>[
                    for (final e in PortExpose.values)
                      (l.t(kExposeLabel[e]!), e),
                  ],
                  onChanged: (v) => setState(() => m.expose = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ToolField(
            fieldKey: Key('portplan-note-$i'),
            controller: m.note,
            hint: l.t('用途说明'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(OpsL10n l, String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 4, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.t(tip),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<String> _kTips = <String>[
  '端口范围必须在 1–65535 之间；1–1023 为特权端口，非 root 进程需要 CAP_NET_BIND_SERVICE 才能监听。',
  'Linux 默认临时端口范围通常为 32768–60999，服务监听端口尽量避开该区间，避免与客户端出站连接随机端口冲突；如确实需要可调整 net.ipv4.ip_local_port_range。',
  '冲突判定按「节点 + 协议 + 端口区间」进行：同一节点内同协议端口重叠为错误，TCP 与 UDP 同端口互不冲突，不同节点/主机可复用同一端口；节点留空或 * 表示所有节点（与指定节点重叠也会视为冲突）。',
  '公网暴露的高危端口（如 MySQL 3306、Redis 6379、Elasticsearch 9200、Docker 2375、etcd 2379、Kubelet 10250 等）以及公网 SSH 会被重点提示；生产建议仅暴露必要的 80/443 等入口，数据面与管理端口收敛到内网或通过 VPN/跳板机访问。',
  '防火墙与服务实际监听需以目标主机为准：可用 ss -tulnp 查看实际监听，firewall-cmd --list-all、ufw status、nft list ruleset 核对防火墙放行范围。',
  '云服务器还需同时核对安全组 / 网络 ACL 规则，Kubernetes 环境需同步核对 Service、NodePort、NetworkPolicy 与云负载均衡监听配置。',
];
