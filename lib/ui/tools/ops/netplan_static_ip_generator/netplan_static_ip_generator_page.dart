import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'netplan_static_ip_generator_core.dart';
import 'netplan_static_ip_generator_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '选择场景预设或直接填写表单，实时生成 Ubuntu / Debian 的 netplan YAML': <String>[
    '選擇情境預設或直接填寫表單，即時產生 Ubuntu / Debian 的 netplan YAML',
    'Pick a preset or fill in the form to generate Ubuntu / Debian netplan YAML in real time',
    'シナリオプリセットを選ぶかフォームに入力すると、Ubuntu / Debian の netplan YAML をリアルタイム生成します',
    'Elige un preajuste o rellena el formulario para generar YAML de netplan para Ubuntu / Debian en tiempo real',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Preajustes'],
  '单网卡静态 IP': <String>[
    '單網卡靜態 IP',
    'Single NIC static IP',
    '単一 NIC の静的 IP',
    'IP estática de una NIC',
  ],
  'eth0 配置 192.168.1.10/24 + 网关 + 公共 DNS': <String>[
    'eth0 設定 192.168.1.10/24 + 閘道 + 公共 DNS',
    'eth0 with 192.168.1.10/24, gateway and public DNS',
    'eth0 に 192.168.1.10/24・ゲートウェイ・パブリック DNS を設定',
    'eth0 con 192.168.1.10/24, puerta de enlace y DNS públicas',
  ],
  '双网卡（业务 + 内网）': <String>[
    '雙網卡（業務 + 內網）',
    'Dual NIC (business + internal)',
    'デュアル NIC（業務 + 内部）',
    'Doble NIC (negocio + interna)',
  ],
  'eth0 业务口带默认网关，eth1 内网口仅静态 IP': <String>[
    'eth0 業務埠帶預設閘道，eth1 內網埠僅靜態 IP',
    'eth0 business port with default gateway, eth1 internal port with static IP only',
    'eth0 業務ポートにデフォルトゲートウェイ、eth1 内部ポートは静的 IP のみ',
    'eth0 puerto de negocio con puerta de enlace, eth1 puerto interno solo con IP estática',
  ],
  '单网卡多 IP / VIP': <String>[
    '單網卡多 IP / VIP',
    'Single NIC with multiple IPs / VIP',
    '単一 NIC で複数 IP / VIP',
    'Una NIC con varias IP / VIP',
  ],
  '一个网卡同时配置主地址与附加地址': <String>[
    '一個網卡同時設定主地址與附加地址',
    'One NIC configured with primary and additional addresses',
    '1 つの NIC に主アドレスと追加アドレスを設定',
    'Una NIC con dirección principal y direcciones adicionales',
  ],
  '静态 IP + 多条路由': <String>[
    '靜態 IP + 多條路由',
    'Static IP with multiple routes',
    '静的 IP + 複数ルート',
    'IP estática con varias rutas',
  ],
  '配置默认网关，并追加内网网段静态路由': <String>[
    '設定預設閘道，並追加內網網段靜態路由',
    'Default gateway plus additional static routes for internal subnets',
    'デフォルトゲートウェイに加え、内部サブネットの静的ルートを追加',
    'Puerta de enlace predeterminada más rutas estáticas para subredes internas',
  ],
  'IPv4 + IPv6 双栈': <String>[
    'IPv4 + IPv6 雙棧',
    'IPv4 + IPv6 dual stack',
    'IPv4 + IPv6 デュアルスタック',
    'Doble pila IPv4 + IPv6',
  ],
  'eth0 同时配置 IPv4 与 IPv6 地址和默认路由': <String>[
    'eth0 同時設定 IPv4 與 IPv6 位址和預設路由',
    'eth0 with both IPv4 and IPv6 addresses and default routes',
    'eth0 に IPv4 と IPv6 のアドレスおよびデフォルトルートを設定',
    'eth0 con direcciones IPv4 e IPv6 y rutas predeterminadas',
  ],
  '全局选项': <String>['全域選項', 'Global options', 'グローバルオプション', 'Opciones globales'],
  '配置文件名（写入 /etc/netplan/）': <String>[
    '設定檔名稱（寫入 /etc/netplan/）',
    'Config filename (under /etc/netplan/)',
    '設定ファイル名（/etc/netplan/ に書き込み）',
    'Nombre de archivo (en /etc/netplan/)',
  ],
  'Renderer（网络渲染后端）': <String>[
    'Renderer（網路渲染後端）',
    'Renderer (network backend)',
    'Renderer（ネットワークバックエンド）',
    'Renderer (backend de red)',
  ],
  '不指定（使用系统默认 renderer）': <String>[
    '不指定（使用系統預設 renderer）',
    'Unspecified (use system default renderer)',
    '指定しない（システム既定の renderer を使用）',
    'Sin especificar (usar renderer del sistema)',
  ],
  'networkd（systemd-networkd）': <String>[
    'networkd（systemd-networkd）',
    'networkd (systemd-networkd)',
    'networkd（systemd-networkd）',
    'networkd (systemd-networkd)',
  ],
  'NetworkManager': <String>[
    'NetworkManager',
    'NetworkManager',
    'NetworkManager',
    'NetworkManager',
  ],
  '不确定后端时保持「不指定」即可；networkd 对应 systemd-networkd，NetworkManager 对应桌面版或使用 nmcli 管理的服务器。':
      <String>[
        '不確定後端時保持「不指定」即可；networkd 對應 systemd-networkd，NetworkManager 對應桌面版或使用 nmcli 管理的主機。',
        'Keep "Unspecified" if unsure; networkd maps to systemd-networkd, NetworkManager suits desktops or servers managed via nmcli.',
        '不明な場合は「指定しない」のままで構いません。networkd は systemd-networkd、NetworkManager はデスクトップや nmcli 管理のサーバー向けです。',
        'Si no estás seguro, deja "Sin especificar"; networkd corresponde a systemd-networkd y NetworkManager a escritorios o servidores gestionados con nmcli.',
      ],
  '网卡接口（共 {n} 个）': <String>[
    '網卡介面（共 {n} 個）',
    'Network interfaces ({n})',
    'ネットワークインターフェース（{n} 個）',
    'Interfaces de red ({n})',
  ],
  '添加网卡': <String>['新增網卡', 'Add interface', 'インターフェースを追加', 'Añadir interfaz'],
  '网卡 #{n}': <String>[
    '網卡 #{n}',
    'Interface #{n}',
    'インターフェース #{n}',
    'Interfaz #{n}',
  ],
  '接口：{name}': <String>[
    '介面：{name}',
    'Interface: {name}',
    'インターフェース：{name}',
    'Interfaz: {name}',
  ],
  '删除': <String>['刪除', 'Remove', '削除', 'Eliminar'],
  '未命名网卡': <String>[
    '未命名網卡',
    'Unnamed interface',
    '名前なしインターフェース',
    'Interfaz sin nombre',
  ],
  '网卡名': <String>['網卡名稱', 'Interface name', 'インターフェース名', 'Nombre de interfaz'],
  'MAC 地址（可选，按 MAC 匹配）': <String>[
    'MAC 位址（選填，依 MAC 比對）',
    'MAC address (optional, match by MAC)',
    'MAC アドレス（任意、MAC で照合）',
    'Dirección MAC (opcional, coincidencia por MAC)',
  ],
  'MTU（可选）': <String>['MTU（選填）', 'MTU (optional)', 'MTU（任意）', 'MTU (opcional)'],
  'optional（未插网线也允许启动）': <String>[
    'optional（未插網路線也允許啟動）',
    'optional (allow boot even without cable)',
    'optional（ケーブル未接続でも起動を許可）',
    'optional (permitir arranque sin cable)',
  ],
  '静态 IP 地址（CIDR，每行一个或用逗号分隔，支持 IPv4 / IPv6）': <String>[
    '靜態 IP 位址（CIDR，每行一個或用逗號分隔，支援 IPv4 / IPv6）',
    'Static IP addresses (CIDR, one per line or comma-separated, IPv4 / IPv6)',
    '静的 IP アドレス（CIDR、1 行に 1 つまたはカンマ区切り、IPv4 / IPv6 対応）',
    'Direcciones IP estáticas (CIDR, una por línea o separadas por comas, IPv4 / IPv6)',
  ],
  '默认网关（IPv4 / IPv6，可选）': <String>[
    '預設閘道（IPv4 / IPv6，選填）',
    'Default gateway (IPv4 / IPv6, optional)',
    'デフォルトゲートウェイ（IPv4 / IPv6、任意）',
    'Puerta de enlace predeterminada (IPv4 / IPv6, opcional)',
  ],
  '网关 metric（可选）': <String>[
    '閘道 metric（選填）',
    'Gateway metric (optional)',
    'ゲートウェイ metric（任意）',
    'Métrica de puerta de enlace (opcional)',
  ],
  'DNS 服务器（逗号 / 空格分隔）': <String>[
    'DNS 伺服器（逗號 / 空格分隔）',
    'DNS servers (comma / space separated)',
    'DNS サーバー（カンマ / スペース区切り）',
    'Servidores DNS (separados por comas / espacios)',
  ],
  'DNS 搜索域（可选，逗号分隔）': <String>[
    'DNS 搜尋網域（選填，逗號分隔）',
    'DNS search domains (optional, comma-separated)',
    'DNS 検索ドメイン（任意、カンマ区切り）',
    'Dominios de búsqueda DNS (opcional, separados por comas)',
  ],
  '用 ip -br link 查看实际网卡名。默认网关会写成 netplan 的 routes: to: default；多网卡均有默认网关时，建议设置不同的 metric。':
      <String>[
        '用 ip -br link 查看實際網卡名稱。預設閘道會寫成 netplan 的 routes: to: default；多網卡均有預設閘道時，建議設定不同的 metric。',
        'Use ip -br link to check interface names. Default gateways are written as routes: to: default; use distinct metrics if multiple NICs have default gateways.',
        'ip -br link で実際のインターフェース名を確認してください。デフォルトゲートウェイは netplan の routes: to: default として出力されます。複数 NIC にデフォルトゲートウェイがある場合は metric を分けることを推奨します。',
        'Usa ip -br link para ver los nombres reales de las interfaces. Las puertas de enlace predeterminadas se escriben como routes: to: default; si varias NIC tienen puerta de enlace, usa métricas distintas.',
      ],
  '附加静态路由（可选，共 {n} 条）': <String>[
    '附加靜態路由（選填，共 {n} 條）',
    'Additional static routes (optional, {n})',
    '追加静的ルート（任意、{n} 件）',
    'Rutas estáticas adicionales (opcional, {n})',
  ],
  '添加路由': <String>['新增路由', 'Add route', 'ルートを追加', 'Añadir ruta'],
  '未配置附加静态路由。如需访问经由其他网关到达的网段（如内网专线、对端 VPC、多网段互联），可点击「添加路由」。': <String>[
    '未設定附加靜態路由。如需存取經由其他閘道到達的網段（如內網專線、對端 VPC、多網段互聯），可點擊「新增路由」。',
    'No additional static routes. To reach subnets via another gateway (leased line, peer VPC, multi-subnet interconnect), click "Add route".',
    '追加静的ルートは設定されていません。別のゲートウェイ経由のサブネット（専用線、対向 VPC、複数サブネット接続など）へ到達したい場合は「ルートを追加」をクリックしてください。',
    'No hay rutas estáticas adicionales. Para alcanzar subredes mediante otra puerta de enlace (línea dedicada, VPC remota, interconexión de subredes), pulsa "Añadir ruta".',
  ],
  '所在网卡': <String>['所在網卡', 'Interface', '対象インターフェース', 'Interfaz'],
  '目标网段 CIDR': <String>[
    '目標網段 CIDR',
    'Destination CIDR',
    '宛先 CIDR',
    'CIDR de destino',
  ],
  '下一跳 via': <String>[
    '下一跳 via',
    'Next hop via',
    'ネクストホップ via',
    'Siguiente salto via',
  ],
  'metric（可选）': <String>[
    'metric（選填）',
    'metric (optional)',
    'metric（任意）',
    'metric (opcional)',
  ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータに誤りがあります',
    'Parámetros no válidos',
  ],
  '配置校验通过：网卡名、IP/CIDR、网关、DNS、路由与 metric 等检查均正常。应用前建议先用 sudo netplan try 验证，60 秒内不确认会自动回滚。':
      <String>[
        '設定校驗通過：網卡名稱、IP/CIDR、閘道、DNS、路由與 metric 等檢查均正常。套用前建議先用 sudo netplan try 驗證，60 秒內不確認會自動回滾。',
        'Validation passed: interface names, IP/CIDR, gateways, DNS, routes and metrics are all OK. Verify with sudo netplan try first; it auto-rolls back after 60 seconds without confirmation.',
        '検証に成功しました：インターフェース名、IP/CIDR、ゲートウェイ、DNS、ルート、metric などのチェックはすべて正常です。適用前に sudo netplan try で確認することを推奨します（60 秒以内に確定しないと自動でロールバックされます）。',
        'Validación correcta: nombres de interfaz, IP/CIDR, puertas de enlace, DNS, rutas y métricas están bien. Antes de aplicar, prueba con sudo netplan try; si no confirmas en 60 s, se revierte automáticamente.',
      ],
  'netplan YAML': <String>[
    'netplan YAML',
    'netplan YAML',
    'netplan YAML',
    'netplan YAML',
  ],
  '{n} 个网卡': <String>[
    '{n} 個網卡',
    '{n} interfaces',
    '{n} 個のインターフェース',
    '{n} interfaces',
  ],
  '{n} 个地址': <String>[
    '{n} 個位址',
    '{n} addresses',
    '{n} 個のアドレス',
    '{n} direcciones',
  ],
  '{n} 条附加路由': <String>[
    '{n} 條附加路由',
    '{n} additional routes',
    '{n} 件の追加ルート',
    '{n} rutas adicionales',
  ],
  '{n} 个默认网关': <String>[
    '{n} 個預設閘道',
    '{n} default gateways',
    '{n} 個のデフォルトゲートウェイ',
    '{n} puertas de enlace predeterminadas',
  ],
  '请将 YAML 保存到 /etc/netplan/{name} 并设置 chmod 600；远程改网络前先备份配置并准备 IPMI / 云控制台 / 本地终端。':
      <String>[
        '請將 YAML 儲存到 /etc/netplan/{name} 並設定 chmod 600；遠端改網路前先備份設定並準備 IPMI / 雲端控制台 / 本地終端。',
        'Save the YAML to /etc/netplan/{name} with mode 600; back up first and keep IPMI / cloud console / local terminal ready before remote network changes.',
        'YAML を /etc/netplan/{name} に保存し chmod 600 を設定してください。リモートでネットワークを変更する前に設定をバックアップし、IPMI / クラウドコンソール / ローカル端末を用意してください。',
        'Guarda el YAML en /etc/netplan/{name} con chmod 600; antes de cambiar la red en remoto, haz copia de seguridad y ten listo IPMI / consola en la nube / terminal local.',
      ],
  '配置风险提示': <String>[
    '設定風險提示',
    'Configuration risk check',
    '設定のリスク警告',
    'Avisos de riesgo de configuración',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '未发现明显风险。仍建议应用前备份配置并准备带外控制台': <String>[
    '未發現明顯風險。仍建議套用前備份設定並準備帶外控制台',
    'No obvious risks. Still back up the config and prepare out-of-band console access before applying',
    '明らかなリスクは見つかりませんでした。適用前に設定をバックアップし、アウトオブバンドコンソールを用意することを推奨します',
    'No se detectaron riesgos evidentes. Aun así, haz copia de seguridad y prepara una consola fuera de banda antes de aplicar',
  ],
  '未指定 renderer：netplan 会使用系统默认后端，建议根据系统显式指定 networkd 或 NetworkManager':
      <String>[
        '未指定 renderer：netplan 會使用系統預設後端，建議依系統顯式指定 networkd 或 NetworkManager',
        'Renderer unspecified: netplan uses the system default; explicitly set networkd or NetworkManager',
        'renderer 未指定：netplan はシステム既定のバックエンドを使用します。システムに応じて networkd または NetworkManager を明示的に指定することを推奨します',
        'Renderer sin especificar: netplan usa el backend predeterminado del sistema; especifica networkd o NetworkManager según corresponda',
      ],
  '配置了多个默认网关或默认路由：请确认业务流量走向，并为同协议族默认网关设置不同 metric': <String>[
    '設定了多個預設閘道或預設路由：請確認業務流量走向，並為同協定族預設閘道設定不同 metric',
    'Multiple default gateways/routes configured: confirm traffic paths and use distinct metrics for same-family defaults',
    '複数のデフォルトゲートウェイ／デフォルトルートが設定されています：トラフィックの経路を確認し、同じプロトコルファミリーのデフォルトゲートウェイには異なる metric を設定してください',
    'Se configuraron varias puertas de enlace/rutas predeterminadas: confirma el flujo del tráfico y usa métricas distintas para puertas del mismo protocolo',
  ],
  '未配置默认网关：服务器可能无法访问其它网段，如仅内网互联可忽略': <String>[
    '未設定預設閘道：伺服器可能無法存取其他網段，如僅內網互聯可忽略',
    'No default gateway: the server may not reach other subnets (ignore for isolated internal links)',
    'デフォルトゲートウェイが未設定です：他のサブネットへアクセスできない可能性があります（内部接続のみの場合は無視できます）',
    'Sin puerta de enlace predeterminada: el servidor podría no alcanzar otras subredes (ignorable si solo hay interconexión interna)',
  ],
  '存在未配置 DNS 服务器的网卡：可能需要手动维护 /etc/resolv.conf': <String>[
    '存在未設定 DNS 伺服器的網卡：可能需要手動維護 /etc/resolv.conf',
    'Some interface has no DNS server: you may need to maintain /etc/resolv.conf manually',
    'DNS サーバーが未設定のインターフェースがあります：/etc/resolv.conf を手動で管理する必要があるかもしれません',
    'Hay una interfaz sin servidor DNS: es posible que debas mantener /etc/resolv.conf manualmente',
  ],
  '使用 match: macaddress 按 MAC 匹配网卡：更换网卡后配置不会自动生效，请同步更新 macaddress': <String>[
    '使用 match: macaddress 依 MAC 比對網卡：更換網卡後設定不會自動生效，請同步更新 macaddress',
    'Using match: macaddress: after replacing the NIC the config will not apply; update macaddress accordingly',
    'match: macaddress で MAC 照合しています：NIC を交換すると設定が自動適用されなくなるため、macaddress を更新してください',
    'Se usa match: macaddress para coincidir la NIC: tras cambiar la tarjeta la configuración no se aplicará; actualiza macaddress',
  ],
  '附加静态路由未设置 metric：多条同目标路由时可能产生优先级冲突': <String>[
    '附加靜態路由未設定 metric：多條同目標路由時可能產生優先級衝突',
    'Additional route without metric: multiple routes to the same destination may conflict',
    '追加静的ルートに metric が未設定です：同じ宛先への複数ルートで優先順位が競合する可能性があります',
    'Ruta adicional sin metric: varias rutas al mismo destino pueden entrar en conflicto',
  ],
  '配置文件名不是 01-netcfg.yaml：请确认 /etc/netplan/ 下没有其它配置冲突': <String>[
    '設定檔名稱不是 01-netcfg.yaml：請確認 /etc/netplan/ 下沒有其他設定衝突',
    'Filename is not 01-netcfg.yaml: ensure no other config conflicts under /etc/netplan/',
    '設定ファイル名が 01-netcfg.yaml ではありません：/etc/netplan/ 配下に他の設定との競合がないか確認してください',
    'El nombre no es 01-netcfg.yaml: comprueba que no haya otros conflictos en /etc/netplan/',
  ],
  '应用与验证': <String>[
    '套用與驗證',
    'Apply & verify',
    '適用と検証',
    'Aplicación y verificación',
  ],
  '先 netplan generate 校验，再 netplan try 测试（60 秒内不确认自动回滚），确认后用 netplan apply 应用':
      <String>[
        '先 netplan generate 校驗，再 netplan try 測試（60 秒內不確認自動回滾），確認後用 netplan apply 套用',
        'Validate with netplan generate, test with netplan try (auto rollback after 60s), then apply with netplan apply',
        'まず netplan generate で検証し、netplan try でテスト（60 秒以内に確定しないと自動ロールバック）、確認後に netplan apply で適用します',
        'Valida con netplan generate, prueba con netplan try (revierte automáticamente en 60 s) y aplica con netplan apply',
      ],
  '修改网络配置可能导致远程 SSH 断线，务必先备份并在带外控制台操作；sudo netplan try 会在 60 秒内未确认时自动回滚到原配置。':
      <String>[
        '修改網路設定可能導致遠端 SSH 斷線，務必先備份並在帶外控制台操作；sudo netplan try 會在 60 秒內未確認時自動回滾到原設定。',
        'Network changes may drop remote SSH; back up first and use out-of-band console. sudo netplan try auto-rolls back after 60 seconds without confirmation.',
        'ネットワーク設定の変更でリモート SSH が切断される可能性があるため、必ずバックアップし、アウトオブバンドコンソールで操作してください。sudo netplan try は 60 秒以内に確認しないと元の設定へ自動ロールバックします。',
        'Cambiar la red puede cortar la SSH remota; haz copia de seguridad y usa consola fuera de banda. sudo netplan try revierte automáticamente si no confirmas en 60 s.',
      ],
  '配置说明与安全建议': <String>[
    '設定說明與安全建議',
    'Usage notes & security tips',
    '設定の説明とセキュリティ推奨事項',
    'Notas de configuración y seguridad',
  ],
  'Netplan 是 Ubuntu 18.04+ / Debian 10+ 的网络配置抽象层，后端由 renderer 决定：Ubuntu Server 通常是 networkd，桌面与部分云镜像使用 NetworkManager。':
      <String>[
        'Netplan 是 Ubuntu 18.04+ / Debian 10+ 的網路設定抽象層，後端由 renderer 決定：Ubuntu Server 通常是 networkd，桌面與部分雲端映像使用 NetworkManager。',
        'Netplan is the network abstraction for Ubuntu 18.04+ / Debian 10+; the backend is chosen by renderer (usually networkd on Ubuntu Server, NetworkManager on desktops and some cloud images).',
        'Netplan は Ubuntu 18.04+ / Debian 10+ のネットワーク設定抽象化レイヤーで、バックエンドは renderer により決まります：Ubuntu Server は通常 networkd、デスクトップや一部のクラウドイメージは NetworkManager を使います。',
        'Netplan es la capa de abstracción de red de Ubuntu 18.04+ / Debian 10+; el backend lo decide el renderer (normalmente networkd en Ubuntu Server y NetworkManager en escritorios y algunas imágenes de nube).',
      ],
  '默认网关生成在 routes: 下（to: default 或 "::/0"），不再使用已废弃的 gateway4 / gateway6 字段，兼容较新的 netplan 版本。':
      <String>[
        '預設閘道產生在 routes: 下（to: default 或 "::/0"），不再使用已廢棄的 gateway4 / gateway6 欄位，相容較新的 netplan 版本。',
        'Default gateways are emitted under routes: (to: default or "::/0") instead of the deprecated gateway4 / gateway6 fields for newer netplan compatibility.',
        'デフォルトゲートウェイは routes: の下（to: default または "::/0"）に出力され、非推奨の gateway4 / gateway6 フィールドは使いません。新しい netplan バージョンと互換性があります。',
        'Las puertas de enlace predeterminadas se generan bajo routes: (to: default o "::/0"), sin usar los campos obsoletos gateway4 / gateway6, compatible con versiones recientes de netplan.',
      ],
  '静态 IP 地址使用 CIDR 写法（如 192.168.1.10/24），同一个网卡可配置多个地址或同时配置 IPv4 与 IPv6；地址与 DNS 支持 IPv6。':
      <String>[
        '靜態 IP 位址使用 CIDR 寫法（如 192.168.1.10/24），同一個網卡可設定多個位址或同時設定 IPv4 與 IPv6；位址與 DNS 支援 IPv6。',
        'Static IPs use CIDR (e.g. 192.168.1.10/24); one NIC can hold multiple addresses or both IPv4 and IPv6; addresses and DNS support IPv6.',
        '静的 IP アドレスは CIDR 表記（例：192.168.1.10/24）です。1 つの NIC に複数のアドレスや IPv4 と IPv6 の両方を設定でき、アドレスと DNS は IPv6 に対応します。',
        'Las IP estáticas usan notación CIDR (p. ej. 192.168.1.10/24); una NIC puede tener varias direcciones o IPv4 e IPv6 a la vez; direcciones y DNS admiten IPv6.',
      ],
  '填写 MAC 地址会生成 match: macaddress，适合网卡名可能变化的环境；网卡改名场景请结合 set-name 使用。':
      <String>[
        '填寫 MAC 位址會產生 match: macaddress，適合網卡名稱可能變化的環境；網卡改名情境請結合 set-name 使用。',
        'Filling MAC generates match: macaddress, useful when interface names may change; combine with set-name for renaming.',
        'MAC アドレスを入力すると match: macaddress が生成され、インターフェース名が変わりうる環境に適しています。名前変更を行う場合は set-name と併用してください。',
        'Rellenar la MAC genera match: macaddress, útil cuando los nombres de interfaz pueden cambiar; combínalo con set-name para renombrar.',
      ],
  '云服务器常自带 /etc/netplan/50-cloud-init.yaml，写入前先 ls /etc/netplan/ 检查，必要时清理或禁用 cloud-init 网络配置，避免多份配置互相覆盖。':
      <String>[
        '雲端伺服器常自帶 /etc/netplan/50-cloud-init.yaml，寫入前先 ls /etc/netplan/ 檢查，必要時清理或停用 cloud-init 網路設定，避免多份設定互相覆蓋。',
        'Cloud servers often ship /etc/netplan/50-cloud-init.yaml; run ls /etc/netplan/ first and disable cloud-init networking if needed to avoid conflicting configs.',
        'クラウドサーバーには /etc/netplan/50-cloud-init.yaml が同梱されていることが多いため、書き込む前に ls /etc/netplan/ で確認し、必要なら cloud-init のネットワーク設定を無効化して競合を防いでください。',
        'Los servidores en la nube suelen incluir /etc/netplan/50-cloud-init.yaml; ejecuta ls /etc/netplan/ antes y desactiva la red de cloud-init si es necesario para evitar conflictos.',
      ],
  '保存到 /etc/netplan/ 后权限应为 600（属主 root），应用前先 netplan generate 校验，再 netplan try / netplan apply。':
      <String>[
        '儲存到 /etc/netplan/ 後權限應為 600（擁有者 root），套用前先 netplan generate 校驗，再 netplan try / netplan apply。',
        'Keep files under /etc/netplan/ at mode 600 owned by root; run netplan generate, then netplan try / netplan apply.',
        '/etc/netplan/ に保存した後の権限は 600（所有者 root）にしてください。適用前に netplan generate で検証し、netplan try / netplan apply を実行します。',
        'Los archivos en /etc/netplan/ deben tener permisos 600 y propietario root; antes de aplicar, ejecuta netplan generate y luego netplan try / netplan apply.',
      ],
  '配置文件名不能为空': <String>[
    '設定檔名稱不能為空',
    'Config filename cannot be empty',
    '設定ファイル名を空にできません',
    'El nombre de archivo no puede estar vacío',
  ],
  '配置文件名格式无效（仅文件名，需以 .yaml 或 .yml 结尾）': <String>[
    '設定檔名稱格式無效（僅檔名，需以 .yaml 或 .yml 結尾）',
    'Invalid filename (basename only, must end with .yaml or .yml)',
    '設定ファイル名の形式が無効です（ファイル名のみ、.yaml または .yml で終わる必要があります）',
    'Nombre de archivo no válido (solo nombre, debe terminar en .yaml o .yml)',
  ],
  '至少需要一个网卡接口': <String>[
    '至少需要一個網卡介面',
    'At least one network interface is required',
    '少なくとも 1 つのネットワークインターフェースが必要です',
    'Se requiere al menos una interfaz de red',
  ],
  '网卡名称不能为空': <String>[
    '網卡名稱不能為空',
    'Interface name cannot be empty',
    'インターフェース名を空にできません',
    'El nombre de interfaz no puede estar vacío',
  ],
  '网卡名称格式无效（最多 15 个字符，仅允许字母、数字、下划线、点号、连字符与冒号）': <String>[
    '網卡名稱格式無效（最多 15 個字元，僅允許字母、數字、底線、點號、連字號與冒號）',
    'Invalid interface name (max 15 chars; letters, digits, underscore, dot, hyphen and colon only)',
    'インターフェース名の形式が無効です（最大 15 文字、英数字・アンダースコア・ドット・ハイフン・コロンのみ）',
    'Nombre de interfaz no válido (máx. 15 caracteres; solo letras, dígitos, guion bajo, punto, guion y dos puntos)',
  ],
  'MAC 地址格式无效（如 aa:bb:cc:dd:ee:ff）': <String>[
    'MAC 位址格式無效（如 aa:bb:cc:dd:ee:ff）',
    'Invalid MAC address (e.g. aa:bb:cc:dd:ee:ff)',
    'MAC アドレスの形式が無効です（例：aa:bb:cc:dd:ee:ff）',
    'Dirección MAC no válida (p. ej. aa:bb:cc:dd:ee:ff)',
  ],
  'MTU 必须为 68-65535 之间的整数': <String>[
    'MTU 必須為 68-65535 之間的整數',
    'MTU must be an integer between 68 and 65535',
    'MTU は 68〜65535 の整数である必要があります',
    'La MTU debe ser un entero entre 68 y 65535',
  ],
  '至少需要一个静态 IP 地址': <String>[
    '至少需要一個靜態 IP 位址',
    'At least one static IP address is required',
    '少なくとも 1 つの静的 IP アドレスが必要です',
    'Se requiere al menos una dirección IP estática',
  ],
  'IP/CIDR 格式无效（应为 地址/前缀，如 192.168.1.10/24）': <String>[
    'IP/CIDR 格式無效（應為 位址/前綴，如 192.168.1.10/24）',
    'Invalid IP/CIDR (expected address/prefix, e.g. 192.168.1.10/24)',
    'IP/CIDR の形式が無効です（アドレス/プレフィックス形式、例：192.168.1.10/24）',
    'IP/CIDR no válido (se espera dirección/prefijo, p. ej. 192.168.1.10/24)',
  ],
  '默认网关格式无效（应为 IPv4 或 IPv6 地址）': <String>[
    '預設閘道格式無效（應為 IPv4 或 IPv6 位址）',
    'Invalid default gateway (expected IPv4 or IPv6 address)',
    'デフォルトゲートウェイの形式が無効です（IPv4 または IPv6 アドレス）',
    'Puerta de enlace predeterminada no válida (se espera dirección IPv4 o IPv6)',
  ],
  'DNS 服务器格式无效（应为 IPv4 或 IPv6 地址）': <String>[
    'DNS 伺服器格式無效（應為 IPv4 或 IPv6 位址）',
    'Invalid DNS server (expected IPv4 or IPv6 address)',
    'DNS サーバーの形式が無効です（IPv4 または IPv6 アドレス）',
    'Servidor DNS no válido (se espera dirección IPv4 o IPv6)',
  ],
  'DNS 搜索域格式无效（应为域名，如 example.com）': <String>[
    'DNS 搜尋網域格式無效（應為網域名稱，如 example.com）',
    'Invalid DNS search domain (expected a domain name, e.g. example.com)',
    'DNS 検索ドメインの形式が無効です（ドメイン名、例：example.com）',
    'Dominio de búsqueda DNS no válido (se espera un nombre de dominio, p. ej. example.com)',
  ],
  'metric 必须为 0-4294967295 之间的整数': <String>[
    'metric 必須為 0-4294967295 之間的整數',
    'metric must be an integer between 0 and 4294967295',
    'metric は 0〜4294967295 の整数である必要があります',
    'metric debe ser un entero entre 0 y 4294967295',
  ],
  '默认网关协议族需与网卡地址协议族一致': <String>[
    '預設閘道協定族需與網卡位址協定族一致',
    'Default gateway family must match the interface address family',
    'デフォルトゲートウェイのプロトコルファミリーをインターフェースアドレスと一致させる必要があります',
    'La familia de la puerta de enlace debe coincidir con la de la dirección de la interfaz',
  ],
  '默认网关不在网卡地址所在网段内': <String>[
    '預設閘道不在網卡位址所在網段內',
    'Default gateway is outside the interface subnet',
    'デフォルトゲートウェイがインターフェースアドレスのサブネット外にあります',
    'La puerta de enlace está fuera de la subred de la interfaz',
  ],
  'IP 地址重复': <String>[
    'IP 位址重複',
    'Duplicate IP address',
    'IP アドレスが重複しています',
    'Dirección IP duplicada',
  ],
  '网卡名称重复': <String>[
    '網卡名稱重複',
    'Duplicate interface name',
    'インターフェース名が重複しています',
    'Nombre de interfaz duplicado',
  ],
  '存在网段重叠（同一或不同网卡的 IP 子网相互重叠）': <String>[
    '存在網段重疊（同一或不同網卡的 IP 子網相互重疊）',
    'Overlapping subnets detected across interfaces',
    'サブネットの重複があります（同一または別インターフェースの IP サブネットが重なっています）',
    'Subredes solapadas (las subredes IP de la misma o distinta interfaz se superponen)',
  ],
  '附加路由必须选择所在网卡': <String>[
    '附加路由必須選擇所在網卡',
    'Additional route must select an interface',
    '追加ルートには対象インターフェースを選択する必要があります',
    'La ruta adicional debe seleccionar una interfaz',
  ],
  '附加路由目标网段格式无效（应为 CIDR，如 10.0.0.0/8）': <String>[
    '附加路由目標網段格式無效（應為 CIDR，如 10.0.0.0/8）',
    'Invalid route destination (expected CIDR, e.g. 10.0.0.0/8)',
    '追加ルートの宛先形式が無効です（CIDR、例：10.0.0.0/8）',
    'Destino de ruta no válido (se espera CIDR, p. ej. 10.0.0.0/8)',
  ],
  '附加路由下一跳格式无效（应为 IPv4 或 IPv6 地址）': <String>[
    '附加路由下一跳格式無效（應為 IPv4 或 IPv6 位址）',
    'Invalid route next hop (expected IPv4 or IPv6 address)',
    '追加ルートのネクストホップ形式が無効です（IPv4 または IPv6 アドレス）',
    'Siguiente salto de ruta no válido (se espera dirección IPv4 o IPv6)',
  ],
  '附加路由目标网段与下一跳协议族不一致': <String>[
    '附加路由目標網段與下一跳協定族不一致',
    'Route destination and next hop families do not match',
    '追加ルートの宛先とネクストホップのプロトコルファミリーが一致しません',
    'La familia del destino y del siguiente salto no coinciden',
  ],
  '同一协议族存在多个默认网关时，请为每个网关设置不同的 metric': <String>[
    '同一協定族存在多個預設閘道時，請為每個閘道設定不同的 metric',
    'Multiple default gateways for the same family need distinct metrics',
    '同じプロトコルファミリーに複数のデフォルトゲートウェイがある場合は、それぞれ異なる metric を設定してください',
    'Si hay varias puertas de enlace predeterminadas del mismo protocolo, asigna métricas distintas a cada una',
  ],
});

