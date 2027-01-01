import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'prometheus_storage_calc_core.dart';
import 'prometheus_storage_calc_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '按活跃序列数、采集间隔与保留天数估算 TSDB 磁盘需求、写入速率，生成启动参数、告警规则与分析命令': <String>[
    '按活躍序列數、採集間隔與保留天數估算 TSDB 磁碟需求、寫入速率，產生啟動參數、告警規則與分析命令',
    'Estimate TSDB disk needs and write rate from active series, scrape interval and retention days, and generate startup flags, alert rules and analysis commands',
    'アクティブ系列数・収集間隔・保持日数から TSDB のディスク要件と書き込みレートを見積もり、起動引数・アラートルール・分析コマンドを生成',
    'Estima los requisitos de disco TSDB y la tasa de escritura a partir de series activas, intervalo de recolección y días de retención, y genera flags de inicio, reglas de alerta y comandos de análisis',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Ajustes predefinidos'],
  '中小规模监控': <String>[
    '中小規模監控',
    'Small / medium monitoring',
    '中小規模モニタリング',
    'Monitoreo pequeño / mediano',
  ],
  '100,000 序列 · 15 s · 15 天 · 200 GB × 1 实例': <String>[
    '100,000 序列 · 15 s · 15 天 · 200 GB × 1 實例',
    '100,000 series · 15 s · 15 days · 200 GB × 1 instance',
    '100,000 系列 · 15 s · 15 日 · 200 GB × 1 インスタンス',
    '100,000 series · 15 s · 15 días · 200 GB × 1 instancia',
  ],
  '生产标准（HA 双实例）': <String>[
    '生產標準（HA 雙實例）',
    'Production standard (HA dual instance)',
    '本番標準（HA デュアルインスタンス）',
    'Estándar de producción (HA doble instancia)',
  ],
  '500,000 序列 · 15 s · 30 天 · 500 GB × 2 实例': <String>[
    '500,000 序列 · 15 s · 30 天 · 500 GB × 2 實例',
    '500,000 series · 15 s · 30 days · 500 GB × 2 instances',
    '500,000 系列 · 15 s · 30 日 · 500 GB × 2 インスタンス',
    '500,000 series · 15 s · 30 días · 500 GB × 2 instancias',
  ],
  '大规模监控集群': <String>[
    '大規模監控叢集',
    'Large-scale monitoring cluster',
    '大規模モニタリングクラスタ',
    'Clúster de monitoreo a gran escala',
  ],
  '2,000,000 序列 · 15 s · 30 天 · 2000 GB × 2 实例': <String>[
    '2,000,000 序列 · 15 s · 30 天 · 2000 GB × 2 實例',
    '2,000,000 series · 15 s · 30 days · 2000 GB × 2 instances',
    '2,000,000 系列 · 15 s · 30 日 · 2000 GB × 2 インスタンス',
    '2,000,000 series · 15 s · 30 días · 2000 GB × 2 instancias',
  ],
  '高频采集（5s）': <String>[
    '高頻採集（5s）',
    'High-frequency scraping (5s)',
    '高頻度収集（5s）',
    'Recolección de alta frecuencia (5s)',
  ],
  '500,000 序列 · 5 s · 15 天 · 1000 GB × 1 实例': <String>[
    '500,000 序列 · 5 s · 15 天 · 1000 GB × 1 實例',
    '500,000 series · 5 s · 15 days · 1000 GB × 1 instance',
    '500,000 系列 · 5 s · 15 日 · 1000 GB × 1 インスタンス',
    '500,000 series · 5 s · 15 días · 1000 GB × 1 instancia',
  ],
  '长期保留（90 天）': <String>[
    '長期保留（90 天）',
    'Long retention (90 days)',
    '長期保持（90 日）',
    'Retención prolongada (90 días)',
  ],
  '200,000 序列 · 30 s · 90 天 · 1000 GB × 1 实例': <String>[
    '200,000 序列 · 30 s · 90 天 · 1000 GB × 1 實例',
    '200,000 series · 30 s · 90 days · 1000 GB × 1 instance',
    '200,000 系列 · 30 s · 90 日 · 1000 GB × 1 インスタンス',
    '200,000 series · 30 s · 90 días · 1000 GB × 1 instancia',
  ],
  '采集规模与保留策略': <String>[
    '採集規模與保留策略',
    'Scrape scale & retention policy',
    '収集規模と保持ポリシー',
    'Escala de recolección y política de retención',
  ],
  '活跃时间序列数（active series）': <String>[
    '活躍時間序列數（active series）',
    'Active time series',
    'アクティブ時系列数（active series）',
    'Series temporales activas (active series)',
  ],
  '采集间隔（秒）': <String>[
    '採集間隔（秒）',
    'Scrape interval (seconds)',
    '収集間隔（秒）',
    'Intervalo de recolección (segundos)',
  ],
  '每样本占用字节（压缩后，常见 1–2）': <String>[
    '每樣本佔用位元組（壓縮後，常見 1–2）',
    'Bytes per sample (compressed, typically 1–2)',
    '1 サンプルあたりのバイト数（圧縮後、通常 1–2）',
    'Bytes por muestra (comprimido, habitualmente 1–2)',
  ],
  '保留天数（天）': <String>[
    '保留天數（天）',
    'Retention (days)',
    '保持日数（日）',
    'Retención (días)',
  ],
  '磁盘安全余量（%）': <String>[
    '磁碟安全餘量（%）',
    'Disk safety margin (%)',
    'ディスク安全余裕（%）',
    'Margen de seguridad del disco (%)',
  ],
  'TSDB 数据目录（--storage.tsdb.path）': <String>[
    'TSDB 資料目錄（--storage.tsdb.path）',
    'TSDB data directory (--storage.tsdb.path)',
    'TSDB データディレクトリ（--storage.tsdb.path）',
    'Directorio de datos TSDB (--storage.tsdb.path)',
  ],
  '活跃时间序列数可在 Prometheus 中查询': <String>[
    '活躍時間序列數可在 Prometheus 中查詢',
    'Active series can be checked in Prometheus via',
    'アクティブ時系列数は Prometheus で次のクエリで確認できます:',
    'Las series activas se pueden consultar en Prometheus con',
  ],
  '；每秒样本数 = 活跃序列数 ÷ 采集间隔，磁盘需求 = 日增数据量 × 保留天数 × (1 + 磁盘余量)。': <String>[
    '；每秒樣本數 = 活躍序列數 ÷ 採集間隔，磁碟需求 = 日增資料量 × 保留天數 × (1 + 磁碟餘量)。',
    '; samples/s = active series ÷ scrape interval, disk need = daily data × retention days × (1 + disk margin).',
    '。毎秒サンプル数 = アクティブ系列数 ÷ 収集間隔、ディスク要件 = 日次データ量 × 保持日数 × (1 + ディスク余裕)。',
    '; muestras/s = series activas ÷ intervalo de recolección, disco necesario = datos diarios × días de retención × (1 + margen de disco).',
  ],
  '磁盘与部署规模': <String>[
    '磁碟與部署規模',
    'Disk & deployment scale',
    'ディスクとデプロイ規模',
    'Disco y escala de despliegue',
  ],
  '单节点可用磁盘容量（GB）': <String>[
    '單節點可用磁碟容量（GB）',
    'Single-node disk capacity (GB)',
    '単一ノードの利用可能ディスク容量（GB）',
    'Capacidad de disco disponible por nodo (GB)',
  ],
  'Prometheus 实例数（HA 双副本填 2）': <String>[
    'Prometheus 實例數（HA 雙副本填 2）',
    'Prometheus instances (2 for HA dual replica)',
    'Prometheus インスタンス数（HA デュアルレプリカなら 2）',
    'Instancias de Prometheus (2 para réplica doble HA)',
  ],
  '容量按': <String>['容量按', 'Capacity assumes', '容量は', 'La capacidad asume'],
  '估算；磁盘余量用于覆盖 WAL、Head block、2h block 压缩合并与快照等临时空间峰值。': <String>[
    '估算；磁碟餘量用於涵蓋 WAL、Head block、2h block 壓縮合併與快照等暫存空間峰值。',
    '; the disk margin covers temporary peaks from WAL, head block, 2h block compaction and snapshots.',
    'で推定します。ディスク余裕は WAL、Head block、2h block の圧縮統合、スナップショットなどの一時的なピークを吸収するためのものです。',
    '; el margen de disco cubre los picos temporales de WAL, head block, compactación de bloques de 2h y snapshots.',
  ],
  'Prometheus HA 是双实例各自采集与存储完整数据（不是分片），总存储约为单实例的实例数倍。': <String>[
    'Prometheus HA 是雙實例各自採集與儲存完整資料（不是分片），總儲存約為單實例的實例數倍。',
    'Prometheus HA runs two instances that each scrape and store the full dataset (not sharded); total storage is roughly the instance count times a single instance.',
    'Prometheus の HA は 2 インスタンスがそれぞれ完全なデータを収集・保存する方式（シャーディングではない）で、合計ストレージは単一インスタンスのインスタンス数倍になります。',
    'La HA de Prometheus ejecuta dos instancias que recolectan y almacenan el conjunto completo (sin fragmentar); el almacenamiento total es aproximadamente el número de instancias por una instancia.',
  ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '估算结果': <String>[
    '估算結果',
    'Estimate result',
    '推定結果',
    'Resultado de la estimación',
  ],
  '复制估算结果': <String>[
    '複製估算結果',
    'Copy estimate result',
    '推定結果をコピー',
    'Copiar resultado',
  ],
  '每秒样本数': <String>[
    '每秒樣本數',
    'Samples per second',
    '1 秒あたりのサンプル数',
    'Muestras por segundo',
  ],
  '{size} / 天': <String>[
    '{size} / 天',
    '{size} / day',
    '{size} / 日',
    '{size} / día',
  ],
  '日增数据量': <String>[
    '日增資料量',
    'Daily data growth',
    '1 日あたりの増加データ量',
    'Crecimiento diario de datos',
  ],
  '保留期单实例数据': <String>[
    '保留期單實例資料',
    'Retention data (single instance)',
    '保持期間の単一インスタンスデータ',
    'Datos de retención (instancia única)',
  ],
  '单实例建议磁盘': <String>[
    '單實例建議磁碟',
    'Recommended disk (single instance)',
    '単一インスタンスの推奨ディスク',
    'Disco recomendado (instancia única)',
  ],
  '单节点磁盘占用': <String>[
    '單節點磁碟佔用',
    'Single-node disk usage',
    '単一ノードのディスク使用量',
    'Uso de disco por nodo',
  ],
  '按当前磁盘容量约可支撑 {days} 天（目标保留 {retention} 天，含 {margin}% 余量）；推荐 --storage.tsdb.retention.size={size}GB。':
      <String>[
        '按目前磁碟容量約可支撐 {days} 天（目標保留 {retention} 天，含 {margin}% 餘量）；建議 --storage.tsdb.retention.size={size}GB。',
        'Current disk capacity supports about {days} days (target retention {retention} days with {margin}% margin); recommended --storage.tsdb.retention.size={size}GB.',
        '現在のディスク容量で約 {days} 日を支えられます（目標保持 {retention} 日、{margin}% の余裕を含む）。推奨 --storage.tsdb.retention.size={size}GB。',
        'La capacidad de disco actual soporta unos {days} días (retención objetivo {retention} días con {margin}% de margen); se recomienda --storage.tsdb.retention.size={size}GB.',
      ],
  '其他指标': <String>['其他指標', 'Other metrics', 'その他の指標', 'Otras métricas'],
  '每日样本数': <String>[
    '每日樣本數',
    'Daily samples',
    '1 日あたりのサンプル数',
    'Muestras diarias',
  ],
  '写入速率（压缩后）': <String>[
    '寫入速率（壓縮後）',
    'Write rate (compressed)',
    '書き込みレート（圧縮後）',
    'Tasa de escritura (comprimida)',
  ],
  '月增 / 年增数据量': <String>[
    '月增 / 年增資料量',
    'Monthly / yearly data growth',
    '月次 / 年次増加データ量',
    'Crecimiento mensual / anual',
  ],
  '全部 {n} 个实例总磁盘需求': <String>[
    '全部 {n} 個實例總磁碟需求',
    'Total disk need for {n} instance(s)',
    '全 {n} インスタンスの合計ディスク要件',
    'Necesidad total de disco para {n} instancia(s)',
  ],
  'Head 内存粗估（3 KB/序列）': <String>[
    'Head 記憶體粗估（3 KB/序列）',
    'Head memory estimate (3 KB/series)',
    'Head メモリ概算（3 KB/系列）',
    'Estimación de memoria Head (3 KB/serie)',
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
  '当前按 {n} 个 Prometheus 实例估算；Prometheus 本身无高可用能力，生产环境建议部署双实例采集相同目标（存储按 2 份计算）或使用支持多副本的远程存储。':
      <String>[
        '目前按 {n} 個 Prometheus 實例估算；Prometheus 本身無高可用能力，生產環境建議部署雙實例採集相同目標（儲存按 2 份計算）或使用支援多副本的遠端儲存。',
        'Estimated with {n} Prometheus instance(s); Prometheus alone has no HA, so production should run dual instances scraping the same targets (storage ×2) or use a replicated remote store.',
        '現在 {n} 個の Prometheus インスタンスで推定しています。Prometheus 自体には高可用性がないため、本番では同じターゲットを収集する 2 インスタンスをデプロイする（ストレージは 2 倍）か、複数レプリカ対応のリモートストレージを使用してください。',
        'Estimado con {n} instancia(s) de Prometheus; Prometheus por sí solo no tiene HA, así que en producción se recomienda desplegar dos instancias que recolecten los mismos objetivos (almacenamiento ×2) o usar un almacén remoto replicado.',
      ],
  '活跃时间序列数达到 {series}，属于高基数场景：TSDB 内存与磁盘开销会快速上升，建议控制标签基数或拆分采集。': <String>[
    '活躍時間序列數達到 {series}，屬於高基數情境：TSDB 記憶體與磁碟開銷會快速上升，建議控制標籤基數或拆分採集。',
    'Active series reaches {series} (high cardinality): TSDB memory and disk costs grow fast; control label cardinality or split scraping.',
    'アクティブ時系列数が {series} に達しており、高カーディナリティ環境です。TSDB のメモリとディスクのコストが急増するため、ラベルのカーディナリティを抑えるか収集を分割してください。',
    'Las series activas alcanzan {series} (alta cardinalidad): el costo de memoria y disco del TSDB crece rápido; controla la cardinalidad de etiquetas o divide la recolección.',
  ],
  '采集间隔仅 {interval} 秒，过短的采集间隔会显著放大样本量、磁盘与内存占用，建议不低于 15 秒。': <String>[
    '採集間隔僅 {interval} 秒，過短的採集間隔會顯著放大樣本量、磁碟與記憶體佔用，建議不低於 15 秒。',
    'Scrape interval is only {interval}s; short intervals greatly amplify samples, disk and memory use — 15s or more is recommended.',
    '収集間隔がわずか {interval} 秒です。短すぎる間隔はサンプル数、ディスク、メモリ使用量を大幅に増やすため、15 秒以上を推奨します。',
    'El intervalo de recolección es de solo {interval} s; un intervalo tan corto multiplica muestras, disco y memoria — se recomienda 15 s o más.',
  ],
  '每样本占用字节数 {bytes} 偏离常见经验范围（1–2 字节/样本），估算结果可能偏差较大，建议用 promtool tsdb analyze 校准。':
      <String>[
        '每樣本佔用位元組數 {bytes} 偏離常見經驗範圍（1–2 位元組/樣本），估算結果可能偏差較大，建議用 promtool tsdb analyze 校準。',
        'Bytes per sample {bytes} is outside the usual 1–2 bytes/sample range; results may be off — calibrate with promtool tsdb analyze.',
        '1 サンプルあたりのバイト数 {bytes} は一般的な目安（1–2 バイト/サンプル）を外れており、推定結果が大きくずれる可能性があります。promtool tsdb analyze で較正してください。',
        'Los bytes por muestra {bytes} están fuera del rango habitual (1–2 bytes/muestra); el resultado puede desviarse bastante — calíbralo con promtool tsdb analyze.',
      ],
  '磁盘安全余量仅 {margin}%，低于建议的 20%，WAL 与 compaction 峰值可能写满磁盘，建议提高到 20%–30%。':
      <String>[
        '磁碟安全餘量僅 {margin}%，低於建議的 20%，WAL 與 compaction 峰值可能寫滿磁碟，建議提高到 20%–30%。',
        'Disk safety margin is only {margin}%, below the recommended 20%; WAL and compaction peaks may fill the disk — raise it to 20%–30%.',
        'ディスク安全余裕が {margin}% しかなく、推奨の 20% を下回っています。WAL や compaction のピークでディスクが満杯になる可能性があるため、20%–30% に引き上げてください。',
        'El margen de seguridad del disco es solo {margin}%, por debajo del 20% recomendado; los picos de WAL y compaction pueden llenar el disco — súbelo al 20%–30%.',
      ],
  '保留天数达到 {days} 天，长期保留会显著增加磁盘需求，建议配合 remote_write / Thanos / Mimir 等长期存储方案。':
      <String>[
        '保留天數達到 {days} 天，長期保留會顯著增加磁碟需求，建議搭配 remote_write / Thanos / Mimir 等長期儲存方案。',
        'Retention reaches {days} days; long retention greatly increases disk needs — pair it with remote_write / Thanos / Mimir long-term storage.',
        '保持日数が {days} 日に達しています。長期保持はディスク要件を大きく増やすため、remote_write / Thanos / Mimir などの長期ストレージと併用してください。',
        'La retención alcanza {days} días; la retención prolongada aumenta mucho el disco — combínala con remote_write / Thanos / Mimir.',
      ],
  '预计单实例需要 {need} GB 磁盘，已超过单节点可用容量 {cap} GB，请扩容磁盘或缩短保留天数 / 降低序列规模。': <String>[
    '預計單實例需要 {need} GB 磁碟，已超過單節點可用容量 {cap} GB，請擴容磁碟或縮短保留天數 / 降低序列規模。',
    'Estimated single-instance disk need is {need} GB, exceeding available {cap} GB — expand the disk or shorten retention / reduce series.',
    '単一インスタンスで {need} GB のディスクが必要と推定され、単一ノードの利用可能容量 {cap} GB を超えています。ディスクを拡張するか、保持日数を短縮するか、系列規模を削減してください。',
    'Se estiman {need} GB de disco por instancia, por encima de la capacidad disponible de {cap} GB — amplía el disco o reduce la retención / las series.',
  ],
  '单节点磁盘占用率约 {pct}%，已超过 85% 安全阈值，建议扩容或调整 retention.size 与保留策略。': <String>[
    '單節點磁碟佔用率約 {pct}%，已超過 85% 安全閾值，建議擴容或調整 retention.size 與保留策略。',
    'Single-node disk usage is about {pct}%, above the 85% safety threshold — expand the disk or adjust retention.size and retention policy.',
    '単一ノードのディスク使用率が約 {pct}% で、85% の安全しきい値を超えています。ディスクを拡張するか、retention.size と保持ポリシーを調整してください。',
    'El uso de disco por nodo es de unos {pct}%, por encima del umbral de seguridad del 85% — amplía el disco o ajusta retention.size y la política de retención.',
  ],
  '配置与排查命令': <String>[
    '設定與排查命令',
    'Config & troubleshooting commands',
    '設定とトラブルシューティングコマンド',
    'Comandos de configuración y diagnóstico',
  ],
  '启动参数': <String>['啟動參數', 'Startup flags', '起動引数', 'Flags de inicio'],
  '告警规则': <String>['告警規則', 'Alert rules', 'アラートルール', 'Reglas de alerta'],
  '分析命令': <String>[
    '分析命令',
    'Analysis commands',
    '分析コマンド',
    'Comandos de análisis',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '估算说明': <String>['估算說明', 'Estimation notes', '推定の説明', 'Notas de estimación'],
  '核心公式：每秒样本数 = 活跃时间序列数 ÷ 采集间隔（秒）；日增数据量 = 每秒样本数 × 86400 × 每样本字节数；保留期存储 = 日增数据量 × 保留天数 × (1 + 磁盘余量)。':
      <String>[
        '核心公式：每秒樣本數 = 活躍時間序列數 ÷ 採集間隔（秒）；日增資料量 = 每秒樣本數 × 86400 × 每樣本位元組數；保留期儲存 = 日增資料量 × 保留天數 × (1 + 磁碟餘量)。',
        'Core formulas: samples/s = active series ÷ scrape interval (s); daily data = samples/s × 86400 × bytes/sample; retention storage = daily data × retention days × (1 + disk margin).',
        '基本式：毎秒サンプル数 = アクティブ時系列数 ÷ 収集間隔（秒）。日次データ量 = 毎秒サンプル数 × 86400 × 1 サンプルあたりのバイト数。保持期間のストレージ = 日次データ量 × 保持日数 × (1 + ディスク余裕)。',
        'Fórmulas clave: muestras/s = series activas ÷ intervalo de recolección (s); datos diarios = muestras/s × 86400 × bytes/muestra; almacenamiento de retención = datos diarios × días de retención × (1 + margen de disco).',
      ],
  'Prometheus 对样本做差值时间戳与 XOR 浮点压缩，官方经验值约为 1–2 字节/样本；默认取 1.5 字节，实际值受指标值变化幅度、是否启用 native histogram、exemplars 与乱序写入影响，建议用 promtool tsdb analyze 与真实磁盘占用校准。':
      <String>[
        'Prometheus 對樣本做差值時間戳與 XOR 浮點壓縮，官方經驗值約為 1–2 位元組/樣本；預設取 1.5 位元組，實際值受指標值變化幅度、是否啟用 native histogram、exemplars 與亂序寫入影響，建議用 promtool tsdb analyze 與真實磁碟佔用校準。',
        'Prometheus uses delta timestamps and XOR float compression, typically 1–2 bytes/sample; 1.5 bytes is the default, but actual usage varies with value changes, native histograms, exemplars and out-of-order writes — calibrate with promtool tsdb analyze and real disk usage.',
        'Prometheus はサンプルに対して差分タイムスタンプと XOR 浮動小数点圧縮を行い、公式の経験値は約 1–2 バイト/サンプルです。既定値は 1.5 バイトですが、実際の値は指標の変化幅、native histogram の有無、exemplars、順不同書き込みに左右されるため、promtool tsdb analyze と実際のディスク使用量で較正してください。',
        'Prometheus aplica marcas de tiempo delta y compresión XOR de coma flotante, con una referencia de 1–2 bytes/muestra; el valor por defecto es 1,5 bytes, pero depende de la variación de los valores, del uso de native histograms, de exemplars y de escrituras fuera de orden — calibra con promtool tsdb analyze y el uso real de disco.',
      ],
  '磁盘余量用于覆盖 WAL、Head block、2h block 与后续压缩合并、快照等临时空间峰值，生产环境建议保留 20%–30%。':
      <String>[
        '磁碟餘量用於涵蓋 WAL、Head block、2h block 與後續壓縮合併、快照等暫存空間峰值，生產環境建議保留 20%–30%。',
        'The disk margin covers temporary peaks from WAL, head block, 2h blocks, later compactions and snapshots; keep 20%–30% in production.',
        'ディスク余裕は WAL、Head block、2h block と後続の compaction、スナップショットなどの一時的なピークを吸収するためのものです。本番環境では 20%–30% を確保してください。',
        'El margen de disco cubre los picos temporales de WAL, head block, bloques de 2h, compactions posteriores y snapshots; en producción deja un 20%–30%.',
      ],
  'Prometheus 的 --storage.tsdb.retention.time 与 --storage.tsdb.retention.size 同时生效，任一条件先达到即清理旧 block；retention.size 建议设置为磁盘容量的 85% 左右，避免 compaction 期间写满磁盘。':
      <String>[
        'Prometheus 的 --storage.tsdb.retention.time 與 --storage.tsdb.retention.size 同時生效，任一條件先達到即清理舊 block；retention.size 建議設定為磁碟容量的 85% 左右，避免 compaction 期間寫滿磁碟。',
        'Prometheus applies --storage.tsdb.retention.time and --storage.tsdb.retention.size together, deleting old blocks when either is hit; set retention.size to about 85% of disk capacity to avoid filling the disk during compaction.',
        'Prometheus の --storage.tsdb.retention.time と --storage.tsdb.retention.size は同時に適用され、どちらかが先に達すると古い block が削除されます。retention.size はディスク容量の約 85% に設定し、compaction 中にディスクが満杯になるのを防いでください。',
        'Prometheus aplica a la vez --storage.tsdb.retention.time y --storage.tsdb.retention.size, borrando bloques antiguos cuando se alcanza cualquiera; ajusta retention.size a unos 85% de la capacidad del disco para no llenarlo durante la compaction.',
      ],
  '这里只估算本地 TSDB 磁盘；如使用 remote_write、Thanos / Mimir / VictoriaMetrics 做长期存储，需另行估算对象存储或远端集群容量。':
      <String>[
        '這裡只估算本地 TSDB 磁碟；如使用 remote_write、Thanos / Mimir / VictoriaMetrics 做長期儲存，需另行估算物件儲存或遠端叢集容量。',
        'This only estimates local TSDB disk; long-term storage via remote_write, Thanos / Mimir / VictoriaMetrics needs separate object-storage or remote-cluster sizing.',
        'ここではローカル TSDB のディスクのみを推定します。remote_write、Thanos / Mimir / VictoriaMetrics で長期保存する場合は、オブジェクトストレージやリモートクラスタの容量を別途見積もってください。',
        'Esto solo estima el disco TSDB local; si usas remote_write, Thanos / Mimir / VictoriaMetrics para retención prolongada, dimensiona aparte el almacenamiento de objetos o el clúster remoto.',
      ],
  'Prometheus 单实例没有高可用，生产通常部署双实例采集相同目标；两个实例各存一份完整数据，因此总磁盘约为单实例的 2 倍。': <String>[
    'Prometheus 單實例沒有高可用，生產通常部署雙實例採集相同目標；兩個實例各存一份完整資料，因此總磁碟約為單實例的 2 倍。',
    'A single Prometheus instance is not HA; production usually runs two instances scraping the same targets, each storing a full copy, so total disk is about 2× a single instance.',
    'Prometheus の単一インスタンスには高可用性がなく、本番では同じターゲットを収集する 2 インスタンスをデプロイするのが一般的です。2 つのインスタンスはそれぞれ完全なデータを保存するため、合計ディスクは単一インスタンスの約 2 倍になります。',
    'Una sola instancia de Prometheus no tiene HA; en producción se suelen desplegar dos instancias que recolectan los mismos objetivos, cada una almacenando una copia completa, por lo que el disco total es unas 2 veces el de una instancia.',
  ],
  '活跃时间序列数必须大于 0': <String>[
    '活躍時間序列數必須大於 0',
    'Active series must be greater than 0',
    'アクティブ時系列数は 0 より大きい必要があります',
    'Las series activas deben ser mayores que 0',
  ],
  '活跃时间序列数必须为整数': <String>[
    '活躍時間序列數必須為整數',
    'Active series must be an integer',
    'アクティブ時系列数は整数である必要があります',
    'Las series activas deben ser un entero',
  ],
  '采集间隔必须大于 0 秒': <String>[
    '採集間隔必須大於 0 秒',
    'Scrape interval must be greater than 0 seconds',
    '収集間隔は 0 秒より大きい必要があります',
    'El intervalo de recolección debe ser mayor que 0 segundos',
  ],
  '采集间隔不应超过 3600 秒': <String>[
    '採集間隔不應超過 3600 秒',
    'Scrape interval must not exceed 3600 seconds',
    '収集間隔は 3600 秒を超えてはなりません',
    'El intervalo de recolección no debe superar 3600 segundos',
  ],
  '每样本占用字节数必须大于 0': <String>[
    '每樣本佔用位元組數必須大於 0',
    'Bytes per sample must be greater than 0',
    '1 サンプルあたりのバイト数は 0 より大きい必要があります',
    'Los bytes por muestra deben ser mayores que 0',
  ],
  '每样本占用字节数不应超过 10（常见 1–2 字节）': <String>[
    '每樣本佔用位元組數不應超過 10（常見 1–2 位元組）',
    'Bytes per sample must not exceed 10 (typically 1–2 bytes)',
    '1 サンプルあたりのバイト数は 10 を超えてはなりません（通常 1–2 バイト）',
    'Los bytes por muestra no deben superar 10 (habitualmente 1–2 bytes)',
  ],
  '保留天数必须大于 0': <String>[
    '保留天數必須大於 0',
    'Retention days must be greater than 0',
    '保持日数は 0 より大きい必要があります',
    'Los días de retención deben ser mayores que 0',
  ],
  '磁盘安全余量不能小于 0': <String>[
    '磁碟安全餘量不能小於 0',
    'Disk safety margin cannot be less than 0',
    'ディスク安全余裕は 0 未満にできません',
    'El margen de seguridad del disco no puede ser menor que 0',
  ],
  '磁盘安全余量不应超过 90%': <String>[
    '磁碟安全餘量不應超過 90%',
    'Disk safety margin must not exceed 90%',
    'ディスク安全余裕は 90% を超えてはなりません',
    'El margen de seguridad del disco no debe superar el 90%',
  ],
  'TSDB 数据目录不能为空': <String>[
    'TSDB 資料目錄不能為空',
    'TSDB data directory cannot be empty',
    'TSDB データディレクトリは空にできません',
    'El directorio de datos TSDB no puede estar vacío',
  ],
  'TSDB 数据目录必须为绝对路径（以 / 开头）': <String>[
    'TSDB 資料目錄必須為絕對路徑（以 / 開頭）',
    'TSDB data directory must be an absolute path (starting with /)',
    'TSDB データディレクトリは絶対パス（/ で始まる）である必要があります',
    'El directorio de datos TSDB debe ser una ruta absoluta (empezar por /)',
  ],
  '单节点可用磁盘容量必须大于 0': <String>[
    '單節點可用磁碟容量必須大於 0',
    'Single-node disk capacity must be greater than 0',
    '単一ノードの利用可能ディスク容量は 0 より大きい必要があります',
    'La capacidad de disco disponible por nodo debe ser mayor que 0',
  ],
  'Prometheus 实例数不能小于 1': <String>[
    'Prometheus 實例數不能小於 1',
    'Prometheus instances cannot be less than 1',
    'Prometheus インスタンス数は 1 未満にできません',
    'Las instancias de Prometheus no pueden ser menores que 1',
  ],
  'Prometheus 实例数必须为整数': <String>[
    'Prometheus 實例數必須為整數',
    'Prometheus instances must be an integer',
    'Prometheus インスタンス数は整数である必要があります',
    'Las instancias de Prometheus deben ser un entero',
  ],
});

const List<String> _noteKeys = <String>[
  '核心公式：每秒样本数 = 活跃时间序列数 ÷ 采集间隔（秒）；日增数据量 = 每秒样本数 × 86400 × 每样本字节数；保留期存储 = 日增数据量 × 保留天数 × (1 + 磁盘余量)。',
  'Prometheus 对样本做差值时间戳与 XOR 浮点压缩，官方经验值约为 1–2 字节/样本；默认取 1.5 字节，实际值受指标值变化幅度、是否启用 native histogram、exemplars 与乱序写入影响，建议用 promtool tsdb analyze 与真实磁盘占用校准。',
  '磁盘余量用于覆盖 WAL、Head block、2h block 与后续压缩合并、快照等临时空间峰值，生产环境建议保留 20%–30%。',
  'Prometheus 的 --storage.tsdb.retention.time 与 --storage.tsdb.retention.size 同时生效，任一条件先达到即清理旧 block；retention.size 建议设置为磁盘容量的 85% 左右，避免 compaction 期间写满磁盘。',
  '这里只估算本地 TSDB 磁盘；如使用 remote_write、Thanos / Mimir / VictoriaMetrics 做长期存储，需另行估算对象存储或远端集群容量。',
  'Prometheus 单实例没有高可用，生产通常部署双实例采集相同目标；两个实例各存一份完整数据，因此总磁盘约为单实例的 2 倍。',
];

enum _PromTab { args, alerts, analysis }

class PrometheusStorageCalcPage extends StatefulWidget {
  const PrometheusStorageCalcPage({super.key});

  @override
  State<PrometheusStorageCalcPage> createState() =>
      _PrometheusStorageCalcPageState();
}

class _PrometheusStorageCalcPageState extends State<PrometheusStorageCalcPage> {
  final TextEditingController _seriesCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.series),
  );
  final TextEditingController _intervalCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.scrapeInterval),
  );
  final TextEditingController _bytesCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.bytesPerSample),
  );
  final TextEditingController _retentionCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.retentionDays),
  );
  final TextEditingController _marginCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.diskMargin),
  );
  final TextEditingController _pathCtrl = TextEditingController(
    text: kDefaultPromStorageInput.tsdbPath,
  );
  final TextEditingController _capacityCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.diskCapacityGb),
  );
  final TextEditingController _instancesCtrl = TextEditingController(
    text: opsFmtNum(kDefaultPromStorageInput.instances),
  );

  PromStorageInput _input = kDefaultPromStorageInput;
  _PromTab _tab = _PromTab.args;

  @override
  void dispose() {
    _seriesCtrl.dispose();
    _intervalCtrl.dispose();
    _bytesCtrl.dispose();
    _retentionCtrl.dispose();
    _marginCtrl.dispose();
    _pathCtrl.dispose();
    _capacityCtrl.dispose();
    _instancesCtrl.dispose();
    super.dispose();
  }

  double _num(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 0;
    return double.tryParse(s) ?? double.nan;
  }

  PromStorageInput _readInput() => PromStorageInput(
    series: _num(_seriesCtrl.text),
    scrapeInterval: _num(_intervalCtrl.text),
    bytesPerSample: _num(_bytesCtrl.text),
    retentionDays: _num(_retentionCtrl.text),
    diskMargin: _num(_marginCtrl.text),
    tsdbPath: _pathCtrl.text,
    diskCapacityGb: _num(_capacityCtrl.text),
    instances: _num(_instancesCtrl.text),
  );

  void _syncControllers(PromStorageInput v) {
    _seriesCtrl.text = opsFmtNum(v.series);
    _intervalCtrl.text = opsFmtNum(v.scrapeInterval);
    _bytesCtrl.text = opsFmtNum(v.bytesPerSample);
    _retentionCtrl.text = opsFmtNum(v.retentionDays);
    _marginCtrl.text = opsFmtNum(v.diskMargin);
    _pathCtrl.text = v.tsdbPath;
    _capacityCtrl.text = opsFmtNum(v.diskCapacityGb);
    _instancesCtrl.text = opsFmtNum(v.instances);
  }

  void _update() {
    setState(() => _input = _readInput());
  }

  void _applyPreset(PromStoragePreset preset) {
    final next = preset.patch.applyTo(kDefaultPromStorageInput);
    setState(() {
      _input = next;
      _syncControllers(next);
    });
  }

  Widget _numField({
    required String label,
    required Key key,
    required TextEditingController controller,
    double width = 150,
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
    Widget? extra,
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
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
          if (extra != null) ...<Widget>[const SizedBox(height: 6), extra],
        ],
      ),
    );
  }

  Widget _riskTag(PromRiskLevel level, {Key? textKey}) {
    final color = switch (level) {
      PromRiskLevel.high => AppColors.error,
      PromRiskLevel.medium => AppColors.warning,
      PromRiskLevel.low => AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        _l.t(kPromRiskLabel[level]!),
        key: textKey,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _riskText(PromRisk r) {
    final vars = <String, String>{
      for (final e in (r.vars ?? const <String, Object?>{}).entries)
        e.key: formatPromVar(e.value),
    };
    return _l.tt(r.text, vars);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kPrometheusStorageCalcLang);
    final inp = _input;
    final errors = validatePromStorage(inp);
    final result = calculatePromStorage(inp);
    final risks = checkPromStorageRisks(inp, result);
    final level = overallPromRisk(risks);
    final args = buildPromStartupArgs(inp, result);
    final alerts = buildPromAlertRules(inp, result);
    final analysis = buildPromAnalysisCommands(inp, result);
    final summary = buildPromSummary(inp, result);
    final activeConfig = switch (_tab) {
      _PromTab.args => args,
      _PromTab.alerts => alerts,
      _PromTab.analysis => analysis,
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
            message: l.t('按活跃序列数、采集间隔与保留天数估算 TSDB 磁盘需求、写入速率，生成启动参数、告警规则与分析命令'),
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
                    for (final p in kPromStoragePresets)
                      _PresetButton(
                        key: Key('prom-preset-${p.key}'),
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
                OtherSectionTitle(l.t('采集规模与保留策略')),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    _numField(
                      label: l.t('活跃时间序列数（active series）'),
                      key: const Key('prom-series'),
                      controller: _seriesCtrl,
                      width: 180,
                    ),
                    _numField(
                      label: l.t('采集间隔（秒）'),
                      key: const Key('prom-interval'),
                      controller: _intervalCtrl,
                      width: 140,
                    ),
                    _numField(
                      label: l.t('每样本占用字节（压缩后，常见 1–2）'),
                      key: const Key('prom-bytes'),
                      controller: _bytesCtrl,
                      width: 200,
                    ),
                    _numField(
                      label: l.t('保留天数（天）'),
                      key: const Key('prom-retention'),
                      controller: _retentionCtrl,
                      width: 140,
                    ),
                    _numField(
                      label: l.t('磁盘安全余量（%）'),
                      key: const Key('prom-margin'),
                      controller: _marginCtrl,
                      width: 160,
                    ),
                    SizedBox(
                      width: 240,
                      child: LabeledField(
                        label: l.t('TSDB 数据目录（--storage.tsdb.path）'),
                        child: ToolField(
                          fieldKey: const Key('prom-path'),
                          controller: _pathCtrl,
                          hint: '/var/lib/prometheus',
                          onChanged: (_) => _update(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${l.t('活跃时间序列数可在 Prometheus 中查询')} prometheus_tsdb_head_series'
                  '${l.t('；每秒样本数 = 活跃序列数 ÷ 采集间隔，磁盘需求 = 日增数据量 × 保留天数 × (1 + 磁盘余量)。')}',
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
                OtherSectionTitle(l.t('磁盘与部署规模')),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    _numField(
                      label: l.t('单节点可用磁盘容量（GB）'),
                      key: const Key('prom-capacity'),
                      controller: _capacityCtrl,
                      width: 200,
                    ),
                    _numField(
                      label: l.t('Prometheus 实例数（HA 双副本填 2）'),
                      key: const Key('prom-instances'),
                      controller: _instancesCtrl,
                      width: 220,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${l.t('容量按')} 1 GB = 10^9 字节${l.t('估算；磁盘余量用于覆盖 WAL、Head block、2h block 压缩合并与快照等临时空间峰值。')}',
                  style: noteStyle,
                ),
                const SizedBox(height: 4),
                Text(
                  l.t('Prometheus HA 是双实例各自采集与存储完整数据（不是分片），总存储约为单实例的实例数倍。'),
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
              lineKey: const Key('prom-errors'),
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
                      key: const Key('prom-copy-summary'),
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
                              label: l.t('每秒样本数'),
                              value:
                                  '${fmtSampleRate(result.samplesPerSec)} samples/s',
                              valueKey: const Key('prom-result-samples'),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('日增数据量'),
                              value: l.tt('{size} / 天', <String, String>{
                                'size': fmtDailySize(result.dailyGb),
                              }),
                              valueKey: const Key('prom-result-daily'),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('保留期单实例数据'),
                              value:
                                  '${result.retentionGb.toStringAsFixed(2)} GB',
                              valueKey: const Key('prom-result-retention'),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('单实例建议磁盘'),
                              value:
                                  '${result.suggestedDiskGb.toStringAsFixed(1)} GB',
                              valueKey: const Key('prom-result-suggested'),
                            ),
                          ),
                          SizedBox(
                            width: w,
                            child: _metricTile(
                              label: l.t('单节点磁盘占用'),
                              value:
                                  '${result.suggestedDiskGb.toStringAsFixed(1)} GB / '
                                  '${formatPromVar(inp.diskCapacityGb)} GB · '
                                  '${fmtPercent(result.diskUsagePct)} %',
                              valueKey: const Key('prom-result-usage'),
                              extra: LinearProgressIndicator(
                                value:
                                    result.diskUsagePct.clamp(0.0, 100.0) / 100,
                                minHeight: 6,
                                backgroundColor: AppColors.surfaceHigher,
                                color: result.diskUsagePct > 85
                                    ? AppColors.error
                                    : AppColors.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.tt(
                      '按当前磁盘容量约可支撑 {days} 天（目标保留 {retention} 天，含 {margin}% 余量）；推荐 --storage.tsdb.retention.size={size}GB。',
                      <String, String>{
                        'days': result.supportDays.toStringAsFixed(1),
                        'retention': formatPromVar(inp.retentionDays),
                        'margin': formatPromVar(inp.diskMargin),
                        'size': '${result.recommendedRetentionSizeGb}',
                      },
                    ),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.t('其他指标'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  OpsValueRow(
                    label: l.t('每日样本数'),
                    value: fmtNumber(result.dailySamples),
                    valueKey: const Key('prom-result-daily-samples'),
                  ),
                  OpsValueRow(
                    label: l.t('写入速率（压缩后）'),
                    value: '${result.writeRateMBps.toStringAsFixed(2)} MB/s',
                    valueKey: const Key('prom-result-write-rate'),
                  ),
                  OpsValueRow(
                    label: l.t('月增 / 年增数据量'),
                    value:
                        '${result.monthlyGb.toStringAsFixed(2)} GB / '
                        '${result.yearlyGb.toStringAsFixed(2)} GB',
                    valueKey: const Key('prom-result-growth'),
                  ),
                  OpsValueRow(
                    label: l.tt('全部 {n} 个实例总磁盘需求', <String, String>{
                      'n': formatPromVar(inp.instances),
                    }),
                    value: '${result.totalDiskGb.toStringAsFixed(1)} GB',
                    valueKey: const Key('prom-result-total-disk'),
                  ),
                  OpsValueRow(
                    label: l.t('Head 内存粗估（3 KB/序列）'),
                    value: '${result.headMemoryMb.toStringAsFixed(1)} MB',
                    valueKey: const Key('prom-result-head-memory'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('风险与建议')),
                  Row(
                    children: <Widget>[
                      Text(
                        '${l.t('风险等级')}：',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _riskTag(level, textKey: const Key('prom-risk-level')),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                              key: Key('prom-risk-$i'),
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
                  OtherSectionTitle(
                    l.t('配置与排查命令'),
                    trailing: OpsSmallButton(
                      key: const Key('prom-copy-config'),
                      label: l.t('复制'),
                      onTap: () =>
                          copyOtherText(context, activeConfig, l.t('已复制')),
                    ),
                  ),
                  opsChoiceBar<_PromTab>(
                    value: _tab,
                    keyPrefix: 'prom-tab',
                    options: <(_PromTab, String)>[
                      (_PromTab.args, l.t('启动参数')),
                      (_PromTab.alerts, l.t('告警规则')),
                      (_PromTab.analysis, l.t('分析命令')),
                    ],
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  const SizedBox(height: 10),
                  OpsCodeBlock(
                    text: activeConfig,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('prom-output'),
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
                for (final line in _noteKeys)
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
