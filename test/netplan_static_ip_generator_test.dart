import 'package:flutter_test/flutter_test.dart';

import 'package:develop_assistant/ui/tools/ops/netplan_static_ip_generator/netplan_static_ip_generator_core.dart';

NetplanInput cfg({
  String? filename,
  NetplanRenderer? renderer,
  List<NetplanIfaceInput>? interfaces,
  List<NetplanRouteInput>? routes,
}) {
  return cloneNetplanInput(kDefaultNetplanInput).copyWith(
    filename: filename,
    renderer: renderer,
    interfaces: interfaces,
    routes: routes,
  );
}

NetplanIfaceInput iface({
  String? id,
  String? name,
  String? mac,
  String? mtu,
  bool? optional,
  String? addresses,
  String? gateway,
  String? gatewayMetric,
  String? dns,
  String? dnsSearch,
}) {
  return cloneNetplanInput(kDefaultNetplanInput).interfaces.first.copyWith(
    id: id,
    name: name,
    mac: mac,
    mtu: mtu,
    optional: optional,
    addresses: addresses,
    gateway: gateway,
    gatewayMetric: gatewayMetric,
    dns: dns,
    dnsSearch: dnsSearch,
  );
}

void main() {
  group('Netplan 解析与校验', () {
    test('IP 与 CIDR 解析', () {
      final v4 = parseIp('192.168.1.1');
      expect(v4, isNotNull);
      expect(v4!.family, IpFamily.v4);
      expect(v4.family.bits, 4);
      expect(v4.value, BigInt.parse('3232235777'));
      expect(parseIp('2001:db8::1'), isNotNull);
      expect(parseIp('2001::db8::1'), isNull);
      expect(parseIp('999.1.1.1'), isNull);
      expect(parseCidr('192.168.1.10/24')!.prefix, 24);
      expect(parseCidr('192.168.1.10/33'), isNull);
      expect(parseCidr('192.168.1.10'), isNull);
      expect(parseCidr('2001:db8::10/64')!.family, IpFamily.v6);
      expect(parseCidr('2001:db8::10/129'), isNull);
      expect(
        cidrsOverlap(parseCidr('10.0.0.0/8')!, parseCidr('10.1.0.0/16')!),
        isTrue,
      );
      expect(
        cidrsOverlap(parseCidr('10.0.0.0/8')!, parseCidr('11.0.0.0/8')!),
        isFalse,
      );
    });

    test('默认输入校验通过', () {
      expect(validateNetplan(kDefaultNetplanInput), isEmpty);
    });

    test('全局与网卡字段校验', () {
      expect(
        validateNetplan(cfg(filename: '')).join(' '),
        contains('配置文件名不能为空'),
      );
      expect(
        validateNetplan(cfg(filename: '../etc/passwd')).join(' '),
        contains('配置文件名格式无效'),
      );
      expect(
        validateNetplan(cfg(filename: 'net.txt')).join(' '),
        contains('配置文件名格式无效'),
      );
      expect(
        validateNetplan(cfg(interfaces: <NetplanIfaceInput>[])).join(' '),
        contains('至少需要一个网卡接口'),
      );
      expect(
        validateNetplan(cfg(interfaces: <NetplanIfaceInput>[iface(name: '')]))
            .join(' '),
        contains('网卡名称不能为空'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(name: 'bad name')]),
        ).join(' '),
        contains('网卡名称格式无效'),
      );
      expect(
        validateNetplan(
          cfg(
            interfaces: <NetplanIfaceInput>[
              iface(),
              iface(id: 'nic-2', addresses: '192.168.2.10/24'),
            ],
          ),
        ).join(' '),
        contains('网卡名称重复'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(mac: 'zz:bb:cc:dd:ee:ff')]),
        ).join(' '),
        contains('MAC 地址格式无效'),
      );
      expect(
        validateNetplan(cfg(interfaces: <NetplanIfaceInput>[iface(mtu: '10')]))
            .join(' '),
        contains('MTU'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(addresses: '')]),
        ).join(' '),
        contains('至少需要一个静态 IP 地址'),
      );
      expect(
        validateNetplan(
          cfg(
            interfaces: <NetplanIfaceInput>[iface(addresses: '192.168.1.10')],
          ),
        ).join(' '),
        contains('IP/CIDR 格式无效'),
      );
      expect(
        validateNetplan(
          cfg(
            interfaces: <NetplanIfaceInput>[
              iface(addresses: '192.168.1.10/33'),
            ],
          ),
        ).join(' '),
        contains('IP/CIDR 格式无效'),
      );
      expect(
        validateNetplan(
          cfg(
            interfaces: <NetplanIfaceInput>[
              iface(addresses: '192.168.1.10/24\n192.168.1.10/24'),
            ],
          ),
        ).join(' '),
        contains('IP 地址重复'),
      );
    });

    test('网关、DNS、搜索域与 metric 校验', () {
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(gateway: 'not-an-ip')]),
        ).join(' '),
        contains('默认网关格式无效'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(gateway: '2001:db8::1')]),
        ).join(' '),
        contains('协议族需与网卡地址'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(gateway: '192.168.2.1')]),
        ).join(' '),
        contains('不在网卡地址所在网段'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(dns: '223.5.5.5, bad')]),
        ).join(' '),
        contains('DNS 服务器格式无效'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(dnsSearch: 'bad_domain')]),
        ).join(' '),
        contains('DNS 搜索域格式无效'),
      );
      expect(
        validateNetplan(
          cfg(interfaces: <NetplanIfaceInput>[iface(gatewayMetric: '-1')]),
        ).join(' '),
        contains('metric 必须为'),
      );
    });

    test('网段重叠仅跨网卡检查', () {
      expect(
        validateNetplan(
          cfg(
            interfaces: <NetplanIfaceInput>[
              iface(addresses: '192.168.1.10/24\n192.168.1.20/24'),
            ],
          ),
        ),
        isEmpty,
      );
      final overlap = cfg(
        interfaces: <NetplanIfaceInput>[
          iface(
            id: 'nic-1',
            name: 'eth0',
            addresses: '192.168.1.10/24',
            gateway: '192.168.1.1',
          ),
          iface(
            id: 'nic-2',
            name: 'eth1',
            addresses: '192.168.1.20/24',
            gateway: '',
          ),
        ],
      );
      expect(validateNetplan(overlap).join(' '), contains('存在网段重叠'));
    });

    test('附加路由校验与多默认网关 metric', () {
      final base = cfg(
        routes: <NetplanRouteInput>[
          const NetplanRouteInput(
            id: 'r1',
            ifaceId: 'nic-1',
            to: '10.0.0.0/8',
            via: '192.168.1.254',
            metric: '100',
          ),
        ],
      );
      expect(validateNetplan(base), isEmpty);
      expect(
        validateNetplan(
          cfg(
            routes: <NetplanRouteInput>[
              const NetplanRouteInput(
                id: 'r1',
                ifaceId: 'missing',
                to: '10.0.0.0/8',
                via: '192.168.1.254',
                metric: '',
              ),
            ],
          ),
        ).join(' '),
        contains('必须选择所在网卡'),
      );
      expect(
        validateNetplan(
          cfg(
            routes: <NetplanRouteInput>[
              const NetplanRouteInput(
                id: 'r1',
                ifaceId: 'nic-1',
                to: 'bad',
                via: '192.168.1.254',
                metric: '',
              ),
            ],
          ),
        ).join(' '),
        contains('目标网段格式无效'),
      );
      expect(
        validateNetplan(
          cfg(
            routes: <NetplanRouteInput>[
              const NetplanRouteInput(
                id: 'r1',
                ifaceId: 'nic-1',
                to: '10.0.0.0/8',
                via: 'bad',
                metric: '',
              ),
            ],
          ),
        ).join(' '),
        contains('下一跳格式无效'),
      );
      expect(
        validateNetplan(
          cfg(
            routes: <NetplanRouteInput>[
              const NetplanRouteInput(
                id: 'r1',
                ifaceId: 'nic-1',
                to: '10.0.0.0/8',
                via: '2001:db8::1',
                metric: '',
              ),
            ],
          ),
        ).join(' '),
        contains('协议族不一致'),
      );
      expect(
        validateNetplan(
          cfg(
            routes: <NetplanRouteInput>[
              const NetplanRouteInput(
                id: 'r1',
                ifaceId: 'nic-1',
                to: '10.0.0.0/8',
                via: '192.168.1.254',
                metric: 'abc',
              ),
            ],
          ),
        ).join(' '),
        contains('metric 必须为'),
      );

      final twoGw = cfg(
        interfaces: <NetplanIfaceInput>[
          iface(
            id: 'nic-1',
            name: 'eth0',
            addresses: '192.168.1.10/24',
            gateway: '192.168.1.1',
          ),
          iface(
            id: 'nic-2',
            name: 'eth1',
            addresses: '10.0.0.10/24',
            gateway: '10.0.0.1',
          ),
        ],
      );
      expect(validateNetplan(twoGw).join(' '), contains('同一协议族存在多个默认网关'));
      expect(
        validateNetplan(
          twoGw.copyWith(
            interfaces: <NetplanIfaceInput>[
              iface(
                id: 'nic-1',
                name: 'eth0',
                addresses: '192.168.1.10/24',
                gateway: '192.168.1.1',
                gatewayMetric: '100',
              ),
              iface(
                id: 'nic-2',
                name: 'eth1',
                addresses: '10.0.0.10/24',
                gateway: '10.0.0.1',
                gatewayMetric: '200',
              ),
            ],
          ),
        ),
        isEmpty,
      );
    });
  });

  group('Netplan YAML 与命令生成', () {
    test('默认配置输出', () {
      final out = buildNetplanYaml(kDefaultNetplanInput);
      expect(out, contains('# /etc/netplan/01-netcfg.yaml'));
      expect(out, contains('# 由 MagicTools 生成 - netplan 静态 IP 配置'));
      expect(out, contains('network:'));
      expect(out, contains('  version: 2'));
      expect(out, isNot(contains('renderer:')));
      expect(out, contains('  ethernets:'));
      expect(out, contains('    eth0:'));
      expect(out, contains('      dhcp4: false'));
      expect(out, contains('      dhcp6: false'));
      expect(out, contains('      addresses:'));
      expect(out, contains('        - 192.168.1.10/24'));
      expect(out, contains('      routes:'));
      expect(out, contains('        - to: default'));
      expect(out, contains('          via: 192.168.1.1'));
      expect(out, contains('      nameservers:'));
      expect(out, contains('          - 223.5.5.5'));
      expect(out, contains('          - 119.29.29.29'));
    });

    test('renderer、MAC、MTU、optional、DNS 搜索域与附加路由', () {
      final out = buildNetplanYaml(
        cfg(
          filename: '99-custom.yaml',
          renderer: NetplanRenderer.networkd,
          interfaces: <NetplanIfaceInput>[
            iface(
              mac: 'aa:bb:cc:dd:ee:ff',
              mtu: '1500',
              optional: true,
              dnsSearch: 'example.com corp.local',
            ),
          ],
          routes: <NetplanRouteInput>[
            const NetplanRouteInput(
              id: 'r1',
              ifaceId: 'nic-1',
              to: '10.10.0.0/16',
              via: '192.168.1.254',
              metric: '100',
            ),
          ],
        ),
      );
      expect(out, contains('# /etc/netplan/99-custom.yaml'));
      expect(out, contains('  renderer: networkd'));
      expect(out, contains('      match:'));
      expect(out, contains('        macaddress: "aa:bb:cc:dd:ee:ff"'));
      expect(out, contains('      mtu: 1500'));
      expect(out, contains('      optional: true'));
      expect(out, contains('        - to: 10.10.0.0/16'));
      expect(out, contains('          via: 192.168.1.254'));
      expect(out, contains('          metric: 100'));
      expect(out, contains('        search:'));
      expect(out, contains('          - example.com'));
    });

    test('双栈与 IPv6 默认路由', () {
      final p = kNetplanPresets.firstWhere((x) => x.key == 'dualstack');
      final out = buildNetplanYaml(presetToInput(p));
      expect(out, contains('        - 192.168.1.10/24'));
      expect(out, contains('        - 2001:db8::10/64'));
      expect(out, contains('        - to: default'));
      expect(out, contains('        - to: "::/0"'));
      expect(out, contains('          via: 2001:db8::1'));
      expect(out, contains('          - 2400:3200::1'));
    });

    test('预设均合法且结果随预设变化', () {
      expect(kNetplanPresets.length, 5);
      for (final p in kNetplanPresets) {
        expect(validateNetplan(presetToInput(p)), isEmpty);
      }
      final dual = buildNetplanYaml(presetToInput(kNetplanPresets[1]));
      expect(dual, contains('    eth1:'));
      expect(dual, contains('        - 192.168.100.10/24'));
      final vip = buildNetplanYaml(presetToInput(kNetplanPresets[2]));
      expect(vip, contains('        - 192.168.1.20/24'));
      final routes = buildNetplanYaml(presetToInput(kNetplanPresets[3]));
      expect(routes, contains('        - to: 10.10.0.0/16'));
      expect(routes, contains('        - to: 172.16.0.0/12'));
    });

    test('统计与应用命令', () {
      final routesPreset = presetToInput(kNetplanPresets[3]);
      final summary = summarizeNetplan(routesPreset);
      expect(summary.interfaces, 1);
      expect(summary.addresses, 1);
      expect(summary.additionalRoutes, 2);
      expect(summary.defaultRoutes, 1);
      final cmds = buildNetplanCommands(routesPreset);
      expect(cmds, contains('ls -l /etc/netplan/'));
      expect(cmds, contains('sudo cp -a /etc/netplan'));
      expect(cmds, contains('sudo tee /etc/netplan/01-netcfg.yaml'));
      expect(cmds, contains('sudo chmod 600 /etc/netplan/01-netcfg.yaml'));
      expect(cmds, contains('sudo netplan generate'));
      expect(cmds, contains('sudo netplan try'));
      expect(cmds, contains('sudo netplan apply'));
      expect(cmds, contains('resolvectl status'));
      expect(cmds, contains('ping -c 3 223.5.5.5'));
      expect(cmds, contains('sudo cp -a /etc/netplan.bak'));
    });

    test('风险提示', () {
      final def = checkNetplanRisks(kDefaultNetplanInput);
      expect(def.any((r) => r.text.contains('未指定 renderer')), isTrue);
      expect(overallNetplanRisk(def), RiskLevel.low);
      final r = checkNetplanRisks(
        cfg(
          renderer: NetplanRenderer.networkd,
          filename: '99-net.yaml',
          interfaces: <NetplanIfaceInput>[
            iface(mac: 'aa:bb:cc:dd:ee:ff', dns: ''),
          ],
          routes: <NetplanRouteInput>[
            const NetplanRouteInput(
              id: 'r1',
              ifaceId: 'nic-1',
              to: '10.0.0.0/8',
              via: '192.168.1.254',
              metric: '',
            ),
          ],
        ),
      );
      expect(r.any((x) => x.text.contains('MAC')), isTrue);
      expect(r.any((x) => x.text.contains('DNS')), isTrue);
      expect(r.any((x) => x.text.contains('metric')), isTrue);
      expect(r.any((x) => x.text.contains('01-netcfg.yaml')), isTrue);
      final noGw = checkNetplanRisks(
        cfg(
          renderer: NetplanRenderer.networkd,
          interfaces: <NetplanIfaceInput>[iface(gateway: '')],
        ),
      );
      expect(noGw.any((x) => x.text.contains('未配置默认网关')), isTrue);
      expect(
        overallNetplanRisk(const <NetplanRisk>[
          NetplanRisk(level: RiskLevel.high, text: 'x'),
        ]),
        RiskLevel.high,
      );
      expect(
        overallNetplanRisk(const <NetplanRisk>[
          NetplanRisk(level: RiskLevel.medium, text: 'x'),
        ]),
        RiskLevel.medium,
      );
    });
  });
}
