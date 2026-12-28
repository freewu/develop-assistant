// 网络设备配置生成器：按厂商 (Cisco / 华为 / H3C) 与配置类型生成路由器 / 交换机配置模板。
enum NetDeviceKey {
  ciscoRouter,
  ciscoSwitch,
  huaweiRouter,
  huaweiSwitch,
  h3cSwitch,
}

enum NetVendor { cisco, huawei, h3c }

enum NetConfigType { basic, vlan, ospf, bgp, acl, nat }

extension NetDeviceKeyX on NetDeviceKey {
  String get key => switch (this) {
    NetDeviceKey.ciscoRouter => 'cisco-router',
    NetDeviceKey.ciscoSwitch => 'cisco-switch',
    NetDeviceKey.huaweiRouter => 'huawei-router',
    NetDeviceKey.huaweiSwitch => 'huawei-switch',
    NetDeviceKey.h3cSwitch => 'h3c-switch',
  };
}

extension NetConfigTypeX on NetConfigType {
  String get key => name;
}

class NetDeviceOption {
  const NetDeviceOption(this.key, this.label);
  final NetDeviceKey key;
  final String label;

  String get keyName => key.key;
}

class NetConfigTypeOption {
  const NetConfigTypeOption(this.key, this.label);
  final NetConfigType key;
  final String label;

  String get keyName => key.key;
}

const List<NetDeviceOption> kNetDeviceList = <NetDeviceOption>[
  NetDeviceOption(NetDeviceKey.ciscoRouter, 'Cisco 路由器'),
  NetDeviceOption(NetDeviceKey.ciscoSwitch, 'Cisco 交换机'),
  NetDeviceOption(NetDeviceKey.huaweiRouter, '华为 路由器'),
  NetDeviceOption(NetDeviceKey.huaweiSwitch, '华为 交换机'),
  NetDeviceOption(NetDeviceKey.h3cSwitch, 'H3C 交换机'),
];

const List<NetConfigTypeOption> kNetConfigTypeList = <NetConfigTypeOption>[
  NetConfigTypeOption(NetConfigType.basic, '基础配置'),
  NetConfigTypeOption(NetConfigType.vlan, 'VLAN 配置'),
  NetConfigTypeOption(NetConfigType.ospf, 'OSPF 配置'),
  NetConfigTypeOption(NetConfigType.bgp, 'BGP 配置'),
  NetConfigTypeOption(NetConfigType.acl, 'ACL 配置'),
  NetConfigTypeOption(NetConfigType.nat, 'NAT 配置'),
];

NetVendor netVendorOf(NetDeviceKey device) {
  if (device == NetDeviceKey.ciscoRouter ||
      device == NetDeviceKey.ciscoSwitch) {
    return NetVendor.cisco;
  }
  if (device == NetDeviceKey.huaweiRouter ||
      device == NetDeviceKey.huaweiSwitch) {
    return NetVendor.huawei;
  }
  return NetVendor.h3c;
}

bool netIsSwitch(NetDeviceKey device) =>
    device == NetDeviceKey.ciscoSwitch ||
    device == NetDeviceKey.huaweiSwitch ||
    device == NetDeviceKey.h3cSwitch;

/// 清洗主机名: 仅保留字母、数字、- _ .
String sanitizeNetHostname(String input, [NetDeviceKey? device]) {
  final cleaned = input.trim().replaceAll(RegExp(r'[^A-Za-z0-9\-_.]'), '');
  if (cleaned.isNotEmpty) return cleaned;
  return device != null && netIsSwitch(device) ? 'SW1' : 'R1';
}