class _IfaceRow {
  _IfaceRow(NetplanIfaceInput v)
    : id = v.id,
      optional = v.optional,
      name = TextEditingController(text: v.name),
      mac = TextEditingController(text: v.mac),
      mtu = TextEditingController(text: v.mtu),
      addresses = TextEditingController(text: v.addresses),
      gateway = TextEditingController(text: v.gateway),
      gatewayMetric = TextEditingController(text: v.gatewayMetric),
      dns = TextEditingController(text: v.dns),
      dnsSearch = TextEditingController(text: v.dnsSearch);

  final String id;
  bool optional;
  final TextEditingController name;
  final TextEditingController mac;
  final TextEditingController mtu;
  final TextEditingController addresses;
  final TextEditingController gateway;
  final TextEditingController gatewayMetric;
  final TextEditingController dns;
  final TextEditingController dnsSearch;

  NetplanIfaceInput toInput() => NetplanIfaceInput(
    id: id,
    name: name.text,
    mac: mac.text,
    mtu: mtu.text,
    optional: optional,
    addresses: addresses.text,
    gateway: gateway.text,
    gatewayMetric: gatewayMetric.text,
    dns: dns.text,
    dnsSearch: dnsSearch.text,
  );

  void dispose() {
    name.dispose();
    mac.dispose();
    mtu.dispose();
    addresses.dispose();
    gateway.dispose();
    gatewayMetric.dispose();
    dns.dispose();
    dnsSearch.dispose();
  }
}

