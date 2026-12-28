import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'config_core.dart';
import 'config_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '支持华为（Huawei）、华三（H3C）、思科（Cisco）等主流厂商设备配置，包括接口配置、VLAN、路由、ACL、NAT 等。': <String>[
    '支援華為（Huawei）、華三（H3C）、思科（Cisco）等主流廠商裝置設定，包含介面設定、VLAN、路由、ACL、NAT 等。',
    'Supports mainstream vendors (Huawei, H3C, Cisco) covering interfaces, VLAN, routing, ACL and NAT.',
    'Huawei、H3C、Cisco など主要ベンダーの機器設定（インターフェース、VLAN、ルーティング、ACL、NAT など）に対応します。',
    'Admite configuración de equipos de Huawei, H3C y Cisco, incluyendo interfaces, VLAN, enrutamiento, ACL y NAT.',
  ],
  '生成路由器/交换机配置模板': <String>[
    '產生路由器／交換器設定範本',
    'Generate router and switch configuration templates',
    'ルーター・スイッチ設定テンプレートを生成',
    'Generar plantillas de configuración de routers y switches',
  ],
  '设备类型': <String>['裝置類型', 'Device type', 'デバイス種類', 'Tipo de dispositivo'],
  '配置类型': <String>['設定類型', 'Config type', '設定タイプ', 'Tipo de configuración'],
  '主机名': <String>['主機名稱', 'Hostname', 'ホスト名', 'Nombre de host'],
  '生成的配置': <String>[
    '產生的設定',
    'Generated config',
    '生成された設定',
    'Configuración generada',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  'Cisco 路由器': <String>[
    'Cisco 路由器',
    'Cisco router',
    'Cisco ルーター',
    'Router Cisco',
  ],
  'Cisco 交换机': <String>[
    'Cisco 交換器',
    'Cisco switch',
    'Cisco スイッチ',
    'Switch Cisco',
  ],
  '华为 路由器': <String>['華為 路由器', 'Huawei router', 'Huawei ルーター', 'Router Huawei'],
  '华为 交换机': <String>['華為 交換器', 'Huawei switch', 'Huawei スイッチ', 'Switch Huawei'],
  'H3C 交换机': <String>['H3C 交換器', 'H3C switch', 'H3C スイッチ', 'Switch H3C'],
  '基础配置': <String>['基礎設定', 'Basic config', '基本設定', 'Configuración básica'],
  'VLAN 配置': <String>[
    'VLAN 設定',
    'VLAN config',
    'VLAN 設定',
    'Configuración VLAN',
  ],
  'OSPF 配置': <String>[
    'OSPF 設定',
    'OSPF config',
    'OSPF 設定',
    'Configuración OSPF',
  ],
  'BGP 配置': <String>['BGP 設定', 'BGP config', 'BGP 設定', 'Configuración BGP'],
  'ACL 配置': <String>['ACL 設定', 'ACL config', 'ACL 設定', 'Configuración ACL'],
  'NAT 配置': <String>['NAT 設定', 'NAT config', 'NAT 設定', 'Configuración NAT'],
  '示例网段与口令仅为占位, 上线前请按实际规划修改。': <String>[
    '範例網段與口令僅為佔位，上線前請依實際規劃修改。',
    'Sample subnets and passwords are placeholders; adjust them to your real plan before deployment.',
    'サンプルの網段とパスワードは仮の値です。本番前に実際の設計に合わせて変更してください。',
    'Las subredes y contraseñas de ejemplo son marcadores; ajústalos a tu plan real antes de publicar.',
  ],
});

class ConfigGeneratorPage extends StatefulWidget {
  const ConfigGeneratorPage({super.key});

  @override
  State<ConfigGeneratorPage> createState() => _ConfigGeneratorPageState();
}

class _ConfigGeneratorPageState extends State<ConfigGeneratorPage> {
  final _hostCtrl = TextEditingController(text: 'R1');
  NetDeviceKey _device = NetDeviceKey.ciscoRouter;
  NetConfigType _type = NetConfigType.basic;

  @override
  void dispose() {
    _hostCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kConfigGeneratorLang);
    final config = generateNetConfig(_device, _type, _hostCtrl.text);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: t.tagline),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('生成路由器/交换机配置模板')),
                Text(
                  l.t(
                    '支持华为（Huawei）、华三（H3C）、思科（Cisco）等主流厂商设备配置，包括接口配置、VLAN、路由、ACL、NAT 等。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: l.t('设备类型'),
                        child: ToolDropdown<NetDeviceKey>(
                          value: _device,
                          width: 220,
                          options: <(String, NetDeviceKey)>[
                            for (final d in kNetDeviceList)
                              (l.t(d.label), d.key),
                          ],
                          onChanged: (v) => setState(() => _device = v),
                        ),
                      ),
                    ),
                    LabeledField(
                      label: l.t('配置类型'),
                      child: opsChoiceBar<NetConfigType>(
                        value: _type,
                        keyPrefix: 'config-type',
                        options: <(NetConfigType, String)>[
                          for (final c in kNetConfigTypeList)
                            (c.key, l.t(c.label)),
                        ],
                        onChanged: (v) => setState(() => _type = v),
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: LabeledField(
                        label: l.t('主机名'),
                        child: ToolField(
                          fieldKey: const Key('config-hostname'),
                          controller: _hostCtrl,
                          onChanged: (_) => setState(() {}),
                        ),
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
                OtherSectionTitle(l.t('生成的配置')),
                OpsCodeBlock(
                  text: config,
                  copyLabel: l.t('复制配置'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('config-output'),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t('示例网段与口令仅为占位, 上线前请按实际规划修改。'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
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
