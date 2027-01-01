import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'swap_ulimit_planner_core.dart';
import 'swap_ulimit_planner_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '按内存与业务场景规划 Swap 大小、swappiness，按并发连接推算 nofile/nproc 并生成 sysctl、limits.conf 与 systemd 配置':
      <String>[
        '按記憶體與業務情境規劃 Swap 大小、swappiness，依並發連線推算 nofile/nproc 並產生 sysctl、limits.conf 與 systemd 設定',
        'Plan Swap size and swappiness from RAM and workload, estimate nofile/nproc from concurrency and generate sysctl, limits.conf and systemd configs',
        'メモリと用途から Swap サイズと swappiness を計画し、同時接続数から nofile/nproc を見積もって sysctl・limits.conf・systemd 設定を生成',
        'Planifica el tamaño de Swap y swappiness según RAM y carga, estima nofile/nproc por concurrencia y genera configuración de sysctl, limits.conf y systemd',
      ],
  'vm.swappiness': <String>[
    'vm.swappiness',
    'vm.swappiness',
    'vm.swappiness',
    'vm.swappiness',
  ],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Preajustes'],
  '通用应用服务器': <String>[
    '通用應用伺服器',
    'General app server',
    '汎用アプリケーションサーバー',
    'Servidor de aplicaciones general',
  ],
  '16GB 内存 · 自动 Swap · 1 万并发连接': <String>[
    '16GB 記憶體 · 自動 Swap · 1 萬並發連線',
    '16GB RAM · auto Swap · 10k concurrent connections',
    '16GB メモリ · 自動 Swap · 1 万同時接続',
    '16GB RAM · Swap automático · 10 000 conexiones simultáneas',
  ],
  '数据库服务器': <String>[
    '資料庫伺服器',
    'Database server',
    'データベースサーバー',
    'Servidor de base de datos',
  ],
  '64GB 内存 · 小 Swap + swappiness 1 · LVM 逻辑卷': <String>[
    '64GB 記憶體 · 小 Swap + swappiness 1 · LVM 邏輯卷',
    '64GB RAM · small Swap + swappiness 1 · LVM volume',
    '64GB メモリ · 小さな Swap + swappiness 1 · LVM 論理ボリューム',
    '64GB RAM · Swap pequeño + swappiness 1 · volumen LVM',
  ],
  'Redis / 缓存服务器': <String>[
    'Redis / 快取伺服器',
    'Redis / cache server',
    'Redis / キャッシュサーバー',
    'Redis / servidor de caché',
  ],
  '32GB 内存 · 小 Swap 兜底 · swappiness 1': <String>[
    '32GB 記憶體 · 小 Swap 兜底 · swappiness 1',
    '32GB RAM · small fallback Swap · swappiness 1',
    '32GB メモリ · 小さな Swap で保険 · swappiness 1',
    '32GB RAM · Swap pequeño de respaldo · swappiness 1',
  ],
  'Kubernetes 节点': <String>[
    'Kubernetes 節點',
    'Kubernetes node',
    'Kubernetes ノード',
    'Nodo de Kubernetes',
  ],
  '64GB 内存 · 禁用 Swap · 高 fd 上限': <String>[
    '64GB 記憶體 · 停用 Swap · 高 fd 上限',
    '64GB RAM · Swap disabled · high fd limit',
    '64GB メモリ · Swap 無効 · fd 上限を高めに',
    '64GB RAM · Swap desactivado · límite fd alto',
  ],
  '高并发网关 / Nginx': <String>[
    '高並發閘道 / Nginx',
    'High-concurrency gateway / Nginx',
    '高同時接続ゲートウェイ / Nginx',
    'Pasarela de alta concurrencia / Nginx',
  ],
  '32GB 内存 · 10 万并发连接 · nofile 自动选档': <String>[
    '32GB 記憶體 · 10 萬並發連線 · nofile 自動選檔',
    '32GB RAM · 100k concurrent connections · auto nofile tier',
    '32GB メモリ · 10 万同時接続 · nofile 自動選択',
    '32GB RAM · 100 000 conexiones simultáneas · nivel nofile automático',
  ],
  '桌面 / 休眠开发机': <String>[
    '桌面 / 休眠開發機',
    'Desktop / hibernate dev machine',
    'デスクトップ / 休止状態開発マシン',
    'Escritorio / máquina de desarrollo con hibernación',
  ],
  '32GB 内存 · 支持休眠 · 桌面 swappiness': <String>[
    '32GB 記憶體 · 支援休眠 · 桌面 swappiness',
    '32GB RAM · hibernate enabled · desktop swappiness',
    '32GB メモリ · 休止状態対応 · デスクトップ向け swappiness',
    '32GB RAM · hibernación activada · swappiness de escritorio',
  ],
  '内存与 Swap 规划': <String>[
    '記憶體與 Swap 規劃',
    'Memory & Swap planning',
    'メモリと Swap の計画',
    'Planificación de memoria y Swap',
  ],
  '物理内存 RAM（GB）': <String>[
    '實體記憶體 RAM（GB）',
    'Physical RAM (GB)',
    '物理メモリ RAM（GB）',
    'RAM física (GB)',
  ],
  '使用场景': <String>['使用情境', 'Scenario', '用途', 'Escenario'],
  '通用服务器 / 应用服务器': <String>[
    '通用伺服器 / 應用伺服器',
    'General / application server',
    '汎用サーバー / アプリケーションサーバー',
    'Servidor general / de aplicaciones',
  ],
  '数据库（MySQL / PostgreSQL / Oracle）': <String>[
    '資料庫（MySQL / PostgreSQL / Oracle）',
    'Database (MySQL / PostgreSQL / Oracle)',
    'データベース（MySQL / PostgreSQL / Oracle）',
    'Base de datos (MySQL / PostgreSQL / Oracle)',
  ],
  'Redis / 内存缓存': <String>[
    'Redis / 記憶體快取',
    'Redis / in-memory cache',
    'Redis / インメモリキャッシュ',
    'Redis / caché en memoria',
  ],
  'Kubernetes 节点（建议禁用 Swap）': <String>[
    'Kubernetes 節點（建議停用 Swap）',
    'Kubernetes node (Swap disabled recommended)',
    'Kubernetes ノード（Swap 無効を推奨）',
    'Nodo de Kubernetes (se recomienda desactivar Swap)',
  ],
  '桌面 / 开发机': <String>[
    '桌面 / 開發機',
    'Desktop / dev machine',
    'デスクトップ / 開発マシン',
    'Escritorio / máquina de desarrollo',
  ],
  'vm.swappiness（0–100）': <String>[
    'vm.swappiness（0–100）',
    'vm.swappiness (0–100)',
    'vm.swappiness（0–100）',
    'vm.swappiness (0–100)',
  ],
  '自定义 Swap 大小（GB，0=按推荐）': <String>[
    '自訂 Swap 大小（GB，0=依建議）',
    'Custom Swap size (GB, 0 = use recommendation)',
    'カスタム Swap サイズ（GB、0=推奨値）',
    'Tamaño de Swap personalizado (GB, 0 = usar recomendación)',
  ],
  '当前已配置 Swap（GB，0=未填写）': <String>[
    '目前已設定 Swap（GB，0=未填寫）',
    'Current Swap (GB, 0 = not set)',
    '現在設定済みの Swap（GB、0=未入力）',
    'Swap configurado actualmente (GB, 0 = sin especificar)',
  ],
  'Swap 类型': <String>['Swap 類型', 'Swap type', 'Swap タイプ', 'Tipo de Swap'],
  'swapfile（文件）': <String>[
    'swapfile（檔案）',
    'swapfile (file)',
    'swapfile（ファイル）',
    'swapfile (archivo)',
  ],
  '独立 Swap 分区': <String>[
    '獨立 Swap 分割區',
    'Dedicated Swap partition',
    '独立 Swap パーティション',
    'Partición Swap dedicada',
  ],
  'LVM 逻辑卷': <String>[
    'LVM 邏輯卷',
    'LVM logical volume',
    'LVM 論理ボリューム',
    'Volumen lógico LVM',
  ],
  'swapfile 路径': <String>[
    'swapfile 路徑',
    'swapfile path',
    'swapfile のパス',
    'Ruta del swapfile',
  ],
  'Swap 分区设备路径': <String>[
    'Swap 分割區裝置路徑',
    'Swap partition device path',
    'Swap パーティションのデバイスパス',
    'Ruta del dispositivo de partición Swap',
  ],
  'LVM 逻辑卷设备路径': <String>[
    'LVM 邏輯卷裝置路徑',
    'LVM logical volume device path',
    'LVM 論理ボリュームのデバイスパス',
    'Ruta del dispositivo de volumen lógico LVM',
  ],
  '启用 Swap': <String>['啟用 Swap', 'Enable Swap', 'Swap を有効化', 'Activar Swap'],
  '支持休眠（Hibernate，Swap ≥ RAM）': <String>[
    '支援休眠（Hibernate，Swap ≥ RAM）',
    'Enable hibernate (Swap >= RAM)',
    '休止状態を有効化（Hibernate、Swap ≥ RAM）',
    'Activar hibernación (Hibernate, Swap >= RAM)',
  ],
  '按内存分档：≤2GB 为 2×，2–8GB 为 1×，8–64GB 为 0.5×，>64GB 按 0.25×（最多 32GB）。推荐值仅供参考，你可以填写自定义 Swap 大小覆盖；Kubernetes 节点通常禁用 Swap。':
      <String>[
        '依記憶體分檔：≤2GB 為 2×，2–8GB 為 1×，8–64GB 為 0.5×，>64GB 依 0.25×（最多 32GB）。建議值僅供參考，你可以填寫自訂 Swap 大小覆蓋；Kubernetes 節點通常停用 Swap。',
        'By RAM tier: <=2GB uses 2x, 2-8GB uses 1x, 8-64GB uses 0.5x, >64GB uses 0.25x (capped at 32GB). Values are guidelines; override with a custom Swap size. Kubernetes nodes usually disable Swap.',
        'メモリ規模別の目安：2GB 以下は 2 倍、2〜8GB は 1 倍、8〜64GB は 0.5 倍、64GB 超は 0.25 倍（最大 32GB）。推奨値は参考情報で、カスタム Swap サイズで上書きできます。Kubernetes ノードでは通常 Swap を無効化します。',
        'Por tramos de RAM: <=2GB usa 2x, 2-8GB usa 1x, 8-64GB usa 0.5x, >64GB usa 0.25x (máximo 32GB). Son valores orientativos; puedes sobrescribirlos con un tamaño de Swap personalizado. Los nodos de Kubernetes suelen desactivar Swap.',
      ],
  'vm.swappiness=0 并不禁用 Swap，只是尽量避免换出。': <String>[
    'vm.swappiness=0 並不停用 Swap，只是盡量避免換出。',
    'vm.swappiness=0 does not disable Swap, it only avoids swapping out.',
    'vm.swappiness=0 は Swap を無効化せず、スワップアウトを避けるだけです。',
    'vm.swappiness=0 no desactiva Swap, solo evita en lo posible el intercambio.',
  ],
  '文件句柄与进程数（ulimit）规划': <String>[
    '檔案控制代碼與程序數（ulimit）規劃',
    'File descriptors & processes (ulimit) planning',
    'ファイルディスクリプタとプロセス数（ulimit）の計画',
    'Planificación de descriptores de archivo y procesos (ulimit)',
  ],
  '最大并发连接数': <String>[
    '最大並發連線數',
    'Max concurrent connections',
    '最大同時接続数',
    'Máximo de conexiones simultáneas',
  ],
  '每连接占用 FD 数（反向代理约 2）': <String>[
    '每連線佔用 FD 數（反向代理約 2）',
    'FDs per connection (reverse proxy ~2)',
    '接続あたりの FD 数（リバースプロキシは約 2）',
    'FD por conexión (proxy inverso ~2)',
  ],
  'FD 预留冗余（%）': <String>[
    'FD 預留冗餘（%）',
    'FD headroom (%)',
    'FD の予備率（%）',
    'Margen de FD (%)',
  ],
  '进程 / 线程数目标（nproc）': <String>[
    '程序 / 執行緒數目標（nproc）',
    'Process/thread target (nproc)',
    'プロセス / スレッド数の目標（nproc）',
    'Objetivo de procesos/hilos (nproc)',
  ],
  'limits.conf 生效对象（* / 用户 / @组）': <String>[
    'limits.conf 生效對象（* / 使用者 / @群組）',
    'limits.conf target (* / user / @group)',
    'limits.conf の適用対象（* / ユーザー / @グループ）',
    'Destino de limits.conf (* / usuario / @grupo)',
  ],
  'memlock unlimited（Elasticsearch / Vault 等需要 mlock 的服务）': <String>[
    'memlock unlimited（Elasticsearch / Vault 等需要 mlock 的服務）',
    'memlock unlimited (services needing mlock, e.g. Elasticsearch / Vault)',
    'memlock unlimited（Elasticsearch / Vault など mlock が必要なサービス）',
    'memlock unlimited (servicios que necesitan mlock, p. ej. Elasticsearch / Vault)',
  ],
  'nofile 估算：并发连接数 × 每连接 FD × (1 + 冗余比例) + 1024（日志/管道/套接字基线），向上取整到常见档位；nproc 建议按每用户进程/线程峰值设置。limits.conf 只影响 PAM 登录会话，systemd 服务需使用 systemd 限制。':
      <String>[
        'nofile 估算：並發連線數 × 每連線 FD × (1 + 冗餘比例) + 1024（日誌/管線/通訊端基線），向上取整到常見檔位；nproc 建議依每使用者程序/執行緒峰值設定。limits.conf 僅影響 PAM 登入工作階段，systemd 服務需使用 systemd 限制。',
        'nofile estimate: connections x FD per connection x (1 + headroom) + 1024 baseline, rounded up to a common tier; set nproc from per-user process/thread peak. limits.conf only affects PAM login sessions; systemd services need systemd limits.',
        'nofile の見積もり：同時接続数 × 接続あたり FD ×（1 + 予備率）+ 1024（ログ・パイプ・ソケットの基準値）を一般的な段階に切り上げます。nproc はユーザーごとのプロセス/スレッドのピークに合わせて設定します。limits.conf は PAM ログインセッションにのみ影響し、systemd サービスには systemd の制限が必要です。',
        'Estimación de nofile: conexiones × FD por conexión × (1 + margen) + 1024 de base, redondeado al nivel común superior; fija nproc según el pico de procesos/hilos por usuario. limits.conf solo afecta a sesiones de inicio PAM; los servicios systemd necesitan límites de systemd.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '规划结果': <String>['規劃結果', 'Plan result', '計画結果', 'Resultado del plan'],
  '推荐 Swap（场景）': <String>[
    '建議 Swap（情境）',
    'Recommended Swap (scenario)',
    '推奨 Swap（シナリオ）',
    'Swap recomendado (escenario)',
  ],
  '规划 Swap（启用/自定义）': <String>[
    '規劃 Swap（啟用/自訂）',
    'Planned Swap (enabled/custom)',
    '計画 Swap（有効化/カスタム）',
    'Swap planificado (activado/personalizado)',
  ],
  'nofile soft / hard': <String>[
    'nofile soft / hard',
    'nofile soft / hard',
    'nofile soft / hard',
    'nofile soft / hard',
  ],
  'nproc soft / hard': <String>[
    'nproc soft / hard',
    'nproc soft / hard',
    'nproc soft / hard',
    'nproc soft / hard',
  ],
  'FD 与内核参数明细': <String>[
    'FD 與核心參數明細',
    'FD & kernel parameter details',
    'FD とカーネルパラメータの詳細',
    'Detalles de FD y parámetros del núcleo',
  ],
  'FD 原始估算': <String>[
    'FD 原始估算',
    'Raw FD estimate',
    'FD の生推定値',
    'Estimación bruta de FD',
  ],
  '含': <String>['含', 'with', '含む', 'con'],
  '% 冗余 + 1024 基线': <String>[
    '% 冗餘 + 1024 基線',
    '% headroom + 1024 baseline',
    '% 予備 + 1024 基準',
    '% margen + 1024 base',
  ],
  'fs.nr_open / fs.file-max': <String>[
    'fs.nr_open / fs.file-max',
    'fs.nr_open / fs.file-max',
    'fs.nr_open / fs.file-max',
    'fs.nr_open / fs.file-max',
  ],
  '当前 Swap / 休眠': <String>[
    '目前 Swap / 休眠',
    'Current Swap / hibernate',
    '現在の Swap / 休止状態',
    'Swap actual / hibernación',
  ],
  '未填写': <String>['未填寫', 'Not set', '未入力', 'Sin especificar'],
  '不需要': <String>['不需要', 'Not needed', '不要', 'No necesario'],
  '需要（≥{n}）': <String>[
    '需要（≥{n}）',
    'Needed (>= {n})',
    '必要（≥{n}）',
    'Necesario (>= {n})',
  ],
  '规划建议': <String>[
    '規劃建議',
    'Planning advice',
    '計画のアドバイス',
    'Recomendaciones del plan',
  ],
  '生成结果': <String>['產生結果', 'Generated output', '生成結果', 'Resultado generado'],
  'Swap 操作': <String>[
    'Swap 操作',
    'Swap operations',
    'Swap 操作',
    'Operaciones de Swap',
  ],
  'sysctl 配置': <String>[
    'sysctl 設定',
    'sysctl config',
    'sysctl 設定',
    'Configuración de sysctl',
  ],
  'limits.conf': <String>[
    'limits.conf',
    'limits.conf',
    'limits.conf',
    'limits.conf',
  ],
  'systemd 限制': <String>[
    'systemd 限制',
    'systemd limits',
    'systemd の制限',
    'Límites de systemd',
  ],
  '部署与验证': <String>[
    '部署與驗證',
    'Deploy & verify',
    'デプロイと検証',
    'Despliegue y verificación',
  ],
  '按当前规划创建 {n} Swap，swappiness 设为 {s}；磁盘分区/文件路径与 fstab 持久化命令见「Swap 操作」标签页。':
      <String>[
        '依目前規劃建立 {n} Swap，swappiness 設為 {s}；磁碟分割/檔案路徑與 fstab 持久化命令見「Swap 操作」分頁。',
        'Create {n} of Swap as planned with swappiness = {s}; see the Swap operations tab for disk path and fstab persistence commands.',
        '計画どおり {n} の Swap を作成し、swappiness を {s} に設定します。ディスクパーティション/ファイルパスと fstab の永続化コマンドは「Swap 操作」タブを確認してください。',
        'Crea {n} de Swap según el plan con swappiness = {s}; consulta la pestaña Operaciones de Swap para la ruta de disco y los comandos de persistencia en fstab.',
      ],
  '当前场景规划为禁用 Swap，swappiness 设为 {s}；执行「Swap 操作」标签页中的 swapoff -a 并清理 /etc/fstab 中的 Swap 条目。':
      <String>[
        '目前情境規劃為停用 Swap，swappiness 設為 {s}；執行「Swap 操作」分頁中的 swapoff -a 並清理 /etc/fstab 中的 Swap 項目。',
        'This scenario plans Swap as disabled with swappiness = {s}; run swapoff -a from the Swap operations tab and clean Swap entries in /etc/fstab.',
        'このシナリオでは Swap を無効として計画し、swappiness を {s} に設定します。「Swap 操作」タブの swapoff -a を実行し、/etc/fstab の Swap エントリを整理してください。',
        'Este escenario planifica Swap como desactivado con swappiness = {s}; ejecuta swapoff -a desde la pestaña Operaciones de Swap y limpia las entradas de Swap en /etc/fstab.',
      ],
  'nofile 建议 soft/hard 为 {soft} / {hard}，nproc 建议 {ns} / {nh}；配置后请重新登录验证 PAM 限制，并对 systemd 服务使用 drop-in 或重启服务。':
      <String>[
        'nofile 建議 soft/hard 為 {soft} / {hard}，nproc 建議 {ns} / {nh}；設定後請重新登入驗證 PAM 限制，並對 systemd 服務使用 drop-in 或重啟服務。',
        'Recommended nofile soft/hard is {soft} / {hard} and nproc is {ns} / {nh}; log in again to verify PAM limits, and use a drop-in or restart for systemd services.',
        'nofile の推奨 soft/hard は {soft} / {hard}、nproc は {ns} / {nh} です。設定後は再ログインして PAM 制限を確認し、systemd サービスには drop-in の適用または再起動を行ってください。',
        'Se recomienda nofile soft/hard {soft} / {hard} y nproc {ns} / {nh}; vuelve a iniciar sesión para verificar los límites PAM y usa un drop-in o reinicia los servicios systemd.',
      ],
  '请按部署顺序应用配置：Swap 操作 → sysctl → limits.conf → systemd；远程操作前备份 /etc/fstab 并确认可接受重启或重新登录带来的影响。':
      <String>[
        '請依部署順序套用設定：Swap 操作 → sysctl → limits.conf → systemd；遠端操作前備份 /etc/fstab 並確認可接受重啟或重新登入帶來的影響。',
        'Apply in order: Swap operations -> sysctl -> limits.conf -> systemd; back up /etc/fstab before remote changes and confirm reboot/relogin impact is acceptable.',
        'デプロイ順に設定を適用してください：Swap 操作 → sysctl → limits.conf → systemd。リモート操作の前に /etc/fstab をバックアップし、再起動や再ログインの影響を許容できることを確認してください。',
        'Aplica en orden: operaciones de Swap -> sysctl -> limits.conf -> systemd; haz copia de /etc/fstab antes de cambios remotos y confirma que aceptas el impacto de reiniciar o volver a iniciar sesión.',
      ],
  '注意事项与优化建议': <String>[
    '注意事項與最佳化建議',
    'Cautions & optimization tips',
    '注意事項と最適化のヒント',
    'Precauciones y consejos de optimización',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '未发现明显风险。仍建议结合业务内存峰值、延迟要求与磁盘容量复核规划值。': <String>[
    '未發現明顯風險。仍建議結合業務記憶體峰值、延遲要求與磁碟容量複核規劃值。',
    'No obvious risks. Still review the plan against memory peaks, latency requirements and disk capacity.',
    '明確なリスクは見つかりませんでした。ただし、業務のメモリピーク、遅延要件、ディスク容量と照らして計画値を再確認することをおすすめします。',
    'No se detectan riesgos evidentes. Aun así, revisa el plan frente a los picos de memoria, requisitos de latencia y capacidad de disco.',
  ],
  '规划说明': <String>['規劃說明', 'Planning notes', '計画の説明', 'Notas del plan'],
  'swapfile 与所在分区共享磁盘空间，请确认 swapfile 所在分区剩余空间大于规划 Swap 大小并留有余量。': <String>[
    'swapfile 與所在分割區共享磁碟空間，請確認 swapfile 所在分割區剩餘空間大於規劃 Swap 大小並留有餘量。',
    'A swapfile shares space with its partition; ensure the free space exceeds the planned Swap size with headroom.',
    'swapfile は配置パーティションとディスク領域を共有します。空き容量が計画 Swap サイズを上回り、余裕があることを確認してください。',
    'Un swapfile comparte espacio con su partición; asegúrate de que el espacio libre supere el Swap planificado con margen.',
  ],
  'vm.swappiness 控制内核换出匿名页的倾向（0–100）；0 不代表关闭 Swap，关闭 Swap 需要 swapoff -a 并清理持久化配置。':
      <String>[
        'vm.swappiness 控制核心換出匿名頁的傾向（0–100）；0 不代表關閉 Swap，關閉 Swap 需要 swapoff -a 並清理持久化設定。',
        'vm.swappiness controls how eagerly the kernel swaps out anonymous pages (0-100); 0 does not disable Swap — use swapoff -a and clean persistence settings to disable it.',
        'vm.swappiness はカーネルが匿名ページをスワップアウトする傾向（0–100）を制御します。0 は Swap 無効を意味せず、無効化するには swapoff -a と永続化設定の削除が必要です。',
        'vm.swappiness controla la tendencia del núcleo a intercambiar páginas anónimas (0–100); 0 no desactiva Swap: usa swapoff -a y limpia la configuración persistente.',
      ],
  'swapfile 建议按发行版文档创建：ext4 / xfs 通常可用 fallocate；btrfs 需关闭 COW（chattr +C）且不能启用压缩或位于快照子卷。':
      <String>[
        'swapfile 建議依發行版文件建立：ext4 / xfs 通常可用 fallocate；btrfs 需關閉 COW（chattr +C）且不能啟用壓縮或位於快照子卷。',
        'Create swapfiles per distro docs: ext4/xfs usually support fallocate; btrfs requires disabling COW (chattr +C) and no compression or snapshot subvolume.',
        'swapfile はディストリビューションのドキュメントに従って作成してください。ext4 / xfs では通常 fallocate が使え、btrfs では COW を無効化（chattr +C）し、圧縮やスナップショットサブボリュームを避ける必要があります。',
        'Crea swapfiles según la documentación de tu distro: ext4/xfs suelen admitir fallocate; btrfs requiere desactivar COW (chattr +C) y no usar compresión ni subvolúmenes de instantáneas.',
      ],
  '休眠（Hibernate）要求 Swap 容量不小于物理内存（本工具按 1.1× 估算），还需配置 resume=UUID=... 或 resume_offset=... 并更新 initramfs。':
      <String>[
        '休眠（Hibernate）要求 Swap 容量不小於實體記憶體（本工具依 1.1× 估算），還需設定 resume=UUID=... 或 resume_offset=... 並更新 initramfs。',
        'Hibernate requires Swap >= RAM (estimated at 1.1x here) plus resume=UUID=... or resume_offset=... and an updated initramfs.',
        '休止状態（Hibernate）には物理メモリ以上の Swap 容量が必要です（本ツールでは 1.1 倍で見積もり）。さらに resume=UUID=... または resume_offset=... の設定と initramfs の更新も必要です。',
        'La hibernación requiere Swap >= RAM (aquí se estima 1,1x) y además resume=UUID=... o resume_offset=... y actualizar initramfs.',
      ],
  'nofile 估算基于并发连接数、每连接 FD 系数与冗余比例，并加 1024 基线；可用 ls /proc/<pid>/fd | wc -l 与 cat /proc/<pid>/limits 观测校准。':
      <String>[
        'nofile 估算基於並發連線數、每連線 FD 係數與冗餘比例，並加 1024 基線；可用 ls /proc/<pid>/fd | wc -l 與 cat /proc/<pid>/limits 觀測校準。',
        'nofile is estimated from connections, FDs per connection and headroom plus a 1024 baseline; verify with ls /proc/<pid>/fd | wc -l and cat /proc/<pid>/limits.',
        'nofile は同時接続数、接続あたり FD 係数、予備率に 1024 の基準値を加えて見積もります。ls /proc/<pid>/fd | wc -l と cat /proc/<pid>/limits で実測して調整できます。',
        'nofile se estima con conexiones, FD por conexión y margen más una base de 1024; verifícalo con ls /proc/<pid>/fd | wc -l y cat /proc/<pid>/limits.',
      ],
  '/etc/security/limits.d/*.conf 通过 pam_limits 作用于登录会话，不影响已运行进程；systemd 服务应使用 DefaultLimit* 或 drop-in 的 LimitNOFILE / LimitNPROC / TasksMax。':
      <String>[
        '/etc/security/limits.d/*.conf 透過 pam_limits 作用於登入工作階段，不影響已執行程序；systemd 服務應使用 DefaultLimit* 或 drop-in 的 LimitNOFILE / LimitNPROC / TasksMax。',
        '/etc/security/limits.d/*.conf applies to login sessions via pam_limits and does not affect running processes; use DefaultLimit* or drop-in LimitNOFILE / LimitNPROC / TasksMax for systemd services.',
        '/etc/security/limits.d/*.conf は pam_limits を介してログインセッションにのみ作用し、実行中のプロセスには影響しません。systemd サービスには DefaultLimit* または drop-in の LimitNOFILE / LimitNPROC / TasksMax を使用してください。',
        '/etc/security/limits.d/*.conf se aplica a sesiones de inicio mediante pam_limits y no afecta a procesos en ejecución; para servicios systemd usa DefaultLimit* o un drop-in con LimitNOFILE / LimitNPROC / TasksMax.',
      ],
  '系统级 fs.file-max 与 fs.nr_open 必须高于单进程 nofile 上限；修改 systemd 全局配置后用 systemctl daemon-reexec，服务级 drop-in 用 daemon-reload 并重启服务。':
      <String>[
        '系統級 fs.file-max 與 fs.nr_open 必須高於單程序 nofile 上限；修改 systemd 全域設定後用 systemctl daemon-reexec，服務級 drop-in 用 daemon-reload 並重啟服務。',
        'System-wide fs.file-max and fs.nr_open must exceed per-process nofile; after changing global systemd config run systemctl daemon-reexec, and daemon-reload plus restart for drop-ins.',
        'システム全体の fs.file-max と fs.nr_open は単一プロセスの nofile 上限より大きくする必要があります。systemd の全体設定を変更したら systemctl daemon-reexec、サービス単位の drop-in は daemon-reload とサービスの再起動を行ってください。',
        'fs.file-max y fs.nr_open del sistema deben superar el nofile por proceso; tras cambiar la configuración global de systemd ejecuta systemctl daemon-reexec, y daemon-reload más reinicio para drop-ins.',
      ],
  '生产变更前请备份 fstab、sysctl.d、limits.d 与 systemd 配置，并确认有 IPMI / 控制台等回滚入口。':
      <String>[
        '生產變更前請備份 fstab、sysctl.d、limits.d 與 systemd 設定，並確認有 IPMI / 主控台等回滾入口。',
        'Back up fstab, sysctl.d, limits.d and systemd config before production changes, and ensure you have IPMI/console rollback access.',
        '本番変更の前に fstab、sysctl.d、limits.d、systemd の設定をバックアップし、IPMI やコンソールなどのロールバック手段があることを確認してください。',
        'Haz copia de fstab, sysctl.d, limits.d y la configuración de systemd antes de cambios en producción, y asegúrate de tener acceso de rollback por IPMI o consola.',
      ],
  '物理内存必须为大于 0 的数值': <String>[
    '實體記憶體必須為大於 0 的數值',
    'RAM must be a number greater than 0',
    '物理メモリは 0 より大きい数値である必要があります',
    'La RAM debe ser un número mayor que 0',
  ],
  '物理内存不应超过 4096 GB': <String>[
    '實體記憶體不應超過 4096 GB',
    'RAM should not exceed 4096 GB',
    '物理メモリは 4096 GB 以下にしてください',
    'La RAM no debe superar 4096 GB',
  ],
  'swappiness 必须为 0–100 的整数': <String>[
    'swappiness 必須為 0–100 的整數',
    'swappiness must be an integer between 0 and 100',
    'swappiness は 0〜100 の整数である必要があります',
    'swappiness debe ser un entero entre 0 y 100',
  ],
  '自定义 Swap 大小不能为负数（0 表示按推荐）': <String>[
    '自訂 Swap 大小不能為負數（0 表示依建議）',
    'Custom Swap size cannot be negative (0 means use recommendation)',
    'カスタム Swap サイズは負の値にできません（0 は推奨値を使用）',
    'El tamaño de Swap personalizado no puede ser negativo (0 usa la recomendación)',
  ],
  '当前已配置 Swap 不能为负数（0 表示未填写）': <String>[
    '目前已設定 Swap 不能為負數（0 表示未填寫）',
    'Current Swap cannot be negative (0 means not set)',
    '現在設定済みの Swap は負の値にできません（0 は未入力）',
    'El Swap actual no puede ser negativo (0 significa sin especificar)',
  ],
  'Swap 路径或设备不能为空': <String>[
    'Swap 路徑或裝置不能為空',
    'Swap path or device cannot be empty',
    'Swap のパスまたはデバイスは空にできません',
    'La ruta o dispositivo de Swap no puede estar vacío',
  ],
  'swapfile 路径必须以 / 开头且为绝对路径（例如 /swapfile）': <String>[
    'swapfile 路徑必須以 / 開頭且為絕對路徑（例如 /swapfile）',
    'swapfile path must be absolute and start with / (e.g. /swapfile)',
    'swapfile のパスは / で始まる絶対パスである必要があります（例：/swapfile）',
    'La ruta del swapfile debe ser absoluta y empezar por / (p. ej. /swapfile)',
  ],
  'Swap 分区设备路径必须以 /dev/ 开头（例如 /dev/sdb1）': <String>[
    'Swap 分割區裝置路徑必須以 /dev/ 開頭（例如 /dev/sdb1）',
    'Swap partition device path must start with /dev/ (e.g. /dev/sdb1)',
    'Swap パーティションのデバイスパスは /dev/ で始まる必要があります（例：/dev/sdb1）',
    'La ruta del dispositivo de partición Swap debe empezar por /dev/ (p. ej. /dev/sdb1)',
  ],
  'LVM 逻辑卷路径格式应为 /dev/<vg>/<lv> 或 /dev/mapper/<vg>-<lv>': <String>[
    'LVM 邏輯卷路徑格式應為 /dev/<vg>/<lv> 或 /dev/mapper/<vg>-<lv>',
    'LVM path should be /dev/<vg>/<lv> or /dev/mapper/<vg>-<lv>',
    'LVM のパスは /dev/<vg>/<lv> または /dev/mapper/<vg>-<lv> の形式にしてください',
    'La ruta LVM debe ser /dev/<vg>/<lv> o /dev/mapper/<vg>-<lv>',
  ],
  '启用休眠时必须启用 Swap': <String>[
    '啟用休眠時必須啟用 Swap',
    'Swap must be enabled when hibernate is on',
    '休止状態を有効にする場合は Swap を有効にする必要があります',
    'Swap debe estar activado cuando la hibernación está activada',
  ],
  '休眠要求 Swap 容量不小于 1.1× 物理内存': <String>[
    '休眠要求 Swap 容量不小於 1.1× 實體記憶體',
    'Hibernate requires Swap >= 1.1x RAM',
    '休止状態には物理メモリの 1.1 倍以上の Swap 容量が必要です',
    'La hibernación requiere Swap >= 1,1x RAM',
  ],
  '最大并发连接数必须为大于 0 的整数': <String>[
    '最大並發連線數必須為大於 0 的整數',
    'Max concurrent connections must be an integer greater than 0',
    '最大同時接続数は 0 より大きい整数である必要があります',
    'El máximo de conexiones simultáneas debe ser un entero mayor que 0',
  ],
  '每连接占用 FD 数必须大于 0': <String>[
    '每連線佔用 FD 數必須大於 0',
    'FDs per connection must be greater than 0',
    '接続あたりの FD 数は 0 より大きい必要があります',
    'Los FD por conexión deben ser mayores que 0',
  ],
  'FD 预留冗余必须为 0–300 之间的数值': <String>[
    'FD 預留冗餘必須為 0–300 之間的數值',
    'FD headroom must be between 0 and 300',
    'FD の予備率は 0〜300 の数値である必要があります',
    'El margen de FD debe estar entre 0 y 300',
  ],
  '进程 / 线程数目标必须为大于 0 的整数': <String>[
    '程序 / 執行緒數目標必須為大於 0 的整數',
    'Process/thread target must be an integer greater than 0',
    'プロセス / スレッド数の目標は 0 より大きい整数である必要があります',
    'El objetivo de procesos/hilos debe ser un entero mayor que 0',
  ],
  'limits.conf 生效对象不能为空': <String>[
    'limits.conf 生效對象不能為空',
    'limits.conf target cannot be empty',
    'limits.conf の適用対象は空にできません',
    'El destino de limits.conf no puede estar vacío',
  ],
  'limits.conf 生效对象格式无效（仅支持 *、用户名或 @组名）': <String>[
    'limits.conf 生效對象格式無效（僅支援 *、使用者名稱或 @群組名稱）',
    'Invalid limits.conf target (only *, username or @group)',
    'limits.conf の適用対象の形式が不正です（*、ユーザー名、@グループ名のみ対応）',
    'Destino de limits.conf no válido (solo *, usuario o @grupo)',
  ],
  'vm.swappiness=0 并不禁用 Swap，只是尽量避免换出；关闭 Swap 需要 swapoff -a 并清理持久化配置': <String>[
    'vm.swappiness=0 並不停用 Swap，只是盡量避免換出；關閉 Swap 需要 swapoff -a 並清理持久化設定',
    'vm.swappiness=0 does not disable Swap, it only avoids swapping out; to disable Swap use swapoff -a and clean persistence settings',
    'vm.swappiness=0 は Swap を無効化せず、スワップアウトを避けるだけです。Swap を無効にするには swapoff -a を実行し、永続化設定を削除してください。',
    'vm.swappiness=0 no desactiva Swap, solo evita el intercambio; para desactivarlo usa swapoff -a y limpia la configuración persistente',
  ],
  '数据库/缓存场景 swappiness 当前为 {n}，建议降至 1 左右，避免热数据被换出导致延迟升高': <String>[
    '資料庫/快取情境 swappiness 目前為 {n}，建議降至 1 左右，避免熱資料被換出導致延遲升高',
    'For database/cache workloads swappiness is {n}; reduce it to about 1 to avoid swapping hot data and raising latency',
    'データベース/キャッシュ用途では swappiness が現在 {n} です。ホットデータのスワップアウトによる遅延増加を避けるため、1 程度に下げることを推奨します。',
    'Para cargas de base de datos/caché, swappiness es {n}; redúcelo a alrededor de 1 para evitar intercambiar datos calientes y elevar la latencia',
  ],
  '数据库/缓存场景规划 Swap 为 {n} GB，偏大时需确认磁盘 IO 不会拖慢热数据访问': <String>[
    '資料庫/快取情境規劃 Swap 為 {n} GB，偏大時需確認磁碟 IO 不會拖慢熱資料存取',
    'Database/cache workload plans {n} GB of Swap; if large, ensure disk IO will not slow hot data access',
    'データベース/キャッシュ用途では Swap を {n} GB と計画しています。大きすぎる場合は、ディスク IO がホットデータのアクセスを遅らせないことを確認してください。',
    'La carga de base de datos/caché planifica {n} GB de Swap; si es grande, asegúrate de que la IO de disco no ralentice el acceso a datos calientes',
  ],
  'Kubernetes 节点通常建议禁用 Swap，启用后可能影响 kubelet 调度与内存隔离': <String>[
    'Kubernetes 節點通常建議停用 Swap，啟用後可能影響 kubelet 排程與記憶體隔離',
    'Kubernetes nodes usually disable Swap; enabling it may affect kubelet scheduling and memory isolation',
    'Kubernetes ノードでは通常 Swap を無効化します。有効にすると kubelet のスケジューリングやメモリ分離に影響する可能性があります。',
    'Los nodos de Kubernetes suelen desactivar Swap; activarlo puede afectar la planificación de kubelet y el aislamiento de memoria',
  ],
  'swapfile 与所在分区共享磁盘空间，请确认 {path} 所在分区剩余空间大于规划 Swap 大小并留有余量': <String>[
    'swapfile 與所在分割區共享磁碟空間，請確認 {path} 所在分割區剩餘空間大於規劃 Swap 大小並留有餘量',
    'The swapfile shares space with its partition; ensure free space on {path} exceeds the planned Swap size with headroom',
    'swapfile は配置パーティションとディスク領域を共有します。{path} のパーティションの空き容量が計画 Swap サイズを上回り、余裕があることを確認してください。',
    'El swapfile comparte espacio con su partición; asegúrate de que el espacio libre en {path} supere el Swap planificado con margen',
  ],
  '独立分区执行 mkswap 会覆盖分区签名，请确认 {path} 路径无误并已备份数据': <String>[
    '獨立分割區執行 mkswap 會覆蓋分割區簽章，請確認 {path} 路徑無誤並已備份資料',
    'mkswap on a dedicated partition overwrites its signature; verify {path} and back up data first',
    '独立パーティションで mkswap を実行するとパーティションの署名が上書きされます。{path} のパスが正しいことと、データをバックアップ済みであることを確認してください。',
    'mkswap en una partición dedicada sobrescribe su firma; verifica {path} y haz copia de los datos primero',
  ],
  '启用休眠需配置 resume=UUID=... 或 resume_offset=... 内核参数并更新 initramfs，仅创建 Swap 不足以启用休眠':
      <String>[
        '啟用休眠需設定 resume=UUID=... 或 resume_offset=... 核心參數並更新 initramfs，僅建立 Swap 不足以啟用休眠',
        'Hibernate needs resume=UUID=... or resume_offset=... kernel parameters and an updated initramfs; creating Swap alone is not enough',
        '休止状態を有効にするには resume=UUID=... または resume_offset=... のカーネルパラメータ設定と initramfs の更新が必要です。Swap を作成するだけでは不十分です。',
        'La hibernación necesita los parámetros del núcleo resume=UUID=... o resume_offset=... y actualizar initramfs; crear Swap no es suficiente',
      ],
  'nofile soft 已达 {n}，过高上限会增加内核内存占用与滥用风险，请确认确有并发需求': <String>[
    'nofile soft 已達 {n}，過高上限會增加核心記憶體佔用與濫用風險，請確認確有並發需求',
    'nofile soft reaches {n}; very high limits increase kernel memory use and abuse risk — confirm the concurrency requirement',
    'nofile soft が {n} に達しています。上限が高すぎるとカーネルのメモリ使用量と悪用リスクが増えるため、本当に高い同時接続が必要か確認してください。',
    'nofile soft alcanza {n}; límites muy altos aumentan el uso de memoria del núcleo y el riesgo de abuso; confirma la necesidad real de concurrencia',
  ],
  'nproc 目标较高（{n}），请确认系统 pid_max 与内存可承载': <String>[
    'nproc 目標較高（{n}），請確認系統 pid_max 與記憶體可承載',
    'nproc target is high ({n}); verify pid_max and memory can handle it',
    'nproc の目標が高めです（{n}）。システムの pid_max とメモリで対応できるか確認してください。',
    'El objetivo de nproc es alto ({n}); verifica que pid_max y la memoria puedan soportarlo',
  ],
  'memlock unlimited 仅建议授权给 Elasticsearch / Vault 等确实需要 mlock 的服务，避免普通用户锁定大量内存':
      <String>[
        'memlock unlimited 僅建議授權給 Elasticsearch / Vault 等確實需要 mlock 的服務，避免一般使用者鎖定大量記憶體',
        'memlock unlimited should only be granted to services that need mlock (Elasticsearch / Vault); avoid letting regular users lock large amounts of memory',
        'memlock unlimited は本当に mlock が必要な Elasticsearch / Vault などのサービスにのみ付与することを推奨します。一般ユーザーが大量のメモリをロックしないようにしてください。',
        'memlock unlimited solo debe concederse a servicios que realmente necesitan mlock (Elasticsearch / Vault); evita que usuarios normales bloqueen gran cantidad de memoria',
      ],
  '当前使用自定义 Swap {custom} GB（场景推荐 {rec} GB），请确认与磁盘容量和业务峰值匹配': <String>[
    '目前使用自訂 Swap {custom} GB（情境建議 {rec} GB），請確認與磁碟容量和業務峰值匹配',
    'Using custom Swap of {custom} GB (scenario recommends {rec} GB); verify it matches disk capacity and workload peaks',
    'カスタム Swap {custom} GB（シナリオ推奨 {rec} GB）を使用しています。ディスク容量と業務ピークに合っているか確認してください。',
    'Usando Swap personalizado de {custom} GB (el escenario recomienda {rec} GB); verifica que coincide con la capacidad de disco y los picos de carga',
  ],
  '当前已配置 Swap 为 {cur} GB，与规划值 {plan} GB 不一致，可按「Swap 操作」标签页调整': <String>[
    '目前已設定 Swap 為 {cur} GB，與規劃值 {plan} GB 不一致，可依「Swap 操作」分頁調整',
    'Current Swap is {cur} GB, which differs from the planned {plan} GB; adjust using the Swap operations tab',
    '現在設定済みの Swap は {cur} GB で、計画値 {plan} GB と一致しません。「Swap 操作」タブで調整できます。',
    'El Swap actual es {cur} GB, distinto del planificado {plan} GB; ajústalo en la pestaña Operaciones de Swap',
  ],
});

