import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'k8s_resource_core.dart';

class K8sResourceStrings {
  const K8sResourceStrings(this.language);

  final AppLanguage language;

  static K8sResourceStrings of(AppLanguage language) =>
      K8sResourceStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按节点规格、预留与 Pod Requests/Limits，估算单节点可调度 Pod、所需节点数与资源利用率',
    '按節點規格、預留與 Pod Requests/Limits，估算單節點可調度 Pod、所需節點數與資源使用率',
    'Estimate schedulable Pods per node, required nodes and utilization from node specs, reservations and Pod Requests/Limits',
    'ノード仕様・予約・Pod の Requests/Limits から、ノードあたりの Pod 数・必要ノード数・使用率を見積もります',
    'Estima Pods por nodo, nodos necesarios y utilización según especificaciones, reservas y Requests/Limits',
  );
  String get presetsTitle => _t('场景预设', '情境預設', 'Presets', 'プリセット', 'Ajustes');
  String get presetGeneral =>
      _t('3 节点 16C/64G 通用应用', '3 節點 16C/64G 通用應用', '3 nodes 16C/64G general apps', '3 ノード 16C/64G 汎用アプリ', '3 nodos 16C/64G apps generales');
  String get presetGeneralDesc => _t(
    '3 台 16 核 64 GiB，Pod 0.5C/1Gi，目标 30 副本 +1 冗余',
    '3 台 16 核 64 GiB，Pod 0.5C/1Gi，目標 30 副本 +1 備援',
    '3 × 16-core 64 GiB nodes, 0.5C/1Gi Pods, 30 replicas +1 spare',
    '16 コア 64 GiB × 3 台、Pod 0.5C/1Gi、30 レプリカ +1 予備',
    '3 × 16 núcleos 64 GiB, Pods 0.5C/1Gi, 30 réplicas +1',
  );
  String get presetProd =>
      _t('6 节点 32C/128G 生产集群', '6 節點 32C/128G 生產叢集', '6 nodes 32C/128G production cluster', '6 ノード 32C/128G 本番クラスタ', '6 nodos 32C/128G producción');
  String get presetProdDesc => _t(
    '6 台 32 核 128 GiB，Pod 1C/2Gi，目标 60 副本 +2 冗余',
    '6 台 32 核 128 GiB，Pod 1C/2Gi，目標 60 副本 +2 備援',
    '6 × 32-core 128 GiB nodes, 1C/2Gi Pods, 60 replicas +2 spare',
    '32 コア 128 GiB × 6 台、Pod 1C/2Gi、60 レプリカ +2 予備',
    '6 × 32 núcleos 128 GiB, Pods 1C/2Gi, 60 réplicas +2',
  );
  String get presetCompute =>
      _t('8 节点 64C/256G 计算密集', '8 節點 64C/256G 運算密集', '8 nodes 64C/256G compute-heavy', '8 ノード 64C/256G 演算集中', '8 nodos 64C/256G cálculo intensivo');
  String get presetComputeDesc => _t(
    '8 台 64 核 256 GiB，Pod 2C/4Gi，目标 48 副本 +2 冗余',
    '8 台 64 核 256 GiB，Pod 2C/4Gi，目標 48 副本 +2 備援',
    '8 × 64-core 256 GiB nodes, 2C/4Gi Pods, 48 replicas +2 spare',
    '64 コア 256 GiB × 8 台、Pod 2C/4Gi、48 レプリカ +2 予備',
    '8 × 64 núcleos 256 GiB, Pods 2C/4Gi, 48 réplicas +2',
  );
  String get presetMicro =>
      _t('3 节点 8C/32G 微服务', '3 節點 8C/32G 微服務', '3 nodes 8C/32G microservices', '3 ノード 8C/32G マイクロサービス', '3 nodos 8C/32G microservicios');
  String get presetMicroDesc => _t(
    '3 台 8 核 32 GiB，Pod 0.25C/0.5Gi，目标 50 副本 +1 冗余',
    '3 台 8 核 32 GiB，Pod 0.25C/0.5Gi，目標 50 副本 +1 備援',
    '3 × 8-core 32 GiB nodes, 0.25C/0.5Gi Pods, 50 replicas +1 spare',
    '8 コア 32 GiB × 3 台、Pod 0.25C/0.5Gi、50 レプリカ +1 予備',
    '3 × 8 núcleos 32 GiB, Pods 0.25C/0.5Gi, 50 réplicas +1',
  );
  String get nodeTitle => _t('节点规格与预留', '節點規格與預留', 'Node specs & reservations', 'ノード仕様と予約', 'Nodos y reservas');
  String get nodes => _t('工作节点数量（台）', '工作節點數量（台）', 'Worker nodes', 'ワーカーノード数', 'Nodos worker');
  String get nodeCpu => _t('单节点 CPU（核）', '單節點 CPU（核）', 'CPU per node (cores)', 'ノードあたり CPU（コア）', 'CPU por nodo (núcleos)');
  String get nodeMem => _t('单节点内存（GiB）', '單節點記憶體（GiB）', 'Memory per node (GiB)', 'ノードあたりメモリ（GiB）', 'Memoria por nodo (GiB)');
  String get maxPods => _t('每节点最大 Pod 数（max-pods）', '每節點最大 Pod 數（max-pods）', 'Max Pods per node (max-pods)', 'ノードあたり最大 Pod 数（max-pods）', 'Máx. Pods por nodo (max-pods)');
  String get cpuReserve => _t('CPU 预留比例（%，含系统/Kube/驱逐）', 'CPU 預留比例（%，含系統/Kube/驅逐）', 'CPU reservation (%, system/Kube/eviction)', 'CPU 予約率（%、システム/Kube/退避込み）', 'Reserva de CPU (%, sistema/Kube/desalojo)');
  String get memReserve => _t('内存预留比例（%，含系统/Kube/驱逐）', '記憶體預留比例（%，含系統/Kube/驅逐）', 'Memory reservation (%, system/Kube/eviction)', 'メモリ予約率（%、システム/Kube/退避込み）', 'Reserva de memoria (%, sistema/Kube/desalojo)');
  String get dsCpu => _t('每节点 DaemonSet 预留 CPU（核）', '每節點 DaemonSet 預留 CPU（核）', 'DaemonSet CPU per node (cores)', 'ノードあたり DaemonSet CPU（コア）', 'CPU DaemonSet por nodo (núcleos)');
  String get dsMem => _t('每节点 DaemonSet 预留内存（GiB）', '每節點 DaemonSet 預留記憶體（GiB）', 'DaemonSet memory per node (GiB)', 'ノードあたり DaemonSet メモリ（GiB）', 'Memoria DaemonSet por nodo (GiB)');
  String get podTitle => _t('单个 Pod 资源规格', '單一 Pod 資源規格', 'Pod resource spec', 'Pod リソース仕様', 'Recursos del Pod');
  String get reqCpu => _t('Requests CPU（核）', 'Requests CPU（核）', 'Requests CPU (cores)', 'Requests CPU（コア）', 'Requests CPU (núcleos)');
  String get reqMem => _t('Requests 内存（GiB）', 'Requests 記憶體（GiB）', 'Requests memory (GiB)', 'Requests メモリ（GiB）', 'Requests memoria (GiB)');
  String get limCpu => _t('Limits CPU（核）', 'Limits CPU（核）', 'Limits CPU (cores)', 'Limits CPU（コア）', 'Limits CPU (núcleos)');
  String get limMem => _t('Limits 内存（GiB）', 'Limits 記憶體（GiB）', 'Limits memory (GiB)', 'Limits メモリ（GiB）', 'Limits memoria (GiB)');
  String oversellHint(String c, String m) => _t(
    '单 Pod 资源超卖比：CPU $c×，内存 $m×',
    '單 Pod 資源超賣比：CPU $c×，記憶體 $m×',
    'Per-Pod oversell: CPU $c×, memory $m×',
    'Pod あたりのオーバーコミット：CPU $c×、メモリ $m×',
    'Sobreventa por Pod: CPU $c×, memoria $m×',
  );
  String get workloadTitle => _t('业务规模与冗余', '業務規模與備援', 'Workload & redundancy', '業務規模と冗長性', 'Carga y redundancia');
  String get targetPods => _t('目标 Pod 副本数（个）', '目標 Pod 副本數（個）', 'Target Pod replicas', '目標 Pod レプリカ数', 'Réplicas objetivo');
  String get redundancy => _t('故障冗余节点数（N+X）', '故障備援節點數（N+X）', 'Failure spare nodes (N+X)', '障害予備ノード数（N+X）', 'Nodos de reserva (N+X)');
  String get errorsTitle => _t('参数有误', '參數有誤', 'Invalid parameters', 'パラメータが不正です', 'Parámetros no válidos');
  String get podsTitle => _t('单节点可调度 Pod 数（平均分配口径）', '單節點可調度 Pod 數（平均分配口徑）', 'Schedulable Pods per node (even spread)', 'ノードあたりスケジュール可能 Pod 数（均等配分）', 'Pods programables por nodo (reparto uniforme)');
  String get podUnit => _t('个', '個', '', '個', '');
  String bottleneck(String b) => _t('瓶颈：$b', '瓶頸：$b', 'Bottleneck: $b', 'ボトルネック：$b', 'Cuello de botella: $b');
  String bottleneckName(K8sBottleneck b) => switch (b) {
    K8sBottleneck.cpu => 'CPU',
    K8sBottleneck.mem => _t('内存', '記憶體', 'Memory', 'メモリ', 'Memoria'),
    K8sBottleneck.maxPods => 'max-pods',
  };
  String capacityHint(int n, int cap, int target) => _t(
    '当前 $n 个节点共可承载 $cap 个目标 Pod，目标 $target 个',
    '目前 $n 個節點共可承載 $cap 個目標 Pod，目標 $target 個',
    '$n nodes can host $cap target Pods; target is $target',
    '現在 $n ノードで $cap Pod を収容可能、目標 $target Pod',
    '$n nodos pueden alojar $cap Pods; objetivo $target',
  );
  String get resultTitle => _t('估算结果', '估算結果', 'Estimate', '試算結果', 'Estimación');
  String get usableCpu => _t('单节点可调度 CPU', '單節點可調度 CPU', 'Schedulable CPU per node', 'ノードあたりスケジュール可能 CPU', 'CPU programable por nodo');
  String cores(String v) => _t('$v 核', '$v 核', '$v cores', '$v コア', '$v núcleos');
  String get usableMem => _t('单节点可调度内存', '單節點可調度記憶體', 'Schedulable memory per node', 'ノードあたりスケジュール可能メモリ', 'Memoria programable por nodo');
  String gib(String v) => _t('$v GiB', '$v GiB', '$v GiB', '$v GiB', '$v GiB');
  String get minNodesLabel => _t('目标所需最少节点', '目標所需最少節點', 'Minimum nodes required', '必要な最小ノード数', 'Nodos mínimos necesarios');
  String countUnit(String v) => _t('$v 个', '$v 個', v, '$v 個', v);
  String recNodes(int x) => _t('含 $x 个冗余建议节点', '含 $x 個備援建議節點', 'Recommended with $x spare', '予備 $x 台を含む推奨', 'Recomendado con $x de reserva');
  String get totalReq => _t('目标 Pod 总 Requests', '目標 Pod 總 Requests', 'Total Pod Requests', 'Pod 合計 Requests', 'Requests totales de Pods');
  String get totalLim => _t('目标 Pod 总 Limits', '目標 Pod 總 Limits', 'Total Pod Limits', 'Pod 合計 Limits', 'Limits totales de Pods');
  String coreMemPair(String c, String m) => _t('$c 核 / $m GiB', '$c 核 / $m GiB', '$c cores / $m GiB', '$c コア / $m GiB', '$c núcleos / $m GiB');
  String get oversellRatio => _t('CPU / 内存超卖比', 'CPU / 記憶體超賣比', 'CPU / memory oversell', 'CPU / メモリ オーバーコミット', 'Sobreventa CPU / memoria');
  String get qosClass => _t('Pod QoS 类型', 'Pod QoS 類型', 'Pod QoS class', 'Pod QoS クラス', 'Clase QoS del Pod');
  String get breakdownTitle => _t('单节点容量拆解', '單節點容量拆解', 'Per-node capacity breakdown', 'ノード容量の内訳', 'Desglose de capacidad por nodo');
  String breakdownText({
    required String cpu,
    required String cp,
    required String dsc,
    required String uc,
    required int pc,
    required String mem,
    required String mp,
    required String dsm,
    required String um,
    required int pm,
    required String mx,
    required int finalPods,
    required String bottleneck,
  }) => _t(
    'CPU：$cpu 核 − 预留 $cp% − DaemonSet $dsc 核 → 可用 $uc 核，可放 $pc 个 Pod； 内存：$mem GiB − 预留 $mp% − DaemonSet $dsm GiB → 可用 $um GiB，可放 $pm 个 Pod； max-pods 上限 $mx → 最终单节点 $finalPods 个（$bottleneck 瓶颈）。',
    'CPU：$cpu 核 − 預留 $cp% − DaemonSet $dsc 核 → 可用 $uc 核，可放 $pc 個 Pod； 記憶體：$mem GiB − 預留 $mp% − DaemonSet $dsm GiB → 可用 $um GiB，可放 $pm 個 Pod； max-pods 上限 $mx → 最終單節點 $finalPods 個（$bottleneck 瓶頸）。',
    'CPU: $cpu cores − $cp% reserved − DaemonSet $dsc → $uc cores usable, room for $pc Pods; memory: $mem GiB − $mp% − DaemonSet $dsm GiB → $um GiB usable, room for $pm Pods; max-pods $mx → $finalPods Pods per node ($bottleneck bottleneck).',
    'CPU：$cpu コア − 予約 $cp% − DaemonSet $dsc → 利用可能 $uc コア、$pc Pod；メモリ：$mem GiB − 予約 $mp% − DaemonSet $dsm GiB → 利用可能 $um GiB、$pm Pod；max-pods 上限 $mx → 最終 $finalPods Pod（ボトルネック：$bottleneck）。',
    'CPU: $cpu núcleos − $cp% reservado − DaemonSet $dsc → $uc núcleos útiles, hasta $pc Pods; memoria: $mem GiB − $mp% − DaemonSet $dsm GiB → $um GiB útiles, hasta $pm Pods; max-pods $mx → $finalPods Pods por nodo (cuello: $bottleneck).',
  );
  String get clusterTitle => _t('集群容量与利用率', '叢集容量與使用率', 'Cluster capacity & utilization', 'クラスタ容量と使用率', 'Capacidad y utilización del clúster');
  String clusterText({
    required int n,
    required String c,
    required String m,
    required String target,
    required String rc,
    required String cp,
    required String rm,
    required String mp,
    required String sp,
    required int min,
    required int red,
    required int rec,
  }) => _t(
    '当前 $n 节点可用 CPU $c 核、内存 $m GiB。 目标 $target 个 Pod 的 Requests 占用 CPU $rc 核（$cp%）、内存 $rm GiB（$mp%），Pod 槽位占用 $sp%。 满足目标最少需 $min 个节点，含 $red 个故障冗余建议 $rec 个节点。',
    '目前 $n 節點可用 CPU $c 核、記憶體 $m GiB。 目標 $target 個 Pod 的 Requests 佔用 CPU $rc 核（$cp%）、記憶體 $rm GiB（$mp%），Pod 槽位佔用 $sp%。 滿足目標最少需 $min 個節點，含 $red 個故障備援建議 $rec 個節點。',
    '$n nodes provide $c usable cores and $m GiB memory. $target Pods request $rc cores ($cp%) and $rm GiB ($mp%), using $sp% of Pod slots. At least $min nodes are required; $rec recommended with $red spare.',
    '$n ノードの利用可能 CPU $c コア、メモリ $m GiB。$target Pod の Requests は CPU $rc コア（$cp%）、メモリ $rm GiB（$mp%）を使用し、Pod スロットは $sp% です。最小 $min ノード、予備 $red 台を含め $rec ノードを推奨します。',
    '$n nodos aportan $c núcleos y $m GiB útiles. $target Pods solicitan $rc núcleos ($cp%) y $rm GiB ($mp%), usando el $sp% de las ranuras. Se requieren al menos $min nodos; recomendado $rec con $red de reserva.',
  );
  String get riskTitle => _t('风险与优化建议', '風險與最佳化建議', 'Risks & optimization', 'リスクと最適化', 'Riesgos y optimización');
  String get riskLevel => _t('风险等级', '風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo');
  String get noRisks => _t('未发现明显风险。', '未發現明顯風險。', 'No obvious risks.', '明確なリスクはありません。', 'Sin riesgos evidentes.');
  String riskLabel(RiskLevel l) => switch (l) {
    RiskLevel.high => _t('高', '高', 'High', '高', 'Alto'),
    RiskLevel.medium => _t('中', '中', 'Medium', '中', 'Medio'),
    RiskLevel.low => _t('低', '低', 'Low', '低', 'Bajo'),
  };
  String errorText(String zh) => switch (zh) {
    '工作节点数量必须 ≥ 1' => _t('工作节点数量必须 ≥ 1', '工作節點數量必須 ≥ 1', 'Worker node count must be ≥ 1', 'ワーカーノード数は 1 以上', 'Los nodos worker deben ser ≥ 1'),
    '单节点 CPU 必须大于 0' => _t('单节点 CPU 必须大于 0', '單節點 CPU 必須大於 0', 'CPU per node must be > 0', 'ノードあたり CPU は 0 より大きい必要があります', 'La CPU por nodo debe ser > 0'),
    '单节点内存必须大于 0' => _t('单节点内存必须大于 0', '單節點記憶體必須大於 0', 'Memory per node must be > 0', 'ノードあたりメモリは 0 より大きい必要があります', 'La memoria por nodo debe ser > 0'),
    '每节点最大 Pod 数必须 ≥ 1' => _t('每节点最大 Pod 数必须 ≥ 1', '每節點最大 Pod 數必須 ≥ 1', 'Max Pods per node must be ≥ 1', 'ノードあたり最大 Pod 数は 1 以上', 'Máx. Pods por nodo debe ser ≥ 1'),
    'CPU 预留比例需在 0-99% 之间' => _t('CPU 预留比例需在 0-99% 之间', 'CPU 預留比例需在 0-99% 之間', 'CPU reservation must be 0–99%', 'CPU 予約率は 0〜99% の範囲', 'La reserva de CPU debe estar entre 0–99%'),
    '内存预留比例需在 0-99% 之间' => _t('内存预留比例需在 0-99% 之间', '記憶體預留比例需在 0-99% 之間', 'Memory reservation must be 0–99%', 'メモリ予約率は 0〜99% の範囲', 'La reserva de memoria debe estar entre 0–99%'),
    'DaemonSet 预留 CPU 不能为负数' => _t('DaemonSet 预留 CPU 不能为负数', 'DaemonSet 預留 CPU 不能為負數', 'DaemonSet CPU cannot be negative', 'DaemonSet CPU は負数にできません', 'La CPU de DaemonSet no puede ser negativa'),
    'DaemonSet 预留内存不能为负数' => _t('DaemonSet 预留内存不能为负数', 'DaemonSet 預留記憶體不能為負數', 'DaemonSet memory cannot be negative', 'DaemonSet メモリは負数にできません', 'La memoria de DaemonSet no puede ser negativa'),
    'Pod Requests CPU 必须大于 0' => _t('Pod Requests CPU 必须大于 0', 'Pod Requests CPU 必須大於 0', 'Pod Requests CPU must be > 0', 'Pod Requests CPU は 0 より大きい必要があります', 'Requests CPU del Pod debe ser > 0'),
    'Pod Requests 内存必须大于 0' => _t('Pod Requests 内存必须大于 0', 'Pod Requests 記憶體必須大於 0', 'Pod Requests memory must be > 0', 'Pod Requests メモリは 0 より大きい必要があります', 'Requests memoria del Pod debe ser > 0'),
    'Pod Limits CPU 不能为负数' => _t('Pod Limits CPU 不能为负数', 'Pod Limits CPU 不能為負數', 'Pod Limits CPU cannot be negative', 'Pod Limits CPU は負数にできません', 'Limits CPU del Pod no puede ser negativo'),
    'Pod Limits 内存不能为负数' => _t('Pod Limits 内存不能为负数', 'Pod Limits 記憶體不能為負數', 'Pod Limits memory cannot be negative', 'Pod Limits メモリは負数にできません', 'Limits memoria del Pod no puede ser negativo'),
    'Limits CPU 不能小于 Requests CPU' => _t('Limits CPU 不能小于 Requests CPU', 'Limits CPU 不能小於 Requests CPU', 'Limits CPU cannot be less than Requests CPU', 'Limits CPU は Requests CPU 未満にできません', 'Limits CPU no puede ser menor que Requests CPU'),
    'Limits 内存不能小于 Requests 内存' => _t('Limits 内存不能小于 Requests 内存', 'Limits 記憶體不能小於 Requests 記憶體', 'Limits memory cannot be less than Requests memory', 'Limits メモリは Requests メモリ未満にできません', 'Limits memoria no puede ser menor que Requests memoria'),
    '目标 Pod 副本数必须 ≥ 1' => _t('目标 Pod 副本数必须 ≥ 1', '目標 Pod 副本數必須 ≥ 1', 'Target Pod replicas must be ≥ 1', '目標 Pod レプリカ数は 1 以上', 'Las réplicas objetivo deben ser ≥ 1'),
    '故障冗余节点数不能为负数' => _t('故障冗余节点数不能为负数', '故障備援節點數不能為負數', 'Spare node count cannot be negative', '予備ノード数は負数にできません', 'Los nodos de reserva no pueden ser negativos'),
    'CPU 预留与 DaemonSet 预留已占满单节点 CPU，无可用资源' => _t('CPU 预留与 DaemonSet 预留已占满单节点 CPU，无可用资源', 'CPU 預留與 DaemonSet 預留已佔滿單節點 CPU，無可用資源', 'CPU reservations leave no usable CPU on a node', 'CPU 予約と DaemonSet 予約でノード CPU が埋まり、利用可能な資源がありません', 'Las reservas de CPU agotan la CPU del nodo'),
    '内存预留与 DaemonSet 预留已占满单节点内存，无可用资源' => _t('内存预留与 DaemonSet 预留已占满单节点内存，无可用资源', '記憶體預留與 DaemonSet 預留已佔滿單節點記憶體，無可用資源', 'Memory reservations leave no usable memory on a node', 'メモリ予約と DaemonSet 予約でノードメモリが埋まり、利用可能な資源がありません', 'Las reservas de memoria agotan la memoria del nodo'),
    '单节点可用资源不足以调度 1 个 Pod' => _t('单节点可用资源不足以调度 1 个 Pod', '單節點可用資源不足以調度 1 個 Pod', 'A single node cannot fit even one Pod', '1 ノードで 1 Pod もスケジュールできません', 'Un nodo no puede alojar ni un Pod'),
    _ => zh,
  };
  String riskText(String zh) => switch (zh) {
    '内存超卖比高于 1.2，内存不可压缩，多个 Pod 同时达到峰值时可能触发 OOMKill，建议内存 Requests 接近或等于 Limits' => _t(
      '内存超卖比高于 1.2，内存不可压缩，多个 Pod 同时达到峰值时可能触发 OOMKill，建议内存 Requests 接近或等于 Limits',
      '記憶體超賣比高於 1.2，記憶體不可壓縮，多個 Pod 同時達到峰值時可能觸發 OOMKill，建議記憶體 Requests 接近或等於 Limits',
      'Memory oversell above 1.2 is risky: multiple Pods peaking together may trigger OOMKill; keep memory Requests close to Limits',
      'メモリのオーバーコミットが 1.2 を超えると、同時ピーク時に OOMKill の恐れがあります。Requests を Limits に近づけてください',
      'Sobreventa de memoria > 1.2: varios Pods al pico pueden provocar OOMKill; acerque Requests a Limits',
    ),
    'CPU 超卖比高于 4，可能导致 CPU 节流与调度延迟，请确认业务峰谷特征' => _t(
      'CPU 超卖比高于 4，可能导致 CPU 节流与调度延迟，请确认业务峰谷特征',
      'CPU 超賣比高於 4，可能導致 CPU 節流與調度延遲，請確認業務峰谷特徵',
      'CPU oversell above 4 may cause throttling and scheduling latency — check workload peaks',
      'CPU オーバーコミットが 4 を超えるとスロットリングや遅延の恐れがあります。負荷の山谷を確認してください',
      'Sobreventa de CPU > 4 puede causar limitación y latencia; revise los picos',
    ),
    'max-pods 超过 64，需确认 CNI Pod IP 池（如 Calico 默认每个节点 /26 仅 64 个 IP）与 conntrack/内核参数已同步调优；kubelet 默认上限为 110' => _t(
      'max-pods 超过 64，需确认 CNI Pod IP 池（如 Calico 默认每个节点 /26 仅 64 个 IP）与 conntrack/内核参数已同步调优；kubelet 默认上限为 110',
      'max-pods 超過 64，需確認 CNI Pod IP 池（如 Calico 預設每節點 /26 僅 64 個 IP）與 conntrack/核心參數已同步調校；kubelet 預設上限為 110',
      'max-pods above 64: verify CNI Pod IP pool (Calico defaults to /26 = 64 IPs per node) and conntrack/kernel tuning; kubelet default cap is 110',
      'max-pods が 64 を超える場合、CNI の Pod IP プール（Calico 既定はノードあたり /26 = 64 IP）と conntrack／カーネル設定を調整済みか確認してください（kubelet 既定上限 110）',
      'max-pods > 64: confirme el pool IP del CNI (Calico /26 = 64 IPs por nodo) y el ajuste de conntrack/kernel; el límite de kubelet es 110',
    ),
    '目标 Pod 数超过当前节点可承载上限，需要增加节点或调整 Pod 资源规格' => _t(
      '目标 Pod 数超过当前节点可承载上限，需要增加节点或调整 Pod 资源规格',
      '目標 Pod 數超過目前節點可承載上限，需要增加節點或調整 Pod 資源規格',
      'Target Pods exceed current node capacity — add nodes or adjust Pod resources',
      '目標 Pod 数が現在のノード容量を超えています。ノード追加または Pod リソース調整が必要です',
      'Los Pods objetivo superan la capacidad actual; añada nodos o ajuste los recursos',
    ),
    '当前节点数少于满足目标所需的最少节点数，目标副本无法全部调度' => _t(
      '当前节点数少于满足目标所需的最少节点数，目标副本无法全部调度',
      '目前節點數少於滿足目標所需的最少節點數，目標副本無法全部調度',
      'Current node count is below the minimum required — not all replicas can be scheduled',
      '現在のノード数が必要最小ノード数を下回るため、全レプリカをスケジュールできません',
      'Los nodos actuales son menos que el mínimo requerido; no se programarán todas las réplicas',
    ),
    '未设置故障冗余节点数，单节点故障时可能没有足够资源承接驱逐的 Pod' => _t(
      '未设置故障冗余节点数，单节点故障时可能没有足够资源承接驱逐的 Pod',
      '未設定故障備援節點數，單節點故障時可能沒有足夠資源承接驅逐的 Pod',
      'No spare nodes configured — an evicted node may leave Pods unschedulable',
      '予備ノードが未設定です。単一ノード障害時に退避 Pod を収容できない可能性があります',
      'Sin nodos de reserva: un fallo puede dejar Pods sin programar',
    ),
    'Pod QoS 为 Burstable：节点内存压力大时优先级低于 Guaranteed，核心业务建议 Requests = Limits' => _t(
      'Pod QoS 为 Burstable：节点内存压力大时优先级低于 Guaranteed，核心业务建议 Requests = Limits',
      'Pod QoS 為 Burstable：節點記憶體壓力大時優先級低於 Guaranteed，核心業務建議 Requests = Limits',
      'Pod QoS is Burstable: lower priority than Guaranteed under memory pressure; set Requests = Limits for critical services',
      'Pod QoS が Burstable です。メモリ逼迫時は Guaranteed より優先度が低いため、重要業務では Requests = Limits を推奨します',
      'QoS Burstable: menor prioridad que Guaranteed bajo presión de memoria; para servicios críticos use Requests = Limits',
    ),
    '部分 Limits 未设置，Pod 可无上限使用节点资源，可能影响同节点其他工作负载' => _t(
      '部分 Limits 未设置，Pod 可无上限使用节点资源，可能影响同节点其他工作负载',
      '部分 Limits 未設定，Pod 可無上限使用節點資源，可能影響同節點其他工作負載',
      'Some Limits are unset; Pods may consume unlimited node resources and affect neighbors',
      '一部の Limits が未設定です。Pod がノード資源を無制限に使用し、同じノードの他のワークロードに影響する恐れがあります',
      'Algunos Limits no están definidos; los Pods pueden consumir recursos sin límite y afectar a sus vecinos',
    ),
    _ => zh,
  };
  String get yamlTitle => _t('Pod 资源声明示例', 'Pod 資源宣告範例', 'Pod resource manifest example', 'Pod リソース定義の例', 'Ejemplo de manifiesto de recursos');
  String get copyYaml => _t('复制 YAML', '複製 YAML', 'Copy YAML', 'YAML をコピー', 'Copiar YAML');
  String get yamlHint => _t(
    '按当前 Requests / Limits / 副本数生成 Deployment 资源片段，镜像与端口请按实际业务调整',
    '按目前 Requests / Limits / 副本數產生 Deployment 資源片段，映像與連接埠請按實際業務調整',
    'Deployment snippet generated from current Requests / Limits / replicas — adjust image and ports for your workload',
    '現在の Requests / Limits / レプリカ数から Deployment リソース断片を生成します。イメージとポートは実際の業務に合わせて調整してください',
    'Fragmento de Deployment generado con Requests / Limits / réplicas; ajuste imagen y puertos a su carga',
  );
  String get referenceTitle => _t('K8s 资源规划参考', 'K8s 資源規劃參考', 'K8s resource planning reference', 'K8s リソース計画の参考', 'Referencia de planificación K8s');
  String get refItem => _t('项目', '項目', 'Item', '項目', 'Elemento');
  String get refAdvice => _t('建议值', '建議值', 'Recommendation', '推奨値', 'Recomendación');
  String get refNote => _t('说明', '說明', 'Notes', '説明', 'Notas');
  List<(String, String, String)> get referenceRows => <(String, String, String)>[
    (
      _t('单节点预留', '單節點預留', 'Per-node reservation', 'ノード予約', 'Reserva por nodo'),
      _t('CPU 10% 左右；内存 15%–20%', 'CPU 10% 左右；記憶體 15%–20%', 'CPU ~10%; memory 15–20%', 'CPU 約 10%、メモリ 15〜20%', 'CPU ~10%; memoria 15–20%'),
      _t('覆盖 OS、容器运行时、kubelet system-reserved / kube-reserved 与驱逐阈值，DaemonSet 单独扣除', '覆蓋 OS、容器執行環境、kubelet system-reserved / kube-reserved 與驅逐閾值，DaemonSet 單獨扣除', 'Covers OS, runtime, kubelet system/kube-reserved and eviction thresholds; DaemonSet is deducted separately', 'OS、コンテナランタイム、kubelet の system/kube-reserved と退避しきい値を含み、DaemonSet は別途差し引きます', 'Cubre SO, runtime, system/kube-reserved de kubelet y umbrales de desalojo; DaemonSet se resta aparte'),
    ),
    (
      _t('Requests / Limits', 'Requests / Limits', 'Requests / Limits', 'Requests / Limits', 'Requests / Limits'),
      _t('Requests ≈ 日常峰值；Limits = 1.5–2×', 'Requests ≈ 日常峰值；Limits = 1.5–2×', 'Requests ≈ normal peak; Limits = 1.5–2×', 'Requests ≈ 通常ピーク、Limits = 1.5〜2 倍', 'Requests ≈ pico normal; Limits = 1.5–2×'),
      _t('Requests 决定调度，Limits 决定突发上限；Requests 过小会导致节点超卖与 OOM/节流', 'Requests 決定調度，Limits 決定突發上限；Requests 過小會導致節點超賣與 OOM/節流', 'Requests drive scheduling, Limits cap bursts; too-small Requests cause oversell and OOM/throttling', 'Requests はスケジュール、Limits はバースト上限を決めます。Requests が小さいとオーバーコミットや OOM／スロットリングの原因になります', 'Requests define la programación y Limits los picos; Requests bajos causan sobreventa y OOM/throttling'),
    ),
    (
      _t('内存超卖', '記憶體超賣', 'Memory oversell', 'メモリ オーバーコミット', 'Sobreventa de memoria'),
      _t('≤ 1.2×，核心业务 1×', '≤ 1.2×，核心業務 1×', '≤ 1.2×, 1× for critical services', '≤ 1.2 倍、重要業務は 1 倍', '≤ 1.2×, 1× para servicios críticos'),
      _t('内存是不可压缩资源，超卖过高时节点内存压力会触发 OOMKill', '記憶體是不可壓縮資源，超賣過高時節點記憶體壓力會觸發 OOMKill', 'Memory is incompressible; high oversell triggers OOMKill under node pressure', 'メモリは圧縮できない資源で、過度なオーバーコミットは OOMKill を引き起こします', 'La memoria no se comprime; la sobreventa alta provoca OOMKill'),
    ),
    (
      _t('CPU 超卖', 'CPU 超賣', 'CPU oversell', 'CPU オーバーコミット', 'Sobreventa de CPU'),
      _t('2–4×（视峰谷特征）', '2–4×（視峰谷特徵）', '2–4× (depends on peaks)', '2〜4 倍（負荷特性による）', '2–4× (según picos)'),
      _t('CPU 可压缩（CFS 节流），但超卖过高会导致延迟升高与吞吐下降', 'CPU 可壓縮（CFS 節流），但超賣過高會導致延遲升高與吞吐下降', 'CPU is compressible (CFS throttling), but excessive oversell raises latency and cuts throughput', 'CPU は圧縮可能（CFS スロットリング）ですが、過度なオーバーコミットは遅延増加とスループット低下を招きます', 'La CPU se comprime (CFS), pero el exceso eleva la latencia y baja el rendimiento'),
    ),
    (
      _t('max-pods', 'max-pods', 'max-pods', 'max-pods', 'max-pods'),
      _t('≤ 64（Calico 默认 /26）', '≤ 64（Calico 預設 /26）', '≤ 64 (Calico default /26)', '≤ 64（Calico 既定 /26）', '≤ 64 (Calico /26 por defecto)'),
      _t('受 CNI IP 池、conntrack 表与 kubelet 上限（默认 110）共同限制', '受 CNI IP 池、conntrack 表與 kubelet 上限（預設 110）共同限制', 'Limited by CNI IP pool, conntrack table and kubelet cap (default 110)', 'CNI の IP プール、conntrack テーブル、kubelet 上限（既定 110）に制限されます', 'Limitado por el pool IP del CNI, conntrack y el tope de kubelet (110)'),
    ),
    (
      _t('Pod QoS', 'Pod QoS', 'Pod QoS', 'Pod QoS', 'Pod QoS'),
      _t('核心业务 Guaranteed', '核心業務 Guaranteed', 'Guaranteed for critical services', '重要業務は Guaranteed', 'Guaranteed para servicios críticos'),
      _t('Requests = Limits 的 Pod 为 Guaranteed，节点压力时最后被驱逐', 'Requests = Limits 的 Pod 為 Guaranteed，節點壓力時最後被驅逐', 'Pods with Requests = Limits are Guaranteed and evicted last under node pressure', 'Requests = Limits の Pod は Guaranteed で、ノード逼迫時に最後に退避されます', 'Pods con Requests = Limits son Guaranteed y se desalojan al final'),
    ),
    (
      _t('节点冗余', '節點備援', 'Node redundancy', 'ノード冗長性', 'Redundancia de nodos'),
      _t('至少 N+1（生产建议 N+2）', '至少 N+1（生產建議 N+2）', 'At least N+1 (N+2 for production)', '最低 N+1（本番は N+2 推奨）', 'Al menos N+1 (N+2 en producción)'),
      _t('预留故障冗余，避免单节点故障时目标副本无法全部调度', '預留故障備援，避免單節點故障時目標副本無法全部調度', 'Keep spare capacity so replicas can reschedule after a node failure', '障害時の再スケジュール余力を確保し、ノード障害時もレプリカを維持します', 'Mantiene capacidad para reprogramar réplicas tras un fallo'),
    ),
  ];
  String get notesTitle => _t('计算说明', '計算說明', 'Calculation notes', '計算の説明', 'Notas de cálculo');
  List<String> get calculationNotes => <String>[
    _t('单节点可调度 CPU = CPU 核数 × (1 − CPU 预留比例) − DaemonSet 预留 CPU；内存同理', '單節點可調度 CPU = CPU 核數 × (1 − CPU 預留比例) − DaemonSet 預留 CPU；記憶體同理', 'Schedulable CPU per node = cores × (1 − CPU reserve) − DaemonSet CPU; same for memory', 'ノードあたり利用可能 CPU = コア数 × (1 − CPU 予約率) − DaemonSet CPU（メモリも同様）', 'CPU programable por nodo = núcleos × (1 − reserva CPU) − CPU DaemonSet; igual para memoria'),
    _t('单节点 Pod 数 = min(floor(可调度 CPU ÷ Requests CPU), floor(可调度内存 ÷ Requests 内存), max-pods)，并列时按 CPU、内存优先展示瓶颈', '單節點 Pod 數 = min(floor(可調度 CPU ÷ Requests CPU), floor(可調度記憶體 ÷ Requests 記憶體), max-pods)，並列時按 CPU、記憶體優先顯示瓶頸', 'Pods per node = min(floor(usable CPU ÷ Requests CPU), floor(usable memory ÷ Requests memory), max-pods); ties prefer CPU/memory', 'ノードあたり Pod 数 = min(floor(利用可能 CPU ÷ Requests CPU), floor(利用可能メモリ ÷ Requests メモリ), max-pods)。同値時は CPU／メモリを優先表示', 'Pods por nodo = min(floor(CPU útil ÷ Requests CPU), floor(memoria útil ÷ Requests memoria), max-pods); en empate se prefiere CPU/memoria'),
    _t('最少节点数 = ceil(目标 Pod 数 ÷ 单节点可调度 Pod 数)，建议节点数 = 最少节点数 + 冗余节点数', '最少節點數 = ceil(目標 Pod 數 ÷ 單節點可調度 Pod 數)，建議節點數 = 最少節點數 + 備援節點數', 'Min nodes = ceil(target Pods ÷ Pods per node); recommended = min + spare nodes', '最小ノード数 = ceil(目標 Pod 数 ÷ ノードあたり Pod 数)、推奨ノード数 = 最小 + 予備ノード数', 'Nodos mínimos = ceil(Pods objetivo ÷ Pods por nodo); recomendado = mínimos + reserva'),
    _t('超卖比 = Limits ÷ Requests；Requests = Limits（且四者均设置）时 QoS 为 Guaranteed，否则为 Burstable', '超賣比 = Limits ÷ Requests；Requests = Limits（且四者均設定）時 QoS 為 Guaranteed，否則為 Burstable', 'Oversell = Limits ÷ Requests; QoS is Guaranteed when all four are set and Requests = Limits, else Burstable', 'オーバーコミット比 = Limits ÷ Requests。4 項目すべて設定され Requests = Limits なら QoS は Guaranteed、それ以外は Burstable', 'Sobreventa = Limits ÷ Requests; QoS es Guaranteed si los cuatro están definidos y Requests = Limits, si no Burstable'),
    _t('利用率按当前工作节点数的可用资源计算，未计入节点故障后的重调度余量与其他系统组件开销', '使用率按目前工作節點數的可用資源計算，未計入節點故障後的重新調度餘量與其他系統元件開銷', 'Utilization uses current worker nodes; rescheduling headroom after failures and system components are not included', '使用率は現在のワーカーノード資源で算出し、障害後の再スケジュール余力や他システムコンポーネントの負荷は含みません', 'La utilización usa los nodos actuales; no incluye margen de reprogramación ni otros componentes del sistema'),
  ];
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
}

K8sResourceStrings get k8sS => K8sResourceStrings.of(appLanguage);