String _cisco(NetConfigType type, bool sw) => switch (type) {
  NetConfigType.basic =>
    sw
        ? <String>[
            'spanning-tree mode rapid-pvst',
            '!',
            'vlan 10',
            ' name Users',
            'vlan 20',
            ' name Servers',
            'vlan 99',
            ' name Management',
            '!',
            'interface GigabitEthernet0/1',
            ' switchport mode trunk',
            ' switchport trunk allowed vlan 10,20,99',
            '!',
            'interface range GigabitEthernet0/2 - 23',
            ' switchport mode access',
            ' switchport access vlan 10',
            ' spanning-tree portfast',
            '!',
            'interface Vlan99',
            ' ip address 192.168.99.11 255.255.255.0',
            ' no shutdown',
            '!',
            'ip default-gateway 192.168.99.1',
            '!',
            'end',
          ].join('\n')
        : <String>[
            'service password-encryption',
            'no ip domain-lookup',
            '!',
            'interface GigabitEthernet0/0',
            ' description LAN',
            ' ip address 192.168.1.1 255.255.255.0',
            ' no shutdown',
            '!',
            'interface GigabitEthernet0/1',
            ' description WAN',
            ' ip address 203.0.113.2 255.255.255.252',
            ' no shutdown',
            '!',
            'ip route 0.0.0.0 0.0.0.0 203.0.113.1',
            '!',
            'line con 0',
            ' logging synchronous',
            'line vty 0 4',
            ' login local',
            ' transport input ssh',
            '!',
            'end',
          ].join('\n'),
  NetConfigType.vlan =>
    sw
        ? <String>[
            'vlan 10',
            ' name Users',
            'vlan 20',
            ' name Servers',
            'vlan 99',
            ' name Management',
            '!',
            'interface GigabitEthernet0/1',
            ' switchport mode trunk',
            ' switchport trunk allowed vlan 10,20,99',
            '!',
            'interface GigabitEthernet0/2',
            ' switchport mode access',
            ' switchport access vlan 10',
            '!',
            'end',
          ].join('\n')
        : <String>[
            '! 单臂路由: 每个 VLAN 一个子接口',
            'interface GigabitEthernet0/0',
            ' no shutdown',
            '!',
            'interface GigabitEthernet0/0.10',
            ' encapsulation dot1Q 10',
            ' ip address 192.168.10.1 255.255.255.0',
            '!',
            'interface GigabitEthernet0/0.20',
            ' encapsulation dot1Q 20',
            ' ip address 192.168.20.1 255.255.255.0',
            '!',
            'end',
          ].join('\n'),
  NetConfigType.ospf => <String>[
    'router ospf 1',
    ' router-id 1.1.1.1',
    ' network 192.168.1.0 0.0.0.255 area 0',
    ' network 203.0.113.0 0.0.0.3 area 0',
    ' passive-interface GigabitEthernet0/0',
    '!',
    'end',
  ].join('\n'),
  NetConfigType.bgp => <String>[
    'router bgp 65001',
    ' bgp router-id 1.1.1.1',
    ' neighbor 203.0.113.1 remote-as 65000',
    ' network 192.168.1.0 mask 255.255.255.0',
    ' !',
    ' address-family ipv4 unicast',
    '  neighbor 203.0.113.1 activate',
    ' exit-address-family',
    '!',
    'end',
  ].join('\n'),
  NetConfigType.acl => <String>[
    'ip access-list extended ACL-MGMT-IN',
    ' permit tcp 192.168.99.0 0.0.0.255 any eq 22',
    ' deny ip any any log',
    '!',
    'interface GigabitEthernet0/1',
    ' ip access-group ACL-MGMT-IN in',
    '!',
    'end',
  ].join('\n'),
  NetConfigType.nat => <String>[
    'interface GigabitEthernet0/0',
    ' ip nat inside',
    'interface GigabitEthernet0/1',
    ' ip nat outside',
    '!',
    'ip access-list standard NAT-INSIDE',
    ' permit 192.168.1.0 0.0.0.255',
    '!',
    'ip nat inside source list NAT-INSIDE interface GigabitEthernet0/1 overload',
    '!',
    'end',
  ].join('\n'),
};

