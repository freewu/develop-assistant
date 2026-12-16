import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'tc_rules.dart';

abstract class TcRulesStrings {
  const TcRulesStrings();

  static TcRulesStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get banner;
  String get dev;
  String get devHint;
  String get mode;
  String modeName(TcMode mode);
  String get direction;
  String directionName(TcDirection direction);
  String get ifbDev;
  String get presets;
  String presetName(TcPresetId id);
  String get total;
  String get rate;
  String get ceil;
  String get burst;
  String get latency;
  String get classId;
  String get defaultClass;
  String get prio;
  String get handle;
  String get sfq;
  String get filterKind;
  String filterName(TcFilterKind kind);
  String get filterPort;
  String get filterIp;
  String get filterProto;
  String get delay;
  String get jitter;
  String get loss;
  String get duplicate;
  String get corrupt;
  String get reorder;
  String get gap;
  String get netemLimit;
  String unitName(TcRateUnit unit);
  String get optional;
  String get sectionAdd;
  String get sectionView;
  String get sectionClear;
  String get sectionScript;
  String get copy;
  String get copied;
  String error(String code);
  String warning(String code);
}

TcRulesStrings get tcs => TcRulesStrings.of(appLanguage);

class _ZhHans extends TcRulesStrings {
  const _ZhHans();
  @override
  String get banner => '配置网卡、模式与限速参数，实时生成 tc qdisc / class / filter 指令与可执行脚本。';
  @override
  String get dev => '网卡设备';
  @override
  String get devHint => '如 eth0';
  @override
  String get mode => '模式';
  @override
  String modeName(TcMode mode) => switch (mode) {
    TcMode.htb => 'HTB 分层限速',
    TcMode.tbf => 'TBF 令牌桶',
    TcMode.netem => 'Netem 延迟/丢包模拟',
  };
  @override
  String get direction => '方向';
  @override
  String directionName(TcDirection direction) => switch (direction) {
    TcDirection.egress => '出站 (egress)',
    TcDirection.ingress => '入站 (ingress 需 ifb)',
  };
  @override
  String get ifbDev => 'ifb 设备';
  @override
  String get presets => '场景示例';
  @override
  String presetName(TcPresetId id) => switch (id) {
    TcPresetId.total10m => '整卡限速 10Mbit',
    TcPresetId.port80 => '80 端口限速 2Mbit',
    TcPresetId.ingress5m => '入站限速 5Mbit',
    TcPresetId.mobile4g => '4G 弱网 (100ms/1%)',
    TcPresetId.weakNet => '极端弱网 (200ms/5%)',
    TcPresetId.tbf1m => 'TBF 令牌桶 1Mbit',
  };
  @override
  String get total => '根类总速率';
  @override
  String get rate => '限速速率';
  @override
  String get ceil => '最高速率 (ceil)';
  @override
  String get burst => 'burst (kb)';
  @override
  String get latency => 'latency (ms)';
  @override
  String get classId => '限速类 ID';
  @override
  String get defaultClass => '默认类 ID';
  @override
  String get prio => '优先级 (prio)';
  @override
  String get handle => 'qdisc handle';
  @override
  String get sfq => '为每个类挂 sfq 队列';
  @override
  String get filterKind => '分流方式';
  @override
  String filterName(TcFilterKind kind) => switch (kind) {
    TcFilterKind.none => '不区分（整卡）',
    TcFilterKind.port => '按端口',
    TcFilterKind.ip => '按目标 IP',
    TcFilterKind.proto => '按协议',
  };
  @override
  String get filterPort => '端口';
  @override
  String get filterIp => '目标 IP / CIDR';
  @override
  String get filterProto => '协议';
  @override
  String get delay => '延迟 (ms)';
  @override
  String get jitter => '抖动 (ms)';
  @override
  String get loss => '丢包率 (%)';
  @override
  String get duplicate => '重复率 (%)';
  @override
  String get corrupt => '损坏率 (%)';
  @override
  String get reorder => '乱序率 (%)';
  @override
  String get gap => '乱序间隔';
  @override
  String get netemLimit => '队列上限 limit';
  @override
  String unitName(TcRateUnit unit) => unit.name;
  @override
  String get optional => '留空使用默认值';
  @override
  String get sectionAdd => '添加规则';
  @override
  String get sectionView => '查看统计';
  @override
  String get sectionClear => '清除规则';
  @override
  String get sectionScript => '完整脚本';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制到剪贴板';
  @override
  String error(String code) => switch (code) {
    'dev' => '网卡设备不能为空',
    'dev-format' => '网卡设备名称只能包含字母、数字和 _.-:@ 等字符',
    'ifb' => '入站方向需要填写 ifb 设备名',
    'rate' => '请填写大于 0 的速率数字',
    'ceil' => '最高速率必须是大于 0 的数字',
    'total' => '总速率必须是大于 0 的数字',
    'rate-total' => '限速速率不能大于根类总速率',
    'burst' => 'burst 必须是大于 0 的数字',
    'latency' => 'latency 必须是大于 0 的数字',
    'netem-empty' => '至少填写一项延迟、丢包、重复、损坏或乱序参数',
    'delay' => '延迟必须是大于 0 的数字',
    'jitter-needs-delay' => '填写抖动前必须先填写延迟',
    'jitter' => '抖动必须是数字',
    'loss' => '丢包率需为 0~100 的数字',
    'duplicate' => '重复率需为 0~100 的数字',
    'corrupt' => '损坏率需为 0~100 的数字',
    'reorder' => '乱序率需为 0~100 的数字',
    'netem-limit' => '队列上限必须是数字',
    'gap' => '乱序间隔必须是数字',
    'class-id' => '限速类 ID 需为 2~9999 的整数（1 保留给根类）',
    'default-class' => '默认类 ID 需为 2~9999 的整数',
    'default-equals-class' => '默认类 ID 不能与限速类 ID 相同',
    'filter-port' => '端口需为 1~65535 的整数',
    'filter-proto' => '请选择有效的协议',
    'filter-ip' => '目标 IP 需为有效的 IPv4 地址（可带 /前缀）',
    'prio' => '优先级需为非负整数',
    _ => code,
  };
  @override
  String warning(String code) => switch (code) {
    'need-root' => '以下命令需要 root 权限执行（可加 sudo）。',
    'whole-dev' => '此模式作用于整张网卡，不保留其他类与分流规则。',
    'ifb-note' => '入站限速依赖 ifb 虚拟网卡，需内核支持 ifb 模块。',
    'htb-class-only' => 'HTB 分流只作用于新建的限速类，默认类仍走其余带宽。',
    'not-persist' => 'tc 规则重启后失效，如需持久化请写入开机脚本。',
    _ => code,
  };
}

