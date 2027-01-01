import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'docker_daemon_json_generator_core.dart';
import 'docker_daemon_json_generator_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令': <String>[
    '視覺化產生 /etc/docker/daemon.json，涵蓋資料目錄、日誌輪轉、網路位址池、映像來源與安全選項，附校驗與排障指令',
    'Visually generate /etc/docker/daemon.json covering data-root, log rotation, address pools, registry mirrors and security options, with validation and troubleshooting commands',
    '/etc/docker/daemon.json を視覚的に生成。データルート、ログローテーション、アドレスプール、レジストリミラー、セキュリティオプションを網羅し、検証とトラブルシューティングコマンド付き',
    'Genera visualmente /etc/docker/daemon.json con data-root, rotación de logs, pools de direcciones, mirrors de registro y opciones de seguridad, con validación y comandos de diagnóstico',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'プリセット', 'Preajustes'],
  '生产推荐': <String>[
    '生產推薦',
    'Production recommended',
    '本番推奨',
    'Producción recomendada',
  ],
  'overlay2 + 日志轮转 + live-restore': <String>[
    'overlay2 + 日誌輪轉 + live-restore',
    'overlay2 + log rotation + live-restore',
    'overlay2 + ログローテーション + live-restore',
    'overlay2 + rotación de logs + live-restore',
  ],
  '日志轮转与磁盘保护': <String>[
    '日誌輪轉與磁碟保護',
    'Log rotation & disk protection',
    'ログローテーションとディスク保護',
    'Rotación de logs y protección de disco',
  ],
  'json-file 100m × 5 + live-restore': <String>[
    'json-file 100m × 5 + live-restore',
    'json-file 100m × 5 + live-restore',
    'json-file 100m × 5 + live-restore',
    'json-file 100m × 5 + live-restore',
  ],
  'K8s 节点': <String>['K8s 節點', 'K8s node', 'K8s ノード', 'Nodo K8s'],
  'systemd cgroup + userland-proxy 关闭 + 地址池规划': <String>[
    'systemd cgroup + 關閉 userland-proxy + 位址池規劃',
    'systemd cgroup + userland-proxy off + address pool plan',
    'systemd cgroup + userland-proxy 無効 + アドレスプール計画',
    'systemd cgroup + userland-proxy desactivado + plan de pool de direcciones',
  ],
  '镜像加速与日志轮转': <String>[
    '映像加速與日誌輪轉',
    'Registry mirror & log rotation',
    'レジストリミラーとログローテーション',
    'Mirror de registro y rotación de logs',
  ],
  'registry-mirrors + DNS + 日志轮转': <String>[
    'registry-mirrors + DNS + 日誌輪轉',
    'registry-mirrors + DNS + log rotation',
    'registry-mirrors + DNS + ログローテーション',
    'registry-mirrors + DNS + rotación de logs',
  ],
  '安全加固': <String>[
    '安全強化',
    'Security hardening',
    'セキュリティ強化',
    'Refuerzo de seguridad',
  ],
  'no-new-privileges + 本地日志驱动 + 指标端口': <String>[
    'no-new-privileges + 本地日誌驅動 + 指標連接埠',
    'no-new-privileges + local log driver + metrics port',
    'no-new-privileges + ローカルログドライバー + メトリクスポート',
    'no-new-privileges + log driver local + puerto de métricas',
  ],
  '数据目录、存储与日志': <String>[
    '資料目錄、儲存與日誌',
    'Data root, storage & logging',
    'データルート、ストレージ、ログ',
    'Data root, almacenamiento y registro',
  ],
  '数据目录（data-root）': <String>[
    '資料目錄（data-root）',
    'Data root (data-root)',
    'データルート（data-root）',
    'Data root (data-root)',
  ],
  '存储驱动（storage-driver）': <String>[
    '儲存驅動（storage-driver）',
    'Storage driver (storage-driver)',
    'ストレージドライバー（storage-driver）',
    'Driver de almacenamiento (storage-driver)',
  ],
  '不指定（默认 overlay2）': <String>[
    '不指定（預設 overlay2）',
    'Unset (default overlay2)',
    '未指定（既定 overlay2）',
    'Sin especificar (overlay2 por defecto)',
  ],
  'overlay2（推荐）': <String>[
    'overlay2（建議）',
    'overlay2 (recommended)',
    'overlay2（推奨）',
    'overlay2 (recomendado)',
  ],
  'btrfs': <String>['btrfs', 'btrfs', 'btrfs', 'btrfs'],
  'zfs': <String>['zfs', 'zfs', 'zfs', 'zfs'],
  'vfs（无 CoW，性能差）': <String>[
    'vfs（無 CoW，效能差）',
    'vfs (no CoW, slow)',
    'vfs（CoW なし、性能低下）',
    'vfs (sin CoW, lento)',
  ],
  'cgroup 驱动（exec-opts）': <String>[
    'cgroup 驅動（exec-opts）',
    'cgroup driver (exec-opts)',
    'cgroup ドライバー（exec-opts）',
    'Driver de cgroup (exec-opts)',
  ],
  '不指定': <String>['不指定', 'Unset', '未指定', 'Sin especificar'],
  'systemd（K8s / systemd 主机推荐）': <String>[
    'systemd（K8s / systemd 主機建議）',
    'systemd (recommended for K8s / systemd hosts)',
    'systemd（K8s / systemd ホスト推奨）',
    'systemd (recomendado para hosts K8s / systemd)',
  ],
  'cgroupfs': <String>['cgroupfs', 'cgroupfs', 'cgroupfs', 'cgroupfs'],
  '日志驱动（log-driver）': <String>[
    '日誌驅動（log-driver）',
    'Log driver (log-driver)',
    'ログドライバー（log-driver）',
    'Driver de registro (log-driver)',
  ],
  'json-file（默认）': <String>[
    'json-file（預設）',
    'json-file (default)',
    'json-file（既定）',
    'json-file (por defecto)',
  ],
  'local（推荐，结构化小体积）': <String>[
    'local（建議，結構化小體積）',
    'local (recommended, structured and compact)',
    'local（推奨、構造化で小容量）',
    'local (recomendado, estructurado y compacto)',
  ],
  'journald（写入 systemd-journald）': <String>[
    'journald（寫入 systemd-journald）',
    'journald (write to systemd-journald)',
    'journald（systemd-journald に書き込み）',
    'journald (escribe en systemd-journald)',
  ],
  'syslog（转发 syslog）': <String>[
    'syslog（轉發 syslog）',
    'syslog (forward to syslog)',
    'syslog（syslog に転送）',
    'syslog (reenvía a syslog)',
  ],
  'none（丢弃日志，不建议）': <String>[
    'none（捨棄日誌，不建議）',
    'none (discard logs, not recommended)',
    'none（ログを破棄、非推奨）',
    'none (descarta los logs, no recomendado)',
  ],
  '日志单文件上限（max-size）': <String>[
    '日誌單檔上限（max-size）',
    'Log file size limit (max-size)',
    'ログ単一ファイル上限（max-size）',
    'Límite por archivo de log (max-size)',
  ],
  '日志保留文件数（max-file）': <String>[
    '日誌保留檔案數（max-file）',
    'Log files to keep (max-file)',
    'ログ保持ファイル数（max-file）',
    'Archivos de log a conservar (max-file)',
  ],
  'live-restore（重启 dockerd 时保持容器运行）': <String>[
    'live-restore（重啟 dockerd 時保持容器運行）',
    'live-restore (keep containers running when dockerd restarts)',
    'live-restore（dockerd 再起動時もコンテナを維持）',
    'live-restore (mantiene contenedores al reiniciar dockerd)',
  ],
  'json-file 与 local 支持 max-size / max-file，可防止容器日志写满磁盘；live-restore 与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用。修改 data-root 不会自动迁移已有数据。':
      <String>[
        'json-file 與 local 支援 max-size / max-file，可防止容器日誌寫滿磁碟；live-restore 與 Docker Swarm 模式不相容，單機 / Compose 情境更適用。修改 data-root 不會自動遷移既有資料。',
        'json-file and local support max-size / max-file to keep container logs from filling the disk; live-restore is incompatible with Docker Swarm and fits single-node / Compose setups. Changing data-root does not migrate existing data.',
        'json-file と local は max-size / max-file に対応し、コンテナログによるディスク充盈を防ぎます。live-restore は Docker Swarm と非互換で、単一ホスト / Compose 向けです。data-root の変更では既存データは自動移行されません。',
        'json-file y local admiten max-size / max-file para evitar que los logs de contenedor llenen el disco; live-restore es incompatible con Docker Swarm y encaja en escenarios de un solo nodo / Compose. Cambiar data-root no migra los datos existentes.',
      ],
  '网络、地址池与镜像仓库': <String>[
    '網路、位址池與映像倉庫',
    'Networking, address pools & registries',
    'ネットワーク、アドレスプール、レジストリ',
    'Red, pools de direcciones y registros',
  ],
  '默认网桥网关（bip）': <String>[
    '預設網橋閘道（bip）',
    'Default bridge gateway (bip)',
    '既定ブリッジゲートウェイ（bip）',
    'Pasarela bridge por defecto (bip)',
  ],
  '默认网桥容器网段（fixed-cidr）': <String>[
    '預設網橋容器網段（fixed-cidr）',
    'Default bridge container subnet (fixed-cidr)',
    '既定ブリッジのコンテナサブネット（fixed-cidr）',
    'Subred de contenedores del bridge por defecto (fixed-cidr)',
  ],
  '默认地址池 base': <String>[
    '預設位址池 base',
    'Default address pool base',
    '既定アドレスプール base',
    'Base del pool de direcciones por defecto',
  ],
  '默认地址池子网大小 size': <String>[
    '預設位址池子網大小 size',
    'Default address pool subnet size',
    '既定アドレスプールのサブネットサイズ size',
    'Tamaño de subred del pool de direcciones por defecto',
  ],
  '禁用默认 docker0 网桥（bridge: none）': <String>[
    '停用預設 docker0 網橋（bridge: none）',
    'Disable default docker0 bridge (bridge: none)',
    '既定の docker0 ブリッジを無効化（bridge: none）',
    'Desactivar el bridge docker0 por defecto (bridge: none)',
  ],
  'iptables（默认启用，关闭会写入 false）': <String>[
    'iptables（預設啟用，關閉會寫入 false）',
    'iptables (enabled by default, writes false when off)',
    'iptables（既定で有効、オフにすると false を書き込み）',
    'iptables (activado por defecto, escribe false al desactivarlo)',
  ],
  'ip-forward': <String>[
    'ip-forward',
    'ip-forward',
    'ip-forward',
    'ip-forward',
  ],
  'ip-masq': <String>['ip-masq', 'ip-masq', 'ip-masq', 'ip-masq'],
  'userland-proxy（关闭后写入 false）': <String>[
    'userland-proxy（關閉後寫入 false）',
    'userland-proxy (writes false when off)',
    'userland-proxy（オフにすると false を書き込み）',
    'userland-proxy (escribe false al desactivarlo)',
  ],
  '镜像加速地址 registry-mirrors（每行一个 URL）': <String>[
    '映像加速位址 registry-mirrors（每行一個 URL）',
    'Registry mirrors registry-mirrors (one URL per line)',
    'レジストリミラー registry-mirrors（1 行に 1 つの URL）',
    'Mirrors de registro registry-mirrors (una URL por línea)',
  ],
  '不安全仓库 insecure-registries（每行一个 host/IP/CIDR，不含 http://）': <String>[
    '不安全倉庫 insecure-registries（每行一個 host/IP/CIDR，不含 http://）',
    'Insecure registries insecure-registries (one host/IP/CIDR per line, no http://)',
    '不安全なレジストリ insecure-registries（1 行に host/IP/CIDR、http:// は不要）',
    'Registros inseguros insecure-registries (un host/IP/CIDR por línea, sin http://)',
  ],
  'DNS 服务器（逗号或空格分隔，可选）': <String>[
    'DNS 伺服器（逗號或空格分隔，選填）',
    'DNS servers (comma or space separated, optional)',
    'DNS サーバー（カンマまたは空白区切り、任意）',
    'Servidores DNS (separados por coma o espacio, opcional)',
  ],
  'DNS 搜索域 dns-search（可选）': <String>[
    'DNS 搜尋域 dns-search（選填）',
    'DNS search domains dns-search (optional)',
    'DNS 検索ドメイン dns-search（任意）',
    'Dominios de búsqueda DNS dns-search (opcional)',
  ],
  '地址池用于自动创建自定义网络（docker network create），可避开公司内网与 K8s Pod/Service 网段；镜像加速地址需包含 http(s)://，优先使用 HTTPS。':
      <String>[
        '位址池用於自動建立自訂網路（docker network create），可避開公司內網與 K8s Pod/Service 網段；映像加速位址需包含 http(s)://，優先使用 HTTPS。',
        'Address pools are used for docker network create and should avoid corporate, K8s Pod/Service and VPC ranges; registry mirrors must include http(s):// and HTTPS is preferred.',
        'アドレスプールはカスタムネットワーク（docker network create）自動作成に使われ、社内ネットワークや K8s Pod/Service の網段を避けてください。レジストリミラーは http(s):// を含め、HTTPS を優先します。',
        'Los pools de direcciones se usan para docker network create y deben evitar rangos corporativos y de Pod/Service de K8s; los mirrors deben incluir http(s):// y se prefiere HTTPS.',
      ],
  '资源限制、安全与监控': <String>[
    '資源限制、安全與監控',
    'Resource limits, security & monitoring',
    'リソース制限、セキュリティ、監視',
    'Límites de recursos, seguridad y monitorización',
  ],
  '最大并发下载（留空默认）': <String>[
    '最大並行下載（留空為預設）',
    'Max concurrent downloads (blank for default)',
    '最大並行ダウンロード（空欄で既定値）',
    'Máximo de descargas concurrentes (vacío para el valor por defecto)',
  ],
  '最大并发上传（留空默认）': <String>[
    '最大並行上傳（留空為預設）',
    'Max concurrent uploads (blank for default)',
    '最大並行アップロード（空欄で既定値）',
    'Máximo de subidas concurrentes (vacío para el valor por defecto)',
  ],
  'metrics-addr（Prometheus 指标地址，可选）': <String>[
    'metrics-addr（Prometheus 指標位址，選填）',
    'metrics-addr (Prometheus metrics address, optional)',
    'metrics-addr（Prometheus メトリクスアドレス、任意）',
    'metrics-addr (dirección de métricas Prometheus, opcional)',
  ],
  '启用 no-new-privileges（禁止容器内 setuid 提权）': <String>[
    '啟用 no-new-privileges（禁止容器內 setuid 提權）',
    'Enable no-new-privileges (block setuid escalation in containers)',
    'no-new-privileges を有効化（コンテナ内の setuid 昇格を禁止）',
    'Activar no-new-privileges (bloquea la escalada setuid en contenedores)',
  ],
  '配置 default-ulimits（nofile）': <String>[
    '設定 default-ulimits（nofile）',
    'Configure default-ulimits (nofile)',
    'default-ulimits を設定（nofile）',
    'Configurar default-ulimits (nofile)',
  ],
  '同时写入 experimental: true（部分 Docker 版本开启 metrics 需要）': <String>[
    '同時寫入 experimental: true（部分 Docker 版本開啟 metrics 需要）',
    'Also write experimental: true (required for metrics on some Docker versions)',
    'experimental: true も書き込む（一部の Docker バージョンで metrics 有効化に必要）',
    'Escribir también experimental: true (necesario para metrics en algunas versiones de Docker)',
  ],
  'no-new-privileges 适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像；default-ulimits 可提高容器内文件描述符上限（默认继承 dockerd 的限制）。':
      <String>[
        'no-new-privileges 適合安全基線，但可能影響依賴 sudo/su 或 setuid 的容器映像；default-ulimits 可提高容器內檔案描述子上限（預設繼承 dockerd 的限制）。',
        'no-new-privileges fits security baselines but may break images relying on sudo/su or setuid; default-ulimits raises the container file descriptor limit (inherits dockerd limits by default).',
        'no-new-privileges はセキュリティ基準に適合しますが、sudo/su や setuid に依存するイメージに影響する場合があります。default-ulimits はコンテナ内のファイル記述子上限を上げます（既定では dockerd の制限を継承）。',
        'no-new-privileges encaja en líneas base de seguridad pero puede afectar a imágenes que dependen de sudo/su o setuid; default-ulimits eleva el límite de descriptores dentro del contenedor (por defecto hereda el límite de dockerd).',
      ],
  '设置 metrics-addr 后，Docker 会在该地址暴露 Prometheus 指标（如 http://127.0.0.1:9323/metrics）；建议绑定 127.0.0.1 并通过防火墙或反向代理限制访问。':
      <String>[
        '設定 metrics-addr 後，Docker 會在該位址暴露 Prometheus 指標（如 http://127.0.0.1:9323/metrics）；建議綁定 127.0.0.1 並透過防火牆或反向代理限制存取。',
        'Once metrics-addr is set, Docker exposes Prometheus metrics there (e.g. http://127.0.0.1:9323/metrics); bind 127.0.0.1 and restrict access via firewall or reverse proxy.',
        'metrics-addr を設定すると、Docker はそのアドレスで Prometheus メトリクスを公開します（例: http://127.0.0.1:9323/metrics）。127.0.0.1 にバインドし、ファイアウォールやリバースプロキシで制限してください。',
        'Al configurar metrics-addr, Docker expone métricas Prometheus en esa dirección (p. ej. http://127.0.0.1:9323/metrics); vincula a 127.0.0.1 y restringe el acceso con firewall o proxy inverso.',
      ],
  '关闭 userland-proxy 可减少 docker-proxy 进程、提升端口转发性能，但要求 iptables 开启；两者同时关闭会导致 -p 端口发布失效。':
      <String>[
        '關閉 userland-proxy 可減少 docker-proxy 行程、提升連接埠轉發效能，但要求 iptables 開啟；兩者同時關閉會導致 -p 連接埠發布失效。',
        'Disabling userland-proxy reduces docker-proxy processes and improves port forwarding, but requires iptables; disabling both breaks -p port publishing.',
        'userland-proxy を無効にすると docker-proxy プロセスが減りポート転送性能が上がりますが、iptables の有効化が必要です。両方を無効にすると -p のポート公開が失效します。',
        'Desactivar userland-proxy reduce procesos docker-proxy y mejora el reenvío de puertos, pero requiere iptables; desactivar ambos rompe la publicación de puertos -p.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータに誤りがあります',
    'Parámetros no válidos',
  ],
  '配置校验通过：数据目录、日志轮转、网络地址池、DNS、资源限制与指标地址等检查均正常。部署前请确认 systemd drop-in 中没有与 daemon.json 冲突的启动参数。':
      <String>[
        '設定校驗通過：資料目錄、日誌輪轉、網路位址池、DNS、資源限制與指標位址等檢查均正常。部署前請確認 systemd drop-in 中沒有與 daemon.json 衝突的啟動參數。',
        'Validation passed: data-root, log rotation, address pools, DNS, resource limits and metrics address all look fine. Before deploying, make sure systemd drop-ins do not pass conflicting flags.',
        '検証に通過しました。データルート、ログローテーション、アドレスプール、DNS、リソース制限、メトリクスアドレスはいずれも問題ありません。デプロイ前に systemd drop-in に daemon.json と競合する起動パラメータがないか確認してください。',
        'Validación superada: data-root, rotación de logs, pools de direcciones, DNS, límites de recursos y dirección de métricas son correctos. Antes de desplegar, comprueba que los systemd drop-in no pasen parámetros en conflicto con daemon.json.',
      ],
  '生成结果': <String>['產生結果', 'Generated result', '生成結果', 'Resultado generado'],
  'daemon.json': <String>[
    'daemon.json',
    'daemon.json',
    'daemon.json',
    'daemon.json',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '保存到': <String>['儲存到', 'Save to', '保存先', 'Guardar en'],
  '请将 JSON 保存到 /etc/docker/daemon.json，确保文件是合法 JSON 且没有 systemd drop-in 冲突参数；重启 Docker 可能影响正在运行的容器，建议在可中断窗口操作并准备回滚备份。':
      <String>[
        '請將 JSON 儲存到 /etc/docker/daemon.json，確保檔案是合法 JSON 且沒有 systemd drop-in 衝突參數；重啟 Docker 可能影響正在運行的容器，建議在可中斷視窗操作並準備回滾備份。',
        'Save the JSON to /etc/docker/daemon.json, ensure it is valid JSON and no systemd drop-in conflicts; restarting Docker may interrupt running containers, so use a maintenance window and keep a rollback backup.',
        'JSON を /etc/docker/daemon.json に保存し、有効な JSON であることと systemd drop-in との競合がないことを確認してください。Docker の再起動は実行中のコンテナに影響するため、中断可能な時間帯に操作しロールバック用のバックアップを用意してください。',
        'Guarda el JSON en /etc/docker/daemon.json, asegúrate de que es JSON válido y de que no hay conflictos con systemd drop-in; reiniciar Docker puede interrumpir contenedores, así que usa una ventana de mantenimiento y conserva una copia de rollback.',
      ],
  '部署步骤': <String>['部署步驟', 'Deploy steps', 'デプロイ手順', 'Pasos de despliegue'],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '校验与排查': <String>[
    '校驗與排查',
    'Validate & troubleshoot',
    '検証とトラブル調査',
    'Validar y diagnosticar',
  ],
  '风险与建议': <String>[
    '風險與建議',
    'Risks & recommendations',
    'リスクと推奨事項',
    'Riesgos y recomendaciones',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '未发现明显风险。仍建议遵循最小权限原则，修改配置前备份并在可中断窗口重启 Docker。': <String>[
    '未發現明顯風險。仍建議遵循最小權限原則，修改設定前備份並在可中斷視窗重啟 Docker。',
    'No obvious risks. Still follow least privilege, back up before changes and restart Docker in a maintenance window.',
    '明確なリスクは見つかりませんでした。最小権限の原則を守り、変更前にバックアップし、中断可能な時間帯に Docker を再起動してください。',
    'No se detectan riesgos evidentes. Aplica el principio de mínimo privilegio, haz copia de seguridad antes de cambiar y reinicia Docker en una ventana de mantenimiento.',
  ],
  '配置说明与安全建议': <String>[
    '設定說明與安全建議',
    'Configuration & security tips',
    '設定の説明とセキュリティ推奨',
    'Explicación de configuración y consejos de seguridad',
  ],
  'daemon.json 位于 /etc/docker/daemon.json；修改后需要重启 docker 服务生效（live-restore 可减少容器中断，但不能替代配置变更后的重启）。':
      <String>[
        'daemon.json 位於 /etc/docker/daemon.json；修改後需要重啟 docker 服務生效（live-restore 可減少容器中斷，但不能取代設定變更後的重啟）。',
        'daemon.json lives at /etc/docker/daemon.json; restart docker to apply changes (live-restore reduces interruptions but does not replace a restart after config changes).',
        'daemon.json は /etc/docker/daemon.json にあります。変更後は docker サービスの再起動が必要です（live-restore は中断を減らしますが、設定変更後の再起動の代替にはなりません）。',
        'daemon.json está en /etc/docker/daemon.json; reinicia el servicio docker para aplicar los cambios (live-restore reduce interrupciones pero no sustituye el reinicio tras cambiar la configuración).',
      ],
  'log-driver 为 json-file 或 local 时支持 max-size 与 max-file，强烈建议配置日志轮转避免磁盘被容器日志写满。':
      <String>[
        'log-driver 為 json-file 或 local 時支援 max-size 與 max-file，強烈建議設定日誌輪轉避免磁碟被容器日誌寫滿。',
        'log-driver json-file and local support max-size and max-file; always configure log rotation so container logs cannot fill the disk.',
        'log-driver が json-file または local の場合は max-size と max-file に対応します。コンテナログでディスクが充盈しないよう、ログローテーションの設定を強く推奨します。',
        'log-driver json-file y local admiten max-size y max-file; configura siempre la rotación de logs para que los logs de contenedor no llenen el disco.',
      ],
  'data-root 修改后 Docker 不会自动迁移旧数据目录，需要停止 Docker 后同步原有镜像与容器数据；storage-driver 切换通常只影响新建的容器与镜像。':
      <String>[
        'data-root 修改後 Docker 不會自動遷移舊資料目錄，需要停止 Docker 後同步原有映像與容器資料；storage-driver 切換通常只影響新建容器與映像。',
        'Changing data-root does not migrate old data: stop Docker and copy existing images and containers; switching storage-driver usually affects only new containers and images.',
        'data-root を変更しても Docker は旧データディレクトリを自動移行しません。Docker を停止して既存のイメージとコンテナデータを同期してください。storage-driver の切り替えは通常、新規のコンテナとイメージにのみ影響します。',
        'Cambiar data-root no migra los datos antiguos: detén Docker y sincroniza las imágenes y contenedores existentes; cambiar storage-driver normalmente solo afecta a contenedores e imágenes nuevos.',
      ],
  'bip / fixed-cidr 控制默认 docker0 网桥与容器地址段，default-address-pools 控制 docker network create 自动分配的子网；请避开内网、K8s Pod/Service 与 VPC 已使用网段。':
      <String>[
        'bip / fixed-cidr 控制預設 docker0 網橋與容器位址段，default-address-pools 控制 docker network create 自動分配的網段；請避開內網、K8s Pod/Service 與 VPC 已使用網段。',
        'bip / fixed-cidr control the default docker0 bridge and container subnet, default-address-pools controls subnets for docker network create; avoid corporate, K8s Pod/Service and VPC ranges.',
        'bip / fixed-cidr は既定の docker0 ブリッジとコンテナのアドレス帯を制御し、default-address-pools は docker network create が自動割り当てするサブネットを制御します。社内ネットワーク、K8s Pod/Service、VPC の使用済み網段を避けてください。',
        'bip / fixed-cidr controlan el bridge docker0 por defecto y el subred de contenedores, default-address-pools controla las subredes de docker network create; evita rangos corporativos, de Pod/Service de K8s y VPC.',
      ],
  'registry-mirrors 仅加速 Docker Hub 拉取，不会代理私有仓库；insecure-registries 会允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网。':
      <String>[
        'registry-mirrors 僅加速 Docker Hub 拉取，不會代理私有倉庫；insecure-registries 會允許 HTTP 或跳過 TLS 校驗，存在中間人風險，僅用於受信任內網。',
        'registry-mirrors only speed up Docker Hub pulls and do not proxy private registries; insecure-registries allows HTTP or skips TLS checks with MITM risk - trusted internal networks only.',
        'registry-mirrors は Docker Hub のプルのみを高速化し、プライベートレジストリはプロキシしません。insecure-registries は HTTP を許可し TLS 検証をスキップするため中間者攻撃のリスクがあり、信頼できる社内ネットワーク専用です。',
        'registry-mirrors solo acelera las descargas de Docker Hub y no actúa como proxy de registros privados; insecure-registries permite HTTP o salta la verificación TLS con riesgo de intermediario, solo para redes internas de confianza.',
      ],
  'systemd drop-in（如 /etc/systemd/system/docker.service.d/*.conf）中的 --data-root、--log-driver、--bip 等参数会覆盖或冲突 daemon.json，修改前请用 grep -R ExecStart 检查。':
      <String>[
        'systemd drop-in（如 /etc/systemd/system/docker.service.d/*.conf）中的 --data-root、--log-driver、--bip 等參數會覆蓋或衝突 daemon.json，修改前請用 grep -R ExecStart 檢查。',
        'Flags like --data-root, --log-driver and --bip in systemd drop-ins (/etc/systemd/system/docker.service.d/*.conf) override or conflict with daemon.json; check with grep -R ExecStart first.',
        'systemd drop-in（/etc/systemd/system/docker.service.d/*.conf など）の --data-root、--log-driver、--bip などのパラメータは daemon.json を上書きまたは競合します。変更前に grep -R ExecStart で確認してください。',
        'Parámetros como --data-root, --log-driver y --bip en systemd drop-in (/etc/systemd/system/docker.service.d/*.conf) sobrescriben o entran en conflicto con daemon.json; compruébalo primero con grep -R ExecStart.',
      ],
  '重启 Docker 前请确认业务可中断，downtime 影响可通过多节点编排、提前迁移或 live-restore 降低；出现异常可用备份恢复 daemon.json 并查看 journalctl -u docker。':
      <String>[
        '重啟 Docker 前請確認業務可中斷，downtime 影響可透過多節點編排、提前遷移或 live-restore 降低；出現異常可用備份還原 daemon.json 並查看 journalctl -u docker。',
        'Confirm workloads can tolerate downtime before restarting Docker; reduce impact with multi-node orchestration, early migration or live-restore; on failure restore the backup and check journalctl -u docker.',
        'Docker 再起動前に業務の中断可否を確認してください。ダウンタイムの影響はマルチノード編成、事前移行、live-restore で軽減できます。異常時はバックアップから daemon.json を復元し journalctl -u docker を確認してください。',
        'Confirma que las cargas de trabajo toleran el tiempo de inactividad antes de reiniciar Docker; reduce el impacto con orquestación multinodo, migración previa o live-restore; ante un fallo restaura la copia y revisa journalctl -u docker.',
      ],
  // 校验错误
  '数据目录（data-root）不能为空': <String>[
    '資料目錄（data-root）不能為空',
    'Data root (data-root) cannot be empty',
    'データルート（data-root）は空にできません',
    'El data root (data-root) no puede estar vacío',
  ],
  '数据目录（data-root）必须是绝对路径（以 / 开头）': <String>[
    '資料目錄（data-root）必須是絕對路徑（以 / 開頭）',
    'Data root (data-root) must be an absolute path (start with /)',
    'データルート（data-root）は絶対パス（/ で始まる）である必要があります',
    'El data root (data-root) debe ser una ruta absoluta (empezar por /)',
  ],
  '数据目录（data-root）不能包含空白字符': <String>[
    '資料目錄（data-root）不能包含空白字元',
    'Data root (data-root) cannot contain whitespace',
    'データルート（data-root）に空白文字は使用できません',
    'El data root (data-root) no puede contener espacios en blanco',
  ],
  '日志单文件上限 max-size 格式无效，示例：100m 或 1g': <String>[
    '日誌單檔上限 max-size 格式無效，範例：100m 或 1g',
    'Invalid max-size format, e.g. 100m or 1g',
    'max-size の形式が無効です。例: 100m または 1g',
    'Formato de max-size no válido, p. ej. 100m o 1g',
  ],
  '日志保留文件数 max-file 必须为正整数': <String>[
    '日誌保留檔案數 max-file 必須為正整數',
    'max-file must be a positive integer',
    'max-file は正の整数である必要があります',
    'max-file debe ser un entero positivo',
  ],
  '已禁用默认网桥（bridge: none），不能再配置 bip 与 fixed-cidr': <String>[
    '已停用預設網橋（bridge: none），不能再設定 bip 與 fixed-cidr',
    'Default bridge is disabled (bridge: none); bip and fixed-cidr cannot be set',
    '既定のブリッジが無効（bridge: none）のため、bip と fixed-cidr は設定できません',
    'El bridge por defecto está desactivado (bridge: none); no se puede configurar bip ni fixed-cidr',
  ],
  '默认网桥网关（bip）格式无效，示例：172.17.0.1/16': <String>[
    '預設網橋閘道（bip）格式無效，範例：172.17.0.1/16',
    'Invalid bip format, e.g. 172.17.0.1/16',
    'bip の形式が無効です。例: 172.17.0.1/16',
    'Formato de bip no válido, p. ej. 172.17.0.1/16',
  ],
  '默认网桥容器网段（fixed-cidr）格式无效，示例：172.17.0.0/16': <String>[
    '預設網橋容器網段（fixed-cidr）格式無效，範例：172.17.0.0/16',
    'Invalid fixed-cidr format, e.g. 172.17.0.0/16',
    'fixed-cidr の形式が無効です。例: 172.17.0.0/16',
    'Formato de fixed-cidr no válido, p. ej. 172.17.0.0/16',
  ],
  'fixed-cidr 必须包含在 bip 指定的网段内': <String>[
    'fixed-cidr 必須包含在 bip 指定的網段內',
    'fixed-cidr must be contained in the bip subnet',
    'fixed-cidr は bip で指定した網段に含まれている必要があります',
    'fixed-cidr debe estar contenido en el subred especificado por bip',
  ],
  '默认地址池 base 格式无效，示例：10.20.0.0/16': <String>[
    '預設位址池 base 格式無效，範例：10.20.0.0/16',
    'Invalid address pool base format, e.g. 10.20.0.0/16',
    'アドレスプール base の形式が無効です。例: 10.20.0.0/16',
    'Formato de base del pool de direcciones no válido, p. ej. 10.20.0.0/16',
  ],
  '填写默认地址池 base 后需同时填写子网大小 size（16~32）': <String>[
    '填寫預設位址池 base 後需同時填寫子網大小 size（16~32）',
    'Address pool base requires a subnet size (16-32)',
    'アドレスプール base を入力した場合はサブネットサイズ size（16〜32）も入力してください',
    'Tras indicar el base del pool de direcciones debe indicarse el tamaño de subred size (16-32)',
  ],
  '默认地址池子网大小 size 必须为 16 到 32 之间的整数': <String>[
    '預設位址池子網大小 size 必須為 16 到 32 之間的整數',
    'Address pool size must be an integer between 16 and 32',
    'アドレスプールのサブネットサイズ size は 16 から 32 の整数である必要があります',
    'El tamaño de subred del pool de direcciones debe ser un entero entre 16 y 32',
  ],
  '默认地址池 size 不能小于 base 的前缀长度': <String>[
    '預設位址池 size 不能小於 base 的前綴長度',
    'Address pool size cannot be smaller than the base prefix length',
    'アドレスプール size は base のプレフィックス長未満にできません',
    'El tamaño del pool de direcciones no puede ser menor que la longitud de prefijo de base',
  ],
  '默认地址池与默认网桥 bip 网段重叠，请更换地址池': <String>[
    '預設位址池與預設網橋 bip 網段重疊，請更換位址池',
    'Address pool overlaps the default bridge bip subnet; choose another pool',
    'アドレスプールが既定ブリッジ bip の網段と重なっています。別のプールを指定してください',
    'El pool de direcciones se solapa con el subred bip del bridge por defecto; elige otro pool',
  ],
  '填写默认地址池 size 前需先填写 base 网段': <String>[
    '填寫預設位址池 size 前需先填寫 base 網段',
    'Fill in the address pool base before setting its size',
    'アドレスプール size を入力する前に base 網段を入力してください',
    'Indica primero el base del pool de direcciones antes de definir su tamaño',
  ],
  '镜像加速地址必须以 http:// 或 https:// 开头': <String>[
    '映像加速位址必須以 http:// 或 https:// 開頭',
    'Registry mirror must start with http:// or https://',
    'レジストリミラーは http:// または https:// で始まる必要があります',
    'El mirror de registro debe empezar por http:// o https://',
  ],
  '不安全仓库格式无效（仅填 host、IP 或 CIDR，不要带 http://）': <String>[
    '不安全倉庫格式無效（僅填 host、IP 或 CIDR，不要帶 http://）',
    'Invalid insecure registry (host, IP or CIDR only, no http://)',
    '不安全なレジストリの形式が無効です（host、IP、CIDR のみで http:// は不要）',
    'Registro inseguro no válido (solo host, IP o CIDR, sin http://)',
  ],
  'DNS 服务器格式无效（逗号或空格分隔的 IPv4 地址）': <String>[
    'DNS 伺服器格式無效（逗號或空格分隔的 IPv4 位址）',
    'Invalid DNS server (comma or space separated IPv4 addresses)',
    'DNS サーバーの形式が無効です（カンマまたは空白区切りの IPv4 アドレス）',
    'Servidor DNS no válido (direcciones IPv4 separadas por coma o espacio)',
  ],
  'DNS 搜索域格式无效（逗号或空格分隔的域名）': <String>[
    'DNS 搜尋域格式無效（逗號或空格分隔的網域名稱）',
    'Invalid DNS search domain (comma or space separated domains)',
    'DNS 検索ドメインの形式が無効です（カンマまたは空白区切りのドメイン名）',
    'Dominio de búsqueda DNS no válido (dominios separados por coma o espacio)',
  ],
  '最大并发下载必须为正整数': <String>[
    '最大並行下載必須為正整數',
    'Max concurrent downloads must be a positive integer',
    '最大並行ダウンロードは正の整数である必要があります',
    'El máximo de descargas concurrentes debe ser un entero positivo',
  ],
  '最大并发上传必须为正整数': <String>[
    '最大並行上傳必須為正整數',
    'Max concurrent uploads must be a positive integer',
    '最大並行アップロードは正の整数である必要があります',
    'El máximo de subidas concurrentes debe ser un entero positivo',
  ],
  'metrics-addr 格式无效，示例：127.0.0.1:9323': <String>[
    'metrics-addr 格式無效，範例：127.0.0.1:9323',
    'Invalid metrics-addr format, e.g. 127.0.0.1:9323',
    'metrics-addr の形式が無効です。例: 127.0.0.1:9323',
    'Formato de metrics-addr no válido, p. ej. 127.0.0.1:9323',
  ],
  'default-ulimits 的值不能为空，格式为 Soft:Hard（如 65535:65535）': <String>[
    'default-ulimits 的值不能為空，格式為 Soft:Hard（如 65535:65535）',
    'default-ulimits value cannot be empty; use Soft:Hard (e.g. 65535:65535)',
    'default-ulimits の値は空にできません。Soft:Hard 形式（例: 65535:65535）で指定してください',
    'El valor de default-ulimits no puede estar vacío; usa Soft:Hard (p. ej. 65535:65535)',
  ],
  'default-ulimits 格式无效，示例：65535:65535': <String>[
    'default-ulimits 格式無效，範例：65535:65535',
    'Invalid default-ulimits format, e.g. 65535:65535',
    'default-ulimits の形式が無効です。例: 65535:65535',
    'Formato de default-ulimits no válido, p. ej. 65535:65535',
  ],
  'default-ulimits 的 Soft 不能大于 Hard': <String>[
    'default-ulimits 的 Soft 不能大於 Hard',
    'default-ulimits Soft cannot exceed Hard',
    'default-ulimits の Soft は Hard を超えられません',
    'El Soft de default-ulimits no puede ser mayor que Hard',
  ],
  // 风险与建议
  '修改了数据目录 data-root（{path}）：Docker 不会自动迁移旧数据目录，需停止服务后同步原有镜像与容器数据，并确认新目录空间充足':
      <String>[
        '修改了資料目錄 data-root（{path}）：Docker 不會自動遷移舊資料目錄，需停止服務後同步原有映像與容器資料，並確認新目錄空間充足',
        'data-root changed ({path}): Docker will not migrate old data; stop the service, sync existing images and containers, and make sure the new directory has enough space',
        'データディレクトリ data-root を変更しました（{path}）：Docker は旧データを自動移行しません。サービスを停止して既存のイメージとコンテナデータを同期し、新しいディレクトリの容量を確認してください',
        'Cambiado data-root ({path}): Docker no migra los datos antiguos; detén el servicio, sincroniza las imágenes y contenedores existentes y confirma que el nuevo directorio tiene espacio suficiente',
      ],
  '使用 vfs 存储驱动：无写时复制（CoW），性能与磁盘占用表现差，仅建议用于测试环境': <String>[
    '使用 vfs 儲存驅動：無寫時複製（CoW），效能與磁碟佔用表現差，僅建議用於測試環境',
    'vfs storage driver: no copy-on-write, poor performance and disk usage - test environments only',
    'vfs ストレージドライバーを使用：CoW（コピーオンライト）なし、性能とディスク使用量が悪化するためテスト環境のみ推奨',
    'Usando el driver vfs: sin copy-on-write, mal rendimiento y uso de disco - solo recomendado para entornos de prueba',
  ],
  '显式指定 cgroupfs：K8s / systemd 主机建议使用 native.cgroupdriver=systemd，与 kubelet 保持一致':
      <String>[
        '明確指定 cgroupfs：K8s / systemd 主機建議使用 native.cgroupdriver=systemd，與 kubelet 保持一致',
        'cgroupfs specified: K8s / systemd hosts should use native.cgroupdriver=systemd to match kubelet',
        'cgroupfs を明示指定：K8s / systemd ホストでは kubelet と合わせて native.cgroupdriver=systemd を推奨',
        'cgroupfs especificado: los hosts K8s / systemd deberían usar native.cgroupdriver=systemd para coincidir con kubelet',
      ],
  '日志驱动 none 会丢弃全部容器日志，不建议用于生产环境': <String>[
    '日誌驅動 none 會捨棄全部容器日誌，不建議用於生產環境',
    'Log driver none discards all container logs; not recommended for production',
    'ログドライバー none はすべてのコンテナログを破棄します。本番環境には推奨しません',
    'El driver de registro none descarta todos los logs de contenedor; no recomendado en producción',
  ],
  '当前日志驱动 {driver} 不写入本地文件，max-size 与 max-file 不会写入配置': <String>[
    '目前日誌驅動 {driver} 不寫入本機檔案，max-size 與 max-file 不會寫入設定',
    'Current log driver {driver} does not write local files, so max-size and max-file are omitted from the config',
    '現在のログドライバー {driver} はローカルファイルに書き込まないため、max-size と max-file は設定に含まれません',
    'El driver de registro actual {driver} no escribe archivos locales, así que max-size y max-file no se incluyen en la configuración',
  ],
  '未完整配置日志轮转（max-size 与 max-file）：容器日志可能写满磁盘，建议两者同时设置': <String>[
    '未完整設定日誌輪轉（max-size 與 max-file）：容器日誌可能寫滿磁碟，建議兩者同時設定',
    'Log rotation is incomplete (max-size and max-file): container logs may fill the disk - set both',
    'ログローテーションが不完全です（max-size と max-file）：コンテナログがディスクを満たす可能性があります。両方を設定してください',
    'Rotación de logs incompleta (max-size y max-file): los logs de contenedor pueden llenar el disco; configura ambos',
  ],
  '已启用 live-restore：重启 dockerd 时可保持容器运行，但与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用':
      <String>[
        '已啟用 live-restore：重啟 dockerd 時可保持容器運行，但與 Docker Swarm 模式不相容，單機 / Compose 情境更適用',
        'live-restore enabled: containers stay running when dockerd restarts, but it is incompatible with Docker Swarm and fits single-node / Compose setups',
        'live-restore を有効化：dockerd 再起動時もコンテナを維持できますが、Docker Swarm モードとは非互換で、シングルホスト / Compose 向けです',
        'live-restore activado: los contenedores siguen ejecutándose al reiniciar dockerd, pero es incompatible con Docker Swarm y encaja en entornos de un solo nodo / Compose',
      ],
  '禁用了默认 docker0 网桥（bridge: none）：未指定自定义网络的容器将无法使用默认网桥': <String>[
    '停用了預設 docker0 網橋（bridge: none）：未指定自訂網路的容器將無法使用預設網橋',
    'Default docker0 bridge disabled (bridge: none): containers without a custom network cannot use the default bridge',
    '既定の docker0 ブリッジを無効化（bridge: none）：カスタムネットワークを指定しないコンテナは既定のブリッジを使用できません',
    'Bridge docker0 por defecto desactivado (bridge: none): los contenedores sin red personalizada no podrán usar el bridge por defecto',
  ],
  '同时关闭 iptables 与 userland-proxy：容器 -p 端口发布将失效，只能依赖 host 网络或外部转发': <String>[
    '同時關閉 iptables 與 userland-proxy：容器 -p 連接埠發布將失效，只能依賴 host 網路或外部轉發',
    'Both iptables and userland-proxy are off: -p port publishing breaks; only host networking or external forwarding works',
    'iptables と userland-proxy を両方無効化：コンテナの -p ポート公開が失效し、host ネットワークまたは外部転送に依存するしかありません',
    'iptables y userland-proxy desactivados a la vez: la publicación de puertos -p deja de funcionar; solo queda la red host o el reenvío externo',
  ],
  '关闭 iptables：Docker 不再管理防火墙规则，端口发布与容器网络隔离需自行维护': <String>[
    '關閉 iptables：Docker 不再管理防火牆規則，連接埠發布與容器網路隔離需自行維護',
    'iptables disabled: Docker no longer manages firewall rules; maintain port publishing and isolation yourself',
    'iptables を無効化：Docker はファイアウォールルールを管理しなくなり、ポート公開とコンテナネットワーク分離を自分で維持する必要があります',
    'iptables desactivado: Docker deja de gestionar las reglas de firewall; mantén tú mismo la publicación de puertos y el aislamiento de red',
  ],
  '关闭 userland-proxy：减少 docker-proxy 进程并提升端口转发性能，依赖 iptables 开启': <String>[
    '關閉 userland-proxy：減少 docker-proxy 行程並提升連接埠轉發效能，依賴 iptables 開啟',
    'userland-proxy disabled: fewer docker-proxy processes and faster forwarding, requires iptables enabled',
    'userland-proxy を無効化：docker-proxy プロセスが減りポート転送性能が向上しますが、iptables の有効化が必要です',
    'userland-proxy desactivado: menos procesos docker-proxy y mejor reenvío, requiere iptables activado',
  ],
  '关闭 ip-forward：容器访问外部网络与端口转发可能失效': <String>[
    '關閉 ip-forward：容器存取外部網路與連接埠轉發可能失效',
    'ip-forward disabled: container external access and port forwarding may fail',
    'ip-forward を無効化：コンテナの外部ネットワークアクセスとポート転送が失效する可能性があります',
    'ip-forward desactivado: el acceso externo de los contenedores y el reenvío de puertos pueden fallar',
  ],
  '关闭 ip-masq：容器访问外部地址时不做源地址转换，需自行配置 SNAT': <String>[
    '關閉 ip-masq：容器存取外部位址時不做來源位址轉換，需自行設定 SNAT',
    'ip-masq disabled: no source NAT for container egress; configure SNAT yourself',
    'ip-masq を無効化：コンテナの外部アクセス時に送信元アドレス変換を行わないため、SNAT を自分で設定する必要があります',
    'ip-masq desactivado: sin NAT de origen en la salida de contenedores; configura SNAT tú mismo',
  ],
  '镜像加速地址使用 http:// 明文：存在被中继篡改的风险，优先使用 HTTPS 地址': <String>[
    '映像加速位址使用 http:// 明文：存在被中繼篡改的風險，優先使用 HTTPS 位址',
    'Registry mirror uses plain http://: risk of tampering; prefer HTTPS',
    'レジストリミラーが http:// の平文：途中で改ざんされるリスクがあります。HTTPS を優先してください',
    'El mirror de registro usa http:// en claro: riesgo de manipulación en tránsito; prefiere HTTPS',
  ],
  '配置了 insecure-registries：允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网': <String>[
    '設定了 insecure-registries：允許 HTTP 或跳過 TLS 校驗，存在中間人風險，僅用於受信任內網',
    'insecure-registries configured: allows HTTP or skips TLS checks with MITM risk - trusted internal networks only',
    'insecure-registries を設定：HTTP を許可するか TLS 検証をスキップするため中間者攻撃のリスクがあり、信頼できる社内ネットワーク専用です',
    'insecure-registries configurado: permite HTTP o salta la verificación TLS con riesgo de intermediario - solo para redes internas de confianza',
  ],
  '已启用 no-new-privileges：适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像': <String>[
    '已啟用 no-new-privileges：適合安全基線，但可能影響依賴 sudo/su 或 setuid 的容器映像',
    'no-new-privileges enabled: good for baselines, but may break images relying on sudo/su or setuid',
    'no-new-privileges を有効化：セキュリティ基準には向いていますが、sudo/su や setuid に依存するコンテナイメージに影響する場合があります',
    'no-new-privileges activado: adecuado para líneas base de seguridad, pero puede afectar a imágenes que dependen de sudo/su o setuid',
  ],
  '已配置 default-ulimits（nofile {value}）：容器内文件描述符上限会继承该值，默认继承 dockerd 的限制':
      <String>[
        '已設定 default-ulimits（nofile {value}）：容器內檔案描述子上限會繼承該值，預設繼承 dockerd 的限制',
        'default-ulimits configured (nofile {value}): container file descriptor limits inherit this value instead of dockerd limits',
        'default-ulimits を設定（nofile {value}）：コンテナ内のファイル記述子上限はこの値を継承します（既定では dockerd の制限を継承）',
        'default-ulimits configurado (nofile {value}): el límite de descriptores en contenedores hereda este valor en lugar del límite de dockerd',
      ],
  '已开启 metrics-addr（{addr}）：指标通过 http://{addr}/metrics 暴露，建议用防火墙或反向代理限制访问':
      <String>[
        '已開啟 metrics-addr（{addr}）：指標透過 http://{addr}/metrics 暴露，建議用防火牆或反向代理限制存取',
        'metrics-addr enabled ({addr}): metrics exposed at http://{addr}/metrics - restrict access with a firewall or reverse proxy',
        'metrics-addr を有効化（{addr}）：メトリクスは http://{addr}/metrics で公開されます。ファイアウォールやリバースプロキシでアクセスを制限してください',
        'metrics-addr activado ({addr}): métricas expuestas en http://{addr}/metrics - restringe el acceso con firewall o proxy inverso',
      ],
  'metrics-addr 监听了非回环地址（{addr}）：Prometheus 指标会暴露到外部网络，建议绑定 127.0.0.1 并限制访问':
      <String>[
        'metrics-addr 監聽了非回環位址（{addr}）：Prometheus 指標會暴露到外部網路，建議綁定 127.0.0.1 並限制存取',
        'metrics-addr listens on a non-loopback address ({addr}): Prometheus metrics are exposed externally - bind 127.0.0.1 and restrict access',
        'metrics-addr が非ループバックアドレス（{addr}）で待ち受けています：Prometheus メトリクスが外部に公開されます。127.0.0.1 にバインドしアクセスを制限してください',
        'metrics-addr escucha en una dirección no loopback ({addr}): las métricas Prometheus quedan expuestas al exterior - vincula a 127.0.0.1 y restringe el acceso',
      ],
  '已写入 experimental: true：部分 Docker 版本开启 metrics-addr 等特性需要 experimental':
      <String>[
        '已寫入 experimental: true：部分 Docker 版本開啟 metrics-addr 等特性需要 experimental',
        'experimental: true written: some Docker versions need experimental for metrics-addr and similar features',
        'experimental: true を書き込み：一部の Docker バージョンでは metrics-addr などの機能に experimental が必要です',
        'experimental: true escrito: algunas versiones de Docker necesitan experimental para metrics-addr y funciones similares',
      ],
});

