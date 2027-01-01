import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'bond_bridge_vlan_generator_core.dart';
import 'bond_bridge_vlan_generator_lang.dart';

const Map<String, List<String>> _partA = <String, List<String>>{
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Ajustes predefinidos'],
  '双网卡 LACP Bond': <String>[
    '雙網卡 LACP Bond',
    'Dual-NIC LACP bond',
    'デュアル NIC LACP Bond',
    'Bond LACP de doble NIC',
  ],
  'eth0 + eth1 组成 bond0（802.3ad），静态 IP': <String>[
    'eth0 + eth1 組成 bond0（802.3ad），靜態 IP',
    'eth0 + eth1 in bond0 (802.3ad), static IP',
    'eth0 + eth1 を bond0（802.3ad）にし、静的 IP を設定',
    'eth0 + eth1 en bond0 (802.3ad), IP estática',
  ],
  '主备 Bond 模式': <String>[
    '主備 Bond 模式',
    'Active-backup bond',
    'アクティブ／バックアップ Bond モード',
    'Modo Bond activo-respaldo',
  ],
  'active-backup 主备链路，DHCP 获取地址': <String>[
    'active-backup 主備鏈路，DHCP 取得位址',
    'active-backup link with DHCP',
    'active-backup の主備リンクで DHCP 取得',
    'Enlace activo-respaldo con DHCP',
  ],
  'Bond + 多 VLAN': <String>[
    'Bond + 多 VLAN',
    'Bond with multiple VLANs',
    'Bond + 複数 VLAN',
    'Bond con varias VLAN',
  ],
  'bond0 承载 VLAN 100 / 200 两个业务网段': <String>[
    'bond0 承載 VLAN 100 / 200 兩個業務網段',
    'bond0 carries VLAN 100 / 200 subnets',
    'bond0 に VLAN 100 / 200 の業務サブネットを収容',
    'bond0 transporta las VLAN 100 / 200',
  ],
  'Bond 桥接 KVM': <String>[
    'Bond 橋接 KVM',
    'Bond bridged for KVM',
    'KVM 向け Bond ブリッジ',
    'Bond con puente para KVM',
  ],
  'bond0 作为 br0 成员，br0 承载 IP 供虚拟机桥接': <String>[
    'bond0 作為 br0 成員，br0 承載 IP 供虛擬機橋接',
    'bond0 as a br0 member; br0 holds the IP for VM bridging',
    'bond0 を br0 のメンバーにし、br0 が IP を保持して VM をブリッジ',
    'bond0 como miembro de br0 y br0 con la IP para máquinas virtuales',
  ],
  '单网卡多 VLAN': <String>[
    '單網卡多 VLAN',
    'Single NIC with VLANs',
    '単一 NIC で複数 VLAN',
    'Una NIC con varias VLAN',
  ],
  'eth0 作为 trunk，创建 VLAN 10 / 20': <String>[
    'eth0 作為 trunk，建立 VLAN 10 / 20',
    'eth0 as trunk with VLAN 10 / 20',
    'eth0 をトランクとして VLAN 10 / 20 を作成',
    'eth0 como trunk con VLAN 10 / 20',
  ],
  '双网卡网桥': <String>[
    '雙網卡橋接',
    'Dual-NIC bridge',
    'デュアル NIC ブリッジ',
    'Puente de doble NIC',
  ],
  'eth0 + eth1 桥接到 br0，DHCP 获取地址': <String>[
    'eth0 + eth1 橋接到 br0，DHCP 取得位址',
    'eth0 + eth1 bridged to br0 with DHCP',
    'eth0 + eth1 を br0 にブリッジし DHCP 取得',
    'eth0 + eth1 en puente br0 con DHCP',
  ],
  '物理网卡': <String>['實體網卡', 'Physical NICs', '物理 NIC', 'NIC físicas'],
  '网卡名称列表（逗号或空格分隔）': <String>[
    '網卡名稱列表（逗號或空格分隔）',
    'NIC names (comma or space separated)',
    'NIC 名の一覧（カンマまたは空白区切り）',
    'Nombres de NIC (separados por coma o espacio)',
  ],
  '用 ip -br link 查看实际网卡名（可能是 ens33、enp3s0、eno1 等），按实际名称填写；这些网卡会在 Bond 从网卡、Bridge 成员端口和 VLAN 父接口中被选择。':
      <String>[
        '用 ip -br link 查看實際網卡名稱（可能是 ens33、enp3s0、eno1 等），按實際名稱填寫；這些網卡會在 Bond 從網卡、Bridge 成員埠和 VLAN 父介面中被選擇。',
        'Use ip -br link to find real NIC names (ens33, enp3s0, eno1, etc.) and list them here; they are used for bond slaves, bridge ports and VLAN parents.',
        'ip -br link で実際の NIC 名（ens33、enp3s0、eno1 など）を確認して入力してください。Bond スレーブ、Bridge メンバー、VLAN 親インターフェースの候補になります。',
        'Usa ip -br link para ver los nombres reales (ens33, enp3s0, eno1, etc.) e introdúcelos; se usan para esclavos Bond, puertos Bridge y padres VLAN.',
      ],
  'Bond 网卡绑定': <String>[
    'Bond 網卡綁定',
    'Bond',
    'Bond（NIC ボンディング）',
    'Bond (agrupación de NIC)',
  ],
  '链路聚合 / 主备冗余': <String>[
    '鏈路聚合 / 主備備援',
    'Link aggregation / redundancy',
    'リンク集約 / 冗長化',
    'Agregación de enlaces / redundancia',
  ],
  '已启用 Bond': <String>[
    '已啟用 Bond',
    'Enable Bond',
    'Bond を有効にする',
    'Activar Bond',
  ],
  '未启用 Bond：物理网卡可直接配置 IP 或作为 Bridge 成员、VLAN 父接口。': <String>[
    '未啟用 Bond：實體網卡可直接設定 IP 或作為 Bridge 成員、VLAN 父介面。',
    'Bond disabled: physical NICs can hold IPs or serve as bridge ports and VLAN parents.',
    'Bond 無効：物理 NIC に IP を設定するか、Bridge メンバーや VLAN 親にできます。',
    'Bond desactivado: las NIC físicas pueden tener IP o ser puertos Bridge y padres VLAN.',
  ],
  'Bond 接口名': <String>[
    'Bond 介面名稱',
    'Bond interface name',
    'Bond インターフェース名',
    'Nombre de interfaz Bond',
  ],
  '聚合模式': <String>['聚合模式', 'Aggregation mode', '集約モード', 'Modo de agregación'],
  '802.3ad（LACP 动态聚合）': <String>[
    '802.3ad（LACP 動態聚合）',
    '802.3ad (LACP dynamic aggregation)',
    '802.3ad（LACP 動的集約）',
    '802.3ad (agregación dinámica LACP)',
  ],
  'active-backup（主备，mode=1）': <String>[
    'active-backup（主備，mode=1）',
    'active-backup (mode=1)',
    'active-backup（主備、mode=1）',
    'active-backup (respaldo, mode=1)',
  ],
  'balance-rr（轮询，mode=0）': <String>[
    'balance-rr（輪詢，mode=0）',
    'balance-rr (round robin, mode=0)',
    'balance-rr（ラウンドロビン、mode=0）',
    'balance-rr (round robin, mode=0)',
  ],
  'balance-xor（异或哈希，mode=2）': <String>[
    'balance-xor（XOR 雜湊，mode=2）',
    'balance-xor (mode=2)',
    'balance-xor（XOR ハッシュ、mode=2）',
    'balance-xor (hash XOR, mode=2)',
  ],
  'broadcast（广播，mode=3）': <String>[
    'broadcast（廣播，mode=3）',
    'broadcast (mode=3)',
    'broadcast（ブロードキャスト、mode=3）',
    'broadcast (difusión, mode=3)',
  ],
  'balance-tlb（发送负载均衡，mode=5）': <String>[
    'balance-tlb（傳送負載平衡，mode=5）',
    'balance-tlb (mode=5)',
    'balance-tlb（送信負荷分散、mode=5）',
    'balance-tlb (envío balanceado, mode=5)',
  ],
  'balance-alb（收发负载均衡，mode=6）': <String>[
    'balance-alb（收發負載平衡，mode=6）',
    'balance-alb (mode=6)',
    'balance-alb（送受信負荷分散、mode=6）',
    'balance-alb (envío y recepción balanceados, mode=6)',
  ],
  'miimon（毫秒）': <String>[
    'miimon（毫秒）',
    'miimon (ms)',
    'miimon（ミリ秒）',
    'miimon (ms)',
  ],
  'LACP 速率': <String>['LACP 速率', 'LACP rate', 'LACP レート', 'Tasa LACP'],
  'fast（推荐，每秒一次）': <String>[
    'fast（建議，每秒一次）',
    'fast (recommended, once per second)',
    'fast（推奨、1 秒ごと）',
    'fast (recomendado, una vez por segundo)',
  ],
  'slow（每 30 秒一次）': <String>[
    'slow（每 30 秒一次）',
    'slow (every 30 seconds)',
    'slow（30 秒ごと）',
    'slow (cada 30 segundos)',
  ],
  '哈希策略': <String>['雜湊策略', 'Hash policy', 'ハッシュポリシー', 'Política de hash'],
  '需要交换机端口配置同一 LACP 聚合组，推荐生产使用。交换机侧需配置 LACP 聚合组（如华为 Eth-Trunk、思科 Port-channel），且两端速率、双工与 VLAN 放行一致。':
      <String>[
        '需要交換器埠設定同一 LACP 聚合組，建議生產使用。交換器側需設定 LACP 聚合組（如華為 Eth-Trunk、思科 Port-channel），且兩端速率、雙工與 VLAN 放行一致。',
        'Switch ports must join the same LACP aggregation group; configure LACP on the switch (Eth-Trunk, Port-channel) with matching speed, duplex and allowed VLANs.',
        'スイッチ側も同じ LACP 集約グループに設定する必要があります（Eth-Trunk、Port-channel など）。速度、デュプレックス、許可 VLAN を両端で一致させてください。',
        'Los puertos del switch deben estar en el mismo grupo LACP (Eth-Trunk, Port-channel) con velocidad, dúplex y VLAN permitidas coincidentes.',
      ],
  '从网卡（至少 2 块，勾选后该网卡不再作为 Bridge 端口）': <String>[
    '從網卡（至少 2 張，勾選後該網卡不再作為 Bridge 埠）',
    'Bond slaves (at least 2; selected NICs cannot be bridge ports)',
    'Bond スレーブ（2 つ以上。選択した NIC は Bridge ポートにできません）',
    'Esclavas Bond (al menos 2; las NIC elegidas no pueden ser puertos Bridge)',
  ],
  'IP 配置': <String>[
    'IP 設定',
    'IP configuration',
    'IP 設定',
    'Configuración de IP',
  ],
  '不配置 IP': <String>['不設定 IP', 'No IP', 'IP を設定しない', 'Sin IP'],
  '静态 IPv4': <String>['靜態 IPv4', 'Static IPv4', '静的 IPv4', 'IPv4 estática'],
  'DHCPv4': <String>['DHCPv4', 'DHCPv4', 'DHCPv4', 'DHCPv4'],
  '地址（CIDR）': <String>[
    '位址（CIDR）',
    'Address (CIDR)',
    'アドレス（CIDR）',
    'Dirección (CIDR)',
  ],
  '默认网关': <String>[
    '預設閘道',
    'Default gateway',
    'デフォルトゲートウェイ',
    'Puerta de enlace predeterminada',
  ],
  'DNS（逗号分隔）': <String>[
    'DNS（逗號分隔）',
    'DNS (comma separated)',
    'DNS（カンマ区切り）',
    'DNS (separado por comas)',
  ],
  '当前 Bond 作为 Bridge 成员端口，其 IP 配置会被自动忽略，IP 应配置在 Bridge 上。': <String>[
    '目前 Bond 作為 Bridge 成員埠，其 IP 設定會被自動忽略，IP 應設定在 Bridge 上。',
    'This bond is a bridge port; its IP setting is ignored and the IP belongs on the bridge.',
    'この Bond は Bridge のメンバーポートのため IP 設定は無視されます。IP は Bridge に設定してください。',
    'Este bond es un puerto del puente; su IP se ignora y debe configurarse en el puente.',
  ],
  'Bridge 网桥': <String>[
    'Bridge 橋接',
    'Bridge',
    'Bridge（ブリッジ）',
    'Bridge (puente)',
  ],
  '虚拟化 / 容器桥接转发': <String>[
    '虛擬化 / 容器橋接轉發',
    'Virtualization / container forwarding',
    '仮想化 / コンテナのブリッジ転送',
    'Virtualización / reenvío para contenedores',
  ],
  '已启用 Bridge': <String>[
    '已啟用 Bridge',
    'Enable Bridge',
    'Bridge を有効にする',
    'Activar Bridge',
  ],
  '未启用 Bridge。物理网卡或 Bond 可直接配置 IP；如需承载虚拟机 / 容器网桥，请勾选右上角启用。': <String>[
    '未啟用 Bridge。實體網卡或 Bond 可直接設定 IP；如需承載虛擬機 / 容器橋接，請勾選右上角啟用。',
    'Bridge disabled. Physical NICs or bonds can hold IPs directly; enable it to host VM/container bridging.',
    'Bridge 無効。物理 NIC や Bond に直接 IP を設定できます。VM やコンテナをブリッジする場合は有効にしてください。',
    'Bridge desactivado. Las NIC o los bonds pueden tener IP directa; actívalo para puentes de VM o contenedores.',
  ],
  'Bridge 接口名': <String>[
    'Bridge 介面名稱',
    'Bridge interface name',
    'Bridge インターフェース名',
    'Nombre de interfaz Bridge',
  ],
  '成员端口': <String>['成員埠', 'Member ports', 'メンバーポート', 'Puertos miembros'],
  'STP 优先级': <String>[
    'STP 優先權',
    'STP priority',
    'STP プライオリティ',
    'Prioridad STP',
  ],
  'forward-delay（秒）': <String>[
    'forward-delay（秒）',
    'forward-delay (s)',
    'forward-delay（秒）',
    'forward-delay (s)',
  ],
  'hello-time（秒）': <String>[
    'hello-time（秒）',
    'hello-time (s)',
    'hello-time（秒）',
    'hello-time (s)',
  ],
  'STP 开关': <String>['STP 開關', 'STP switch', 'STP スイッチ', 'Interruptor STP'],
  'VLAN 虚拟局域网': <String>[
    'VLAN 虛擬區域網路',
    'VLAN',
    'VLAN（仮想 LAN）',
    'VLAN (LAN virtual)',
  ],
  '802.1Q 子接口，共 {n} 个': <String>[
    '802.1Q 子介面，共 {n} 個',
    '{n} 802.1Q sub-interfaces',
    '802.1Q サブインターフェース {n} 個',
    '{n} subinterfaces 802.1Q',
  ],
  '添加 VLAN': <String>['新增 VLAN', 'Add VLAN', 'VLAN を追加', 'Añadir VLAN'],
  '未配置 VLAN。绑定/网桥接口可直接使用，也可以在其上划分多个 VLAN 子接口（接口名自动为 父接口.VLAN ID，例如 bond0.100）。':
      <String>[
        '未設定 VLAN。綁定/橋接介面可直接使用，也可以在其上劃分多個 VLAN 子介面（介面名稱自動為 父介面.VLAN ID，例如 bond0.100）。',
        'No VLANs configured. You can use bond/bridge interfaces directly or add VLAN sub-interfaces named parent.VLAN-ID (e.g. bond0.100).',
        'VLAN は未設定です。Bond/Bridge をそのまま使うか、親.VLAN ID（例: bond0.100）の VLAN サブインターフェースを追加できます。',
        'Sin VLAN. Puedes usar las interfaces bond/bridge directamente o añadir subinterfaces VLAN con nombre padre.ID (p. ej. bond0.100).',
      ],
  'VLAN {id}': <String>['VLAN {id}', 'VLAN {id}', 'VLAN {id}', 'VLAN {id}'],
  'VLAN ID': <String>['VLAN ID', 'VLAN ID', 'VLAN ID', 'ID de VLAN'],
  '父接口': <String>['父介面', 'Parent interface', '親インターフェース', 'Interfaz padre'],
  '备注（可选）': <String>['備註（選填）', 'Note (optional)', 'メモ（任意）', 'Nota (opcional)'],
  '删除': <String>['刪除', 'Delete', '削除', 'Eliminar'],
  'VLAN 的父接口只能是未被 Bond 占用的独立物理网卡、已启用的 Bond（未作为网桥成员时）或已启用的 Bridge；对端交换机端口需配置为 Trunk 并放行对应 VLAN。':
      <String>[
        'VLAN 的父介面只能是未被 Bond 佔用的獨立實體網卡、已啟用的 Bond（未作為橋接成員時）或已啟用的 Bridge；對端交換器埠需設定為 Trunk 並放行對應 VLAN。',
        'A VLAN parent must be a standalone physical NIC not used by the bond, an enabled bond not used as a bridge port, or an enabled bridge; peer switch ports must be trunk and allow the VLAN.',
        'VLAN の親は、Bond に使われていない物理 NIC、Bridge メンバーでない有効な Bond、または有効な Bridge のみです。対向スイッチはトランク設定で該当 VLAN を許可してください。',
        'El padre VLAN debe ser una NIC física libre, un bond activo que no sea puerto del puente o un bridge activo; los puertos del switch deben ser trunk y permitir la VLAN.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '校验结果': <String>[
    '校驗結果',
    'Validation result',
    '検証結果',
    'Resultado de la validación',
  ],
  '配置校验通过：接口名、VLAN ID、IP/CIDR、网关、STP 参数等检查均正常。应用前请确认交换机聚合/Trunk 配置与服务器一致，并准备好控制台回滚手段。':
      <String>[
        '設定校驗通過：介面名稱、VLAN ID、IP/CIDR、閘道、STP 參數等檢查均正常。套用前請確認交換器聚合/Trunk 設定與伺服器一致，並準備好控制台回滾手段。',
        'Validation passed: interface names, VLAN IDs, IP/CIDR, gateways and STP parameters are all valid. Confirm switch aggregation/trunk settings match and keep an out-of-band rollback path before applying.',
        '検証に合格しました：インターフェース名、VLAN ID、IP/CIDR、ゲートウェイ、STP パラメータはすべて正常です。適用前にスイッチの集約/トランク設定が一致することと、ロールバック手段を確認してください。',
        'Validación correcta: nombres de interfaz, VLAN, IP/CIDR, puertas de enlace y parámetros STP son válidos. Confirma la agregación/trunk del switch y ten una vía de reversión antes de aplicar.',
      ],
  '物理网卡列表不能为空': <String>[
    '實體網卡列表不能為空',
    'Physical NIC list cannot be empty',
    '物理 NIC の一覧を入力してください',
    'La lista de NIC físicas no puede estar vacía',
  ],
  '物理网卡名称不能超过 15 个字符（Linux 限制）': <String>[
    '實體網卡名稱不能超過 15 個字元（Linux 限制）',
    'Physical NIC name cannot exceed 15 characters (Linux limit)',
    '物理 NIC 名は 15 文字以内にしてください（Linux 制限）',
    'El nombre de la NIC no puede superar 15 caracteres (límite Linux)',
  ],
  '物理网卡名称格式无效（仅允许字母、数字、点号、下划线和连字符）': <String>[
    '實體網卡名稱格式無效（僅允許字母、數字、點號、底線和連字號）',
    'Invalid physical NIC name (letters, digits, dot, underscore and hyphen only)',
    '物理 NIC 名の形式が不正です（英数字、ピリオド、アンダースコア、ハイフンのみ）',
    'Nombre de NIC no válido (solo letras, dígitos, punto, guion bajo y guion)',
  ],
  'Bond 接口名不能为空': <String>[
    'Bond 介面名稱不能為空',
    'Bond interface name cannot be empty',
    'Bond インターフェース名を入力してください',
    'El nombre de la interfaz Bond no puede estar vacío',
  ],
  'Bond 接口名不能超过 15 个字符（Linux 限制）': <String>[
    'Bond 介面名稱不能超過 15 個字元（Linux 限制）',
    'Bond interface name cannot exceed 15 characters (Linux limit)',
    'Bond インターフェース名は 15 文字以内にしてください（Linux 制限）',
    'El nombre Bond no puede superar 15 caracteres (límite Linux)',
  ],
  'Bond 接口名格式无效': <String>[
    'Bond 介面名稱格式無效',
    'Invalid bond interface name',
    'Bond インターフェース名の形式が不正です',
    'Nombre de interfaz Bond no válido',
  ],
  'Bond 接口名不能与物理网卡重名': <String>[
    'Bond 介面名稱不能與實體網卡重名',
    'Bond interface name must not equal a physical NIC name',
    'Bond 名は物理 NIC 名と重複できません',
    'El nombre Bond no puede coincidir con una NIC física',
  ],
  'Bond 从网卡至少选择 2 块': <String>[
    'Bond 從網卡至少選擇 2 張',
    'Select at least 2 bond slaves',
    'Bond スレーブを 2 つ以上選択してください',
    'Selecciona al menos 2 esclavas Bond',
  ],
  'Bond 从网卡必须在物理网卡列表中': <String>[
    'Bond 從網卡必須在實體網卡列表中',
    'Bond slaves must be in the physical NIC list',
    'Bond スレーブは物理 NIC 一覧のものにしてください',
    'Las esclavas Bond deben estar en la lista de NIC físicas',
  ],
  'Bond 从网卡存在重复选择': <String>[
    'Bond 從網卡存在重複選擇',
    'Duplicate bond slaves selected',
    'Bond スレーブが重複しています',
    'Esclavas Bond duplicadas',
  ],
  'miimon 必须为大于 0 的整数（毫秒）': <String>[
    'miimon 必須為大於 0 的整數（毫秒）',
    'miimon must be a positive integer (ms)',
    'miimon は 0 より大きい整数（ミリ秒）にしてください',
    'miimon debe ser un entero mayor que 0 (ms)',
  ],
  '静态 IP 地址不能为空': <String>[
    '靜態 IP 位址不能為空',
    'Static IP address cannot be empty',
    '静的 IP アドレスを入力してください',
    'La dirección IP estática no puede estar vacía',
  ],
  '静态 IP 地址格式无效（需为 IPv4/CIDR，如 192.168.10.10/24）': <String>[
    '靜態 IP 位址格式無效（需為 IPv4/CIDR，如 192.168.10.10/24）',
    'Invalid static IP (use IPv4/CIDR, e.g. 192.168.10.10/24)',
    '静的 IP の形式が不正です（IPv4/CIDR、例: 192.168.10.10/24）',
    'IP estática no válida (usa IPv4/CIDR, p. ej. 192.168.10.10/24)',
  ],
  '默认网关格式无效（需为 IPv4 地址）': <String>[
    '預設閘道格式無效（需為 IPv4 位址）',
    'Invalid default gateway (IPv4 address required)',
    'デフォルトゲートウェイの形式が不正です（IPv4 アドレス）',
    'Puerta de enlace no válida (se requiere IPv4)',
  ],
  'DNS 格式无效（多个用逗号或空格分隔的 IPv4 地址）': <String>[
    'DNS 格式無效（多個以逗號或空格分隔的 IPv4 位址）',
    'Invalid DNS (comma or space separated IPv4 addresses)',
    'DNS の形式が不正です（IPv4 をカンマまたは空白で区切る）',
    'DNS no válido (direcciones IPv4 separadas por coma o espacio)',
  ],
  'Bridge 接口名不能为空': <String>[
    'Bridge 介面名稱不能為空',
    'Bridge interface name cannot be empty',
    'Bridge インターフェース名を入力してください',
    'El nombre de la interfaz Bridge no puede estar vacío',
  ],
  'Bridge 接口名不能超过 15 个字符（Linux 限制）': <String>[
    'Bridge 介面名稱不能超過 15 個字元（Linux 限制）',
    'Bridge interface name cannot exceed 15 characters (Linux limit)',
    'Bridge インターフェース名は 15 文字以内にしてください（Linux 制限）',
    'El nombre Bridge no puede superar 15 caracteres (límite Linux)',
  ],
  'Bridge 接口名格式无效': <String>[
    'Bridge 介面名稱格式無效',
    'Invalid bridge interface name',
    'Bridge インターフェース名の形式が不正です',
    'Nombre de interfaz Bridge no válido',
  ],
  'Bridge 接口名不能与物理网卡重名': <String>[
    'Bridge 介面名稱不能與實體網卡重名',
    'Bridge interface name must not equal a physical NIC name',
    'Bridge 名は物理 NIC 名と重複できません',
    'El nombre Bridge no puede coincidir con una NIC física',
  ],
  'Bridge 接口名不能与 Bond 接口名相同': <String>[
    'Bridge 介面名稱不能與 Bond 介面名稱相同',
    'Bridge and bond interface names must differ',
    'Bridge 名と Bond 名は同じにできません',
    'Los nombres Bridge y Bond deben ser distintos',
  ],
  'Bridge 成员端口至少选择 1 个': <String>[
    'Bridge 成員埠至少選擇 1 個',
    'Select at least 1 bridge member port',
    'Bridge メンバーポートを 1 つ以上選択してください',
    'Selecciona al menos 1 puerto miembro del puente',
  ],
  'Bridge 成员端口存在重复选择': <String>[
    'Bridge 成員埠存在重複選擇',
    'Duplicate bridge members selected',
    'Bridge メンバーが重複しています',
    'Miembros del puente duplicados',
  ],
  'Bridge 成员端口必须在物理网卡列表或已启用的 Bond 中': <String>[
    'Bridge 成員埠必須在實體網卡列表或已啟用的 Bond 中',
    'Bridge members must come from physical NICs or the enabled bond',
    'Bridge メンバーは物理 NIC または有効な Bond から選択してください',
    'Los miembros del puente deben ser NIC físicas o el bond activo',
  ],
  '已被 Bond 占用的物理网卡不能同时作为 Bridge 成员': <String>[
    '已被 Bond 佔用的實體網卡不能同時作為 Bridge 成員',
    'NICs used by the bond cannot also be bridge members',
    'Bond が使用中の物理 NIC は Bridge メンバーにできません',
    'Las NIC usadas por el bond no pueden ser miembros del puente',
  ],
  'STP 优先级需为 0-65535 的整数': <String>[
    'STP 優先權需為 0-65535 的整數',
    'STP priority must be an integer from 0 to 65535',
    'STP プライオリティは 0〜65535 の整数にしてください',
    'La prioridad STP debe ser un entero de 0 a 65535',
  ],
  'STP forward-delay 需为 2-30 的整数（秒）': <String>[
    'STP forward-delay 需為 2-30 的整數（秒）',
    'STP forward-delay must be an integer from 2 to 30 seconds',
    'STP forward-delay は 2〜30 の整数（秒）にしてください',
    'STP forward-delay debe ser un entero de 2 a 30 segundos',
  ],
  'STP hello-time 需为 1-10 的整数（秒）': <String>[
    'STP hello-time 需為 1-10 的整數（秒）',
    'STP hello-time must be an integer from 1 to 10 seconds',
    'STP hello-time は 1〜10 の整数（秒）にしてください',
    'STP hello-time debe ser un entero de 1 a 10 segundos',
  ],
  'VLAN ID 需为 1-4094 的整数': <String>[
    'VLAN ID 需為 1-4094 的整數',
    'VLAN ID must be an integer from 1 to 4094',
    'VLAN ID は 1〜4094 の整数にしてください',
    'El ID de VLAN debe ser un entero de 1 a 4094',
  ],
  '同一父接口上存在重复的 VLAN ID': <String>[
    '同一父介面上存在重複的 VLAN ID',
    'Duplicate VLAN ID on the same parent interface',
    '同じ親インターフェースに VLAN ID が重複しています',
    'ID de VLAN duplicado en la misma interfaz padre',
  ],
  'VLAN 父接口不能为空': <String>[
    'VLAN 父介面不能為空',
    'VLAN parent interface cannot be empty',
    'VLAN の親インターフェースを入力してください',
    'La interfaz padre de la VLAN no puede estar vacía',
  ],
  'VLAN 父接口不能是已被 Bond 占用的物理网卡': <String>[
    'VLAN 父介面不能是已被 Bond 佔用的實體網卡',
    'VLAN parent cannot be a NIC occupied by the bond',
    'VLAN の親に Bond が使用中の物理 NIC は使えません',
    'El padre VLAN no puede ser una NIC usada por el bond',
  ],
  'VLAN 父接口不能是作为 Bridge 成员的 Bond': <String>[
    'VLAN 父介面不能是作為 Bridge 成員的 Bond',
    'VLAN parent cannot be a bond that is a bridge member',
    'Bridge メンバーである Bond は VLAN の親にできません',
    'El padre VLAN no puede ser un bond miembro del puente',
  ],
  'VLAN 父接口无效（需为未被占用的物理网卡、未作网桥成员的 Bond 或已启用的 Bridge）': <String>[
    'VLAN 父介面無效（需為未被佔用的實體網卡、未作橋接成員的 Bond 或已啟用的 Bridge）',
    'Invalid VLAN parent (use a free physical NIC, a bond not in a bridge, or an enabled bridge)',
    'VLAN の親が無効です（未使用の物理 NIC、Bridge メンバーでない Bond、有効な Bridge のいずれか）',
    'Padre VLAN no válido (NIC libre, bond que no sea del puente o bridge activo)',
  ],
  'VLAN 接口名不能超过 15 个字符（Linux 限制）': <String>[
    'VLAN 介面名稱不能超過 15 個字元（Linux 限制）',
    'VLAN interface name cannot exceed 15 characters (Linux limit)',
    'VLAN インターフェース名は 15 文字以内にしてください（Linux 制限）',
    'El nombre de interfaz VLAN no puede superar 15 caracteres (límite Linux)',
  ],
  '存在重复的 IP 地址': <String>[
    '存在重複的 IP 位址',
    'Duplicate IP address detected',
    'IP アドレスが重複しています',
    'Dirección IP duplicada',
  ],
  '存在相同网段的多个接口地址，请调整网络规划': <String>[
    '存在相同網段的多個介面位址，請調整網路規劃',
    'Multiple interfaces use addresses in the same subnet; adjust the network plan',
    '同じサブネットのインターフェースアドレスが複数あります。設計を見直してください',
    'Varias interfaces usan direcciones en la misma subred; ajusta el plan de red',
  ],
  '存在多个默认网关，请只保留一个接口的默认网关': <String>[
    '存在多個預設閘道，請只保留一個介面的預設閘道',
    'Multiple default gateways found; keep only one',
    'デフォルトゲートウェイが複数あります。1 つだけにしてください',
    'Hay varias puertas de enlace; deja solo una',
  ],
  '生成结果': <String>[
    '產生結果',
    'Generated configs',
    '生成結果',
    'Configuraciones generadas',
  ],
  'nmcli 命令': <String>[
    'nmcli 命令',
    'nmcli commands',
    'nmcli コマンド',
    'Comandos nmcli',
  ],
  'netplan': <String>['netplan', 'netplan', 'netplan', 'netplan'],
  'ifcfg': <String>['ifcfg', 'ifcfg', 'ifcfg', 'ifcfg'],
  'networkd': <String>['networkd', 'networkd', 'networkd', 'networkd'],
  '部署步骤': <String>['部署步驟', 'Deploy steps', 'デプロイ手順', 'Pasos de despliegue'],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '根据服务器实际使用的网络管理后端选择对应标签内容应用，不要在 NetworkManager、networking、systemd-networkd 之间重复接管同一批网卡；远程操作请先备份配置，并保留 IPMI / 云控制台 / 本地终端作为回滚入口。':
      <String>[
        '依伺服器實際使用的網路管理後端選擇對應標籤內容套用，不要在 NetworkManager、networking、systemd-networkd 之間重複接管同一批網卡；遠端操作請先備份設定，並保留 IPMI / 雲端控制台 / 本地終端作為回滾入口。',
        'Apply only the tab matching your network backend; do not let NetworkManager, networking and systemd-networkd manage the same NICs. Back up configs and keep IPMI/cloud console/local terminal available for rollback.',
        'サーバーのネットワーク管理方式に合うタブだけを適用し、NetworkManager・networking・systemd-networkd で同じ NIC を重複管理しないでください。リモート作業では設定をバックアップし、IPMI / クラウドコンソール / ローカル端末を用意してください。',
        'Aplica solo la pestaña del backend de red en uso; no dejes que NetworkManager, networking y systemd-networkd gestionen las mismas NIC. Haz copia de seguridad y conserva IPMI/consola remota/terminal local para revertir.',
      ],
  '配置提示与风险': <String>[
    '設定提示與風險',
    'Notes & risks',
    '設定のヒントとリスク',
    'Notas y riesgos',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '未发现明显风险。仍建议在控制台或带外环境中验证配置，并保留回滚手段。': <String>[
    '未發現明顯風險。仍建議在控制台或帶外環境中驗證設定，並保留回滾手段。',
    'No obvious risks. Still validate in a console or out-of-band environment and keep a rollback path.',
    '明確なリスクはありません。それでもコンソールやアウトオブバンド環境で検証し、ロールバック手段を用意してください。',
    'Sin riesgos evidentes. Aun así, valida en consola o entorno fuera de banda y conserva una vía de reversión.',
  ],
  '802.3ad（LACP）需要交换机端口配置同一聚合组，且两端速率、双工与 VLAN 放行一致': <String>[
    '802.3ad（LACP）需要交換器埠設定同一聚合組，且兩端速率、雙工與 VLAN 放行一致',
    '802.3ad (LACP) requires switch ports in the same aggregation group with matching speed, duplex and allowed VLANs',
    '802.3ad（LACP）はスイッチポートを同じ集約グループにし、速度・デュプレックス・許可 VLAN を一致させる必要があります',
    '802.3ad (LACP) requiere puertos del switch en el mismo grupo con velocidad, dúplex y VLAN permitidas coincidentes',
  ],
  'active-backup 主备模式交换机无需聚合配置，但需确认备链路物理连通': <String>[
    'active-backup 主備模式交換器無需聚合設定，但需確認備鏈路物理連通',
    'active-backup needs no switch aggregation, but verify the standby link is physically up',
    'active-backup はスイッチ側の集約設定不要ですが、待機リンクの物理接続を確認してください',
    'active-backup no requiere agregación en el switch, pero verifica que el enlace de respaldo esté conectado',
  ],
  'Bond {name} 作为 Bridge 成员端口时不应配置 IP，已自动忽略其 IP（IP 应配置在 Bridge 上）': <String>[
    'Bond {name} 作為 Bridge 成員埠時不應設定 IP，已自動忽略其 IP（IP 應設定在 Bridge 上）',
    'Bond {name} is a bridge port and should not hold an IP; its IP setting is ignored (put the IP on the bridge)',
    'Bond {name} は Bridge メンバーポートなので IP を設定できません。IP 設定は無視されます（IP は Bridge に設定してください）',
    'Bond {name} es un puerto del puente y no debe tener IP; se ignora (configura la IP en el puente)',
  ],
  'Bridge 已关闭 STP：请确认拓扑中不存在二层环路': <String>[
    'Bridge 已關閉 STP：請確認拓樸中不存在二層迴路',
    'Bridge STP is off: confirm there are no layer-2 loops',
    'Bridge の STP がオフです。レイヤー 2 のループがないか確認してください',
    'STP desactivado en el Bridge: confirma que no haya bucles de capa 2',
  ],
  'DHCP 获取地址时，请确保网络中存在可用的 DHCP 服务器并保留租约记录': <String>[
    'DHCP 取得位址時，請確保網路中存在可用的 DHCP 伺服器並保留租約紀錄',
    'When using DHCP, ensure a reachable DHCP server exists and keep lease records',
    'DHCP を使う場合は利用可能な DHCP サーバーを確認し、リース記録を保持してください',
    'Al usar DHCP, asegúrate de que haya un servidor disponible y conserva el registro de concesiones',
  ],
  'VLAN 对端交换机端口需配置为 Trunk 并放行对应 VLAN ID': <String>[
    'VLAN 對端交換器埠需設定為 Trunk 並放行對應 VLAN ID',
    'Peer switch ports for VLANs must be trunk and allow the VLAN IDs',
    'VLAN の対向スイッチポートはトランク設定で該当 VLAN ID を許可してください',
    'Los puertos del switch para las VLAN deben ser trunk y permitir los IDs',
  ],
  '默认网关 {gw} 不在接口 {name} 的网段内，请确认地址与掩码': <String>[
    '預設閘道 {gw} 不在介面 {name} 的網段內，請確認位址與遮罩',
    'Default gateway {gw} is outside the subnet of {name}; check the address and prefix',
    'デフォルトゲートウェイ {gw} が {name} のサブネット外です。アドレスとプレフィックスを確認してください',
    'La puerta de enlace {gw} está fuera de la subred de {name}; revisa dirección y prefijo',
  ],
  '配置说明与安全建议': <String>[
    '設定說明與安全建議',
    'Notes & security tips',
    '設定の説明と安全上の注意',
    'Notas y consejos de seguridad',
  ],
  'Bond 模式：802.3ad 为 LACP 动态聚合，必须与交换机同一聚合组配合；active-backup 主备模式交换机无需聚合配置；miimon=100 表示每 100 毫秒检测链路。':
      <String>[
        'Bond 模式：802.3ad 為 LACP 動態聚合，必須與交換器同一聚合組配合；active-backup 主備模式交換器無需聚合設定；miimon=100 表示每 100 毫秒偵測鏈路。',
        'Bond modes: 802.3ad is LACP and must match the switch aggregation group; active-backup needs no switch aggregation; miimon=100 checks the link every 100 ms.',
        'Bond モード：802.3ad は LACP 動的集約でスイッチ側の同じ集約グループが必要です。active-backup はスイッチ集約不要です。miimon=100 は 100 ミリ秒ごとのリンク監視を意味します。',
        'Modos Bond: 802.3ad es LACP y debe coincidir con el grupo del switch; active-backup no necesita agregación; miimon=100 comprueba el enlace cada 100 ms.',
      ],
  'Bond / Bridge 接口名不能超过 15 个字符（Linux 限制），且不能与物理网卡重名；VLAN 接口名默认为 父接口.VLAN ID。':
      <String>[
        'Bond / Bridge 介面名稱不能超過 15 個字元（Linux 限制），且不能與實體網卡重名；VLAN 介面名稱預設為 父介面.VLAN ID。',
        'Bond and bridge interface names must be at most 15 characters (Linux limit) and must not collide with physical NIC names; VLAN interfaces default to parent.VLAN-ID.',
        'Bond / Bridge 名は 15 文字以内（Linux 制限）で物理 NIC 名と重複できません。VLAN 名は既定で 親.VLAN ID です。',
        'Los nombres Bond y Bridge deben tener como máximo 15 caracteres (límite Linux) y no coincidir con NIC físicas; las VLAN usan padre.ID.',
      ],
  '作为 Bridge 成员端口的 Bond 不应配置 IP，IP 应配置在 Bridge 上；工具会自动忽略 Bond 上的 IP 并给出提示。':
      <String>[
        '作為 Bridge 成員埠的 Bond 不應設定 IP，IP 應設定在 Bridge 上；工具會自動忽略 Bond 上的 IP 並給出提示。',
        'A bond used as a bridge port should not carry an IP; put the IP on the bridge. The tool ignores the bond IP and shows a note.',
        'Bridge メンバーポートの Bond には IP を設定せず、Bridge に設定してください。ツールは Bond の IP を無視して注意を表示します。',
        'Un bond usado como puerto del puente no debe tener IP; ponla en el puente. La herramienta ignora la IP del bond y lo avisa.',
      ],
  'Bridge 开启 STP 可避免二层环路，但收敛需要数十秒；KVM / 容器虚拟网桥在无环拓扑下常关闭 STP，具体按网络规划决定。':
      <String>[
        'Bridge 開啟 STP 可避免二層迴路，但收斂需要數十秒；KVM / 容器虛擬橋接在無迴路拓樸下常關閉 STP，具體依網路規劃決定。',
        'STP prevents layer-2 loops but takes tens of seconds to converge; KVM/container bridges often disable STP in loop-free topologies — decide based on your design.',
        'Bridge の STP はレイヤー 2 のループを防ぎますが収束に数十秒かかります。ループのない KVM / コンテナのブリッジでは無効にする場合が多いです。設計に応じて判断してください。',
        'STP evita bucles de capa 2 pero tarda decenas de segundos en converger; los puentes KVM/contenedores suelen desactivarlo sin bucles. Decide según tu diseño.',
      ],
  '应用前务必在控制台或带外环境中验证；Netplan 可先用 sudo netplan try（60 秒内不确认会自动回滚），再执行 sudo netplan apply。':
      <String>[
        '套用前務必在控制台或帶外環境中驗證；Netplan 可先用 sudo netplan try（60 秒內不確認會自動回滾），再執行 sudo netplan apply。',
        'Always validate from a console or out-of-band environment; for Netplan run sudo netplan try (auto-rollback after 60 s) before sudo netplan apply.',
        '適用前に必ずコンソールまたはアウトオブバンド環境で検証してください。Netplan は sudo netplan try（60 秒以内に確認しなければ自動ロールバック）の後に sudo netplan apply を実行します。',
        'Valida siempre desde consola o entorno fuera de banda; en Netplan ejecuta sudo netplan try (revierte en 60 s si no se confirma) antes de sudo netplan apply.',
      ],
  'ifcfg 为 RHEL/CentOS 传统 network-scripts 格式，适合 CentOS 7 等老系统；RHEL 8+ 建议使用 nmcli / NetworkManager 或 systemd-networkd。':
      <String>[
        'ifcfg 為 RHEL/CentOS 傳統 network-scripts 格式，適合 CentOS 7 等舊系統；RHEL 8+ 建議使用 nmcli / NetworkManager 或 systemd-networkd。',
        'ifcfg is the legacy RHEL/CentOS network-scripts format for CentOS 7 and older; on RHEL 8+ prefer nmcli/NetworkManager or systemd-networkd.',
        'ifcfg は RHEL/CentOS の従来型 network-scripts 形式で CentOS 7 などの旧システム向けです。RHEL 8 以降は nmcli / NetworkManager または systemd-networkd を推奨します。',
        'ifcfg es el formato heredado de RHEL/CentOS network-scripts para CentOS 7 y anteriores; en RHEL 8+ usa nmcli/NetworkManager o systemd-networkd.',
      ],
};

const OpsL10n _l = OpsL10n(_partA);

String _setCtrl(TextEditingController c, String value) {
  if (c.text != value) c.text = value;
  return value;
}

class BondBridgeVlanGeneratorPage extends StatefulWidget {
  const BondBridgeVlanGeneratorPage({super.key});

  @override
  State<BondBridgeVlanGeneratorPage> createState() =>
      _BondBridgeVlanGeneratorPageState();
}

class _VlanControllers {
  _VlanControllers(VlanConfig v)
    : id = TextEditingController(text: v.id),
      note = TextEditingController(text: v.note),
      address = TextEditingController(text: v.address),
      gateway = TextEditingController(text: v.gateway),
      dns = TextEditingController(text: v.dns);

  final TextEditingController id;
  final TextEditingController note;
  final TextEditingController address;
  final TextEditingController gateway;
  final TextEditingController dns;

  void dispose() {
    id.dispose();
    note.dispose();
    address.dispose();
    gateway.dispose();
    dns.dispose();
  }
}

class _BondBridgeVlanGeneratorPageState
    extends State<BondBridgeVlanGeneratorPage> {
  NetInput _inp = kDefaultNetInput;
  String _tab = 'nmcli';

  late final TextEditingController _nicsCtrl;
  late final TextEditingController _bondNameCtrl;
  late final TextEditingController _bondMiimonCtrl;
  late final TextEditingController _bondAddressCtrl;
  late final TextEditingController _bondGatewayCtrl;
  late final TextEditingController _bondDnsCtrl;
  late final TextEditingController _bridgeNameCtrl;
  late final TextEditingController _bridgePriorityCtrl;
  late final TextEditingController _bridgeForwardCtrl;
  late final TextEditingController _bridgeHelloCtrl;
  late final TextEditingController _bridgeAddressCtrl;
  late final TextEditingController _bridgeGatewayCtrl;
  late final TextEditingController _bridgeDnsCtrl;
  late List<_VlanControllers> _vlanCtrls;

  @override
  void initState() {
    super.initState();
    final d = kDefaultNetInput;
    _nicsCtrl = TextEditingController(text: d.nics);
    _bondNameCtrl = TextEditingController(text: d.bond.name);
    _bondMiimonCtrl = TextEditingController(text: d.bond.miimon);
    _bondAddressCtrl = TextEditingController(text: d.bond.address);
    _bondGatewayCtrl = TextEditingController(text: d.bond.gateway);
    _bondDnsCtrl = TextEditingController(text: d.bond.dns);
    _bridgeNameCtrl = TextEditingController(text: d.bridge.name);
    _bridgePriorityCtrl = TextEditingController(text: d.bridge.priority);
    _bridgeForwardCtrl = TextEditingController(text: d.bridge.forwardDelay);
    _bridgeHelloCtrl = TextEditingController(text: d.bridge.helloTime);
    _bridgeAddressCtrl = TextEditingController(text: d.bridge.address);
    _bridgeGatewayCtrl = TextEditingController(text: d.bridge.gateway);
    _bridgeDnsCtrl = TextEditingController(text: d.bridge.dns);
    _vlanCtrls = <_VlanControllers>[];
  }

  @override
  void dispose() {
    _nicsCtrl.dispose();
    _bondNameCtrl.dispose();
    _bondMiimonCtrl.dispose();
    _bondAddressCtrl.dispose();
    _bondGatewayCtrl.dispose();
    _bondDnsCtrl.dispose();
    _bridgeNameCtrl.dispose();
    _bridgePriorityCtrl.dispose();
    _bridgeForwardCtrl.dispose();
    _bridgeHelloCtrl.dispose();
    _bridgeAddressCtrl.dispose();
    _bridgeGatewayCtrl.dispose();
    _bridgeDnsCtrl.dispose();
    for (final v in _vlanCtrls) {
      v.dispose();
    }
    super.dispose();
  }

  void _syncScalar(NetInput next) {
    _setCtrl(_nicsCtrl, next.nics);
    _setCtrl(_bondNameCtrl, next.bond.name);
    _setCtrl(_bondMiimonCtrl, next.bond.miimon);
    _setCtrl(_bondAddressCtrl, next.bond.address);
    _setCtrl(_bondGatewayCtrl, next.bond.gateway);
    _setCtrl(_bondDnsCtrl, next.bond.dns);
    _setCtrl(_bridgeNameCtrl, next.bridge.name);
    _setCtrl(_bridgePriorityCtrl, next.bridge.priority);
    _setCtrl(_bridgeForwardCtrl, next.bridge.forwardDelay);
    _setCtrl(_bridgeHelloCtrl, next.bridge.helloTime);
    _setCtrl(_bridgeAddressCtrl, next.bridge.address);
    _setCtrl(_bridgeGatewayCtrl, next.bridge.gateway);
    _setCtrl(_bridgeDnsCtrl, next.bridge.dns);
  }

  void _applyInput(NetInput next, {bool rebuildVlans = false}) {
    _syncScalar(next);
    if (rebuildVlans || next.vlans.length != _vlanCtrls.length) {
      for (final v in _vlanCtrls) {
        v.dispose();
      }
      _vlanCtrls = next.vlans.map(_VlanControllers.new).toList();
    } else {
      for (var i = 0; i < next.vlans.length; i++) {
        final v = next.vlans[i];
        final c = _vlanCtrls[i];
        _setCtrl(c.id, v.id);
        _setCtrl(c.note, v.note);
        _setCtrl(c.address, v.address);
        _setCtrl(c.gateway, v.gateway);
        _setCtrl(c.dns, v.dns);
      }
    }
    setState(() => _inp = next);
  }

  void _applyPreset(NetPreset preset) {
    _applyInput(preset.patch.applyTo(kDefaultNetInput), rebuildVlans: true);
  }

  void _addVlan() {
    final inp = _inp;
    final bondName = inp.bond.name.trim();
    final brName = inp.bridge.name.trim();
    final bondInBridge =
        inp.bond.enabled &&
        inp.bridge.enabled &&
        inp.bridge.members.contains(bondName);
    final nics = parseNics(inp.nics);
    final parent = inp.bridge.enabled
        ? (brName.isEmpty ? 'br0' : brName)
        : (inp.bond.enabled && !bondInBridge
              ? (bondName.isEmpty ? 'bond0' : bondName)
              : (nics.isNotEmpty ? nics.first : 'eth0'));
    final used = inp.vlans.map((v) => v.id.trim()).toSet();
    var nextId = 100;
    while (used.contains('$nextId')) {
      nextId++;
    }
    final next = <VlanConfig>[
      ...inp.vlans,
      VlanConfig(
        id: '$nextId',
        parent: parent,
        ipMode: IpMode.none,
        address: '',
        gateway: '',
        dns: '',
        note: '',
      ),
    ];
    _applyInput(inp.copyWith(vlans: next), rebuildVlans: true);
  }

  Widget _ipFields({
    required OpsL10n l,
    required String prefix,
    required IpConfig ip,
    required TextEditingController addressCtrl,
    required TextEditingController gatewayCtrl,
    required TextEditingController dnsCtrl,
    required ValueChanged<IpMode> onMode,
    required ValueChanged<String> onAddress,
    required ValueChanged<String> onGateway,
    required ValueChanged<String> onDns,
    String? note,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              note,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ToolChoiceBar<IpMode>(
          keyPrefix: '$prefix-ip-mode',
          value: ip.ipMode,
          options: <(IpMode, String)>[
            (IpMode.none, l.t('不配置 IP')),
            (IpMode.static, l.t('静态 IPv4')),
            (IpMode.dhcp, l.t('DHCPv4')),
          ],
          onChanged: onMode,
        ),
        if (ip.ipMode == IpMode.static)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              children: <Widget>[
                SizedBox(
                  width: 200,
                  child: LabeledField(
                    label: l.t('地址（CIDR）'),
                    child: ToolField(
                      fieldKey: Key('$prefix-address'),
                      controller: addressCtrl,
                      hint: '192.168.10.10/24',
                      onChanged: onAddress,
                    ),
                  ),
                ),
                SizedBox(
                  width: 160,
                  child: LabeledField(
                    label: l.t('默认网关'),
                    child: ToolField(
                      fieldKey: Key('$prefix-gateway'),
                      controller: gatewayCtrl,
                      hint: '192.168.10.1',
                      onChanged: onGateway,
                    ),
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: LabeledField(
                    label: l.t('DNS（逗号分隔）'),
                    child: ToolField(
                      fieldKey: Key('$prefix-dns'),
                      controller: dnsCtrl,
                      hint: '223.5.5.5, 119.29.29.29',
                      onChanged: onDns,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _bondModeLabel(BondMode mode, OpsL10n l) => switch (mode) {
    BondMode.lacp => l.t('802.3ad（LACP 动态聚合）'),
    BondMode.activeBackup => l.t('active-backup（主备，mode=1）'),
    BondMode.balanceRr => l.t('balance-rr（轮询，mode=0）'),
    BondMode.balanceXor => l.t('balance-xor（异或哈希，mode=2）'),
    BondMode.broadcast => l.t('broadcast（广播，mode=3）'),
    BondMode.balanceTlb => l.t('balance-tlb（发送负载均衡，mode=5）'),
    BondMode.balanceAlb => l.t('balance-alb（收发负载均衡，mode=6）'),
  };

  Widget _vlanCard(OpsL10n l, NetInput inp, int i, List<String> parentChoices) {
    final v = inp.vlans[i];
    final vc = _vlanCtrls[i];
    final parents = <String>{v.parent, ...parentChoices}.toList();
    void update(VlanConfig next) {
      final list = List<VlanConfig>.of(_inp.vlans);
      list[i] = next;
      _applyInput(_inp.copyWith(vlans: list));
    }

    return Container(
      key: Key('bond-vlan-$i'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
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
                child: Text(
                  l.tt('VLAN {id}', <String, String>{
                    'id': v.id.isEmpty ? '?' : v.id,
                  }),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              OpsSmallButton(
                key: Key('bond-vlan-remove-$i'),
                label: l.t('删除'),
                onTap: () {
                  final list = List<VlanConfig>.of(_inp.vlans)..removeAt(i);
                  _applyInput(_inp.copyWith(vlans: list), rebuildVlans: true);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              SizedBox(
                width: 110,
                child: LabeledField(
                  label: l.t('VLAN ID'),
                  child: ToolField(
                    fieldKey: Key('bond-vlan-id-$i'),
                    controller: vc.id,
                    hint: '100',
                    onChanged: (val) => update(v.copyWith(id: val)),
                  ),
                ),
              ),
              SizedBox(
                width: 150,
                child: LabeledField(
                  label: l.t('父接口'),
                  child: ToolDropdown<String>(
                    key: Key('bond-vlan-parent-$i'),
                    value: v.parent,
                    width: 150,
                    options: <(String, String)>[
                      for (final p in parents) (p.isEmpty ? '—' : p, p),
                    ],
                    onChanged: (val) => update(v.copyWith(parent: val)),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: LabeledField(
                  label: l.t('备注（可选）'),
                  child: ToolField(
                    fieldKey: Key('bond-vlan-note-$i'),
                    controller: vc.note,
                    hint: '业务 VLAN',
                    onChanged: (val) => update(v.copyWith(note: val)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ipFields(
            l: l,
            prefix: 'bond-vlan-$i',
            ip: v,
            addressCtrl: vc.address,
            gatewayCtrl: vc.gateway,
            dnsCtrl: vc.dns,
            onMode: (val) => update(v.copyWith(ipMode: val)),
            onAddress: (val) => update(v.copyWith(address: val)),
            onGateway: (val) => update(v.copyWith(gateway: val)),
            onDns: (val) => update(v.copyWith(dns: val)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kBondBridgeVlanGeneratorLang);
    final inp = _inp;
    final nics = parseNics(inp.nics);
    final bondName = inp.bond.name.trim();
    final bridgeName = inp.bridge.name.trim();
    final bondInBridge =
        inp.bond.enabled &&
        inp.bridge.enabled &&
        inp.bridge.members.contains(bondName);
    final currentBondName = bondName.isEmpty ? 'bond0' : bondName;
    final currentBridgeName = bridgeName.isEmpty ? 'br0' : bridgeName;
    final bridgeMembers = <String>{
      ...nics.where((n) => !(inp.bond.enabled && inp.bond.slaves.contains(n))),
      if (inp.bond.enabled) currentBondName,
    }.toList();
    final vlanParents = <String>{
      ...nics.where((n) => !(inp.bond.enabled && inp.bond.slaves.contains(n))),
      if (inp.bond.enabled && !bondInBridge) currentBondName,
      if (inp.bridge.enabled) currentBridgeName,
    }.toList();

    final errors = validateNetInput(inp);
    final risks = checkNetRisks(inp);
    final overall = overallNetRisk(risks);
    final nmcli = buildNmcli(inp);
    final netplan = buildNetplan(inp);
    final ifcfg = buildIfcfg(inp);
    final networkd = buildNetworkd(inp);
    final steps = buildDeploySteps(inp);
    final resultTabs = <(String, String, String)>[
      ('nmcli', l.t('nmcli 命令'), nmcli),
      ('netplan', l.t('netplan'), netplan),
      ('ifcfg', l.t('ifcfg'), ifcfg),
      ('networkd', l.t('networkd'), networkd),
      ('deploy', l.t('部署步骤'), steps),
    ];
    final activeTab = resultTabs.firstWhere(
      (x) => x.$1 == _tab,
      orElse: () => resultTabs.first,
    );
    final hintStyle = TextStyle(
      fontSize: 12,
      color: AppColors.textSecondary,
      height: 1.4,
    );
    const tips = <String>[
      'Bond 模式：802.3ad 为 LACP 动态聚合，必须与交换机同一聚合组配合；active-backup 主备模式交换机无需聚合配置；miimon=100 表示每 100 毫秒检测链路。',
      'Bond / Bridge 接口名不能超过 15 个字符（Linux 限制），且不能与物理网卡重名；VLAN 接口名默认为 父接口.VLAN ID。',
      '作为 Bridge 成员端口的 Bond 不应配置 IP，IP 应配置在 Bridge 上；工具会自动忽略 Bond 上的 IP 并给出提示。',
      'Bridge 开启 STP 可避免二层环路，但收敛需要数十秒；KVM / 容器虚拟网桥在无环拓扑下常关闭 STP，具体按网络规划决定。',
      '应用前务必在控制台或带外环境中验证；Netplan 可先用 sudo netplan try（60 秒内不确认会自动回滚），再执行 sudo netplan apply。',
      'ifcfg 为 RHEL/CentOS 传统 network-scripts 格式，适合 CentOS 7 等老系统；RHEL 8+ 建议使用 nmcli / NetworkManager 或 systemd-networkd。',
    ];

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('场景预设')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kNetPresets)
                      Tooltip(
                        message: l.t(p.desc),
                        child: OpsSmallButton(
                          key: Key('bond-preset-${p.key}'),
                          label: l.t(p.label),
                          onTap: () => _applyPreset(p),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('物理网卡')),
                LabeledField(
                  label: l.t('网卡名称列表（逗号或空格分隔）'),
                  child: ToolField(
                    fieldKey: const Key('bond-nics'),
                    controller: _nicsCtrl,
                    hint: 'eth0, eth1',
                    onChanged: (v) => _applyInput(_inp.copyWith(nics: v)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '用 ip -br link 查看实际网卡名（可能是 ens33、enp3s0、eno1 等），按实际名称填写；这些网卡会在 Bond 从网卡、Bridge 成员端口和 VLAN 父接口中被选择。',
                  ),
                  style: hintStyle,
                ),
              ],
            ),
          ),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          OtherSectionTitle(l.t('Bond 网卡绑定')),
                          Text(l.t('链路聚合 / 主备冗余'), style: hintStyle),
                        ],
                      ),
                    ),
                    Text(
                      l.t('已启用 Bond'),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch(
                      key: const Key('bond-bond-enabled'),
                      value: inp.bond.enabled,
                      onChanged: (v) => _applyInput(
                        _inp.copyWith(bond: _inp.bond.copyWith(enabled: v)),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                if (!inp.bond.enabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l.t('未启用 Bond：物理网卡可直接配置 IP 或作为 Bridge 成员、VLAN 父接口。'),
                      style: hintStyle,
                    ),
                  ),
                if (inp.bond.enabled) ...<Widget>[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        width: 150,
                        child: LabeledField(
                          label: l.t('Bond 接口名'),
                          child: ToolField(
                            fieldKey: const Key('bond-bond-name'),
                            controller: _bondNameCtrl,
                            hint: 'bond0',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(bond: _inp.bond.copyWith(name: v)),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 250,
                        child: LabeledField(
                          label: l.t('聚合模式'),
                          child: ToolDropdown<BondMode>(
                            key: const Key('bond-bond-mode'),
                            value: inp.bond.mode,
                            width: 250,
                            options: <(String, BondMode)>[
                              for (final m in kBondModes)
                                (_bondModeLabel(m, l), m),
                            ],
                            onChanged: (v) {
                              _applyInput(
                                _inp.copyWith(
                                  bond: _inp.bond.copyWith(mode: v),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: LabeledField(
                          label: l.t('miimon（毫秒）'),
                          child: ToolField(
                            fieldKey: const Key('bond-bond-miimon'),
                            controller: _bondMiimonCtrl,
                            hint: '100',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(
                                bond: _inp.bond.copyWith(miimon: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 220,
                          child: LabeledField(
                            label: l.t('LACP 速率'),
                            child: ToolDropdown<LacpRate>(
                              key: const Key('bond-bond-lacp-rate'),
                              value: inp.bond.lacpRate,
                              width: 220,
                              options: <(String, LacpRate)>[
                                (l.t('fast（推荐，每秒一次）'), LacpRate.fast),
                                (l.t('slow（每 30 秒一次）'), LacpRate.slow),
                              ],
                              onChanged: (v) {
                                _applyInput(
                                  _inp.copyWith(
                                    bond: _inp.bond.copyWith(lacpRate: v),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 190,
                          child: LabeledField(
                            label: l.t('哈希策略'),
                            child: ToolDropdown<String>(
                              key: const Key('bond-bond-hash-policy'),
                              value: inp.bond.hashPolicy,
                              width: 190,
                              options: <(String, String)>[
                                ('layer2', 'layer2'),
                                ('layer2+3', 'layer2+3'),
                                ('layer3+4', 'layer3+4'),
                              ],
                              onChanged: (v) {
                                _applyInput(
                                  _inp.copyWith(
                                    bond: _inp.bond.copyWith(hashPolicy: v),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 6),
                    child: Text(
                      l.t(
                        '需要交换机端口配置同一 LACP 聚合组，推荐生产使用。交换机侧需配置 LACP 聚合组（如华为 Eth-Trunk、思科 Port-channel），且两端速率、双工与 VLAN 放行一致。',
                      ),
                      style: hintStyle,
                    ),
                  ),
                  Text(
                    l.t('从网卡（至少 2 块，勾选后该网卡不再作为 Bridge 端口）'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (var i = 0; i < nics.length; i++)
                        OpsCheckTile(
                          key: Key('bond-bond-slave-$i'),
                          label: nics[i],
                          checked: inp.bond.slaves.contains(nics[i]),
                          onChanged: (v) {
                            final next = List<String>.of(_inp.bond.slaves);
                            if (v) {
                              if (!next.contains(nics[i])) next.add(nics[i]);
                            } else {
                              next.remove(nics[i]);
                            }
                            _applyInput(
                              _inp.copyWith(
                                bond: _inp.bond.copyWith(slaves: next),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.t('IP 配置'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _ipFields(
                    l: l,
                    prefix: 'bond-bond',
                    ip: inp.bond,
                    addressCtrl: _bondAddressCtrl,
                    gatewayCtrl: _bondGatewayCtrl,
                    dnsCtrl: _bondDnsCtrl,
                    note: bondInBridge
                        ? l.t(
                            '当前 Bond 作为 Bridge 成员端口，其 IP 配置会被自动忽略，IP 应配置在 Bridge 上。',
                          )
                        : null,
                    onMode: (v) => _applyInput(
                      _inp.copyWith(bond: _inp.bond.copyWith(ipMode: v)),
                    ),
                    onAddress: (v) => _applyInput(
                      _inp.copyWith(bond: _inp.bond.copyWith(address: v)),
                    ),
                    onGateway: (v) => _applyInput(
                      _inp.copyWith(bond: _inp.bond.copyWith(gateway: v)),
                    ),
                    onDns: (v) => _applyInput(
                      _inp.copyWith(bond: _inp.bond.copyWith(dns: v)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          OtherSectionTitle(l.t('Bridge 网桥')),
                          Text(l.t('虚拟化 / 容器桥接转发'), style: hintStyle),
                        ],
                      ),
                    ),
                    Text(
                      l.t('已启用 Bridge'),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch(
                      key: const Key('bond-bridge-enabled'),
                      value: inp.bridge.enabled,
                      onChanged: (v) => _applyInput(
                        _inp.copyWith(bridge: _inp.bridge.copyWith(enabled: v)),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                if (!inp.bridge.enabled)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l.t(
                        '未启用 Bridge。物理网卡或 Bond 可直接配置 IP；如需承载虚拟机 / 容器网桥，请勾选右上角启用。',
                      ),
                      style: hintStyle,
                    ),
                  ),
                if (inp.bridge.enabled) ...<Widget>[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        width: 150,
                        child: LabeledField(
                          label: l.t('Bridge 接口名'),
                          child: ToolField(
                            fieldKey: const Key('bond-bridge-name'),
                            controller: _bridgeNameCtrl,
                            hint: 'br0',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(
                                bridge: _inp.bridge.copyWith(name: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: LabeledField(
                          label: l.t('STP 优先级'),
                          child: ToolField(
                            fieldKey: const Key('bond-bridge-priority'),
                            controller: _bridgePriorityCtrl,
                            hint: '32768',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(
                                bridge: _inp.bridge.copyWith(priority: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 130,
                        child: LabeledField(
                          label: l.t('forward-delay（秒）'),
                          child: ToolField(
                            fieldKey: const Key('bond-bridge-forward-delay'),
                            controller: _bridgeForwardCtrl,
                            hint: '15',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(
                                bridge: _inp.bridge.copyWith(forwardDelay: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: LabeledField(
                          label: l.t('hello-time（秒）'),
                          child: ToolField(
                            fieldKey: const Key('bond-bridge-hello-time'),
                            controller: _bridgeHelloCtrl,
                            hint: '2',
                            onChanged: (v) => _applyInput(
                              _inp.copyWith(
                                bridge: _inp.bridge.copyWith(helloTime: v),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: LabeledField(
                          label: l.t('STP 开关'),
                          child: Row(
                            children: <Widget>[
                              Switch(
                                key: const Key('bond-bridge-stp'),
                                value: inp.bridge.stp,
                                onChanged: (v) => _applyInput(
                                  _inp.copyWith(
                                    bridge: _inp.bridge.copyWith(stp: v),
                                  ),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                inp.bridge.stp ? 'on' : 'off',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.t('成员端口'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (bridgeMembers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('—', style: hintStyle),
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (var i = 0; i < bridgeMembers.length; i++)
                        OpsCheckTile(
                          key: Key('bond-bridge-member-$i'),
                          label: bridgeMembers[i],
                          checked: inp.bridge.members.contains(
                            bridgeMembers[i],
                          ),
                          onChanged: (v) {
                            final next = List<String>.of(_inp.bridge.members);
                            if (v) {
                              if (!next.contains(bridgeMembers[i])) {
                                next.add(bridgeMembers[i]);
                              }
                            } else {
                              next.remove(bridgeMembers[i]);
                            }
                            _applyInput(
                              _inp.copyWith(
                                bridge: _inp.bridge.copyWith(members: next),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.t('IP 配置'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _ipFields(
                    l: l,
                    prefix: 'bond-bridge',
                    ip: inp.bridge,
                    addressCtrl: _bridgeAddressCtrl,
                    gatewayCtrl: _bridgeGatewayCtrl,
                    dnsCtrl: _bridgeDnsCtrl,
                    onMode: (v) => _applyInput(
                      _inp.copyWith(bridge: _inp.bridge.copyWith(ipMode: v)),
                    ),
                    onAddress: (v) => _applyInput(
                      _inp.copyWith(bridge: _inp.bridge.copyWith(address: v)),
                    ),
                    onGateway: (v) => _applyInput(
                      _inp.copyWith(bridge: _inp.bridge.copyWith(gateway: v)),
                    ),
                    onDns: (v) => _applyInput(
                      _inp.copyWith(bridge: _inp.bridge.copyWith(dns: v)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: OtherSectionTitle(l.t('VLAN 虚拟局域网'))),
                    OpsSmallButton(
                      key: const Key('bond-vlan-add'),
                      label: l.t('添加 VLAN'),
                      onTap: _addVlan,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    l.tt('802.1Q 子接口，共 {n} 个', <String, String>{
                      'n': '${inp.vlans.length}',
                    }),
                    style: hintStyle,
                  ),
                ),
                if (inp.vlans.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.t(
                        '未配置 VLAN。绑定/网桥接口可直接使用，也可以在其上划分多个 VLAN 子接口（接口名自动为 父接口.VLAN ID，例如 bond0.100）。',
                      ),
                      style: hintStyle,
                    ),
                  )
                else
                  for (var i = 0; i < inp.vlans.length; i++)
                    _vlanCard(l, inp, i, vlanParents),
                const SizedBox(height: 10),
                Text(
                  l.t(
                    'VLAN 的父接口只能是未被 Bond 占用的独立物理网卡、已启用的 Bond（未作为网桥成员时）或已启用的 Bridge；对端交换机端口需配置为 Trunk 并放行对应 VLAN。',
                  ),
                  style: hintStyle,
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty)
            ToolCard(
              key: const Key('bond-errors'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('参数有误')),
                  for (var i = 0; i < errors.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: OpsNotice(
                        message: l.t(errors[i]),
                        isError: true,
                        lineKey: Key('bond-error-$i'),
                      ),
                    ),
                ],
              ),
            )
          else
            ToolCard(
              key: const Key('bond-validation'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('校验结果')),
                  OpsNotice(
                    message: l.t(
                      '配置校验通过：接口名、VLAN ID、IP/CIDR、网关、STP 参数等检查均正常。应用前请确认交换机聚合/Trunk 配置与服务器一致，并准备好控制台回滚手段。',
                    ),
                    lineKey: const Key('bond-validation-ok'),
                  ),
                ],
              ),
            ),
          if (errors.isEmpty) ...[
            ToolCard(
              key: const Key('bond-results'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('生成结果')),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final tab in resultTabs)
                        OpsSmallButton(
                          key: Key('bond-tab-${tab.$1}'),
                          label: tab.$2,
                          filled: _tab == tab.$1,
                          onTap: () => setState(() => _tab = tab.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _OutputBlock(
                    textKey: Key('bond-output-${activeTab.$1}'),
                    copyButtonKey: const Key('bond-copy'),
                    text: activeTab.$3,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t(
                      '根据服务器实际使用的网络管理后端选择对应标签内容应用，不要在 NetworkManager、networking、systemd-networkd 之间重复接管同一批网卡；远程操作请先备份配置，并保留 IPMI / 云控制台 / 本地终端作为回滚入口。',
                    ),
                    style: hintStyle,
                  ),
                ],
              ),
            ),
            ToolCard(
              key: const Key('bond-risks'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('配置提示与风险')),
                  Row(
                    children: <Widget>[
                      Text(
                        l.t('风险等级'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _RiskTag(
                        level: overall,
                        label: l.t(kNetRiskLabel[overall]!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (risks.isEmpty)
                    Text(
                      l.t('未发现明显风险。仍建议在控制台或带外环境中验证配置，并保留回滚手段。'),
                      style: hintStyle,
                    )
                  else
                    for (var i = 0; i < risks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _RiskTag(
                              level: risks[i].level,
                              label: l.t(kNetRiskLabel[risks[i].level]!),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l.tt(
                                  risks[i].text,
                                  risks[i].vars ?? const <String, String>{},
                                ),
                                key: Key('bond-risk-$i'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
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
          ToolCard(
            key: const Key('bond-tips'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('配置说明与安全建议')),
                for (var i = 0; i < tips.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '• ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l.t(tips[i]),
                            key: Key('bond-tip-$i'),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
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

class _OutputBlock extends StatelessWidget {
  const _OutputBlock({
    required this.text,
    required this.copyLabel,
    required this.copiedLabel,
    required this.textKey,
    required this.copyButtonKey,
  });

  final String text;
  final String copyLabel;
  final String copiedLabel;
  final Key textKey;
  final Key copyButtonKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton.icon(
                key: copyButtonKey,
                onPressed: () => copyOtherText(context, text, copiedLabel),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(copyLabel, style: const TextStyle(fontSize: 11.5)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          SelectableText(
            text,
            key: textKey,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