class _ZhHant extends TcRulesStrings {
  const _ZhHant();
  @override
  String get banner => '設定網卡、模式與限速參數，即時產生 tc qdisc / class / filter 指令與可執行腳本。';
  @override
  String get dev => '網卡裝置';
  @override
  String get devHint => '如 eth0';
  @override
  String get mode => '模式';
  @override
  String modeName(TcMode mode) => switch (mode) {
    TcMode.htb => 'HTB 分層限速',
    TcMode.tbf => 'TBF 令牌桶',
    TcMode.netem => 'Netem 延遲/丟包模擬',
  };
  @override
  String get direction => '方向';
  @override
  String directionName(TcDirection direction) => switch (direction) {
    TcDirection.egress => '出站 (egress)',
    TcDirection.ingress => '入站 (ingress 需 ifb)',
  };
  @override
  String get ifbDev => 'ifb 裝置';
  @override
  String get presets => '場景範例';
  @override
  String presetName(TcPresetId id) => switch (id) {
    TcPresetId.total10m => '整卡限速 10Mbit',
    TcPresetId.port80 => '80 埠限速 2Mbit',
    TcPresetId.ingress5m => '入站限速 5Mbit',
    TcPresetId.mobile4g => '4G 弱網 (100ms/1%)',
    TcPresetId.weakNet => '極端弱網 (200ms/5%)',
    TcPresetId.tbf1m => 'TBF 令牌桶 1Mbit',
  };
  @override
  String get total => '根類總速率';
  @override
  String get rate => '限速速率';
  @override
  String get ceil => '最高速率 (ceil)';
  @override
  String get burst => 'burst (kb)';
  @override
  String get latency => 'latency (ms)';
  @override
  String get classId => '限速類 ID';
  @override
  String get defaultClass => '預設類 ID';
  @override
  String get prio => '優先級 (prio)';
  @override
  String get handle => 'qdisc handle';
  @override
  String get sfq => '為每個類掛 sfq 佇列';
  @override
  String get filterKind => '分流方式';
  @override
  String filterName(TcFilterKind kind) => switch (kind) {
    TcFilterKind.none => '不區分（整卡）',
    TcFilterKind.port => '按埠',
    TcFilterKind.ip => '按目標 IP',
    TcFilterKind.proto => '按協定',
  };
  @override
  String get filterPort => '埠';
  @override
  String get filterIp => '目標 IP / CIDR';
  @override
  String get filterProto => '協定';
  @override
  String get delay => '延遲 (ms)';
  @override
  String get jitter => '抖動 (ms)';
  @override
  String get loss => '丟包率 (%)';
  @override
  String get duplicate => '重複率 (%)';
  @override
  String get corrupt => '損壞率 (%)';
  @override
  String get reorder => '亂序率 (%)';
  @override
  String get gap => '亂序間隔';
  @override
  String get netemLimit => '佇列上限 limit';
  @override
  String unitName(TcRateUnit unit) => unit.name;
  @override
  String get optional => '留空使用預設值';
  @override
  String get sectionAdd => '新增規則';
  @override
  String get sectionView => '查看統計';
  @override
  String get sectionClear => '清除規則';
  @override
  String get sectionScript => '完整腳本';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製到剪貼簿';
  @override
  String error(String code) => switch (code) {
    'dev' => '網卡裝置不能為空',
    'dev-format' => '網卡裝置名稱只能包含字母、數字和 _.-:@ 等字元',
    'ifb' => '入站方向需要填寫 ifb 裝置名',
    'rate' => '請填寫大於 0 的速率數字',
    'ceil' => '最高速率必須是大於 0 的數字',
    'total' => '總速率必須是大於 0 的數字',
    'rate-total' => '限速速率不能大於根類總速率',
    'burst' => 'burst 必須是大於 0 的數字',
    'latency' => 'latency 必須是大於 0 的數字',
    'netem-empty' => '至少填寫一項延遲、丟包、重複、損壞或亂序參數',
    'delay' => '延遲必須是大於 0 的數字',
    'jitter-needs-delay' => '填寫抖動前必須先填寫延遲',
    'jitter' => '抖動必須是數字',
    'loss' => '丟包率需為 0~100 的數字',
    'duplicate' => '重複率需為 0~100 的數字',
    'corrupt' => '損壞率需為 0~100 的數字',
    'reorder' => '亂序率需為 0~100 的數字',
    'netem-limit' => '佇列上限必須是數字',
    'gap' => '亂序間隔必須是數字',
    'class-id' => '限速類 ID 需為 2~9999 的整數（1 保留給根類）',
    'default-class' => '預設類 ID 需為 2~9999 的整數',
    'default-equals-class' => '預設類 ID 不能與限速類 ID 相同',
    'filter-port' => '埠需為 1~65535 的整數',
    'filter-proto' => '請選擇有效的協定',
    'filter-ip' => '目標 IP 需為有效的 IPv4 位址（可帶 /前綴）',
    'prio' => '優先級需為非負整數',
    _ => code,
  };
  @override
  String warning(String code) => switch (code) {
    'need-root' => '以下命令需要 root 權限執行（可加 sudo）。',
    'whole-dev' => '此模式作用於整張網卡，不保留其他類與分流規則。',
    'ifb-note' => '入站限速依賴 ifb 虛擬網卡，需核心支援 ifb 模組。',
    'htb-class-only' => 'HTB 分流只作用於新建立的限速類，預設類仍走其餘頻寬。',
    'not-persist' => 'tc 規則重啟後失效，如需持久化請寫入開機腳本。',
    _ => code,
  };
}