class DockerDaemonJsonGeneratorPage extends StatefulWidget {
  const DockerDaemonJsonGeneratorPage({super.key});

  @override
  State<DockerDaemonJsonGeneratorPage> createState() =>
      _DockerDaemonJsonGeneratorPageState();
}

class _DockerDaemonJsonGeneratorPageState
    extends State<DockerDaemonJsonGeneratorPage> {
  DockerDaemonInput _inp = kDefaultDockerDaemonInput;

  final TextEditingController _dataRoot = TextEditingController(
    text: kDefaultDockerDaemonInput.dataRoot,
  );
  final TextEditingController _maxSize = TextEditingController(
    text: kDefaultDockerDaemonInput.maxSize,
  );
  final TextEditingController _maxFile = TextEditingController(
    text: kDefaultDockerDaemonInput.maxFile,
  );
  final TextEditingController _bip = TextEditingController();
  final TextEditingController _fixedCidr = TextEditingController();
  final TextEditingController _poolBase = TextEditingController();
  final TextEditingController _poolSize = TextEditingController();
  final TextEditingController _mirrors = TextEditingController();
  final TextEditingController _insecure = TextEditingController();
  final TextEditingController _dns = TextEditingController();
  final TextEditingController _dnsSearch = TextEditingController();
  final TextEditingController _maxDownloads = TextEditingController();
  final TextEditingController _maxUploads = TextEditingController();
  final TextEditingController _metricsAddr = TextEditingController();
  final TextEditingController _ulimits = TextEditingController(
    text: kDefaultDockerDaemonInput.ulimits,
  );

  @override
  void dispose() {
    _dataRoot.dispose();
    _maxSize.dispose();
    _maxFile.dispose();
    _bip.dispose();
    _fixedCidr.dispose();
    _poolBase.dispose();
    _poolSize.dispose();
    _mirrors.dispose();
    _insecure.dispose();
    _dns.dispose();
    _dnsSearch.dispose();
    _maxDownloads.dispose();
    _maxUploads.dispose();
    _metricsAddr.dispose();
    _ulimits.dispose();
    super.dispose();
  }

  void _patch(DockerDaemonInput Function(DockerDaemonInput) fn) {
    setState(() => _inp = fn(_inp));
  }

  void _applyPreset(DockerPreset preset) {
    setState(() {
      _inp = preset.patch;
      _dataRoot.text = _inp.dataRoot;
      _maxSize.text = _inp.maxSize;
      _maxFile.text = _inp.maxFile;
      _bip.text = _inp.bip;
      _fixedCidr.text = _inp.fixedCidr;
      _poolBase.text = _inp.addressPoolBase;
      _poolSize.text = _inp.addressPoolSize;
      _mirrors.text = _inp.registryMirrors;
      _insecure.text = _inp.insecureRegistries;
      _dns.text = _inp.dns;
      _dnsSearch.text = _inp.dnsSearch;
      _maxDownloads.text = _inp.maxConcurrentDownloads;
      _maxUploads.text = _inp.maxConcurrentUploads;
      _metricsAddr.text = _inp.metricsAddr;
      _ulimits.text = _inp.ulimits;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kDockerDaemonJsonGeneratorLang);
    final errors = validateDockerDaemon(_inp);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令',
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
                    for (final p in kDockerDaemonPresets)
                      Tooltip(
                        message: l.t(p.desc),
                        child: OpsSmallButton(
                          key: Key('docker-preset-${p.key}'),
                          label: l.t(p.label),
                          onTap: () => _applyPreset(p),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(child: _sectionDataLog(l)),
          const SizedBox(height: 12),
          ToolCard(child: _sectionNetwork(l)),
          const SizedBox(height: 12),
          ToolCard(child: _sectionResource(l)),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
            OpsNotice(
              message: '${l.t('参数有误')}\n${errors.map(l.t).join('\n')}',
              isError: true,
              lineKey: const Key('docker-errors'),
            )
          else ...<Widget>[
            OpsNotice(
              message: l.t(
                '配置校验通过：数据目录、日志轮转、网络地址池、DNS、资源限制与指标地址等检查均正常。部署前请确认 systemd drop-in 中没有与 daemon.json 冲突的启动参数。',
              ),
              lineKey: const Key('docker-ok'),
            ),
            const SizedBox(height: 12),
            ToolCard(child: _sectionResult(l)),
            const SizedBox(height: 12),
            ToolCard(child: _sectionRisks(l)),
          ],
          const SizedBox(height: 12),
          ToolCard(child: _sectionTips(l)),
        ],
      ),
    );
  }

  Widget _textField({
    required Key key,
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    String? hint,
    double width = 220,
  }) {
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolField(
          fieldKey: key,
          controller: controller,
          hint: hint,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required Key key,
    required String label,
    required T value,
    required List<(String, T)> options,
    required ValueChanged<T> onChanged,
    double width = 220,
  }) {
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolDropdown<T>(
          key: key,
          value: value,
          width: width,
          options: options,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _note(String text) => Text(
    text,
    style: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 11.5,
      height: 1.45,
    ),
  );

  Widget _check({
    required Key key,
    required String label,
    required bool checked,
    required ValueChanged<bool> onChanged,
  }) =>
      _CheckRow(key: key, label: label, checked: checked, onChanged: onChanged);

  Widget _sectionDataLog(OpsL10n l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('数据目录、存储与日志')),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _textField(
              key: const Key('docker-dataroot'),
              label: l.t('数据目录（data-root）'),
              controller: _dataRoot,
              hint: '/var/lib/docker',
              width: 230,
              onChanged: (v) => _patch((c) => c.copyWith(dataRoot: v)),
            ),
            _dropdown<StorageDriver>(
              key: const Key('docker-storagedriver'),
              label: l.t('存储驱动（storage-driver）'),
              value: _inp.storageDriver,
              width: 200,
              options: <(String, StorageDriver)>[
                for (final (value, label) in kStorageDriverOptions)
                  (l.t(label), value),
              ],
              onChanged: (v) => _patch((c) => c.copyWith(storageDriver: v)),
            ),
            _dropdown<CgroupDriver>(
              key: const Key('docker-cgroupdriver'),
              label: l.t('cgroup 驱动（exec-opts）'),
              value: _inp.cgroupDriver,
              width: 240,
              options: <(String, CgroupDriver)>[
                for (final (value, label) in kCgroupDriverOptions)
                  (l.t(label), value),
              ],
              onChanged: (v) => _patch((c) => c.copyWith(cgroupDriver: v)),
            ),
            _dropdown<LogDriver>(
              key: const Key('docker-logdriver'),
              label: l.t('日志驱动（log-driver）'),
              value: _inp.logDriver,
              width: 240,
              options: <(String, LogDriver)>[
                for (final (value, label) in kLogDriverOptions)
                  (l.t(label), value),
              ],
              onChanged: (v) => _patch((c) => c.copyWith(logDriver: v)),
            ),
            _textField(
              key: const Key('docker-maxsize'),
              label: l.t('日志单文件上限（max-size）'),
              controller: _maxSize,
              hint: '100m',
              width: 150,
              onChanged: (v) => _patch((c) => c.copyWith(maxSize: v)),
            ),
            _textField(
              key: const Key('docker-maxfile'),
              label: l.t('日志保留文件数（max-file）'),
              controller: _maxFile,
              hint: '3',
              width: 140,
              onChanged: (v) => _patch((c) => c.copyWith(maxFile: v)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            _check(
              key: const Key('docker-liverestore'),
              label: l.t('live-restore（重启 dockerd 时保持容器运行）'),
              checked: _inp.liveRestore,
              onChanged: (v) => _patch((c) => c.copyWith(liveRestore: v)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _note(
          l.t(
            'json-file 与 local 支持 max-size / max-file，可防止容器日志写满磁盘；live-restore 与 Docker Swarm 模式不兼容，单机 / Compose 场景更适用。修改 data-root 不会自动迁移已有数据。',
          ),
        ),
      ],
    );
  }

  Widget _sectionNetwork(OpsL10n l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('网络、地址池与镜像仓库')),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _textField(
              key: const Key('docker-bip'),
              label: l.t('默认网桥网关（bip）'),
              controller: _bip,
              hint: '172.17.0.1/16',
              width: 200,
              onChanged: (v) => _patch((c) => c.copyWith(bip: v)),
            ),
            _textField(
              key: const Key('docker-fixedcidr'),
              label: l.t('默认网桥容器网段（fixed-cidr）'),
              controller: _fixedCidr,
              hint: '172.17.0.0/16',
              width: 220,
              onChanged: (v) => _patch((c) => c.copyWith(fixedCidr: v)),
            ),
            _textField(
              key: const Key('docker-poolbase'),
              label: l.t('默认地址池 base'),
              controller: _poolBase,
              hint: '10.20.0.0/16',
              width: 200,
              onChanged: (v) => _patch((c) => c.copyWith(addressPoolBase: v)),
            ),
            _textField(
              key: const Key('docker-poolsize'),
              label: l.t('默认地址池子网大小 size'),
              controller: _poolSize,
              hint: '24',
              width: 140,
              onChanged: (v) => _patch((c) => c.copyWith(addressPoolSize: v)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            _check(
              key: const Key('docker-disablebridge'),
              label: l.t('禁用默认 docker0 网桥（bridge: none）'),
              checked: _inp.disableBridge,
              onChanged: (v) => _patch((c) => c.copyWith(disableBridge: v)),
            ),
            _check(
              key: const Key('docker-iptables'),
              label: l.t('iptables（默认启用，关闭会写入 false）'),
              checked: _inp.iptables,
              onChanged: (v) => _patch((c) => c.copyWith(iptables: v)),
            ),
            OpsCheckTile(
              key: const Key('docker-ipforward'),
              label: l.t('ip-forward'),
              checked: _inp.ipForward,
              onChanged: (v) => _patch((c) => c.copyWith(ipForward: v)),
            ),
            OpsCheckTile(
              key: const Key('docker-ipmasq'),
              label: l.t('ip-masq'),
              checked: _inp.ipMasq,
              onChanged: (v) => _patch((c) => c.copyWith(ipMasq: v)),
            ),
            _check(
              key: const Key('docker-userlandproxy'),
              label: l.t('userland-proxy（关闭后写入 false）'),
              checked: _inp.userlandProxy,
              onChanged: (v) => _patch((c) => c.copyWith(userlandProxy: v)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LabeledField(
          label: l.t('镜像加速地址 registry-mirrors（每行一个 URL）'),
          child: OpsTextArea(
            fieldKey: const Key('docker-mirrors'),
            controller: _mirrors,
            hint: 'https://docker.m.daocloud.io',
            maxLines: 3,
            onChanged: (v) => _patch((c) => c.copyWith(registryMirrors: v)),
          ),
        ),
        const SizedBox(height: 12),
        LabeledField(
          label: l.t('不安全仓库 insecure-registries（每行一个 host/IP/CIDR，不含 http://）'),
          child: OpsTextArea(
            fieldKey: const Key('docker-insecure'),
            controller: _insecure,
            hint: 'registry.internal:5000\n10.0.0.10:5000',
            maxLines: 3,
            onChanged: (v) => _patch((c) => c.copyWith(insecureRegistries: v)),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _textField(
              key: const Key('docker-dns'),
              label: l.t('DNS 服务器（逗号或空格分隔，可选）'),
              controller: _dns,
              hint: '223.5.5.5, 119.29.29.29',
              width: 260,
              onChanged: (v) => _patch((c) => c.copyWith(dns: v)),
            ),
            _textField(
              key: const Key('docker-dnssearch'),
              label: l.t('DNS 搜索域 dns-search（可选）'),
              controller: _dnsSearch,
              hint: 'example.internal',
              width: 230,
              onChanged: (v) => _patch((c) => c.copyWith(dnsSearch: v)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _note(
          l.t(
            '地址池用于自动创建自定义网络（docker network create），可避开公司内网与 K8s Pod/Service 网段；镜像加速地址需包含 http(s)://，优先使用 HTTPS。',
          ),
        ),
      ],
    );
  }

  Widget _sectionResource(OpsL10n l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('资源限制、安全与监控')),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _textField(
              key: const Key('docker-maxdownloads'),
              label: l.t('最大并发下载（留空默认）'),
              controller: _maxDownloads,
              hint: '3',
              width: 190,
              onChanged: (v) =>
                  _patch((c) => c.copyWith(maxConcurrentDownloads: v)),
            ),
            _textField(
              key: const Key('docker-maxuploads'),
              label: l.t('最大并发上传（留空默认）'),
              controller: _maxUploads,
              hint: '5',
              width: 190,
              onChanged: (v) =>
                  _patch((c) => c.copyWith(maxConcurrentUploads: v)),
            ),
            _textField(
              key: const Key('docker-metricsaddr'),
              label: l.t('metrics-addr（Prometheus 指标地址，可选）'),
              controller: _metricsAddr,
              hint: '127.0.0.1:9323',
              width: 240,
              onChanged: (v) => _patch((c) => c.copyWith(metricsAddr: v)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            _check(
              key: const Key('docker-nonewpriv'),
              label: l.t('启用 no-new-privileges（禁止容器内 setuid 提权）'),
              checked: _inp.noNewPrivileges,
              onChanged: (v) => _patch((c) => c.copyWith(noNewPrivileges: v)),
            ),
            _check(
              key: const Key('docker-ulimits-enable'),
              label: l.t('配置 default-ulimits（nofile）'),
              checked: _inp.enableUlimits,
              onChanged: (v) => _patch((c) => c.copyWith(enableUlimits: v)),
            ),
            _check(
              key: const Key('docker-experimental'),
              label: l.t('同时写入 experimental: true（部分 Docker 版本开启 metrics 需要）'),
              checked: _inp.experimental,
              onChanged: (v) => _patch((c) => c.copyWith(experimental: v)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _textField(
              key: const Key('docker-ulimits'),
              label: 'nofile（Soft:Hard）',
              controller: _ulimits,
              hint: '65535:65535',
              width: 190,
              onChanged: (v) => _patch((c) => c.copyWith(ulimits: v)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _note(
          l.t(
            'no-new-privileges 适合安全基线，但可能影响依赖 sudo/su 或 setuid 的容器镜像；default-ulimits 可提高容器内文件描述符上限（默认继承 dockerd 的限制）。',
          ),
        ),
        const SizedBox(height: 6),
        _note(
          l.t(
            '设置 metrics-addr 后，Docker 会在该地址暴露 Prometheus 指标（如 http://127.0.0.1:9323/metrics）；建议绑定 127.0.0.1 并通过防火墙或反向代理限制访问。',
          ),
        ),
      ],
    );
  }

  Widget _resultBlock(
    OpsL10n l, {
    required String title,
    required String copyLabel,
    required String text,
    required Key textKey,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        OpsCodeBlock(
          text: text,
          copyLabel: copyLabel,
          copiedLabel: l.t('已复制'),
          textKey: textKey,
        ),
      ],
    );
  }

  Widget _sectionResult(OpsL10n l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('生成结果')),
        OpsValueRow(
          label: l.t('保存到'),
          value: kDaemonJsonPath,
          valueKey: const Key('docker-savepath'),
        ),
        const SizedBox(height: 8),
        _resultBlock(
          l,
          title: 'daemon.json',
          copyLabel: l.t('复制配置'),
          text: buildDaemonJson(_inp),
          textKey: const Key('docker-json'),
        ),
        const SizedBox(height: 8),
        _note(
          l.t(
            '请将 JSON 保存到 /etc/docker/daemon.json，确保文件是合法 JSON 且没有 systemd drop-in 冲突参数；重启 Docker 可能影响正在运行的容器，建议在可中断窗口操作并准备回滚备份。',
          ),
        ),
        const SizedBox(height: 16),
        _resultBlock(
          l,
          title: l.t('部署步骤'),
          copyLabel: l.t('复制命令'),
          text: buildDaemonDeployCommands(_inp),
          textKey: const Key('docker-deploy'),
        ),
        const SizedBox(height: 16),
        _resultBlock(
          l,
          title: l.t('校验与排查'),
          copyLabel: l.t('复制命令'),
          text: buildDaemonCheckCommands(_inp),
          textKey: const Key('docker-check'),
        ),
      ],
    );
  }

  Widget _riskTag(OpsL10n l, RiskLevel level, {Key? key}) {
    return _RiskTag(
      key: key,
      level: level,
      text: l.t(kDockerRiskLabel[level] ?? ''),
    );
  }

  Widget _sectionRisks(OpsL10n l) {
    final risks = checkDockerRisks(_inp);
    final level = overallDockerRisk(risks);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('风险与建议')),
        Row(
          children: <Widget>[
            Text(
              l.t('风险等级'),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(width: 8),
            _riskTag(l, level, key: const Key('docker-risk-level')),
          ],
        ),
        const SizedBox(height: 10),
        if (risks.isEmpty)
          _note(l.t('未发现明显风险。仍建议遵循最小权限原则，修改配置前备份并在可中断窗口重启 Docker。'))
        else
          for (var i = 0; i < risks.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            Row(
              key: Key('docker-risk-$i'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _riskTag(l, risks[i].level),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.tt(
                      risks[i].text,
                      risks[i].vars ?? const <String, String>{},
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
          ],
      ],
    );
  }

  Widget _sectionTips(OpsL10n l) {
    final tips = <String>[
      'daemon.json 位于 /etc/docker/daemon.json；修改后需要重启 docker 服务生效（live-restore 可减少容器中断，但不能替代配置变更后的重启）。',
      'log-driver 为 json-file 或 local 时支持 max-size 与 max-file，强烈建议配置日志轮转避免磁盘被容器日志写满。',
      'data-root 修改后 Docker 不会自动迁移旧数据目录，需要停止 Docker 后同步原有镜像与容器数据；storage-driver 切换通常只影响新建的容器与镜像。',
      'bip / fixed-cidr 控制默认 docker0 网桥与容器地址段，default-address-pools 控制 docker network create 自动分配的子网；请避开内网、K8s Pod/Service 与 VPC 已使用网段。',
      'registry-mirrors 仅加速 Docker Hub 拉取，不会代理私有仓库；insecure-registries 会允许 HTTP 或跳过 TLS 校验，存在中间人风险，仅用于受信内网。',
      '关闭 userland-proxy 可减少 docker-proxy 进程、提升端口转发性能，但要求 iptables 开启；两者同时关闭会导致 -p 端口发布失效。',
      'systemd drop-in（如 /etc/systemd/system/docker.service.d/*.conf）中的 --data-root、--log-driver、--bip 等参数会覆盖或冲突 daemon.json，修改前请用 grep -R ExecStart 检查。',
      '重启 Docker 前请确认业务可中断，downtime 影响可通过多节点编排、提前迁移或 live-restore 降低；出现异常可用备份恢复 daemon.json 并查看 journalctl -u docker。',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OtherSectionTitle(l.t('配置说明与安全建议')),
        for (var i = 0; i < tips.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 6),
          _Tip(l.t(tips[i])),
        ],
      ],
    );
  }
}

class _RiskTag extends StatelessWidget {
  const _RiskTag({super.key, required this.level, required this.text});

  final RiskLevel level;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = switch (level) {
      RiskLevel.high => AppColors.error,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.low => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: checked ? AppColors.primaryContainer : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: checked ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 16,
              color: checked ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
