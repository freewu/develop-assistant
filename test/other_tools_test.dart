import 'package:develop_assistant/ui/tools/network/bdp_calc/bdp_core.dart';
import 'package:develop_assistant/ui/tools/other/color_convert/color_convert_core.dart';
import 'package:develop_assistant/ui/tools/other/chmod/chmod_core.dart';
import 'package:develop_assistant/ui/tools/other/disk_watermark/disk_watermark_core.dart' as disk;
import 'package:develop_assistant/ui/tools/network/cidr_calc/cidr_calc.dart';
import 'package:develop_assistant/ui/tools/other/css_colors/color_core.dart';
import 'package:develop_assistant/ui/tools/other/css_colors/color_data.dart';
import 'package:develop_assistant/ui/tools/other/number_convert/number_convert_core.dart';
import 'package:develop_assistant/ui/tools/other/lvm_calc/lvm_core.dart';
import 'package:develop_assistant/ui/tools/other/nvr_calc/nvr_core.dart';
import 'package:develop_assistant/ui/tools/other/raid_calc/raid_core.dart';
import 'package:develop_assistant/ui/tools/other/timestamp_convert/timestamp_core.dart';
import 'package:develop_assistant/ui/tools/other/umask_calc/umask_core.dart';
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
  group('时间戳转换', () {
    test('JS 取整与日期格式化', () {
      expect(jsRound(0.5), 1);
      expect(jsRound(-0.5), 0);
      expect(jsRound(2.5), 3);
      expect(jsRound(-1.5), -1);
      expect(paddingZero(3), '03');
      expect(paddingZero(12), '12');

      final local = DateTime(2020, 1, 5, 3, 4, 5);
      expect(formatDateTime(local), '2020-01-05 03:04:05');
      expect(
        formatDateTime(DateTime(2020, 12, 31, 23, 59, 59)),
        '2020-12-31 23:59:59',
      );

      final utc = DateTime.utc(2020, 1, 5, 3, 4, 5, 123);
      expect(formatIso8601(utc), '2020-01-05T03:04:05.123Z');
      expect(formatUtcString(utc), 'Sun, 05 Jan 2020 03:04:05 GMT');
      expect(formatLocaleDateTime(local, 'zh-Hans'), '2020/1/5 03:04:05');
      expect(formatLocaleDateTime(local, 'zh-Hant'), '2020/1/5 上午3:04:05');
      expect(formatLocaleDateTime(local, 'en'), '1/5/2020, 3:04:05 AM');
      expect(formatLocaleDateTime(local, 'ja'), '2020/1/5 3:04:05');
      expect(formatLocaleDateTime(local, 'es'), '5/1/2020, 03:04:05');
      expect(
        formatLocaleDateTime(DateTime(2020, 1, 5, 15, 4, 5), 'en'),
        '1/5/2020, 3:04:05 PM',
      );
    });

    test('月历边界与跨月截断', () {
      expect(daysInMonth(2020, 1), 29);
      expect(daysInMonth(2021, 1), 28);
      expect(daysInMonth(2020, 3), 30);
      expect(daysInMonth(2019, 11), 31);

      final now = DateTime(2020, 1, 31, 12, 0, 0);
      expect(getLastWeek(now), DateTime(2020, 1, 24, 12, 0, 0));
      expect(getNextWeek(now), DateTime(2020, 2, 7, 12, 0, 0));
      expect(getLastMonth(now), DateTime(2019, 12, 31, 12, 0, 0));
      expect(getNextMonth(now), DateTime(2020, 2, 29, 12, 0, 0));
      expect(getMonthBegin(now), DateTime(2020, 1, 1));
      expect(getMonthEnd(now), DateTime(2020, 1, 31, 23, 59, 59));
      expect(getLastMonthBegin(now), DateTime(2019, 12, 1));
      expect(getLastMonthEnd(now), DateTime(2019, 12, 31, 23, 59, 59));
      expect(getNextMonthBegin(now), DateTime(2020, 2, 1));
      expect(getNextMonthEnd(now), DateTime(2020, 2, 29, 23, 59, 59));
    });

    test('卫星导航时间与儒略日', () {
      const utcMs = 1578193445000;
      final gps = gpsTimeOf(utcMs);
      expect(gps.week, 2087);
      expect(gps.tow, 11063);
      expect(gps.total, 1262228663);
      final bdt = bdtTimeOf(utcMs);
      expect(bdt.week, 731);
      expect(bdt.tow, 11049);
      final gst = gstTimeOf(utcMs);
      expect(gst.week, 1063);
      expect(gst.tow, 11063);
      expect(glonassTimeText(utcMs), '2020-01-05 06:04:05');
      final jd = julianDayOf(utcMs);
      expect(jd.jd, closeTo(utcMs / 86400000 + 2440587.5, 1e-9));
      expect(jd.mjd, closeTo(jd.jd - 2400000.5, 1e-9));
      expect(taiMinusUtc(DateTime.utc(1972, 1, 1).millisecondsSinceEpoch), 10);
      expect(taiMinusUtc(utcMs), 37);
    });

    test('完整详情与本地字段', () {
      const utcMs = 1578193445000;
      final utcDetails = computeTimestampDetails(
        DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true),
      );
      expect(utcDetails.ts10, '1578193445');
      expect(utcDetails.ts13, '1578193445000');
      expect(utcDetails.iso8601, '2020-01-05T03:04:05.000Z');
      expect(utcDetails.utc, 'Sun, 05 Jan 2020 03:04:05 GMT');
      expect(utcDetails.glonass, '2020-01-05 06:04:05');
      expect(utcDetails.gps.week, 2087);

      final local = DateTime(2020, 1, 5, 3, 4, 5);
      final details = computeTimestampDetails(local);
      expect(details.custom, '2020-01-05 03:04:05');
      expect(details.dateOnly, '2020-01-05');
      expect(details.locale, '2020/1/5 03:04:05');
      expect(details.ts13, '${local.millisecondsSinceEpoch}');
      expect(details.ts10, '${local.millisecondsSinceEpoch ~/ 1000}');
      expect(
        computeTimestampDetails(local, locale: 'en').locale,
        '1/5/2020, 3:04:05 AM',
      );
    });

    test('输入解析', () {
      expect(
        parseTimestampInput('1578193445')!.millisecondsSinceEpoch,
        1578193445000,
      );
      expect(
        parseTimestampInput('1578193445000')!.millisecondsSinceEpoch,
        1578193445000,
      );
      expect(
        parseTimestampInput('2020-01-05T03:04:05.000Z')!.millisecondsSinceEpoch,
        1578193445000,
      );
      expect(
        parseTimestampInput('Sun, 05 Jan 2020 03:04:05 GMT')!
            .millisecondsSinceEpoch,
        1578193445000,
      );
      expect(
        parseTimestampInput('2020-01-05 03:04:05 UTC')!.millisecondsSinceEpoch,
        1578193445000,
      );
      expect(
        parseTimestampInput('2020-01-05')!.millisecondsSinceEpoch,
        DateTime.utc(2020, 1, 5).millisecondsSinceEpoch,
      );
      final local = parseTimestampInput('2020-01-05 03:04:05')!;
      expect(
        [
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
          local.second,
        ],
        [2020, 1, 5, 3, 4, 5],
      );
      expect(parseTimestampInput('hello'), isNull);
      expect(parseTimestampInput('2020-02-30'), isNull);
      expect(parseTimestampInput('2020-01-05 25:00:00'), isNull);
      expect(parseTimestampInput(''), isNull);
    });

    test('快捷时间项', () {
      final now = DateTime(2020, 3, 31, 12, 34, 56);
      expect(kTimePresetKeys.length, 12);
      expect(timePresetValue('nowTs', now), '${now.millisecondsSinceEpoch}');
      expect(timePresetValue('now', now), '2020-03-31 12:34:56');
      expect(
        timePresetValue('lastW', now),
        formatDateTime(now.subtract(const Duration(days: 7))),
      );
      expect(timePresetValue('lastM', now), '2020-02-29 12:34:56');
      expect(timePresetValue('nextM', now), '2020-04-30 12:34:56');
      expect(timePresetValue('mBegin', now), '2020-03-01 00:00:00');
      expect(timePresetValue('mEnd', now), '2020-03-31 23:59:59');
      expect(timePresetValue('lmBegin', now), '2020-02-01 00:00:00');
      expect(timePresetValue('lmEnd', now), '2020-02-29 23:59:59');
      expect(timePresetValue('nmBegin', now), '2020-04-01 00:00:00');
      expect(timePresetValue('nmEnd', now), '2020-04-30 23:59:59');
      expect(timePresetValue('unknown', now), '');
    });
  });

  group('进制转换', () {
    test('各进制输入解析', () {
      expect(translateDecimal('1010', NumberInputType.bin), BigInt.from(10));
      expect(
        translateDecimal(' 1 0 1 0 ', NumberInputType.bin),
        BigInt.from(10),
      );
      expect(translateDecimal('377', NumberInputType.oct), BigInt.from(255));
      expect(translateDecimal('255', NumberInputType.dec), BigInt.from(255));
      expect(translateDecimal('+255', NumberInputType.dec), BigInt.from(255));
      expect(translateDecimal('-10', NumberInputType.dec), BigInt.from(-10));
      expect(translateDecimal('ff', NumberInputType.hex), BigInt.from(255));
      expect(translateDecimal('FF', NumberInputType.hex), BigInt.from(255));
      expect(translateDecimal('2', NumberInputType.bin), isNull);
      expect(translateDecimal('8', NumberInputType.oct), isNull);
      expect(translateDecimal('abc', NumberInputType.dec), isNull);
      expect(translateDecimal('g', NumberInputType.hex), isNull);
      expect(translateDecimal('', NumberInputType.hex), isNull);
      expect(translateDecimal('   ', NumberInputType.dec), isNull);
    });

    test('字符串工具与分组', () {
      expect(reverseString('abc'), 'cba');
      expect(reverseString(''), '');
      expect(insertIntervalString('abcdef', 2), 'ab cd ef ');
      expect(insertIntervalString('abcde', 2, '-'), 'ab-cd-e');
      expect(groupDigits('123456', 4), '12 3456');
      expect(groupDigits('abcdef', 2), 'ab cd ef');
      expect(groupDigits('1234', 4), '1234');
      expect(groupDigits('', 4), '');
    });

    test('转换结果与大小写 / 分组', () {
      final r = convertNumber(BigInt.from(255));
      expect(r.bin, '11111111');
      expect(r.oct, '377');
      expect(r.dec, '255');
      expect(r.hex, 'ff');

      final upper = convertNumber(BigInt.from(255), upper: true);
      expect(upper.hex, 'FF');
      expect(upper.dec, '255');

      final grouped = convertNumber(BigInt.from(255), grouped: true);
      expect(grouped.bin, '1111 1111');
      expect(grouped.oct, '377');
      expect(grouped.dec, '255');
      expect(grouped.hex, 'ff');

      final big = convertNumber(
        BigInt.from(123456),
        grouped: true,
        upper: true,
      );
      expect(big.dec, '12 3456');
      expect(big.oct, '36 1100');

      expect(kNumberInputTypes.map((t) => t.code).toList(), [
        'BIN',
        'OCT',
        'DEC',
        'HEX',
      ]);
      expect(kNumberInputTypes.map((t) => t.radix).toList(), [2, 8, 10, 16]);
    });
  });

  group('颜色格式转换', () {
    test('格式输出与自动识别', () {
      expect(formatColorString('#577196', kColorHex), '#577196');
      expect(formatColorString('#577196', kColorRgb), 'rgb(87, 113, 150)');
      expect(formatColorString('#577196', kColorHsl), 'hsl(215, 27, 46)');
      expect(formatColorString('#577196', kColorHsv), 'hsv(215, 42, 59)');
      expect(formatColorString('#577196', kColorCmyk), 'cmyk(42, 25, 0, 41)');
      expect(formatColorString('#577196', kColorLab), 'lab(47, 1, -23)');
      expect(formatColorString('#577196', kColorLch), 'lch(47, 23, 271)');
      expect(formatColorString('#577196', kColorXyz), 'xyz(15, 16, 31)');
      expect(formatColorString('#577196', kColorKeyword), 'slategray');
      expect(formatColorString('#abc', kColorHex), '#abc');
      expect(colorHexToRgb('#abc'), [170, 187, 204]);
      expect(colorHexToRgb('ABC'), [170, 187, 204]);

      expect(detectColorType('rgb(87, 113, 150)'), kColorRgb);
      expect(detectColorType('hsl(215, 27%, 46%)'), kColorHsl);
      expect(detectColorType('cmyk(0,0,0,100)'), kColorCmyk);
      expect(detectColorType('hsv(215,42,59)'), kColorHsv);
      expect(detectColorType('lab(47,1,-23)'), kColorLab);
      expect(detectColorType('lch(47,23,271)'), kColorLch);
      expect(detectColorType('xyz(15,16,31)'), kColorXyz);
      expect(detectColorType('(87, 113, 150)'), kColorRgb);
      expect(detectColorType('(215, 27%, 46%)'), kColorHsl);
      expect(detectColorType('#577196'), kColorHex);
      expect(detectColorType('577196'), kColorHex);
      expect(detectColorType('hello world'), '');
      expect(detectColorType(''), '');
    });

    test('转换为 HEX 与补色 / 取色器换算', () {
      expect(translateToHex('rgb(87, 113, 150)', kColorAuto), '577196');
      expect(translateToHex('hsl(215, 27%, 46%)', kColorAuto), '567095');
      expect(translateToHex('lab(47, 1, -23)', kColorAuto), '587196');
      expect(translateToHex('hsv(215, 42, 59)', kColorAuto), '577296');
      expect(translateToHex('lch(47, 23, 271)', kColorAuto), '577196');
      expect(translateToHex('xyz(15, 16, 31)', kColorAuto), '537296');
      expect(translateToHex('cmyk(0, 0, 0, 100)', kColorAuto), '000000');
      expect(translateToHex('#577196', kColorAuto), '#577196');
      expect(translateToHex('577196', kColorAuto), '577196');
      expect(translateToHex('(215, 27%, 46%)', kColorAuto), '567095');
      expect(translateToHex('(87, 113, 150)', kColorAuto), '577196');
      expect(translateToHex('hello world', kColorAuto), '');
      expect(translateToHex('bad', kColorRgb), '');
      expect(colorTypeOrHex(kColorAuto), kColorHex);
      expect(colorTypeOrHex(null), kColorHex);
      expect(colorTypeOrHex(kColorRgb), kColorRgb);

      expect(calcComplementaryColorHex('#577196'), '#A88E69');
      expect(calcComplementaryColorHex('000000'), '#FFFFFF');
      expect(hsvToHex(215, 42, 59), '#577296');
      expect(kColorInputTypes.length, 9);
    });

    test('全部格式结果与大小写', () {
      final r = buildColorResult('#577196');
      expect(r.isEmpty, isFalse);
      expect(r.hex, '#577196');
      expect(r.rgb, 'rgb(87, 113, 150)');
      expect(r.hsl, 'hsl(215, 27, 46)');
      expect(r.cmyk, 'cmyk(42, 25, 0, 41)');
      expect(r.hsv, 'hsv(215, 42, 59)');
      expect(r.lab, 'lab(47, 1, -23)');
      expect(r.lch, 'lch(47, 23, 271)');
      expect(r.xyz, 'xyz(15, 16, 31)');
      expect(r.keyword, 'slategray');
      expect(r.complementaryColor, '#a88e69');

      final abc = buildColorResult('#abc');
      expect(abc.hex, '#abc');
      expect(abc.rgb, 'rgb(170, 187, 204)');
      expect(abc.hsl, 'hsl(210, 25, 73)');
      expect(abc.keyword, 'lightsteelblue');

      final upper = buildColorResult('#abc', upper: true);
      expect(upper.hex, '#ABC');
      expect(upper.rgb, 'RGB(170, 187, 204)');
      expect(upper.keyword, 'LIGHTSTEELBLUE');
      expect(ColorResult.empty.isEmpty, isTrue);
      expect(buildColorResult('').isEmpty, isTrue);
      expect(buildColorResult('   ').isEmpty, isTrue);
    });

    test('七组配色方案', () {
      List<String> colorsOf(String color, String key) =>
          calcColorSchemes(color)
              .firstWhere((scheme) => scheme.key == key)
              .colors
              .map((c) => c.hex)
              .toList();

      expect(colorsOf('#FF0000', 'analogous'), [
        '#FF0000',
        '#FF0080',
        '#FF8000',
      ]);
      expect(colorsOf('#FF0000', 'split'), ['#FF0000', '#00FF80', '#007FFF']);
      expect(colorsOf('#FF0000', 'triadic'), ['#FF0000', '#00FF00', '#0000FF']);
      expect(colorsOf('#FF0000', 'tetradic'), [
        '#FF0000',
        '#FFFF00',
        '#00FFFF',
        '#0000FF',
      ]);
      expect(colorsOf('#FF0000', 'square'), [
        '#FF0000',
        '#80FF00',
        '#00FFFF',
        '#7F00FF',
      ]);
      expect(colorsOf('#FF0000', 'compound'), [
        '#FF0000',
        '#FF8000',
        '#00FF80',
        '#00FFFF',
      ]);
      expect(colorsOf('#FF0000', 'doubleSplit'), [
        '#FF0000',
        '#FF0080',
        '#FF8000',
        '#00FF80',
        '#007FFF',
      ]);
      expect(colorsOf('#00FFFF', 'analogous'), [
        '#00FFFF',
        '#00FF80',
        '#007FFF',
      ]);

      final schemes = calcColorSchemes('#FF0000');
      expect(schemes.length, 7);
      expect(schemes[0].colors[0].isMain, isTrue);
      expect(schemes[0].colors[1].offset, -30);
      expect(schemes[3].colors[2].isComplement, isTrue);
      expect(calcColorSchemes('#abc'), isEmpty);
      expect(calcColorSchemes('invalid'), isEmpty);
      expect(calcColorSchemes(''), isEmpty);
    });
  });

  group('Umask 权限', () {
    test('umask 解析与默认权限换算', () {
      expect(parseUmask('022'), 0x12);
      expect(parseUmask('27'), 0x17);
      expect(parseUmask('0777'), 0x1ff);
      expect(parseUmask('888'), isNull);
      expect(parseUmask(''), isNull);
      expect(parseUmask('12x'), isNull);

      final p022 = umaskPerms(0x12);
      expect(octalOf(p022.fileMode), '644');
      expect(octalOf(p022.dirMode), '755');
      final p027 = umaskPerms(0x17);
      expect(octalOf(p027.fileMode), '640');
      expect(octalOf(p027.dirMode), '750');
      expect(octalOf(p027.removed), '027');
      expect(octalOf(0x9ed), '4755');
      expect(symbolicOf(0x1a4), 'rw-r--r--');
      expect(symbolicOf(0x9ed), 'rwsr-xr-x');
      expect(symbolicOf(0x1ff), 'rwxrwxrwx');
      expect(symbolicOf(0x5ed), 'rwxr-sr-x');
      expect(symbolicOf(0x9a4), 'rwSr--r--');
    });

    test('符号权限与 chmod 命令', () {
      expect(symbolicSpec(0x1a4), 'u=rw,g=r,o=r');
      expect(symbolicSpec(0x1ed), 'u=rwx,g=rx,o=rx');
      expect(symbolicSpec(0x9ed), 'u=rwx,u+s,g=rx,o=rx');
      final cmds = chmodCommands(0x1ed, 'run.sh');
      expect(cmds.octal, 'chmod 755 run.sh');
      expect(cmds.symbolic, 'chmod u=rwx,g=rx,o=rx run.sh');
      expect(kUmaskPermTable, isNotEmpty);
      expect(kUmaskPermTable.map((r) => r.octal), contains('1777'));
    });
  });

  group('磁盘水位预测', () {
    test('默认输入的使用量、增速与预测', () {
      final r = disk.computeDiskWatermark(disk.kDefaultDiskInput);
      expect(r.totalGb, 2048);
      expect(r.usedGb, closeTo(1269.76, 1e-9));
      expect(r.usedPercent, closeTo(62, 1e-9));
      expect(r.remainingGb, closeTo(778.24, 1e-9));
      expect(r.thresholdGb, closeTo(1740.8, 1e-9));
      expect(r.dailyGb, 5);
      expect(r.monthlyGb, 150);
      expect(r.yearlyGb, 1825);
      expect(r.daysToThreshold, closeTo(94.208, 1e-6));
      expect(r.daysToFull, closeTo(155.648, 1e-6));
      expect(r.maxDailyToSustain, closeTo(2.61689, 1e-4));
      expect(r.overBudget, isTrue);
      expect(r.suggestedTotalGb, closeTo(2552.6588, 1e-3));
      expect(r.extraGb, closeTo(504.6588, 1e-3));
    });

    test('日期推算与非法日期', () {
      expect(disk.parseDiskDate('2024-02-29'), isNotNull);
      expect(disk.parseDiskDate('2025-02-29'), isNull);
      expect(disk.parseDiskDate('2025-1-1'), isNull);
      expect(disk.parseDiskDate(''), isNull);
      expect(disk.addDays(null, 10), '');
      expect(disk.addDays(DateTime(2025, 1, 1), 94.9), '2025-04-05');

      final r = disk.computeDiskWatermark(
        const disk.DiskInput(
          totalGb: 2048,
          usedMode: disk.UsedMode.percent,
          usedValue: 62,
          rateUnit: disk.RateUnit.gbPerDay,
          rateValue: 5,
          thresholdPercent: 85,
          sustainDays: 180,
          baseDate: '2025-01-01',
        ),
      );
      expect(r.thresholdDate, '2025-04-05');
      expect(r.fullDate, '2025-06-05');
    });

    test('容量 / 百分比 / 月速率换算与零增速', () {
      disk.DiskInput base(disk.RateUnit unit, double rate) => disk.DiskInput(
        totalGb: 1000,
        usedMode: disk.UsedMode.capacity,
        usedValue: 500,
        rateUnit: unit,
        rateValue: rate,
        thresholdPercent: 85,
        sustainDays: 30,
      );
      expect(disk.computeDiskWatermark(base(disk.RateUnit.gbPerDay, 5)).dailyGb, 5);
      expect(disk.computeDiskWatermark(base(disk.RateUnit.gbPerMonth, 150)).dailyGb, 5);
      expect(disk.computeDiskWatermark(base(disk.RateUnit.pctPerDay, 0.5)).dailyGb, 5);
      expect(disk.computeDiskWatermark(base(disk.RateUnit.pctPerMonth, 15)).dailyGb, 5);
      final same = disk.computeDiskWatermark(base(disk.RateUnit.gbPerDay, 5));
      expect(same.daysToThreshold, closeTo(70, 1e-9));
      expect(same.overBudget, isFalse);

      final zero = disk.computeDiskWatermark(base(disk.RateUnit.gbPerDay, 0));
      expect(zero.daysToThreshold, isNull);
      expect(zero.daysToFull, isNull);
      expect(zero.overBudget, isFalse);
      expect(disk.formatCapacity(2048), '2.00 TB');
      expect(disk.formatCapacity(512), '512.00 GB');
      expect(disk.splitDuration(94.2).days, 94);
      expect(disk.splitDuration(94.2).months, '3.1');
      expect(disk.splitDuration(155.6).months, '5.2');
    });
  });

  group('LVM 容量规划', () {
    test('默认输入的计算结果与命令', () {
      final r = computeLvm(kDefaultLvmInput);
      expect(r.error, isNull);
      expect(r.rawGb, 8192);
      expect(r.vgTotalGb, closeTo(7372.8, 1e-6));
      expect(r.vgReserveGb, closeTo(819.2, 1e-6));
      expect(r.peCount, 1887435);
      expect(r.peAlignedGb, closeTo(7372.79296875, 1e-6));
      expect(r.allocatedGb, 366);
      expect(r.remainingGb, closeTo(7006.79296875, 1e-6));
      expect(r.fsOverheadGb, 7);
      expect(r.writableGb, 359);
      expect(r.usagePercent, closeTo(4.9642, 1e-3));

      final cmds = buildLvmCommands(kDefaultLvmInput, r);
      expect(
        cmds,
        contains('pvcreate /dev/sdb /dev/sdc /dev/sdd /dev/sde'),
      );
      expect(cmds, contains('vgcreate -s 4M vg_data /dev/sdb'));
      expect(cmds, contains('lvcreate -L 50G -n lv_root vg_data'));
      expect(cmds, contains('lvcreate -L 16G -n lv_swap vg_data'));
      expect(
        cmds,
        contains('mkfs.xfs /dev/vg_data/lv_root && mount /dev/vg_data/lv_root /mnt/lv_root'),
      );
      expect(
        cmds,
        contains('mkswap /dev/vg_data/lv_swap && swapon /dev/vg_data/lv_swap'),
      );
      expect(cmds, contains('6.84 TB stays in the VG'));
      expect(opsFmt(4), '4');
      expect(opsFmt(2.5), '2.5');
    });

    test('size 为 0 的逻辑卷占满 VG，以及各类校验错误', () {
      const input = LvmInput(
        diskCount: 1,
        diskSize: 1,
        diskUnit: LvmDiskUnit.gb,
        peSizeMb: 4,
        vgReservePercent: 0,
        vgName: 'vg_test',
        fsOverheadPercent: 0,
        lvs: <LvSpec>[LvSpec(name: 'lv_root', sizeGb: 0, fs: LvFs.ext4)],
      );
      final r = computeLvm(input);
      expect(r.error, isNull);
      expect(r.allocatedGb, r.peAlignedGb);
      expect(r.remainingGb, 0);
      expect(
        buildLvmCommands(input, r),
        contains('lvcreate -L 1G -n lv_root vg_test'),
      );

      LvmInput make({
        double count = 1,
        double size = 10,
        List<LvSpec> lvs = const <LvSpec>[
          LvSpec(name: 'lv', sizeGb: 1, fs: LvFs.xfs),
        ],
      }) => LvmInput(
        diskCount: count,
        diskSize: size,
        diskUnit: LvmDiskUnit.gb,
        peSizeMb: 4,
        vgReservePercent: 0,
        vgName: 'vg',
        fsOverheadPercent: 0,
        lvs: lvs,
      );

      expect(computeLvm(make(count: 0)).error!.code, 'count');
      expect(computeLvm(make(size: 0)).error!.code, 'size');
      expect(computeLvm(make(lvs: const <LvSpec>[])).error!.code, 'no-lv');
      final over = computeLvm(
        make(lvs: const <LvSpec>[
          LvSpec(name: 'a', sizeGb: 20, fs: LvFs.xfs),
        ]),
      );
      expect(over.error!.code, 'over');
      expect(over.error!.arg, greaterThan(0));
      final small = computeLvm(
        make(
          size: 0.003,
          lvs: const <LvSpec>[
            LvSpec(name: 'a', sizeGb: 0, fs: LvFs.xfs),
          ],
        ),
      );
      expect(small.error!.code, 'small');
    });
  });
}