class _RouteRow {
  _RouteRow(NetplanRouteInput v)
    : id = v.id,
      ifaceId = v.ifaceId,
      to = TextEditingController(text: v.to),
      via = TextEditingController(text: v.via),
      metric = TextEditingController(text: v.metric);

  final String id;
  String ifaceId;
  final TextEditingController to;
  final TextEditingController via;
  final TextEditingController metric;

  NetplanRouteInput toInput() => NetplanRouteInput(
    id: id,
    ifaceId: ifaceId,
    to: to.text,
    via: via.text,
    metric: metric.text,
  );

  void dispose() {
    to.dispose();
    via.dispose();
    metric.dispose();
  }
}

class NetplanStaticIpGeneratorPage extends StatefulWidget {
  const NetplanStaticIpGeneratorPage({super.key});

  @override
  State<NetplanStaticIpGeneratorPage> createState() =>
      _NetplanStaticIpGeneratorPageState();
}

class _NetplanStaticIpGeneratorPageState
    extends State<NetplanStaticIpGeneratorPage> {
  late final TextEditingController _filenameCtrl;
  NetplanRenderer _renderer = NetplanRenderer.unspecified;
  final List<_IfaceRow> _ifaces = <_IfaceRow>[];
  final List<_RouteRow> _routes = <_RouteRow>[];

  @override
  void initState() {
    super.initState();
    final def = cloneNetplanInput(kDefaultNetplanInput);
    _filenameCtrl = TextEditingController(text: def.filename);
    _renderer = def.renderer;
    _ifaces.addAll(def.interfaces.map(_IfaceRow.new));
    _routes.addAll(def.routes.map(_RouteRow.new));
  }

  @override
  void dispose() {
    _filenameCtrl.dispose();
    for (final r in _ifaces) {
      r.dispose();
    }
    for (final r in _routes) {
      r.dispose();
    }
    super.dispose();
  }

  void _applyPreset(NetplanPreset preset) {
    final inp = presetToInput(preset);
    setState(() {
      for (final r in _ifaces) {
        r.dispose();
      }
      for (final r in _routes) {
        r.dispose();
      }
      _filenameCtrl.text = inp.filename;
      _renderer = inp.renderer;
      _ifaces
        ..clear()
        ..addAll(inp.interfaces.map(_IfaceRow.new));
      _routes
        ..clear()
        ..addAll(inp.routes.map(_RouteRow.new));
    });
  }

  String _nextId(List<String> ids, String prefix) {
    final used = ids.toSet();
    var n = ids.length + 1;
    while (used.contains('$prefix$n')) {
      n += 1;
    }
    return '$prefix$n';
  }

  void _addIface() {
    final id = _nextId(_ifaces.map((e) => e.id).toList(), 'nic-');
    final n = _ifaces.length + 1;
    final item = NetplanIfaceInput(
      id: id,
      name: 'eth${n - 1}',
      mac: '',
      mtu: '',
      optional: false,
      addresses: '',
      gateway: '',
      gatewayMetric: '',
      dns: '',
      dnsSearch: '',
    );
    setState(() => _ifaces.add(_IfaceRow(item)));
  }

  void _removeIface(String id) {
    if (_ifaces.length <= 1) return;
    setState(() {
      _ifaces.removeWhere((e) {
        if (e.id == id) {
          e.dispose();
          return true;
        }
        return false;
      });
      _routes.removeWhere((r) {
        if (r.ifaceId == id) {
          r.dispose();
          return true;
        }
        return false;
      });
    });
  }

  void _addRoute() {
    final id = _nextId(_routes.map((e) => e.id).toList(), 'route-');
    final item = NetplanRouteInput(
      id: id,
      ifaceId: _ifaces.isEmpty ? '' : _ifaces.first.id,
      to: '',
      via: '',
      metric: '',
    );
    setState(() => _routes.add(_RouteRow(item)));
  }

  void _removeRoute(String id) {
    setState(() {
      _routes.removeWhere((r) {
        if (r.id == id) {
          r.dispose();
          return true;
        }
        return false;
      });
    });
  }

  NetplanInput get _input => NetplanInput(
    filename: _filenameCtrl.text,
    renderer: _renderer,
    interfaces: _ifaces.map((r) => r.toInput()).toList(),
    routes: _routes.map((r) => r.toInput()).toList(),
  );

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kNetplanStaticIpGeneratorLang);
    final inp = _input;
    final errors = validateNetplan(inp);
    final yaml = buildNetplanYaml(inp);
    final commands = buildNetplanCommands(inp);
    final risks = checkNetplanRisks(inp);
    final summary = summarizeNetplan(inp);
    final filename = inp.filename.trim().isEmpty
        ? '01-netcfg.yaml'
        : inp.filename.trim();
    final overall = overallNetplanRisk(risks);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t('选择场景预设或直接填写表单，实时生成 Ubuntu / Debian 的 netplan YAML'),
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
                    for (final p in kNetplanPresets)
                      Tooltip(
                        message: l.t(p.desc),
                        child: OpsSmallButton(
                          key: Key('netplan-preset-${p.key}'),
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
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('全局选项')),
                LabeledField(
                  label: l.t('配置文件名（写入 /etc/netplan/）'),
                  child: ToolField(
                    fieldKey: const Key('netplan-filename'),
                    controller: _filenameCtrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('Renderer（网络渲染后端）'),
                  child: ToolDropdown<NetplanRenderer>(
                    key: const Key('netplan-renderer'),
                    value: _renderer,
                    options: <(String, NetplanRenderer)>[
                      (
                        l.t('不指定（使用系统默认 renderer）'),
                        NetplanRenderer.unspecified,
                      ),
                      (
                        l.t('networkd（systemd-networkd）'),
                        NetplanRenderer.networkd,
                      ),
                      (l.t('NetworkManager'), NetplanRenderer.networkManager),
                    ],
                    onChanged: (v) => setState(() => _renderer = v),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '不确定后端时保持「不指定」即可；networkd 对应 systemd-networkd，NetworkManager 对应桌面版或使用 nmcli 管理的服务器。',
                  ),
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
                  l.tt('网卡接口（共 {n} 个）', <String, String>{
                    'n': '${_ifaces.length}',
                  }),
                  trailing: OpsSmallButton(
                    key: const Key('netplan-add-iface'),
                    label: l.t('添加网卡'),
                    icon: Icons.add_rounded,
                    onTap: _addIface,
                  ),
                ),
                for (var idx = 0; idx < _ifaces.length; idx += 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildIfaceCard(l, idx),
                  ),
                const SizedBox(height: 2),
                Text(
                  l.t(
                    '用 ip -br link 查看实际网卡名。默认网关会写成 netplan 的 routes: to: default；多网卡均有默认网关时，建议设置不同的 metric。',
                  ),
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
                  l.tt('附加静态路由（可选，共 {n} 条）', <String, String>{
                    'n': '${_routes.length}',
                  }),
                  trailing: OpsSmallButton(
                    key: const Key('netplan-add-route'),
                    label: l.t('添加路由'),
                    icon: Icons.add_rounded,
                    onTap: _addRoute,
                  ),
                ),
                if (_routes.isEmpty)
                  Text(
                    l.t(
                      '未配置附加静态路由。如需访问经由其他网关到达的网段（如内网专线、对端 VPC、多网段互联），可点击「添加路由」。',
                    ),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  )
                else
                  for (var idx = 0; idx < _routes.length; idx += 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildRouteCard(l, idx),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
            OpsNotice(
              message:
                  '${l.t('参数有误')}\n${errors.map((e) => l.t(e)).join('\n')}',
              isError: true,
              lineKey: const Key('netplan-errors'),
            )
          else
            OpsNotice(
              message: l.t(
                '配置校验通过：网卡名、IP/CIDR、网关、DNS、路由与 metric 等检查均正常。应用前建议先用 sudo netplan try 验证，60 秒内不确认会自动回滚。',
              ),
              lineKey: const Key('netplan-ok'),
            ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('netplan YAML')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _statChip(
                      const Key('netplan-summary-interfaces'),
                      l.tt('{n} 个网卡', <String, String>{
                        'n': '${summary.interfaces}',
                      }),
                    ),
                    _statChip(
                      const Key('netplan-summary-addresses'),
                      l.tt('{n} 个地址', <String, String>{
                        'n': '${summary.addresses}',
                      }),
                    ),
                    _statChip(
                      const Key('netplan-summary-routes'),
                      l.tt('{n} 条附加路由', <String, String>{
                        'n': '${summary.additionalRoutes}',
                      }),
                    ),
                    _statChip(
                      const Key('netplan-summary-default-routes'),
                      l.tt('{n} 个默认网关', <String, String>{
                        'n': '${summary.defaultRoutes}',
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OpsCodeBlock(
                  text: yaml,
                  copyLabel: l.t('复制'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('netplan-yaml'),
                ),
                const SizedBox(height: 8),
                Text(
                  l.tt(
                    '请将 YAML 保存到 /etc/netplan/{name} 并设置 chmod 600；远程改网络前先备份配置并准备 IPMI / 云控制台 / 本地终端。',
                    <String, String>{'name': filename},
                  ),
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
                  l.t('配置风险提示'),
                  trailing: Text(
                    '${l.t('风险等级')}：${l.t(kNetplanRiskLabel[overall]!)}',
                    key: const Key('netplan-risk-level'),
                    style: TextStyle(
                      color: _riskColor(overall),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (risks.isEmpty)
                  OpsNotice(
                    message: l.t('未发现明显风险。仍建议应用前备份配置并准备带外控制台'),
                    lineKey: const Key('netplan-risk-none'),
                  )
                else
                  for (var i = 0; i < risks.length; i += 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 15,
                            color: _riskColor(risks[i].level),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l.t(risks[i].text),
                              key: Key('netplan-risk-$i'),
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
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('应用与验证')),
                Text(
                  l.t(
                    '先 netplan generate 校验，再 netplan try 测试（60 秒内不确认自动回滚），确认后用 netplan apply 应用',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                OpsCodeBlock(
                  text: commands,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('netplan-commands'),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    '修改网络配置可能导致远程 SSH 断线，务必先备份并在带外控制台操作；sudo netplan try 会在 60 秒内未确认时自动回滚到原配置。',
                  ),
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 11.5,
                    height: 1.45,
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
                OtherSectionTitle(l.t('配置说明与安全建议')),
                for (final tip in _kNetplanTips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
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
                            l.t(tip),
                            style: TextStyle(
                              color: AppColors.textSecondary,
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
      ),
    );
  }

  Widget _statChip(Key key, String label) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _riskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return AppColors.error;
      case RiskLevel.medium:
        return AppColors.warning;
      case RiskLevel.low:
        return AppColors.textSecondary;
    }
  }

  Widget _buildIfaceCard(OpsL10n l, int idx) {
    final row = _ifaces[idx];
    final display = row.name.text.trim().isEmpty
        ? l.t('未命名网卡')
        : row.name.text.trim();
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
                child: Text(
                  '${l.tt('网卡 #{n}', <String, String>{'n': '${idx + 1}'})} · '
                  '${l.tt('接口：{name}', <String, String>{'name': display})}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                key: Key('netplan-iface-${row.id}-remove'),
                tooltip: l.t('删除'),
                onPressed: _ifaces.length <= 1
                    ? null
                    : () => _removeIface(row.id),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: AppColors.textSecondary,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('网卡名'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-name'),
                    controller: row.name,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('MAC 地址（可选，按 MAC 匹配）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-mac'),
                    controller: row.mac,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LabeledField(
                  label: l.t('MTU（可选）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-mtu'),
                    controller: row.mtu,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LabeledField(
            label: l.t('静态 IP 地址（CIDR，每行一个或用逗号分隔，支持 IPv4 / IPv6）'),
            child: ToolField(
              fieldKey: Key('netplan-iface-${row.id}-addresses'),
              controller: row.addresses,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('默认网关（IPv4 / IPv6，可选）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-gateway'),
                    controller: row.gateway,
                    maxLines: 2,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LabeledField(
                  label: l.t('网关 metric（可选）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-gateway-metric'),
                    controller: row.gatewayMetric,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('DNS 服务器（逗号 / 空格分隔）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-dns'),
                    controller: row.dns,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LabeledField(
                  label: l.t('DNS 搜索域（可选，逗号分隔）'),
                  child: ToolField(
                    fieldKey: Key('netplan-iface-${row.id}-dns-search'),
                    controller: row.dnsSearch,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OpsCheckTile(
              key: Key('netplan-iface-${row.id}-optional'),
              label: l.t('optional（未插网线也允许启动）'),
              checked: row.optional,
              onChanged: (v) => setState(() => row.optional = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(OpsL10n l, int idx) {
    final row = _routes[idx];
    final options = <(String, String)>[
      for (final f in _ifaces)
        (f.name.text.trim().isEmpty ? l.t('未命名网卡') : f.name.text.trim(), f.id),
    ];
    if (row.ifaceId.isNotEmpty && !options.any((e) => e.$2 == row.ifaceId)) {
      options.add((row.ifaceId, row.ifaceId));
    }
    if (options.isEmpty) options.add((l.t('未命名网卡'), ''));
    final value = options.any((e) => e.$2 == row.ifaceId)
        ? row.ifaceId
        : options.first.$2;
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
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('所在网卡'),
                  child: ToolDropdown<String>(
                    key: Key('netplan-route-${row.id}-iface'),
                    value: value,
                    options: options,
                    onChanged: (v) => setState(() => row.ifaceId = v),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: LabeledField(
                  label: l.t('目标网段 CIDR'),
                  child: ToolField(
                    fieldKey: Key('netplan-route-${row.id}-to'),
                    controller: row.to,
                    hint: '10.0.0.0/8',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: LabeledField(
                  label: l.t('下一跳 via'),
                  child: ToolField(
                    fieldKey: Key('netplan-route-${row.id}-via'),
                    controller: row.via,
                    hint: '192.168.1.254',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: Key('netplan-route-${row.id}-remove'),
                tooltip: l.t('删除'),
                onPressed: () => _removeRoute(row.id),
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
                child: LabeledField(
                  label: l.t('metric（可选）'),
                  child: ToolField(
                    fieldKey: Key('netplan-route-${row.id}-metric'),
                    controller: row.metric,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(flex: 3, child: SizedBox.shrink()),
            ],
          ),
        ],
      ),
    );
  }
}

const List<String> _kNetplanTips = <String>[
  'Netplan 是 Ubuntu 18.04+ / Debian 10+ 的网络配置抽象层，后端由 renderer 决定：Ubuntu Server 通常是 networkd，桌面与部分云镜像使用 NetworkManager。',
  '默认网关生成在 routes: 下（to: default 或 "::/0"），不再使用已废弃的 gateway4 / gateway6 字段，兼容较新的 netplan 版本。',
  '静态 IP 地址使用 CIDR 写法（如 192.168.1.10/24），同一个网卡可配置多个地址或同时配置 IPv4 与 IPv6；地址与 DNS 支持 IPv6。',
  '填写 MAC 地址会生成 match: macaddress，适合网卡名可能变化的环境；网卡改名场景请结合 set-name 使用。',
  '云服务器常自带 /etc/netplan/50-cloud-init.yaml，写入前先 ls /etc/netplan/ 检查，必要时清理或禁用 cloud-init 网络配置，避免多份配置互相覆盖。',
  '保存到 /etc/netplan/ 后权限应为 600（属主 root），应用前先 netplan generate 校验，再 netplan try / netplan apply。',
];
