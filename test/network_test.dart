import 'package:develop_assistant/ui/tools/network/netaddr.dart';
import 'package:develop_assistant/ui/tools/network/acl_tool/acl_tool_core.dart';
import 'package:develop_assistant/ui/tools/network/as_check/as_check_core.dart';
import 'package:develop_assistant/ui/tools/network/cidr_overlap/cidr_overlap_core.dart';
import 'package:develop_assistant/ui/tools/network/cidr_visualizer/cidr_visualizer_core.dart';
import 'package:develop_assistant/ui/tools/network/dhcp_pool/dhcp_pool_core.dart';
import 'package:develop_assistant/ui/tools/network/dns_record_check/dns_record_check_core.dart';
import 'package:develop_assistant/ui/tools/network/ip_check/ip_check_core.dart';
import 'package:develop_assistant/ui/tools/network/ip_protocol/ip_protocol_core.dart';
import 'package:develop_assistant/ui/tools/network/ip_sort/ip_sort_core.dart';
import 'package:develop_assistant/ui/tools/network/ip_subnet_calc/ip_subnet_calc_core.dart';
import 'package:develop_assistant/ui/tools/network/ipam/ipam_core.dart';
import 'package:develop_assistant/ui/tools/network/ipv6_subnet/ipv6_subnet_core.dart';
import 'package:develop_assistant/ui/tools/network/mac_tool/mac_tool_core.dart';
import 'package:develop_assistant/ui/tools/network/mask_batch/mask_batch_core.dart';
import 'package:develop_assistant/ui/tools/network/mask_binary/mask_binary_core.dart';
import 'package:develop_assistant/ui/tools/network/mask_numberline/mask_numberline_core.dart';
import 'package:develop_assistant/ui/tools/network/mtu_fragment/mtu_fragment_core.dart';
import 'package:develop_assistant/ui/tools/network/packet_header/packet_header_core.dart';
import 'package:develop_assistant/ui/tools/network/port_duplex/port_duplex_core.dart';
import 'package:develop_assistant/ui/tools/network/route_draw/route_draw_core.dart';
import 'package:develop_assistant/ui/tools/network/route_priority/route_priority_core.dart';
import 'package:develop_assistant/ui/tools/network/route_sum/route_sum_core.dart';
import 'package:develop_assistant/ui/tools/network/subnet_bits/subnet_bits_core.dart';
import 'package:develop_assistant/ui/tools/network/subnet_cheat_sheet/subnet_cheat_sheet_core.dart';
import 'package:develop_assistant/ui/tools/network/subnet_tool/subnet_tool_core.dart';
import 'package:develop_assistant/ui/tools/network/vlan_check/vlan_check_core.dart';
import 'package:develop_assistant/ui/tools/network/vlan_planner/vlan_planner_core.dart';
import 'package:develop_assistant/ui/tools/network/vlan_visualizer/vlan_visualizer_core.dart';
import 'package:develop_assistant/ui/tools/network/vlsm_calc/vlsm_calc_core.dart';
import 'package:develop_assistant/ui/tools/network/wildcard_mask/wildcard_mask_core.dart';
import 'package:develop_assistant/ui/tools/tool_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('netaddr', () {
    test('IPv4 解析/整数互转', () {
      expect(parseIpv4Int('192.168.1.1'), 0xC0A80101);
      expect(intToIpv4(0xC0A80101), '192.168.1.1');
      expect(parseIpv4Int('256.1.1.1'), isNull);
      expect(parseIpv4Int('1.2.3'), isNull);
    });

    test('掩码/前缀/通配符', () {
      expect(maskToPrefix(prefixToMaskInt(24)), 24);
      expect(maskToPrefix(0xFFFFFF00), 24);
      expect(maskToPrefix(0xFF00FF00), isNull);
      expect(maskToPrefix(0), 0);
      expect(prefixToWildcardInt(24), 0x000000FF);
      expect(intToBinary32(0xFF000000), '11111111000000000000000000000000');
    });

    test('CIDR 解析与子网信息', () {
      final p = parseCidr('192.168.1.10/24')!;
      final info = subnetInfo(p.ip, p.prefix);
      expect(info.network, '192.168.1.0');
      expect(info.broadcast, '192.168.1.255');
      expect(info.first, '192.168.1.1');
      expect(info.last, '192.168.1.254');
      expect(info.total, 256);
      expect(info.usable, 254);
      final p2 = parseCidr('10.0.0.0/31')!;
      final info2 = subnetInfo(p2.ip, p2.prefix);
      expect(info2.usable, 2);
      expect(parseCidr('bad'), isNull);
    });

    test('CIDR 范围、汇总', () {
      expect(rangeToCidrs(0xC0A80000, 0xC0A800FF).length, 1);
      expect(rangeToCidrs(0xC0A80000, 0xC0A80100).length, 2);
      final summary = summarizeCidrs([
        const CidrPair(0xC0A80000, 25),
        const CidrPair(0xC0A80080, 25),
      ]);
      expect(summary.length, 1);
      expect(summary.first.prefix, 24);
    });

    test('IPv6 解析与压缩', () {
      final v = parseIpv6('2001:0db8:0000:0000:0000:0000:0000:0001')!;
      expect(formatIpv6Compressed(v), '2001:db8::1');
      expect(formatIpv6Full(v), '2001:0db8:0000:0000:0000:0000:0000:0001');
      expect(parseIpv6('::1'), isNotNull);
      expect(parseIpv6('1::2::3'), isNull);
      final c = parseIpv6Cidr('2001:db8::/32')!;
      expect(c.prefix, 32);
    });
  });

  group('子网/掩码工具', () {
    test('通配符掩码转换与连续性检查', () {
      final r = convertMaskInput('/24')!;
      expect(r.subnetMask, '255.255.255.0');
      expect(r.wildcard, '0.0.0.255');
      final r2 = convertMaskInput('0.0.0.255')!;
      expect(r2.subnetMask, '255.255.255.0');
      expect(isContiguousMask('255.255.255.0').valid, isTrue);
      expect(isContiguousMask('255.0.255.0').valid, isFalse);
      expect(convertMaskInput('xyz'), isNull);
    });

    test('掩码批量转换', () {
      final r = convertMaskBatch('24\n255.255.255.0\n0.0.0.255\nbad');
      expect(r.valid, 3);
      expect(r.invalid, 1);
    });

    test('子网速查表', () {
      final rows = buildCheatSheet();
      expect(rows.length, 33);
      expect(rows.first.prefix, 0);
      expect(rows.firstWhere((r) => r.prefix == 24).mask, '255.255.255.0');
      expect(rows.firstWhere((r) => r.prefix == 24).usable, 254);
    });

    test('子网位可视化', () {
      final r = buildSubnetBits('192.168.1.10/24')!;
      expect(r.family, 'IPv4');
      expect(r.totalBits, 32);
      expect(r.networkCidr, '192.168.1.0/24');
      expect(r.bits.where((b) => b.isNetwork).length, 24);
      expect(buildSubnetBits('2001:db8::/32')!.totalBits, 128);
      expect(buildSubnetBits('bad'), isNull);
    });

    test('IP 子网计算器', () {
      final r = calcSubnet('192.168.1.10', '255.255.255.0')!;
      expect(r.network, '192.168.1.0');
      expect(r.broadcast, '192.168.1.255');
      expect(r.usable, 254);
      expect(r.prefix, 24);
      expect(r.networkClass, 'C');
      expect(calcSubnet('bad', '255.255.255.0'), isNull);
    });

    test('二进制掩码视图', () {
      final r = buildMaskBinary('192.168.1.10/24')!;
      expect(r.network, '192.168.1.0');
      expect(r.maskBinary, '11111111111111111111111100000000');
      expect(r.bits.length, 32);
      expect(prefixForBit(0), 1);
      expect(buildMaskBinary('bad'), isNull);
    });

    test('掩码数轴', () {
      final r = calcNumberline('192.168.1.10', 26)!;
      expect(r.network, '192.168.1.0');
      expect(r.blockSize, 64);
      expect(r.segments.length, 2);
      expect(r.parentPrefix, 25);
      expect(calcNumberline('bad', 24), isNull);
    });

    test('子网划分', () {
      final r = splitSubnet('192.168.1.0/24', 26);
      expect(r.count, 4);
      expect(r.rows.length, 4);
      expect(r.rows.first.network, '192.168.1.0');
      expect(r.rows.first.broadcast, '192.168.1.63');
      expect(r.error, isNull);
      expect(splitSubnet('bad', 26).error, 'invalidCidr');
      expect(splitSubnet('192.168.1.0/24', 20).error, 'prefixTooSmall');
      expect(splitSubnet('10.0.0.0/8', 20).error, 'tooMany');
    });

    test('IPv6 子网计算', () {
      final r = calcIpv6Subnet('2001:db8::/32', 48);
      expect(r.error, isNull);
      expect(r.subnetCount, '65536');
      expect(r.subnets.length, 8);
      expect(r.truncated, isTrue);
      expect(r.subnets.first.cidr, '2001:db8::/48');
      expect(calcIpv6Subnet('bad', 48).error, 'invalidInput');
      expect(calcIpv6Subnet('2001:db8::/32', 16).error, 'targetTooSmall');
    });

    test('IP 地址排序', () {
      final r = sortIpList('10.0.0.2\n192.168.1.1\n10.0.0.1\nbad', dedupe: false);
      expect(r.rows.length, 3);
      expect(r.rows.first.ip, '10.0.0.1');
      expect(r.invalid, ['bad']);
      final desc = sortIpList('10.0.0.1\n10.0.0.2', descending: true);
      expect(desc.rows.first.ip, '10.0.0.2');
      final deduped = sortIpList('10.0.0.1\n10.0.0.1');
      expect(deduped.rows.length, 1);
      expect(deduped.duplicateCount, 1);
    });
  });

  group('地址/路由/VLAN', () {
    test('IP 协议号查询', () {
      final r = lookupProtocol('tcp');
      expect(r.exact?.number, 6);
      expect(lookupProtocol('6').exact?.name, isNotEmpty);
      expect(protocolNameByNumber(17), contains('UDP'));
    });

    test('公网/私网判断', () {
      expect(classifyIpv4('192.168.1.1').category, isNotEmpty);
      expect(classifyIpv4('8.8.8.8').category, isNotEmpty);
      final batch = classifyIpv4Batch('10.0.0.1\n8.8.8.8\nbad');
      expect(batch.rows.length, 3);
      expect(batch.invalid, ['bad']);
    });

    test('网段重叠检测', () {
      final r = detectCidrOverlaps('10.0.0.0/24\n10.0.0.128/25\n192.168.0.0/16');
      expect(r.totalValid, 3);
      expect(r.hasOverlap, isTrue);
      expect(r.pairs.length, 1);
      expect(r.groups.length, 1);
      final ok = detectCidrOverlaps('10.0.0.0/25\n10.0.0.128/25');
      expect(ok.hasOverlap, isFalse);
    });

    test('CIDR 可视化', () {
      final r = visualizeCidrs('10.0.0.0/24\n10.0.0.128/25');
      expect(r.bars.length, 2);
      expect(r.spanStart, '10.0.0.0');
      expect(r.spanEnd, '10.0.0.255');
      expect(r.overlapSize, 128);
      expect(r.overlapPairs.length, 1);
    });

    test('DHCP 地址池规划', () {
      final r = planDhcpPool(
        cidr: '192.168.10.0/24',
        gateway: '192.168.10.1',
        start: '192.168.10.100',
        end: '192.168.10.200',
        excludedText: '192.168.10.150',
      );
      expect(r.poolSize, 101);
      expect(r.reservedInPool, 1);
      expect(r.usable, 100);
      expect(r.errors, isEmpty);
    });

    test('IPAM 规划', () {
      final r = planIpam(
        '10.0.0.0/16',
        'web 10.0.0.0/24\nweb-dr 10.0.0.128/25\noutside 192.168.1.0/24',
        24,
      );
      expect(r.error, isNull);
      expect(r.allocations.length, 3);
      expect(r.overlaps.length, 1);
      expect(r.invalidLines, isEmpty);
      expect(r.nextFree, isNotNull);
      expect(planIpam('bad', '', 24).error, 'invalidBase');
    });

    test('MAC 地址分析', () {
      expect(normalizeMac('00-1A-2B-3C-4D-5E'), '001a2b3c4d5e');
      final r = analyzeMac('00:1A:2B:3C:4D:5E');
      expect(r.valid, isTrue);
      expect(r.cisco, '001a.2b3c.4d5e');
      expect(analyzeMac('ff:ff:ff:ff:ff:ff').isBroadcast, isTrue);
      expect(analyzeMac('zz:00:00:00:00:00').valid, isFalse);
      final batch = analyzeMacBatch('00:1A:2B:3C:4D:5E\nzz');
      expect(batch.length, 2);
    });

    test('AS 号校验', () {
      expect(parseAsn('65001'), 65001);
      expect(parseAsn('1.10'), 65546);
      expect(checkAsn('99999999999').valid, isFalse);
      final r = checkAsBatch('65001\nAS64512\n99999999999');
      expect(r.valid, 2);
      expect(r.invalid, 1);
      expect(buildBgpConfig(65001, '10.0.0.1', 'cisco'), contains('router bgp 65001'));
    });

    test('DNS 记录校验', () {
      final r = checkDnsRecords('@ 3600 A 192.168.1.10\nwww 300 CNAME example.com');
      expect(r.rows.length, 2);
      expect(r.issues.any((i) => i.code == 'missingTrailingDot' || i.code == 'cnameTarget'), isNotNull);
      final bad = checkDnsRecords('bad line here');
      expect(bad.issues, isNotEmpty);
    });

    test('ACL 规则助手', () {
      final r = parseAcl(kAclSample);
      expect(r.rules, isNotEmpty);
      expect(buildAclConfig(r.rules, 'cisco'), isNotEmpty);
      expect(buildAclConfig(r.rules, 'huawei'), isNotEmpty);
      final bad = parseAcl('permit tcp 999.1.1.1 any');
      expect(bad.errors, isNotEmpty);
    });

    test('MTU 分片', () {
      final r = fragmentPacket(3000, 1500, false);
      expect(r.fragmented, isTrue);
      expect(r.fragments.length, 3);
      final noFrag = fragmentPacket(1400, 1500, false);
      expect(noFrag.fragmented, isFalse);
      expect(noFrag.dropped, isFalse);
      final dropped = fragmentPacket(1500, 1400, true);
      expect(dropped.dropped, isTrue);
      expect(dropped.icmpMessage, contains('Fragmentation Needed'));
      expect(fragmentPacket(10, 1500, false).error, 'invalidPacket');
    });

    test('端口双工校验', () {
      expect(parsePortLine('Gi0/1 1000 full')!.speed, 1000);
      expect(parsePortLine('Gi0/1 bad full'), isNull);
      final r = parsePortLines(kPortSample, 1000);
      expect(r.rows, isNotEmpty);
      expect(r.summary.total, r.rows.length);
      expect(formatSpeed(1000), '1G');
    });

    test('路由路径与汇总', () {
      final parsed = parseRouteLines(kRouteDrawSample);
      expect(parsed.routes, isNotEmpty);
      final l = lookupRoute('10.1.2.34', parsed.routes);
      expect(l.matched, isNotNull);
      expect(l.candidates.any((c) => c.matched), isTrue);
      expect(routePathSteps('10.1.2.34', l.matched).length, greaterThan(1));
      expect(lookupRoute('bad', parsed.routes).error, 'invalidDestination');

      final sum = summarizeRoutes(kRouteSumSample);
      expect(sum.inputRows, isNotEmpty);
      expect(sum.summary, isNotEmpty);
      expect(sum.invalid, isEmpty);
    });

    test('路由优先级', () {
      expect(kRoutePriorities.length, 10);
      final sorted = sortRoutePriorities(kRoutePriorities, 'cisco');
      expect(sorted.first.id, 'connected');
      final moved = moveRouteRow(sorted, 0, 2);
      expect(moved[2].id, sorted[0].id);
      expect(equalPriorityValues(kRoutePriorities, 'cisco'), isNotEmpty);
    });

    test('VLAN 校验', () {
      final r = checkVlanBatch(kVlanSample);
      expect(r.total, 9);
      expect(r.duplicates, 1);
      expect(r.invalid, 3);
      expect(checkVlan('1002').level, 'reserved');
      expect(checkVlan('4094').level, 'extended');
    });

    test('VLAN 规划', () {
      final r = planVlans('192.168.0.0/16', 10, 6, 24);
      expect(r.error, isNull);
      expect(r.rows.length, 6);
      expect(r.rows.first.vlanId, 10);
      expect(buildVlanConfig(r.rows, 'cisco'), contains('interface Vlan10'));
      expect(buildVlanConfig(r.rows, 'huawei'), contains('interface Vlanif10'));
      expect(planVlans('bad', 10, 6, 24).error, 'invalidCidr');
    });

    test('VLAN 可视化', () {
      final p = parseVlanPortLine('Gi0/24 trunk 30,10,20,10')!;
      expect(p.mode, 'trunk');
      expect(p.allowed, [10, 20, 30]);
      expect(parseVlanPortLine('Gi0/1 access 0'), isNull);
      final r = visualizeVlans(kVlanVisSample);
      expect(r.ports.length, 6);
      expect(r.domains.length, 3);
      expect(r.broadcastDomainCount, 3);
      expect(r.trunkPorts, ['Gi0/24']);
      expect(r.invalid, isEmpty);
    });

    test('VLSM 计算', () {
      expect(prefixForHosts(100, 0), 25);
      expect(prefixForHosts(2, 0), 31);
      expect(prefixForHosts(1, 0), 32);
      final parsed = parseVlsmLines(kVlsmSample);
      expect(parsed.requests.length, 3);
      final r = allocateVlsm(kVlsmSampleBase, parsed.requests);
      expect(r.error, isNull);
      expect(r.rows.length, 3);
      expect(r.rows.first.name, '办公网');
      expect(r.rows.first.cidr, '192.168.0.0/25');
      expect(allocateVlsm('bad', parsed.requests).error, 'invalidCidr');
    });

    test('数据包首部', () {
      final ip = buildIpv4Header(
        src: '192.168.1.10',
        dst: '93.184.216.34',
        protocol: 6,
        payloadLength: 5,
      );
      expect(ip.error, isNull);
      expect(ip.bytes.length, 20);
      expect(verifyPacketChecksum(ip.bytes), isTrue);
      final tcp = buildTcpHeader(
        srcIp: '192.168.1.10',
        dstIp: '93.184.216.34',
        srcPort: 12345,
        dstPort: 80,
        payload: [1, 2, 3],
      );
      expect(tcp.error, isNull);
      expect(tcp.bytes.length, 20);
      expect(tcp.checksum, isNonZero);
      final udp = buildUdpHeader(
        srcIp: '192.168.1.10',
        dstIp: '93.184.216.34',
        srcPort: 53,
        dstPort: 5353,
        payload: [1, 2],
      );
      expect(udp.error, isNull);
      expect(udp.bytes.length, 8);
      expect(buildUdpHeader(
        srcIp: 'bad',
        dstIp: '93.184.216.34',
        srcPort: 53,
        dstPort: 53,
      ).error, 'invalidIp');
      expect(onesComplementChecksum([0xFF, 0xFF]), 0);
    });
  });

  group('网络工具页面', () {
    testWidgets('32 个网络工具页面可打开且默认样例无异常', (tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final networkTools = kTools
          .where((t) => t.category == ToolCategory.network)
          .toList();
      expect(networkTools.length, 32);
      for (final tool in networkTools) {
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(builder: tool.builder),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(Scaffold),
          findsWidgets,
          reason: tool.id,
        );
      }
    });
  });
}
