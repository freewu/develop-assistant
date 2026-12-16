import 'package:develop_assistant/ui/tools/other/bdp_calc/bdp_core.dart';
import 'package:develop_assistant/ui/tools/other/chmod/chmod_core.dart';
import 'package:develop_assistant/ui/tools/other/cidr_calc/cidr_calc.dart';
import 'package:develop_assistant/ui/tools/other/css_colors/color_core.dart';
import 'package:develop_assistant/ui/tools/other/css_colors/color_data.dart';
import 'package:develop_assistant/ui/tools/other/nvr_calc/nvr_core.dart';
import 'package:develop_assistant/ui/tools/other/raid_calc/raid_core.dart';
import 'package:develop_assistant/ui/tools/other/regex_tester/regex_core.dart';
import 'package:develop_assistant/ui/tools/other/websocket_debug/ws_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CIDR 计算', () {
    test('IPv4 解析与 32 位转换', () {
      expect(parseIpv4('192.168.1.1'), [192, 168, 1, 1]);
      expect(parseIpv4(' 10.0.0.1 '), [10, 0, 0, 1]);
      expect(parseIpv4('256.1.1.1'), isNull);
      expect(parseIpv4('1.2.3'), isNull);
      expect(parseIpv4('1.2.3.4.5'), isNull);
      final u = ipToU32(const [192, 168, 1, 1]);
      expect(u, 0xC0A80101);
      expect(u32ToIp(u), '192.168.1.1');
    });

    test('CIDR 解析与非法输入', () {
      final p = parseCidr('192.168.1.10/24');
      expect(p, isNotNull);
      expect(p!.ip, [192, 168, 1, 10]);
      expect(p.prefix, 24);
      expect(parseCidr('10.0.0.1')!.prefix, 32);
      expect(parseCidr('10.0.0.0/33'), isNull);
      expect(parseCidr('10.0.0.0/-1'), isNull);
      expect(parseCidr('abc'), isNull);
      expect(parseCidr(''), isNull);
      expect(calcCidr('bad'), isNull);
    });

    test('/24 网段计算', () {
      final r = calcCidr('192.168.1.10/24')!;
      expect(r.input, '192.168.1.10/24');
      expect(r.ip, '192.168.1.10');
      expect(r.prefix, 24);
      expect(r.mask, '255.255.255.0');
      expect(r.wildcard, '0.0.0.255');
      expect(r.network, '192.168.1.0');
      expect(r.broadcast, '192.168.1.255');
      expect(r.totalHosts, 256);
      expect(r.usableHosts, 254);
      expect(r.firstHost, '192.168.1.1');
      expect(r.lastHost, '192.168.1.254');
      expect(r.nature, contains('private192'));
    });

    test('/8 与 /31 /32 边界', () {
      final a = calcCidr('10.0.0.0/8')!;
      expect(a.totalHosts, 16777216);
      expect(a.usableHosts, 16777214);
      expect(a.firstHost, '10.0.0.1');
      expect(a.lastHost, '10.255.255.254');
      expect(a.nature, contains('private10'));

      final p2p = calcCidr('198.51.100.4/30')!;
      expect(p2p.network, '198.51.100.4');
      expect(p2p.broadcast, '198.51.100.7');
      expect(p2p.firstHost, '198.51.100.5');
      expect(p2p.lastHost, '198.51.100.6');
      expect(p2p.nature, contains('testNet2'));

      final slash31 = calcCidr('192.0.2.0/31')!;
      expect(slash31.totalHosts, 2);
      expect(slash31.usableHosts, 2);
      expect(slash31.firstHost, '192.0.2.0');
      expect(slash31.lastHost, '192.0.2.1');

      final host = calcCidr('203.0.113.25/32')!;
      expect(host.mask, '255.255.255.255');
      expect(host.wildcard, '0.0.0.0');
      expect(host.totalHosts, 1);
      expect(host.usableHosts, 1);
      expect(host.firstHost, isNull);
      expect(host.lastHost, isNull);

      final all = calcCidr('0.0.0.0/0')!;
      expect(all.mask, '0.0.0.0');
      expect(all.wildcard, '255.255.255.255');
      expect(all.totalHosts, 4294967296);
      expect(all.usableHosts, 4294967294);
    });

    test('网段性质分类', () {
      expect(classifyNetwork(ipToU32(const [127, 0, 0, 1])), ['loopback']);
      expect(classifyNetwork(ipToU32(const [169, 254, 1, 1])), ['linkLocal']);
      expect(classifyNetwork(ipToU32(const [100, 64, 0, 1])), ['cgnat']);
      expect(classifyNetwork(ipToU32(const [224, 0, 0, 1])), ['multicast']);
      expect(classifyNetwork(ipToU32(const [240, 0, 0, 1])), ['reserved']);
      expect(classifyNetwork(ipToU32(const [255, 255, 255, 255])), [
        'reserved',
        'broadcast',
      ]);
      expect(classifyNetwork(ipToU32(const [8, 8, 8, 8])), ['public']);
    });
  });

  group('chmod 权限', () {
    test('位值转字符与 ls 符号', () {
      expect(bitsToChars(0), '---');
      expect(bitsToChars(5), 'r-x');
      expect(bitsToChars(7), 'rwx');
      expect(lsSymbol(const ChmodPerm()), 'rwxr-xr-x');
      expect(lsSymbol(const ChmodPerm(special: 4)), 'rwsr-xr-x');
      expect(lsSymbol(const ChmodPerm(special: 4, user: 6)), 'rwSr-xr-x');
      expect(lsSymbol(const ChmodPerm(special: 2, group: 5)), 'rwxr-sr-x');
      expect(lsSymbol(const ChmodPerm(special: 1, other: 5)), 'rwxr-xr-t');
      expect(lsSymbol(const ChmodPerm(special: 1, other: 6)), 'rwxr-xrwT');
    });

    test('数字 / 符号 / 命令', () {
      expect(modeDigits(const ChmodPerm()), '755');
      expect(modeDigits(const ChmodPerm(special: 4)), '4755');
      expect(symbolicMode(const ChmodPerm()), 'u=rwx,g=rx,o=rx');
      expect(
        symbolicMode(const ChmodPerm(special: 4, user: 6, group: 4, other: 4)),
        'u=rw,g=r,o=r,u+s',
      );
      expect(chmodCommand(const ChmodPerm(), ''), 'chmod 755 file');
      expect(chmodCommand(const ChmodPerm(), 'run.sh'), 'chmod 755 run.sh');
      expect(
        symbolicCommand(const ChmodPerm(), 'run.sh'),
        'chmod u=rwx,g=rx,o=rx run.sh',
      );
    });

    test('权限含义明细', () {
      final rows = describeChmod(const ChmodPerm(special: 4));
      expect(rows.map((r) => r.target), ['user', 'group', 'other']);
      expect(rows[0].bits, 7);
      expect(rows[0].chars, 'rwx');
      expect(rows[0].read, isTrue);
      expect(rows[0].write, isTrue);
      expect(rows[0].exec, isTrue);
      expect(rows[0].special, 'setuid');
      expect(rows[1].write, isFalse);
      expect(rows[1].special, '');
    });

    test('数字 / ls / 命令解析', () {
      final a = parseChmod('755');
      expect(a.perm.user, 7);
      expect(a.perm.group, 5);
      expect(a.perm.other, 5);
      expect(a.perm.special, 0);
      expect(a.typeChar, '-');

      final b = parseChmod('4755');
      expect(b.perm.special, 4);
      expect(b.perm.user, 7);

      final c = parseChmod('-rwxr-xr-x');
      expect(c.perm.user, 7);
      expect(c.perm.group, 5);
      expect(c.perm.other, 5);
      expect(c.typeChar, '-');

      final d = parseChmod('drwsr-xr-x');
      expect(d.typeChar, 'd');
      expect(d.perm.special, 4);
      expect(d.perm.user, 7);

      final e = parseChmod('chmod 2750 deploy.sh');
      expect(e.perm.special, 2);
      expect(e.perm.user, 7);
      expect(e.perm.group, 5);
      expect(e.perm.other, 0);

      expect(
        () => parseChmod(''),
        throwsA(
          isA<ChmodParseException>().having((x) => x.code, 'code', 'empty'),
        ),
      );
      expect(
        () => parseChmod('xyz'),
        throwsA(
          isA<ChmodParseException>()
              .having((x) => x.code, 'code', 'invalid')
              .having((x) => x.token, 'token', 'xyz'),
        ),
      );
    });
  });

  group('BDP 计算', () {
    test('100 Mbit/s × 40 ms', () {
      final r = calcBdp(100, BandwidthUnit.mbit, 40)!;
      expect(r.bandwidthBps, closeTo(1e8, 1e-3));
      expect(r.bdpBits, closeTo(4e6, 1e-6));
      expect(r.bdpBytes, closeTo(5e5, 1e-6));
      expect(r.inFlightPackets, 343);
      expect(r.needWindowScale, isTrue);
      expect(r.windowScale, 3);
      expect(r.recommendWindowBytes, 1000000);
    });

    test('小带宽不需要窗口缩放', () {
      final r = calcBdp(0.5, BandwidthUnit.mbit, 20)!;
      expect(r.bdpBits, closeTo(10000, 1e-6));
      expect(r.bdpBytes, closeTo(1250, 1e-6));
      expect(r.inFlightPackets, 1);
      expect(r.needWindowScale, isFalse);
      expect(r.windowScale, 0);
      expect(r.recommendWindowBytes, 2500);
    });

    test('非法输入', () {
      expect(calcBdp(0, BandwidthUnit.mbit, 40), isNull);
      expect(calcBdp(-1, BandwidthUnit.mbit, 40), isNull);
      expect(calcBdp(100, BandwidthUnit.mbit, 0), isNull);
      expect(calcBdp(double.nan, BandwidthUnit.mbit, 40), isNull);
    });

    test('格式化与单位', () {
      expect(bandwidthUnitLabel(BandwidthUnit.gbit), 'Gbit/s');
      expect(bandwidthFactor(BandwidthUnit.kbit), 1e3);
      expect(formatBdpInt(1234567), '1,234,567');
      expect(formatBdpInt(-1234), '-1,234');
      expect(formatBdpValue(2.5), '2.50');
      expect(formatBits(4e6), '4.00 Mbit');
      expect(formatBits(1e9), '1.00 Gbit');
      expect(formatBits(0), '0 bit');
      expect(formatBytesIec(125000), '122.07 KiB');
      expect(formatBytesIec(1024), '1.00 KiB');
      expect(formatBandwidth(1e9), '1.00 Gbit/s');
    });
  });

  group('NVR 存储计算', () {
    test('默认 4 路 4 Mbps 保存 30 天', () {
      final r = calcNvr(const NvrInput())!;
      expect(r.gbPerCamPerHour, closeTo(1.8, 1e-9));
      expect(r.gbPerCamPerDay, closeTo(43.2, 1e-9));
      expect(r.gbPerDayTotal, closeTo(172.8, 1e-9));
      expect(r.gbRaw, closeTo(5184, 1e-6));
      expect(r.gbTotal, closeTo(5702.4, 1e-6));
      expect(r.tbTotal, closeTo(5.7024, 1e-9));
      expect(diskCount(r.gbTotal, 4), 2);
      expect(diskCount(r.gbTotal, 6), 1);
      expect(diskCount(r.gbTotal, 20), 1);
    });

    test('非法参数', () {
      expect(calcNvr(const NvrInput(cameras: 0)), isNull);
      expect(calcNvr(const NvrInput(bitrateMbps: 0)), isNull);
      expect(calcNvr(const NvrInput(hoursPerDay: 25)), isNull);
      expect(calcNvr(const NvrInput(days: 0)), isNull);
      expect(calcNvr(const NvrInput(overheadPct: -1)), isNull);
      expect(calcNvr(const NvrInput(overheadPct: 101)), isNull);
    });

    test('格式化', () {
      expect(formatNvrInt(1234567), '1,234,567');
      expect(formatCapacity(1.8), '1.8 GB');
      expect(formatCapacity(150), '150 GB');
      expect(formatCapacity(5184), '5.18 TB');
      expect(formatCapacity(0), '0 GB');
    });
  });

  group('RAID 容量计算', () {
    test('RAID5 4 × 4 TB', () {
      final out = calcRaid(const RaidInput());
      expect(out.ok, isTrue);
      final r = out.result!;
      expect(r.arrayDisks, 4);
      expect(r.dataDisks, 3);
      expect(r.parityDisks, 1);
      expect(r.rawGb, 16000);
      expect(r.usableGb, 12000);
      expect(r.overheadGb, 4000);
      expect(r.utilizationPct, closeTo(75, 1e-9));
      expect(r.usableTiB, closeTo(12000 * kGbToTib, 1e-9));
      expect(r.tolerance, 1);
      expect(r.leftoverDisks, 0);
    });

    test('RAID1 / RAID6 / JBOD', () {
      final r1 = calcRaid(
        const RaidInput(level: RaidLevel.raid1, disks: 4, capGb: 1000),
      ).result!;
      expect(r1.dataDisks, 2);
      expect(r1.parityDisks, 2);
      expect(r1.usableGb, 2000);
      expect(r1.tolerance, 2);

      final r6 = calcRaid(
        const RaidInput(level: RaidLevel.raid6, disks: 4, capGb: 1000),
      ).result!;
      expect(r6.dataDisks, 2);
      expect(r6.parityDisks, 2);
      expect(r6.tolerance, 2);

      final jbod = calcRaid(
        const RaidInput(level: RaidLevel.jbod, disks: 1, capGb: 1000),
      ).result!;
      expect(jbod.dataDisks, 1);
      expect(jbod.usableGb, 1000);
      expect(jbod.tolerance, 0);
    });

    test('RAID50 / RAID60 分组', () {
      expect(autoGroupSize(RaidLevel.raid50, 8), 4);
      expect(autoGroupSize(RaidLevel.raid50, 4), 3);
      expect(autoGroupSize(RaidLevel.raid5, 8), 0);

      final r50 = calcRaid(
        const RaidInput(
          level: RaidLevel.raid50,
          disks: 8,
          capGb: 1000,
          groupSize: 4,
        ),
      ).result!;
      expect(r50.groups, 2);
      expect(r50.dataDisks, 6);
      expect(r50.parityDisks, 2);
      expect(r50.tolerance, 2);
      expect(r50.usableGb, 6000);

      final r60 = calcRaid(
        const RaidInput(
          level: RaidLevel.raid60,
          disks: 8,
          capGb: 1000,
          groupSize: 4,
        ),
      ).result!;
      expect(r60.groups, 2);
      expect(r60.dataDisks, 4);
      expect(r60.parityDisks, 4);
      expect(r60.tolerance, 4);
    });

    test('热备与剩余盘', () {
      final spare = calcRaid(
        const RaidInput(level: RaidLevel.raid5, disks: 5, spare: 1),
      ).result!;
      expect(spare.arrayDisks, 4);
      expect(spare.spare, 1);
      expect(spare.rawGb, 5 * 4000);

      final leftover = calcRaid(
        const RaidInput(
          level: RaidLevel.raid50,
          disks: 9,
          groupSize: 4,
          capGb: 1000,
        ),
      ).result!;
      expect(leftover.groups, 2);
      expect(leftover.usedDisks, 8);
      expect(leftover.leftoverDisks, 1);
    });

    test('错误码', () {
      expect(calcRaid(const RaidInput(disks: 2)).error!.code, 'min-disks');
      expect(
        calcRaid(const RaidInput(level: RaidLevel.raid10, disks: 5))
            .error!
            .code,
        'even-disks',
      );
      expect(
        calcRaid(const RaidInput(disks: 4, spare: 4)).error!.code,
        'spare-too-big',
      );
      expect(calcRaid(const RaidInput(disks: 0)).error!.code, 'disks');
      expect(calcRaid(const RaidInput(capGb: 0)).error!.code, 'cap');
      expect(
        calcRaid(const RaidInput(disks: 2, spare: 1)).error!.code,
        'min-disks',
      );
      final gm = calcRaid(
        const RaidInput(level: RaidLevel.raid50, disks: 8, groupSize: 2),
      ).error!;
      expect(gm.code, 'group-min');
      expect(gm.arg, 3);
      expect(
        calcRaid(
          const RaidInput(level: RaidLevel.raid50, disks: 8, groupSize: 5),
        ).error!.code,
        'groups-min',
      );
    });

    test('格式化', () {
      expect(formatRaidInt(1234567), '1,234,567');
      expect(formatRaidCapacity(12000), '12 TB');
      expect(formatRaidCapacity(500), '500 GB');
      expect(formatRaidCapacity(12.5), '12.5 GB');
      expect(formatRaidCapacity(0), '0 GB');
      expect(formatRaidPercent(75), '75%');
      expect(formatRaidPercent(66.666), '66.7%');
    });
  });

  group('正则表达式', () {
    test('编译与标志位', () {
      expect(compileRegex('', []).empty, isTrue);
      expect(compileRegex('[', []).valid, isFalse);
      expect(compileRegex('[', []).error, isNotNull);
      final c = compileRegex('abc', ['i', 'g', 'x']);
      expect(c.valid, isTrue);
      expect(c.regExp!.hasMatch('ABC'), isTrue);
      expect(normalizeRegexFlags(['s', 'i', 'g', 's']), 'igs');
    });

    test('多行与 dotAll', () {
      final multi = compileRegex('^b', ['m']).regExp!;
      expect(lineMatches(multi, 'a\nb'), isTrue);
      final single = compileRegex('^b', []).regExp!;
      expect(lineMatches(single, 'a\nb'), isFalse);
      final dot = compileRegex('a.b', ['s']).regExp!;
      expect(lineMatches(dot, 'a\nb'), isTrue);
      expect(lineMatches(null, 'a'), isNull);
    });

    test('行拆分与匹配计数', () {
      expect(splitRegexLines('a\r\nb\n\n'), ['a', 'b', '', '']);
      expect(splitRegexLines(''), isEmpty);
      expect(matchAllCount(RegExp(r'\d'), 'a1b2c3'), 3);
      expect(matchAllCount(null, 'abc'), 0);
      expect(kRegexSampleText, contains('zhangsan@example.com'));
      expect(kDefaultRegexPresets.length, 17);
    });
  });

  group('WebSocket 调试逻辑', () {
    test('地址校验与规整', () {
      expect(validateWsUrl('').reason, WsUrlReason.empty);
      expect(validateWsUrl(null).reason, WsUrlReason.empty);
      expect(validateWsUrl('ftp://x').reason, WsUrlReason.scheme);
      expect(validateWsUrl('ws://').reason, WsUrlReason.invalid);
      final a = validateWsUrl(' http://example.com ');
      expect(a.ok, isTrue);
      expect(a.url, 'ws://example.com');
      final b = validateWsUrl('https://example.com/a?b=1');
      expect(b.url, 'wss://example.com/a?b=1');
      final c = validateWsUrl('WS://localhost:8080/ws');
      expect(c.ok, isTrue);
    });

    test('字节数、JSON 美化与心跳钳制', () {
      expect(byteLength('abc'), 3);
      expect(byteLength('é'), 2);
      expect(byteLength('中'), 3);
      expect(byteLength('😀'), 4);
      expect(formatPayload('{"a":1}', true), '{\n  "a": 1\n}');
      expect(formatPayload('{"a":1}', false), '{"a":1}');
      expect(formatPayload('not-json', true), 'not-json');
      expect(clampHeartbeat(null), 0);
      expect(clampHeartbeat(-5), 0);
      expect(clampHeartbeat(999), 600);
      expect(clampHeartbeat(12.6), 13);
    });

    test('日志统计与导出', () {
      final t = DateTime(2024, 1, 2, 3, 4, 5, 6);
      final entries = [
        LogEntry(id: 1, dir: LogDir.send, text: 'hi', time: t, bytes: 2),
        LogEntry(id: 2, dir: LogDir.recv, text: 'ok', time: t, bytes: 2),
        LogEntry(id: 3, dir: LogDir.error, text: 'err', time: t, bytes: 3),
      ];
      final stat = countEntries(entries);
      expect(stat.sent, 1);
      expect(stat.recv, 1);
      expect(stat.bytes, 7);
      expect(formatTime(t), '03:04:05.006');
      expect(dirMark(LogDir.send), '↑');
      expect(dirMark(LogDir.recv), '↓');
      expect(dirMark(LogDir.error), '!');
      expect(dirMark(LogDir.sys), '·');
      expect(entriesToText(entries, withTime: false), '↑ hi\n↓ ok\n! err');
      expect(entriesToText(entries).split('\n').first, '[03:04:05.006] ↑ hi');
    });
  });

  group('CSS 配色逻辑', () {
    test('HEX 规范化与互补色', () {
      expect(normalizeHex('#abc'), 'aabbcc');
      expect(normalizeHex(' #FF0000 '), 'FF0000');
      expect(hexToRgb('#FF0000').r, 255);
      expect(hexToRgb('#FF0000').g, 0);
      expect(hexToRgb('#FF0000').b, 0);
      expect(calcComplementaryColor('#FF0000'), '#00ffff');
      expect(calcComplementaryColor('#000000'), '#ffffff');
      expect(() => hexToRgb('xyz'), throwsFormatException);
    });

    test('亮度、对比度与可读文字色', () {
      expect(relativeLuminance(const Rgb(0, 0, 0)), closeTo(0, 1e-9));
      expect(relativeLuminance(const Rgb(255, 255, 255)), closeTo(1, 1e-9));
      expect(
        contrastRatio(const Rgb(0, 0, 0), const Rgb(255, 255, 255)),
        closeTo(21, 1e-6),
      );
      expect(calcReadableTextColor('#ffffff'), '#000000');
      expect(calcReadableTextColor('#000000'), '#ffffff');
      expect(calcReadableTextColor('#ff0000'), '#00ffff');
      expect(calcReadableTextColor('#808080'), '#000000');
    });

    test('颜色字符串格式化', () {
      const red = '#FF0000';
      expect(formatColorValue(red, 'red', ColorType.hex1), '#FF0000');
      expect(formatColorValue(red, 'red', ColorType.hex), 'FF0000');
      expect(formatColorValue(red, 'red', ColorType.rgb), 'rgb(255, 0, 0)');
      expect(
        formatColorValue(red, 'red', ColorType.rgba, opacity: 9),
        'rgba(255, 0, 0, 0.9)',
      );
      expect(formatColorValue(red, 'red', ColorType.hsl), 'hsl(0, 100, 50)');
      expect(
        formatColorValue(red, 'red', ColorType.hsla, opacity: 5),
        'hsla(0, 100, 50, 0.5)',
      );
      expect(
        formatColorValue(red, 'red', ColorType.cmyk),
        'cmyk(0, 100, 100, 0)',
      );
      expect(formatColorValue(red, 'red', ColorType.hsv), 'hsv(0, 100, 100)');
      expect(formatColorValue(red, 'red', ColorType.xyz), 'xyz(41, 21, 2)');
      expect(formatColorValue(red, 'red', ColorType.lab), 'lab(53, 80, 67)');
      expect(formatColorValue(red, 'red', ColorType.lch), 'lch(53, 105, 40)');
      expect(formatColorValue(red, 'red', ColorType.text), 'red');
      expect(isOpacityType(ColorType.rgba), isTrue);
      expect(isOpacityType(ColorType.hsla), isTrue);
      expect(isOpacityType(ColorType.rgb), isFalse);
      expect(colorTypeLabel(ColorType.hex1), '#HEX');
      expect(colorTypeLabel(ColorType.text), 'TEXT');
    });

    test('内置色板数据均合法', () {
      expect(kColorPalettes.length, 14);
      var total = 0;
      for (final palette in kColorPalettes) {
        for (final item in palette.items) {
          if (item.code.isEmpty) continue;
          total++;
          expect(
            () => hexToRgb(item.code),
            returnsNormally,
            reason: '${palette.key}:${item.code}',
          );
        }
      }
      expect(total, greaterThan(3000));
    });
  });
}