String _huawei(NetConfigType type, bool sw) => switch (type) {
  NetConfigType.basic =>
    sw
        ? <String>[
            'vlan batch 10 20 99',
            '#',
            'interface GigabitEthernet0/0/1',
            ' port link-type trunk',
            ' port trunk allow-pass vlan 10 20 99',
            '#',
            'interface GigabitEthernet0/0/2',
            ' port link-type access',
            ' port default vlan 10',
            ' stp edged-port enable',
            '#',
            'interface Vlanif99',
            ' ip address 192.168.99.11 255.255.255.0',
            '#',
            'ip route-static 0.0.0.0 0.0.0.0 192.168.99.1',
            '#',
          ].join('\n')
        : <String>[
            'undo info-center enable',
            '#',
            'interface GigabitEthernet0/0/0',
            ' description LAN',
            ' ip address 192.168.1.1 255.255.255.0',
            '#',
            'interface GigabitEthernet0/0/1',
            ' description WAN',
            ' ip address 203.0.113.2 255.255.255.252',
            '#',
            'ip route-static 0.0.0.0 0.0.0.0 203.0.113.1',
            '#',
            'user-interface console 0',
            ' history-command max-size 20',
            '#',
            'user-interface vty 0 4',
            ' authentication-mode aaa',
            ' protocol inbound ssh',
            '#',
            'aaa',
            ' local-user admin password irreversible-cipher ChangeMe@123',
            ' local-user admin privilege level 15',
            ' local-user admin service-type ssh',
            '#',
            'stelnet server enable',
            'ssh user admin',
            'ssh user admin authentication-type password',
            'ssh user admin service-type stelnet',
            '#',
          ].join('\n'),
  NetConfigType.vlan =>
    sw
        ? <String>[
            'vlan batch 10 20 99',
            '#',
            'vlan 10',
            ' description Users',
            'vlan 20',
            ' description Servers',
            'vlan 99',
            ' description Management',
            '#',
            'interface GigabitEthernet0/0/1',
            ' port link-type trunk',
            ' port trunk allow-pass vlan 10 20 99',
            '#',
            'interface GigabitEthernet0/0/2',
            ' port link-type access',
            ' port default vlan 10',
            '#',
            'interface Vlanif99',
            ' ip address 192.168.99.11 255.255.255.0',
            '#',
          ].join('\n')
        : <String>[
            '! 单臂路由: 每个 VLAN 一个子接口',
            'interface GigabitEthernet0/0/0',
            '#',
            'interface GigabitEthernet0/0/0.10',
            ' dot1q termination vid 10',
            ' ip address 192.168.10.1 255.255.255.0',
            ' arp broadcast enable',
            '#',
            'interface GigabitEthernet0/0/0.20',
            ' dot1q termination vid 20',
            ' ip address 192.168.20.1 255.255.255.0',
            ' arp broadcast enable',
            '#',
          ].join('\n'),
  NetConfigType.ospf => <String>[
    'ospf 1 router-id 1.1.1.1',
    ' area 0.0.0.0',
    '  network 192.168.1.0 0.0.0.255',
    '  network 203.0.113.0 0.0.0.3',
    ' #',
    ' silent-interface GigabitEthernet0/0/0',
    '#',
  ].join('\n'),
  NetConfigType.bgp => <String>[
    'bgp 65001',
    ' router-id 1.1.1.1',
    ' peer 203.0.113.1 as-number 65000',
    ' #',
    ' ipv4-family unicast',
    '  network 192.168.1.0 255.255.255.0',
    '  peer 203.0.113.1 enable',
    ' #',
    '#',
  ].join('\n'),
  NetConfigType.acl => <String>[
    'acl 3000',
    ' rule 5 permit tcp source 192.168.99.0 0.0.0.255 destination-port eq 22',
    ' rule 10 deny ip',
    '#',
    'interface GigabitEthernet0/0/1',
    ' traffic-filter inbound acl 3000',
    '#',
  ].join('\n'),
  NetConfigType.nat => <String>[
    'acl 2000',
    ' rule 5 permit source 192.168.1.0 0.0.0.255',
    '#',
    'interface GigabitEthernet0/0/0',
    ' nat outbound 2000',
    '#',
    'interface GigabitEthernet0/0/1',
    ' nat server protocol tcp global current-interface 8080 inside 192.168.1.100 80',
    '#',
  ].join('\n'),
};