class _En extends TcRulesStrings {
  const _En();
  @override
  String get banner =>
      'Configure the interface, mode and shaping parameters to generate tc qdisc / class / filter commands and a runnable script live.';
  @override
  String get dev => 'Network interface';
  @override
  String get devHint => 'e.g. eth0';
  @override
  String get mode => 'Mode';
  @override
  String modeName(TcMode mode) => switch (mode) {
    TcMode.htb => 'HTB hierarchy shaping',
    TcMode.tbf => 'TBF token bucket',
    TcMode.netem => 'Netem delay/loss simulation',
  };
  @override
  String get direction => 'Direction';
  @override
  String directionName(TcDirection direction) => switch (direction) {
    TcDirection.egress => 'Egress',
    TcDirection.ingress => 'Ingress (needs ifb)',
  };
  @override
  String get ifbDev => 'ifb device';
  @override
  String get presets => 'Example presets';
  @override
  String presetName(TcPresetId id) => switch (id) {
    TcPresetId.total10m => 'Whole interface 10Mbit',
    TcPresetId.port80 => 'Port 80 shaped to 2Mbit',
    TcPresetId.ingress5m => 'Ingress 5Mbit',
    TcPresetId.mobile4g => '4G weak network (100ms/1%)',
    TcPresetId.weakNet => 'Extreme weak network (200ms/5%)',
    TcPresetId.tbf1m => 'TBF token bucket 1Mbit',
  };
  @override
  String get total => 'Root total rate';
  @override
  String get rate => 'Shaped rate';
  @override
  String get ceil => 'Ceiling (ceil)';
  @override
  String get burst => 'burst (kb)';
  @override
  String get latency => 'latency (ms)';
  @override
  String get classId => 'Shaped class ID';
  @override
  String get defaultClass => 'Default class ID';
  @override
  String get prio => 'Priority (prio)';
  @override
  String get handle => 'qdisc handle';
  @override
  String get sfq => 'Attach sfq queue to each class';
  @override
  String get filterKind => 'Classification';
  @override
  String filterName(TcFilterKind kind) => switch (kind) {
    TcFilterKind.none => 'None (whole interface)',
    TcFilterKind.port => 'By port',
    TcFilterKind.ip => 'By destination IP',
    TcFilterKind.proto => 'By protocol',
  };
  @override
  String get filterPort => 'Port';
  @override
  String get filterIp => 'Destination IP / CIDR';
  @override
  String get filterProto => 'Protocol';
  @override
  String get delay => 'Delay (ms)';
  @override
  String get jitter => 'Jitter (ms)';
  @override
  String get loss => 'Loss (%)';
  @override
  String get duplicate => 'Duplicate (%)';
  @override
  String get corrupt => 'Corrupt (%)';
  @override
  String get reorder => 'Reorder (%)';
  @override
  String get gap => 'Reorder gap';
  @override
  String get netemLimit => 'Queue limit';
  @override
  String unitName(TcRateUnit unit) => unit.name;
  @override
  String get optional => 'Blank uses the default';
  @override
  String get sectionAdd => 'Add rules';
  @override
  String get sectionView => 'Show stats';
  @override
  String get sectionClear => 'Clear rules';
  @override
  String get sectionScript => 'Full script';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied to clipboard';
  @override
  String error(String code) => switch (code) {
    'dev' => 'Network interface is required',
    'dev-format' => 'Interface name may only contain letters, digits and _.-:@',
    'ifb' => 'Ingress requires an ifb device name',
    'rate' => 'Rate must be a number greater than 0',
    'ceil' => 'Ceiling must be a number greater than 0',
    'total' => 'Total rate must be a number greater than 0',
    'rate-total' => 'Shaped rate cannot exceed the root total rate',
    'burst' => 'burst must be a number greater than 0',
    'latency' => 'latency must be a number greater than 0',
    'netem-empty' =>
      'Set at least one of delay, loss, duplicate, corrupt or reorder',
    'delay' => 'Delay must be a number greater than 0',
    'jitter-needs-delay' => 'Jitter requires a delay value',
    'jitter' => 'Jitter must be a number',
    'loss' => 'Loss must be a number between 0 and 100',
    'duplicate' => 'Duplicate must be a number between 0 and 100',
    'corrupt' => 'Corrupt must be a number between 0 and 100',
    'reorder' => 'Reorder must be a number between 0 and 100',
    'netem-limit' => 'Queue limit must be a number',
    'gap' => 'Reorder gap must be a number',
    'class-id' => 'Shaped class ID must be an integer from 2 to 9999',
    'default-class' => 'Default class ID must be an integer from 2 to 9999',
    'default-equals-class' =>
      'Default class ID cannot equal the shaped class ID',
    'filter-port' => 'Port must be an integer from 1 to 65535',
    'filter-proto' => 'Select a valid protocol',
    'filter-ip' =>
      'Destination IP must be a valid IPv4 address (optional /prefix)',
    'prio' => 'Priority must be a non-negative integer',
    _ => code,
  };
  @override
  String warning(String code) => switch (code) {
    'need-root' => 'These commands require root privileges (prefix with sudo).',
    'whole-dev' =>
      'This mode applies to the whole interface and has no per-class rules.',
    'ifb-note' =>
      'Ingress shaping requires an ifb virtual device and kernel support.',
    'htb-class-only' =>
      'HTB only shapes the new class; default class traffic keeps the rest.',
    'not-persist' => 'tc rules are lost after reboot; add them to a startup script to persist.',
    _ => code,
  };
}

