import 'package:develop_assistant/ui/tools/ops/bond_bridge_vlan_generator/bond_bridge_vlan_generator_core.dart';
import 'package:develop_assistant/ui/tools/ops/bond_bridge_vlan_generator/bond_bridge_vlan_generator_lang.dart';
import 'package:develop_assistant/ui/tools/ops/bond_bridge_vlan_generator/bond_bridge_vlan_generator_page.dart';
import 'package:develop_assistant/ui/tools/ops/bond_bridge_vlan_generator/defined.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

NetInput _withBond(BondConfig bond, {NetInput base = kDefaultNetInput}) =>
    base.copyWith(bond: bond);

NetInput _withBridge(BridgeConfig bridge, {NetInput base = kDefaultNetInput}) =>
    base.copyWith(bridge: bridge);

VlanConfig _vlan(
  String id,
  String parent,
  String address, {
  String gateway = '',
}) => VlanConfig(
  id: id,
  parent: parent,
  ipMode: IpMode.static,
  address: address,
  gateway: gateway,
  dns: '',
  note: '',
);

void main() {
  group('网卡 Bond / Bridge / VLAN 解析与校验', () {
    test('网卡、CIDR 与 DNS 解析', () {
      expect(parseNics('eth0, eth1  eth0 enp3s0'), <String>[
        'eth0',
        'eth1',
        'enp3s0',
      ]);
      expect(parseNics('  '), isEmpty);
      expect(parseCidr('192.168.10.10/24')?.ip, '192.168.10.10');
      expect(parseCidr('192.168.10.10/24')?.prefix, 24);
      expect(parseCidr('192.168.10.10/24')?.value, 3232238090);
      expect(parseCidr('192.168.10.10'), isNull);
      expect(parseCidr('192.168.10.10/33'), isNull);
      expect(parseCidr('999.1.1.1/24'), isNull);
      expect(parseDns('223.5.5.5, 119.29.29.29'), <String>[
        '223.5.5.5',
        '119.29.29.29',
      ]);
      expect(sameSubnet('192.168.10.10/24', '192.168.10.200/24'), isTrue);
      expect(sameSubnet('192.168.10.10/24', '192.168.20.10/24'), isFalse);
    });

    test('默认输入校验通过', () {
      expect(validateNetInput(kDefaultNetInput), isEmpty);
    });

    test('非法输入校验错误', () {
      String msg(NetInput inp) => validateNetInput(inp).join(' | ');
      expect(msg(kDefaultNetInput.copyWith(nics: '')), contains('物理网卡列表不能为空'));
      expect(
        msg(kDefaultNetInput.copyWith(nics: 'bad nic!')),
        contains('物理网卡名称格式无效'),
      );
      expect(
        msg(_withBond(kDefaultNetInput.bond.copyWith(name: ''))),
        contains('Bond 接口名不能为空'),
      );
      expect(
        msg(
          _withBond(
            kDefaultNetInput.bond.copyWith(name: 'a-very-long-bond-name'),
          ),
        ),
        contains('Bond 接口名不能超过 15 个字符'),
      );
      expect(
        msg(_withBond(kDefaultNetInput.bond.copyWith(name: 'eth0'))),
        contains('Bond 接口名不能与物理网卡重名'),
      );
      expect(
        msg(
          _withBond(kDefaultNetInput.bond.copyWith(slaves: <String>['eth0'])),
        ),
        contains('Bond 从网卡至少选择 2 块'),
      );
      expect(
        msg(
          _withBond(
            kDefaultNetInput.bond.copyWith(slaves: <String>['eth0', 'eth9']),
          ),
        ),
        contains('Bond 从网卡必须在物理网卡列表中'),
      );
      expect(
        msg(_withBond(kDefaultNetInput.bond.copyWith(miimon: '0'))),
        contains('miimon 必须为大于 0 的整数'),
      );
      expect(
        msg(
          _withBond(kDefaultNetInput.bond.copyWith(address: '192.168.10.10')),
        ),
        contains('静态 IP 地址格式无效'),
      );
      expect(
        msg(_withBond(kDefaultNetInput.bond.copyWith(gateway: '192.168.10'))),
        contains('默认网关格式无效'),
      );
      expect(
        msg(_withBond(kDefaultNetInput.bond.copyWith(dns: '8.8.8.8, bad'))),
        contains('DNS 格式无效'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['eth9'],
            ),
            base: kDefaultNetInput.copyWith(
              bond: kDefaultNetInput.bond.copyWith(
                enabled: false,
                slaves: <String>[],
              ),
            ),
          ),
        ),
        contains('Bridge 成员端口必须在物理网卡列表或已启用的 Bond 中'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['eth1'],
            ),
            base: kDefaultNetInput.copyWith(
              bond: kDefaultNetInput.bond.copyWith(
                name: 'bond0',
                slaves: <String>['eth1', 'eth0'],
              ),
            ),
          ),
        ),
        contains('已被 Bond 占用的物理网卡不能同时作为 Bridge 成员'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['bond0'],
              priority: '70000',
            ),
          ),
        ),
        contains('STP 优先级需为 0-65535 的整数'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['bond0'],
              forwardDelay: '1',
            ),
          ),
        ),
        contains('forward-delay'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['bond0'],
              helloTime: '11',
            ),
          ),
        ),
        contains('hello-time'),
      );
    });

    test('VLAN 与 IP 冲突校验', () {
      String msg(NetInput inp) => validateNetInput(inp).join(' | ');
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[_vlan('0', 'bond0', '10.0.0.2/24')],
          ),
        ),
        contains('VLAN ID 需为 1-4094 的整数'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[_vlan('4095', 'bond0', '10.0.0.2/24')],
          ),
        ),
        contains('VLAN ID 需为 1-4094 的整数'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[_vlan('100', 'eth0', '10.0.0.2/24')],
          ),
        ),
        contains('VLAN 父接口不能是已被 Bond 占用的物理网卡'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[
              _vlan('100', 'bond0', '10.0.0.2/24'),
              _vlan('100', 'bond0', '10.0.1.2/24'),
            ],
          ),
        ),
        contains('同一父接口上存在重复的 VLAN ID'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[_vlan('100', 'bond0', '192.168.10.10/24')],
          ),
        ),
        contains('存在重复的 IP 地址'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            vlans: <VlanConfig>[_vlan('100', 'bond0', '192.168.10.11/24')],
          ),
        ),
        contains('存在相同网段的多个接口地址'),
      );
      expect(
        msg(
          kDefaultNetInput.copyWith(
            bond: kDefaultNetInput.bond.copyWith(ipMode: IpMode.none),
            vlans: <VlanConfig>[
              _vlan('100', 'bond0', '10.0.0.2/24', gateway: '10.0.0.1'),
              _vlan('200', 'bond0', '10.0.1.2/24', gateway: '10.0.1.1'),
            ],
          ),
        ),
        contains('存在多个默认网关'),
      );
      expect(
        msg(
          _withBridge(
            kDefaultNetInput.bridge.copyWith(
              enabled: true,
              members: <String>['bond0'],
              ipMode: IpMode.none,
            ),
            base: kDefaultNetInput.copyWith(
              bond: kDefaultNetInput.bond.copyWith(ipMode: IpMode.none),
              vlans: <VlanConfig>[_vlan('100', 'bond0', '10.0.0.2/24')],
            ),
          ),
        ),
        contains('VLAN 父接口不能是作为 Bridge 成员的 Bond'),
      );
    });

    test('全部场景预设合法', () {
      expect(kNetPresets.length, 6);
      for (final p in kNetPresets) {
        final inp = p.patch.applyTo(kDefaultNetInput);
        expect(validateNetInput(inp), isEmpty, reason: p.key);
      }
    });
  });

  group('网卡 Bond / Bridge / VLAN 配置生成', () {
    test('默认 nmcli 脚本内容', () {
      final out = buildNmcli(kDefaultNetInput);
      expect(out, contains('#!/usr/bin/env bash'));
      expect(out, contains('# 由 MagicTools「网卡 Bond/Bridge/VLAN 配置生成器」生成'));
      expect(
        out,
        contains('for con in "bond0" "bond-slave-eth0" "bond-slave-eth1"; do'),
      );
      expect(
        out,
        contains(
          'nmcli connection add type bond con-name "bond0" ifname "bond0" bond.options "mode=802.3ad,miimon=100,lacp_rate=fast,xmit_hash_policy=layer3+4"',
        ),
      );
      expect(
        out,
        contains(
          'nmcli connection modify "bond0" ipv4.method manual ipv4.addresses 192.168.10.10/24 ipv4.gateway 192.168.10.1 ipv4.dns "223.5.5.5 119.29.29.29"',
        ),
      );
      expect(
        out,
        contains(
          'nmcli connection add type ethernet con-name "bond-slave-eth0" ifname "eth0" master "bond0"',
        ),
      );
      expect(out, contains('nmcli connection up "bond0"'));
      expect(out, contains('nmcli connection up "bond-slave-eth1"'));
      expect(
        out.indexOf('nmcli connection up "bond0"'),
        lessThan(out.indexOf('nmcli connection up "bond-slave-eth0"')),
      );
    });

    test('切换为主备 DHCP 与多 VLAN 预设', () {
      final activeBackup = kNetPresets[1].patch.applyTo(kDefaultNetInput);
      final out = buildNmcli(activeBackup);
      expect(out, contains('bond.options "mode=active-backup,miimon=100"'));
      expect(out, contains('nmcli connection modify "bond0" ipv4.method auto'));
      expect(out, isNot(contains('ipv4.addresses')));

      final vlanPreset = kNetPresets[2].patch.applyTo(kDefaultNetInput);
      final vlanOut = buildNmcli(vlanPreset);
      expect(
        vlanOut,
        contains(
          'nmcli connection add type vlan con-name "bond0.100" ifname "bond0.100" dev "bond0" id 100',
        ),
      );
      expect(
        vlanOut,
        contains(
          'nmcli connection add type vlan con-name "bond0.200" ifname "bond0.200" dev "bond0" id 200',
        ),
      );
      expect(
        vlanOut,
        contains('ipv4.addresses 192.168.100.10/24 ipv4.gateway 192.168.100.1'),
      );
    });

    test('Bond 作为 Bridge 成员时忽略其 IP', () {
      final inp = kNetPresets[3].patch.applyTo(kDefaultNetInput);
      final out = buildNmcli(inp);
      expect(
        out,
        contains(
          'nmcli connection add type bridge con-name "br0" ifname "br0"',
        ),
      );
      expect(
        out,
        contains(
          'bridge.stp yes bridge.priority 32768 bridge.forward-delay 15 bridge.hello-time 2',
        ),
      );
      expect(out, contains('nmcli connection modify "bond0" master "br0"'));
      expect(
        out,
        contains(
          'nmcli connection modify "br0" ipv4.method manual ipv4.addresses 192.168.10.20/24',
        ),
      );
      expect(out, isNot(contains('"bond0" ipv4.method')));
      expect(buildNetplan(inp), contains('interfaces: [bond0]'));
      expect(buildIfcfg(inp), contains('BRIDGE=br0'));
      expect(buildNetworkd(inp), contains('Bridge=br0'));
    });

    test('Netplan / ifcfg / networkd 与部署步骤', () {
      final plan = buildNetplan(kDefaultNetInput);
      expect(plan, contains('mode: 802.3ad'));
      expect(plan, contains('lacp-rate: fast'));
      expect(plan, contains('transmit-hash-policy: layer3+4'));
      expect(plan, contains('addresses: [192.168.10.10/24]'));

      final ifcfg = buildIfcfg(kDefaultNetInput);
      expect(
        ifcfg,
        contains(
          'BONDING_OPTS="mode=802.3ad miimon=100 lacp_rate=fast xmit_hash_policy=layer3+4"',
        ),
      );
      expect(ifcfg, contains('IPADDR=192.168.10.10'));
      expect(ifcfg, contains('PREFIX=24'));

      final networkd = buildNetworkd(kDefaultNetInput);
      expect(networkd, contains('[Bond]'));
      expect(networkd, contains('MIIMonitorSec=100ms'));
      expect(networkd, contains('Address=192.168.10.10/24'));

      final steps = buildDeploySteps(kDefaultNetInput);
      expect(steps, contains('sudo netplan try'));
      expect(steps, contains('cat /proc/net/bonding/bond0'));
    });
  });

  group('风险提示', () {
    test('默认输入与预设风险', () {
      final risks = checkNetRisks(kDefaultNetInput);
      expect(risks, isNotEmpty);
      expect(risks.any((r) => r.text.contains('802.3ad（LACP）')), isTrue);
      expect(overallNetRisk(risks), RiskLevel.medium);

      final ab = kNetPresets[1].patch.applyTo(kDefaultNetInput);
      expect(overallNetRisk(checkNetRisks(ab)), RiskLevel.low);
      expect(
        checkNetRisks(ab).any((r) => r.text.contains('DHCP 获取地址时')),
        isTrue,
      );

      final bondBridge = kNetPresets[3].patch.applyTo(kDefaultNetInput);
      final withBondIp = bondBridge.copyWith(
        bond: bondBridge.bond.copyWith(
          ipMode: IpMode.static,
          address: '192.168.10.10/24',
        ),
      );
      expect(
        checkNetRisks(withBondIp)
            .any((r) => r.text.contains('作为 Bridge 成员端口时不应配置 IP')),
        isTrue,
      );
    });
  });

  group('工具定义与页面', () {
    test('工具元数据', () {
      final tool = bondBridgeVlanGeneratorTool;
      expect(tool.id, 'bond_bridge_vlan_generator');
      expect(kBondBridgeVlanGeneratorLang.length, 5);
    });

    testWidgets('页面基础渲染', (tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(home: BondBridgeVlanGeneratorPage()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bond-nics')), findsOneWidget);
      expect(find.byKey(const Key('bond-bond-enabled')), findsOneWidget);
      expect(find.byKey(const Key('bond-results')), findsOneWidget);
      expect(find.byKey(const Key('bond-output-nmcli')), findsOneWidget);
    });
  });
}