String _h3c(NetConfigType type, bool sw) => switch (type) {
  NetConfigType.basic =>
    sw
        ? <String>[
            'vlan 10',
            ' name Users',
            'vlan 20',
            ' name Servers',
            'vlan 99',
            ' name Management',
            '#',
            'interface GigabitEthernet1/0/1',
            ' port link-type trunk',
            ' port trunk permit vlan 10 20 99',
            '#',
            'interface GigabitEthernet1/0/2',
            ' port link-type access',
            ' port access vlan 10',
            '#',
            'interface Vlan-interface99',
            ' ip address 192.168.99.11 255.255.255.0',
            '#',
            'ip route-static 0.0.0.0 0 192.168.99.1',
            '#',
          ].join('\n')
        : <String>[
            'interface GigabitEthernet1/0/1',
            ' port link-type trunk',
            ' port trunk permit vlan 10 20 99',
            '#',
            'interface Vlan-interface99',
            ' ip address 192.168.99.11 255.255.255.0',
            '#',
          ].join('\n'),
  NetConfigType.vlan => <String>[
    'vlan 10',
    ' name Users',
    'vlan 20',
    ' name Servers',
    '#',
    'interface GigabitEthernet1/0/1',
    ' port link-type trunk',
    ' port trunk permit vlan 10 20 99',
    '#',
    'interface GigabitEthernet1/0/2',
    ' port link-type access',
    ' port access vlan 10',
    '#',
  ].join('\n'),
  NetConfigType.ospf => <String>[
    'ospf 1 router-id 1.1.1.1',
    ' area 0.0.0.0',
    '  network 192.168.1.0 0.0.0.255',
    '  network 203.0.113.0 0.0.0.3',
    ' #',
    ' silent-interface GigabitEthernet1/0/2',
    '#',
  ].join('\n'),
  NetConfigType.bgp => <String>[
    'bgp 65001',
    ' router-id 1.1.1.1',
    ' peer 203.0.113.1 as-number 65000',
    ' address-family ipv4 unicast',
    '  network 192.168.1.0 255.255.255.0',
    '  peer 203.0.113.1 enable',
    '#',
  ].join('\n'),
  NetConfigType.acl => <String>[
    'acl advanced 3000',
    ' rule 5 permit tcp source 192.168.99.0 0.0.0.255 destination-port eq 22',
    ' rule 10 deny ip',
    '#',
    'interface GigabitEthernet1/0/1',
    ' packet-filter 3000 inbound',
    '#',
  ].join('\n'),
  NetConfigType.nat => <String>[
    'acl basic 2000',
    ' rule 5 permit source 192.168.1.0 0.0.0.255',
    '#',
    'interface GigabitEthernet1/0/1',
    ' nat outbound 2000',
    '#',
    'interface GigabitEthernet1/0/2',
    ' nat server protocol tcp global current-interface 8080 inside 192.168.1.100 80',
    '#',
  ].join('\n'),
};

/// 生成配置文本。
String generateNetConfig(
  NetDeviceKey device,
  NetConfigType type,
  String hostname,
) {
  final name = sanitizeNetHostname(hostname, device);
  final vendor = netVendorOf(device);
  final sw = netIsSwitch(device);
  final head = vendor == NetVendor.cisco
      ? 'hostname $name\n!'
      : 'sysname $name\n#';
  final body = switch (vendor) {
    NetVendor.cisco => _cisco(type, sw),
    NetVendor.huawei => _huawei(type, sw),
    NetVendor.h3c => _h3c(type, sw),
  };
  return '$head\n$body\n';
}