class _Ja extends TcRulesStrings {
  const _Ja();
  @override
  String get banner =>
      'NIC・モード・帯域制御パラメータを設定し、tc qdisc / class / filter コマンドと実行可能スクリプトをリアルタイム生成します。';
  @override
  String get dev => 'ネットワークデバイス';
  @override
  String get devHint => '例: eth0';
  @override
  String get mode => 'モード';
  @override
  String modeName(TcMode mode) => switch (mode) {
    TcMode.htb => 'HTB 階層型帯域制御',
    TcMode.tbf => 'TBF トークンバケット',
    TcMode.netem => 'Netem 遅延/ロス模擬',
  };
  @override
  String get direction => '方向';
  @override
  String directionName(TcDirection direction) => switch (direction) {
    TcDirection.egress => '出力 (egress)',
    TcDirection.ingress => '入力 (ingress は ifb が必要)',
  };
  @override
  String get ifbDev => 'ifb デバイス';
  @override
  String get presets => 'シナリオ例';
  @override
  String presetName(TcPresetId id) => switch (id) {
    TcPresetId.total10m => 'NIC 全体 10Mbit',
    TcPresetId.port80 => 'ポート 80 を 2Mbit に制限',
    TcPresetId.ingress5m => '入力 5Mbit',
    TcPresetId.mobile4g => '4G 弱回線 (100ms/1%)',
    TcPresetId.weakNet => '極端な弱回線 (200ms/5%)',
    TcPresetId.tbf1m => 'TBF トークンバケット 1Mbit',
  };
  @override
  String get total => 'ルート総レート';
  @override
  String get rate => '制限レート';
  @override
  String get ceil => '上限レート (ceil)';
  @override
  String get burst => 'burst (kb)';
  @override
  String get latency => 'latency (ms)';
  @override
  String get classId => '制限クラス ID';
  @override
  String get defaultClass => 'デフォルトクラス ID';
  @override
  String get prio => '優先度 (prio)';
  @override
  String get handle => 'qdisc handle';
  @override
  String get sfq => '各クラスに sfq キューを付ける';
  @override
  String get filterKind => '振り分け方法';
  @override
  String filterName(TcFilterKind kind) => switch (kind) {
    TcFilterKind.none => 'なし（NIC 全体）',
    TcFilterKind.port => 'ポート指定',
    TcFilterKind.ip => '宛先 IP 指定',
    TcFilterKind.proto => 'プロトコル指定',
  };
  @override
  String get filterPort => 'ポート';
  @override
  String get filterIp => '宛先 IP / CIDR';
  @override
  String get filterProto => 'プロトコル';
  @override
  String get delay => '遅延 (ms)';
  @override
  String get jitter => 'ジッター (ms)';
  @override
  String get loss => 'ロス率 (%)';
  @override
  String get duplicate => '重複率 (%)';
  @override
  String get corrupt => '破損率 (%)';
  @override
  String get reorder => '順序逆転率 (%)';
  @override
  String get gap => '順序逆転間隔';
  @override
  String get netemLimit => 'キュー上限 limit';
  @override
  String unitName(TcRateUnit unit) => unit.name;
  @override
  String get optional => '空欄はデフォルト値';
  @override
  String get sectionAdd => 'ルール追加';
  @override
  String get sectionView => '統計表示';
  @override
  String get sectionClear => 'ルール削除';
  @override
  String get sectionScript => '完全スクリプト';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'クリップボードにコピーしました';
  @override
  String error(String code) => switch (code) {
    'dev' => 'ネットワークデバイスは必須です',
    'dev-format' => 'デバイス名は英数字と _.-:@ のみ使用できます',
    'ifb' => '入力方向には ifb デバイス名が必要です',
    'rate' => 'レートは 0 より大きい数値を入力してください',
    'ceil' => '上限レートは 0 より大きい数値を入力してください',
    'total' => '総レートは 0 より大きい数値を入力してください',
    'rate-total' => '制限レートはルート総レートを超えられません',
    'burst' => 'burst は 0 より大きい数値を入力してください',
    'latency' => 'latency は 0 より大きい数値を入力してください',
    'netem-empty' => '遅延・ロス・重複・破損・順序逆転のいずれかを入力してください',
    'delay' => '遅延は 0 より大きい数値を入力してください',
    'jitter-needs-delay' => 'ジッターを入力するには遅延が必要です',
    'jitter' => 'ジッターは数値で入力してください',
    'loss' => 'ロス率は 0〜100 の数値で入力してください',
    'duplicate' => '重複率は 0〜100 の数値で入力してください',
    'corrupt' => '破損率は 0〜100 の数値で入力してください',
    'reorder' => '順序逆転率は 0〜100 の数値で入力してください',
    'netem-limit' => 'キュー上限は数値で入力してください',
    'gap' => '順序逆転間隔は数値で入力してください',
    'class-id' => '制限クラス ID は 2〜9999 の整数で入力してください',
    'default-class' => 'デフォルトクラス ID は 2〜9999 の整数で入力してください',
    'default-equals-class' => 'デフォルトクラス ID は制限クラス ID と別にしてください',
    'filter-port' => 'ポートは 1〜65535 の整数で入力してください',
    'filter-proto' => '有効なプロトコルを選択してください',
    'filter-ip' => '宛先 IP は有効な IPv4 アドレスで入力してください（/prefix 可）',
    'prio' => '優先度は 0 以上の整数で入力してください',
    _ => code,
  };
  @override
  String warning(String code) => switch (code) {
    'need-root' => '以下のコマンドは root 権限が必要です（sudo を付けて実行）。',
    'whole-dev' => 'このモードは NIC 全体に適用され、個別クラスや振り分けは保持されません。',
    'ifb-note' => '入力方向の制御は ifb 仮想デバイスとカーネルサポートが必要です。',
    'htb-class-only' => 'HTB の振り分けは新規の制限クラスのみが対象で、デフォルトクラスは残りの帯域を使います。',
    'not-persist' => 'tc ルールは再起動で失われます。永続化するには起動スクリプトに追記してください。',
    _ => code,
  };
}