double _parseNum(String v) {
  final s = v.trim();
  if (s.isEmpty) return double.nan;
  return double.tryParse(s) ?? double.nan;
}

class SwapUlimitPlannerPage extends StatefulWidget {
  const SwapUlimitPlannerPage({super.key});

  @override
  State<SwapUlimitPlannerPage> createState() => _SwapUlimitPlannerPageState();
}

class _SwapUlimitPlannerPageState extends State<SwapUlimitPlannerPage> {
  late final TextEditingController _ramCtrl;
  late final TextEditingController _swappinessCtrl;
  late final TextEditingController _customCtrl;
  late final TextEditingController _currentCtrl;
  late final TextEditingController _pathCtrl;
  late final TextEditingController _concurrencyCtrl;
  late final TextEditingController _fdPerConnCtrl;
  late final TextEditingController _fdRedundancyCtrl;
  late final TextEditingController _nprocCtrl;
  late final TextEditingController _targetCtrl;

  SwapScenario _scenario = kDefaultSwapInput.scenario;
  SwapKind _kind = kDefaultSwapInput.swapKind;
  bool _enableSwap = kDefaultSwapInput.enableSwap;
  bool _hibernate = kDefaultSwapInput.hibernate;
  bool _memlock = kDefaultSwapInput.memlockUnlimited;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    const d = kDefaultSwapInput;
    _ramCtrl = TextEditingController(text: opsFmtNum(d.ramGb));
    _swappinessCtrl = TextEditingController(text: opsFmtNum(d.swappiness));
    _customCtrl = TextEditingController(text: opsFmtNum(d.customSwapGb));
    _currentCtrl = TextEditingController(text: opsFmtNum(d.currentSwapGb));
    _pathCtrl = TextEditingController(text: d.swapPath);
    _concurrencyCtrl = TextEditingController(text: opsFmtNum(d.concurrency));
    _fdPerConnCtrl = TextEditingController(text: opsFmtNum(d.fdPerConn));
    _fdRedundancyCtrl = TextEditingController(text: opsFmtNum(d.fdRedundancy));
    _nprocCtrl = TextEditingController(text: opsFmtNum(d.nprocTarget));
    _targetCtrl = TextEditingController(text: d.limitsTarget);
  }

  @override
  void dispose() {
    _ramCtrl.dispose();
    _swappinessCtrl.dispose();
    _customCtrl.dispose();
    _currentCtrl.dispose();
    _pathCtrl.dispose();
    _concurrencyCtrl.dispose();
    _fdPerConnCtrl.dispose();
    _fdRedundancyCtrl.dispose();
    _nprocCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  void _applyInput(SwapUlimitInput i) {
    setState(() {
      _ramCtrl.text = opsFmtNum(i.ramGb);
      _swappinessCtrl.text = opsFmtNum(i.swappiness);
      _customCtrl.text = opsFmtNum(i.customSwapGb);
      _currentCtrl.text = opsFmtNum(i.currentSwapGb);
      _pathCtrl.text = i.swapPath;
      _concurrencyCtrl.text = opsFmtNum(i.concurrency);
      _fdPerConnCtrl.text = opsFmtNum(i.fdPerConn);
      _fdRedundancyCtrl.text = opsFmtNum(i.fdRedundancy);
      _nprocCtrl.text = opsFmtNum(i.nprocTarget);
      _targetCtrl.text = i.limitsTarget;
      _scenario = i.scenario;
      _kind = i.swapKind;
      _enableSwap = i.enableSwap;
      _hibernate = i.hibernate;
      _memlock = i.memlockUnlimited;
    });
  }

  SwapUlimitInput _currentInput() => SwapUlimitInput(
    ramGb: _parseNum(_ramCtrl.text),
    scenario: _scenario,
    swappiness: _parseNum(_swappinessCtrl.text),
    customSwapGb: _parseNum(_customCtrl.text),
    currentSwapGb: _parseNum(_currentCtrl.text),
    swapKind: _kind,
    swapPath: _pathCtrl.text,
    enableSwap: _enableSwap,
    hibernate: _hibernate,
    concurrency: _parseNum(_concurrencyCtrl.text),
    fdPerConn: _parseNum(_fdPerConnCtrl.text),
    fdRedundancy: _parseNum(_fdRedundancyCtrl.text),
    nprocTarget: _parseNum(_nprocCtrl.text),
    limitsTarget: _targetCtrl.text,
    memlockUnlimited: _memlock,
  );

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSwapUlimitPlannerLang);
    final inp = _currentInput();
    final errors = validateSwapInput(inp);
    final plan = calcPlan(inp);
    final risks = checkSwapRisks(inp, plan);
    final level = overallSwapRisk(risks);
    final swapScript = buildSwapScript(inp, plan);
    final sysctlConf = buildSysctlConfig(inp, plan);
    final limitsConf = buildLimitsConfig(inp, plan);
    final systemdConf = buildSystemdConfig(inp, plan);
    final deploySteps = buildDeploySteps(inp, plan);
    final tabs = <(String, String)>[
      (l.t('Swap 操作'), swapScript),
      (l.t('sysctl 配置'), sysctlConf),
      (l.t('limits.conf'), limitsConf),
      (l.t('systemd 限制'), systemdConf),
      (l.t('部署与验证'), deploySteps),
    ];
    final safeTab = _tabIndex < tabs.length ? _tabIndex : 0;
    final pathLabel = _kind == SwapKind.swapfile
        ? l.t('swapfile 路径')
        : _kind == SwapKind.partition
        ? l.t('Swap 分区设备路径')
        : l.t('LVM 逻辑卷设备路径');
    final swappinessText = _swappinessCtrl.text;
    final swapSummary = plan.plannedSwapGb > 0
        ? l.tt(
            '按当前规划创建 {n} Swap，swappiness 设为 {s}；磁盘分区/文件路径与 fstab 持久化命令见「Swap 操作」标签页。',
            <String, String>{
              'n': fmtGb(plan.plannedSwapGb),
              's': swappinessText,
            },
          )
        : l.tt(
            '当前场景规划为禁用 Swap，swappiness 设为 {s}；执行「Swap 操作」标签页中的 swapoff -a 并清理 /etc/fstab 中的 Swap 条目。',
            <String, String>{'s': swappinessText},
          );
    final ulimitSummary = l.tt(
      'nofile 建议 soft/hard 为 {soft} / {hard}，nproc 建议 {ns} / {nh}；配置后请重新登录验证 PAM 限制，并对 systemd 服务使用 drop-in 或重启服务。',
      <String, String>{
        'soft': fmtInt(plan.nofileSoft),
        'hard': fmtInt(plan.nofileHard),
        'ns': fmtInt(plan.nprocSoft),
        'nh': fmtInt(plan.nprocHard),
      },
    );
    final curSwapText = plan.currentSwapConfigured
        ? fmtGb(inp.currentSwapGb)
        : l.t('未填写');
    final hibernateText = inp.hibernate
        ? l.tt('需要（≥{n}）', <String, String>{'n': fmtGb(plan.hibernateNeedGb)})
        : l.t('不需要');
    const notes = <String>[
      'swapfile 与所在分区共享磁盘空间，请确认 swapfile 所在分区剩余空间大于规划 Swap 大小并留有余量。',
      'vm.swappiness 控制内核换出匿名页的倾向（0–100）；0 不代表关闭 Swap，关闭 Swap 需要 swapoff -a 并清理持久化配置。',
      'swapfile 建议按发行版文档创建：ext4 / xfs 通常可用 fallocate；btrfs 需关闭 COW（chattr +C）且不能启用压缩或位于快照子卷。',
      '休眠（Hibernate）要求 Swap 容量不小于物理内存（本工具按 1.1× 估算），还需配置 resume=UUID=... 或 resume_offset=... 并更新 initramfs。',
      'nofile 估算基于并发连接数、每连接 FD 系数与冗余比例，并加 1024 基线；可用 ls /proc/<pid>/fd | wc -l 与 cat /proc/<pid>/limits 观测校准。',
      '/etc/security/limits.d/*.conf 通过 pam_limits 作用于登录会话，不影响已运行进程；systemd 服务应使用 DefaultLimit* 或 drop-in 的 LimitNOFILE / LimitNPROC / TasksMax。',
      '系统级 fs.file-max 与 fs.nr_open 必须高于单进程 nofile 上限；修改 systemd 全局配置后用 systemctl daemon-reexec，服务级 drop-in 用 daemon-reload 并重启服务。',
      '生产变更前请备份 fstab、sysctl.d、limits.d 与 systemd 配置，并确认有 IPMI / 控制台等回滚入口。',
    ];
    final scenarioOptions = <SwapScenario, String>{
      SwapScenario.general: l.t('通用服务器 / 应用服务器'),
      SwapScenario.database: l.t('数据库（MySQL / PostgreSQL / Oracle）'),
      SwapScenario.redis: l.t('Redis / 内存缓存'),
      SwapScenario.k8s: l.t('Kubernetes 节点（建议禁用 Swap）'),
      SwapScenario.desktop: l.t('桌面 / 开发机'),
    };
    final kindOptions = <SwapKind, String>{
      SwapKind.swapfile: l.t('swapfile（文件）'),
      SwapKind.partition: l.t('独立 Swap 分区'),
      SwapKind.lvm: l.t('LVM 逻辑卷'),
    };

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '按内存与业务场景规划 Swap 大小、swappiness，按并发连接推算 nofile/nproc 并生成 sysctl、limits.conf 与 systemd 配置',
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
                    for (final p in kSwapPresets)
                      Tooltip(
                        message: l.t(p.desc),
                        child: OpsSmallButton(
                          key: Key('swap-preset-${p.key}'),
                          label: l.t(p.label),
                          onTap: () => _applyInput(p.patch),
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
                OtherSectionTitle(l.t('内存与 Swap 规划')),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: 130,
                      child: LabeledField(
                        label: l.t('物理内存 RAM（GB）'),
                        child: ToolField(
                          fieldKey: const Key('swap-ram'),
                          controller: _ramCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      child: LabeledField(
                        label: l.t('使用场景'),
                        child: ToolDropdown<SwapScenario>(
                          key: const Key('swap-scenario'),
                          value: _scenario,
                          width: 280,
                          options: <(String, SwapScenario)>[
                            for (final e in scenarioOptions.entries)
                              (e.value, e.key),
                          ],
                          onChanged: (v) => setState(() {
                            _scenario = v;
                            _swappinessCtrl.text = opsFmtNum(
                              recommendSwappiness(v),
                            );
                          }),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: LabeledField(
                        label: l.t('vm.swappiness（0–100）'),
                        child: ToolField(
                          fieldKey: const Key('swap-swappiness'),
                          controller: _swappinessCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('自定义 Swap 大小（GB，0=按推荐）'),
                        child: ToolField(
                          fieldKey: const Key('swap-custom'),
                          controller: _customCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('当前已配置 Swap（GB，0=未填写）'),
                        child: ToolField(
                          fieldKey: const Key('swap-current'),
                          controller: _currentCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('Swap 类型'),
                        child: ToolDropdown<SwapKind>(
                          key: const Key('swap-kind'),
                          value: _kind,
                          width: 180,
                          options: <(String, SwapKind)>[
                            for (final e in kindOptions.entries)
                              (e.value, e.key),
                          ],
                          onChanged: (v) => setState(() {
                            _kind = v;
                            _pathCtrl.text = v == SwapKind.swapfile
                                ? '/swapfile'
                                : v == SwapKind.partition
                                ? '/dev/sdb1'
                                : '/dev/vg0/swap_lv';
                          }),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: pathLabel,
                        child: ToolField(
                          fieldKey: const Key('swap-path'),
                          controller: _pathCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    OpsCheckTile(
                      key: const Key('swap-enable'),
                      label: l.t('启用 Swap'),
                      checked: _enableSwap,
                      onChanged: (v) => setState(() => _enableSwap = v),
                    ),
                    OpsCheckTile(
                      key: const Key('swap-hibernate'),
                      label: l.t('支持休眠（Hibernate，Swap ≥ RAM）'),
                      checked: _hibernate,
                      onChanged: (v) => setState(() => _hibernate = v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    '按内存分档：≤2GB 为 2×，2–8GB 为 1×，8–64GB 为 0.5×，>64GB 按 0.25×（最多 32GB）。推荐值仅供参考，你可以填写自定义 Swap 大小覆盖；Kubernetes 节点通常禁用 Swap。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.t('vm.swappiness=0 并不禁用 Swap，只是尽量避免换出。'),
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
                OtherSectionTitle(l.t('文件句柄与进程数（ulimit）规划')),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 150,
                      child: LabeledField(
                        label: l.t('最大并发连接数'),
                        child: ToolField(
                          fieldKey: const Key('swap-concurrency'),
                          controller: _concurrencyCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('每连接占用 FD 数（反向代理约 2）'),
                        child: ToolField(
                          fieldKey: const Key('swap-fd-per-conn'),
                          controller: _fdPerConnCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: LabeledField(
                        label: l.t('FD 预留冗余（%）'),
                        child: ToolField(
                          fieldKey: const Key('swap-fd-redundancy'),
                          controller: _fdRedundancyCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('进程 / 线程数目标（nproc）'),
                        child: ToolField(
                          fieldKey: const Key('swap-nproc'),
                          controller: _nprocCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: LabeledField(
                        label: l.t('limits.conf 生效对象（* / 用户 / @组）'),
                        child: ToolField(
                          fieldKey: const Key('swap-target'),
                          controller: _targetCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    OpsCheckTile(
                      key: const Key('swap-memlock'),
                      label: 'memlock unlimited',
                      checked: _memlock,
                      onChanged: (v) => setState(() => _memlock = v),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l.t('memlock unlimited（Elasticsearch / Vault 等需要 mlock 的服务）'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    'nofile 估算：并发连接数 × 每连接 FD × (1 + 冗余比例) + 1024（日志/管道/套接字基线），向上取整到常见档位；nproc 建议按每用户进程/线程峰值设置。limits.conf 只影响 PAM 登录会话，systemd 服务需使用 systemd 限制。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('参数有误')}\n${errors.map(l.t).join('\n')}',
              isError: true,
              lineKey: const Key('swap-errors'),
            ),
          ],
          if (errors.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              key: const Key('swap-plan'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('规划结果')),
                  Wrap(
                    spacing: 28,
                    runSpacing: 12,
                    children: <Widget>[
                      _Metric(
                        label: l.t('推荐 Swap（场景）'),
                        value: fmtGb(plan.recommendedSwapGb),
                        valueKey: const Key('swap-recommended'),
                      ),
                      _Metric(
                        label: l.t('规划 Swap（启用/自定义）'),
                        value: fmtGb(plan.plannedSwapGb),
                        valueKey: const Key('swap-planned'),
                      ),
                      _Metric(
                        label: l.t('nofile soft / hard'),
                        value:
                            '${fmtInt(plan.nofileSoft)} / ${fmtInt(plan.nofileHard)}',
                        valueKey: const Key('swap-nofile'),
                      ),
                      _Metric(
                        label: l.t('nproc soft / hard'),
                        value:
                            '${fmtInt(plan.nprocSoft)} / ${fmtInt(plan.nprocHard)}',
                        valueKey: const Key('swap-nproc-result'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OpsValueRow(
                    label: l.t('FD 与内核参数明细'),
                    value:
                        '${fmtInt(plan.fdRaw)} × ${fmtNum(inp.fdPerConn)} = ${fmtInt(plan.fdWithRedundancy)} '
                        '${l.t('含')} ${fmtNum(inp.fdRedundancy)} ${l.t('% 冗余 + 1024 基线')} ${fmtInt(plan.fdTotal)}',
                    valueKey: const Key('swap-fd-detail'),
                  ),
                  OpsValueRow(
                    label: l.t('vm.swappiness'),
                    value: swappinessText,
                    valueKey: const Key('swap-swappiness-value'),
                  ),
                  OpsValueRow(
                    label: l.t('fs.nr_open / fs.file-max'),
                    value:
                        '${fmtInt(plan.fsNrOpen)} / ${fmtInt(plan.fsFileMax)}',
                    valueKey: const Key('swap-fs-values'),
                  ),
                  OpsValueRow(
                    label: l.t('当前 Swap / 休眠'),
                    value: '$curSwapText / $hibernateText',
                    valueKey: const Key('swap-current-status'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t('规划建议'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    swapSummary,
                    key: const Key('swap-advice-swap'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ulimitSummary,
                    key: const Key('swap-advice-ulimit'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              key: const Key('swap-generated'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('生成结果')),
                  opsChoiceBar<int>(
                    value: safeTab,
                    keyPrefix: 'swap-tab',
                    options: <(int, String)>[
                      for (var i = 0; i < tabs.length; i++) (i, tabs[i].$1),
                    ],
                    onChanged: (v) => setState(() => _tabIndex = v),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t(
                      '请按部署顺序应用配置：Swap 操作 → sysctl → limits.conf → systemd；远程操作前备份 /etc/fstab 并确认可接受重启或重新登录带来的影响。',
                    ),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OpsCodeBlock(
                    text: tabs[safeTab].$2,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('swap-output'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              key: const Key('swap-risks'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('注意事项与优化建议')),
                  Row(
                    children: <Widget>[
                      Text(
                        '${l.t('风险等级')}：',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      _RiskTag(
                        level: level,
                        label: l.t(kSwapRiskLabel[level]!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (risks.isEmpty)
                    Text(
                      l.t('未发现明显风险。仍建议结合业务内存峰值、延迟要求与磁盘容量复核规划值。'),
                      key: const Key('swap-no-risks'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    )
                  else
                    for (final r in risks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _RiskTag(
                              level: r.level,
                              label: l.t(kSwapRiskLabel[r.level]!),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l.tt(
                                  r.text,
                                  r.vars ?? const <String, String>{},
                                ),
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
                for (final n in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '• ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l.t(n),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        const SizedBox(height: 3),
        SelectableText(
          value,
          key: valueKey,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

class _RiskTag extends StatelessWidget {
  const _RiskTag({required this.level, required this.label});

  final RiskLevel level;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      RiskLevel.high => AppColors.error,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.low => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