class _Es extends TcRulesStrings {
  const _Es();
  @override
  String get banner =>
      'Configura la interfaz, el modo y los parámetros para generar comandos tc qdisc / class / filter y un script ejecutable al instante.';
  @override
  String get dev => 'Interfaz de red';
  @override
  String get devHint => 'p. ej. eth0';
  @override
  String get mode => 'Modo';
  @override
  String modeName(TcMode mode) => switch (mode) {
    TcMode.htb => 'HTB jerárquico',
    TcMode.tbf => 'TBF token bucket',
    TcMode.netem => 'Netem retardo/pérdida',
  };
  @override
  String get direction => 'Dirección';
  @override
  String directionName(TcDirection direction) => switch (direction) {
    TcDirection.egress => 'Salida (egress)',
    TcDirection.ingress => 'Entrada (ingress requiere ifb)',
  };
  @override
  String get ifbDev => 'Dispositivo ifb';
  @override
  String get presets => 'Escenarios de ejemplo';
  @override
  String presetName(TcPresetId id) => switch (id) {
    TcPresetId.total10m => 'Interfaz completa 10Mbit',
    TcPresetId.port80 => 'Puerto 80 limitado a 2Mbit',
    TcPresetId.ingress5m => 'Entrada 5Mbit',
    TcPresetId.mobile4g => 'Red 4G débil (100ms/1%)',
    TcPresetId.weakNet => 'Red muy débil (200ms/5%)',
    TcPresetId.tbf1m => 'TBF token bucket 1Mbit',
  };
  @override
  String get total => 'Tasa total raíz';
  @override
  String get rate => 'Tasa limitada';
  @override
  String get ceil => 'Techo (ceil)';
  @override
  String get burst => 'burst (kb)';
  @override
  String get latency => 'latency (ms)';
  @override
  String get classId => 'ID de clase limitada';
  @override
  String get defaultClass => 'ID de clase por defecto';
  @override
  String get prio => 'Prioridad (prio)';
  @override
  String get handle => 'qdisc handle';
  @override
  String get sfq => 'Añadir cola sfq a cada clase';
  @override
  String get filterKind => 'Clasificación';
  @override
  String filterName(TcFilterKind kind) => switch (kind) {
    TcFilterKind.none => 'Ninguna (toda la interfaz)',
    TcFilterKind.port => 'Por puerto',
    TcFilterKind.ip => 'Por IP destino',
    TcFilterKind.proto => 'Por protocolo',
  };
  @override
  String get filterPort => 'Puerto';
  @override
  String get filterIp => 'IP destino / CIDR';
  @override
  String get filterProto => 'Protocolo';
  @override
  String get delay => 'Retardo (ms)';
  @override
  String get jitter => 'Jitter (ms)';
  @override
  String get loss => 'Pérdida (%)';
  @override
  String get duplicate => 'Duplicado (%)';
  @override
  String get corrupt => 'Corrupción (%)';
  @override
  String get reorder => 'Reordenamiento (%)';
  @override
  String get gap => 'Intervalo de reorden';
  @override
  String get netemLimit => 'Límite de cola';
  @override
  String unitName(TcRateUnit unit) => unit.name;
  @override
  String get optional => 'Vacío usa el valor por defecto';
  @override
  String get sectionAdd => 'Añadir reglas';
  @override
  String get sectionView => 'Ver estadísticas';
  @override
  String get sectionClear => 'Limpiar reglas';
  @override
  String get sectionScript => 'Script completo';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado al portapapeles';
  @override
  String error(String code) => switch (code) {
    'dev' => 'La interfaz de red es obligatoria',
    'dev-format' =>
      'El nombre de la interfaz solo admite letras, dígitos y _.-:@',
    'ifb' => 'La dirección de entrada requiere un dispositivo ifb',
    'rate' => 'La tasa debe ser un número mayor que 0',
    'ceil' => 'El techo debe ser un número mayor que 0',
    'total' => 'La tasa total debe ser un número mayor que 0',
    'rate-total' => 'La tasa limitada no puede superar la tasa total raíz',
    'burst' => 'burst debe ser un número mayor que 0',
    'latency' => 'latency debe ser un número mayor que 0',
    'netem-empty' =>
      'Indica al menos retardo, pérdida, duplicado, corrupción o reorden',
    'delay' => 'El retardo debe ser un número mayor que 0',
    'jitter-needs-delay' => 'El jitter requiere un valor de retardo',
    'jitter' => 'El jitter debe ser un número',
    'loss' => 'La pérdida debe ser un número entre 0 y 100',
    'duplicate' => 'El duplicado debe ser un número entre 0 y 100',
    'corrupt' => 'La corrupción debe ser un número entre 0 y 100',
    'reorder' => 'El reorden debe ser un número entre 0 y 100',
    'netem-limit' => 'El límite de cola debe ser un número',
    'gap' => 'El intervalo de reorden debe ser un número',
    'class-id' => 'El ID de clase debe ser un entero entre 2 y 9999',
    'default-class' =>
      'El ID de clase por defecto debe ser un entero entre 2 y 9999',
    'default-equals-class' =>
      'El ID por defecto no puede igualar al ID de clase limitada',
    'filter-port' => 'El puerto debe ser un entero entre 1 y 65535',
    'filter-proto' => 'Selecciona un protocolo válido',
    'filter-ip' =>
      'La IP destino debe ser una IPv4 válida (con /prefijo opcional)',
    'prio' => 'La prioridad debe ser un entero no negativo',
    _ => code,
  };
  @override
  String warning(String code) => switch (code) {
    'need-root' => 'Estos comandos requieren privilegios de root (usa sudo).',
    'whole-dev' =>
      'Este modo se aplica a toda la interfaz y no conserva clases ni filtros.',
    'ifb-note' => 'La limitación de entrada requiere un dispositivo ifb y soporte del kernel.',
    'htb-class-only' => 'HTB solo limita la nueva clase; el tráfico de la clase por defecto usa el resto.',
    'not-persist' => 'Las reglas tc se pierden al reiniciar; añádelas a un script de inicio para persistir.',
    _ => code,
  };
}
