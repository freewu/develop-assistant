import 'package:develop_assistant/ui/tools/ops/port_planning_generator/port_planning_generator_core.dart';
import 'package:flutter_test/flutter_test.dart';

PortRow row({
  String id = 't1',
  String service = '测试服务',
  PortProtocol protocol = PortProtocol.tcp,
  String port = '8080',
  String node = '*',
  PortExpose expose = PortExpose.internal,
  String note = '',
}) {
  return PortRow(
    id: id,
    service: service,
    protocol: protocol,
    port: port,
    node: node,
    expose: expose,
    note: note,
  );
}

void expectOk(ParsePortResult r, int start, int end) {
  expect(r.ok, isTrue);
  expect(r.range!.start, start);
  expect(r.range!.end, end);
}

void expectFail(ParsePortResult r, ParsePortError code) {
  expect(r.ok, isFalse);
  expect(r.code, code);
}

void main() {
  group('PortPlanning 解析与节点', () {
    test('parsePortRange', () {
      expectOk(parsePortRange('8080'), 8080, 8080);
      expectOk(parsePortRange(' 30000 - 32767 '), 30000, 32767);
      expectOk(parsePortRange('1'), 1, 1);
      expectOk(parsePortRange('65535'), 65535, 65535);
      expectFail(parsePortRange(''), ParsePortError.empty);
      expectFail(parsePortRange('abc'), ParsePortError.format);
      expectFail(parsePortRange('0'), ParsePortError.range);
      expectFail(parsePortRange('65536'), ParsePortError.range);
      expectFail(parsePortRange('9000-8000'), ParsePortError.order);
    });

    test('nodesConflict', () {
      expect(nodesConflict('', 'app-01'), isTrue);
      expect(nodesConflict('*', 'app-01'), isTrue);
      expect(nodesConflict('app-*', 'app-01'), isTrue);
      expect(nodesConflict('web01', 'web02'), isFalse);
      expect(nodesConflict('app-*', 'db-*'), isFalse);
    });
  });

  group('PortPlanning 默认输入与统计', () {
    test('默认规划校验、警告与概览', () {
      expect(validatePortPlan(kDefaultPortRows), isEmpty);
      final warnings = checkPortWarnings(kDefaultPortRows);
      expect(warnings.length, 1);
      expect(warnings[0].text, contains('特权端口'));
      expect(
        warnings[0].vars?['list'],
        'Nginx HTTP（80）、Nginx HTTPS（443）、SSH（22）',
      );
      final summary = summarizePortPlan(kDefaultPortRows);
      expect(summary.entries, 5);
      expect(summary.totalPorts, 5);
      expect(summary.publicEntries, 2);
      expect(summary.errorCount, 0);
      expect(summary.warningCount, 1);
    });

    test('Markdown 默认输出', () {
      final md = buildMarkdownTable(kDefaultPortRows);
      expect(md, contains('# 端口规划表'));
      expect(
        md,
        contains('| 服务 / 组件 | 协议 | 端口 / 范围 | 节点 / 主机 | 暴露范围 | 用途说明 |'),
      );
      expect(md, contains('| --- | --- | --- | --- | --- | --- |'));
      expect(
        md,
        contains('| Nginx HTTP | TCP | 80 | * | 公网 | 对外 Web 访问，可跳转 HTTPS |'),
      );
      expect(md, contains('| SSH | TCP | 22 | * | 内网 | 运维登录，建议限制堡垒机/办公网 |'));
      expect(
        md,
        contains('| 健康检查 | TCP | 9000 | app-* | 仅本机 | 应用健康检查 / 指标端口 |'),
      );
    });

    test('CSV 默认输出与转义', () {
      final csv = buildCsv(kDefaultPortRows);
      expect(csv.split('\n')[0], '服务 / 组件,协议,端口 / 范围,节点 / 主机,暴露范围,用途说明');
      expect(csv, contains('Nginx HTTP,TCP,80,*,公网,对外 Web 访问，可跳转 HTTPS'));
      final escaped = buildCsv(<PortRow>[row(service: 'A,B', note: '含"引号"说明')]);
      expect(escaped, contains('"A,B",TCP,8080,*,内网,"含""引号""说明"'));
    });

    test('核对命令默认输出', () {
      final cmd = buildCheckCommands(kDefaultPortRows);
      expect(cmd, contains('ss -tulnp'));
      expect(cmd, contains("ss -tulnp | grep -E ':(80|443|22|8080|9000)\\b'"));
      expect(cmd, contains('lsof -nP -iTCP:80 -sTCP:LISTEN'));
      expect(cmd, contains('fuser -vn tcp 80 443 22 8080 9000'));
      expect(cmd, contains('firewall-cmd --list-all'));
      expect(cmd, contains('ufw status verbose'));
      expect(cmd, contains('nft list ruleset'));
      expect(cmd, contains('nc -zv <目标主机> 80'));
      expect(cmd, contains('nmap -Pn -p 80,443,22,8080,9000 <目标主机>'));
    });
  });

  group('PortPlanning 校验与冲突', () {
    test('必填与端口错误分支', () {
      expect(
        validatePortPlan(const <PortRow>[]).map((x) => x.text).join(' '),
        contains('至少需要保留一条'),
      );
      expect(
        validatePortPlan(<PortRow>[row(service: '')])
            .any((x) => x.text.contains('名称不能为空') && x.vars?['row'] == 1),
        isTrue,
      );
      expect(
        validatePortPlan(<PortRow>[row(port: '')])
            .any((x) => x.text.contains('端口不能为空')),
        isTrue,
      );
      expect(
        validatePortPlan(<PortRow>[row(port: 'abc')])
            .any((x) => x.text.contains('端口格式无效')),
        isTrue,
      );
      expect(
        validatePortPlan(<PortRow>[row(port: '70000')])
            .any((x) => x.text.contains('1–65535')),
        isTrue,
      );
      expect(
        validatePortPlan(<PortRow>[row(port: '9000-8000')])
            .any((x) => x.text.contains('起始端口不能大于结束端口')),
        isTrue,
      );
      expect(
        validatePortPlan(<PortRow>[createEmptyRow()]).length,
        greaterThan(0),
      );
    });

    test('冲突判定：节点 + 协议 + 端口区间', () {
      final sameTcp = validatePortPlan(<PortRow>[
        row(id: 'a', port: '80'),
        row(id: 'b', port: '80', service: '重复服务'),
      ]);
      expect(sameTcp.length, 1);
      expect(sameTcp[0].text, contains('端口冲突'));
      expect(sameTcp[0].vars?['node'], '*');
      expect(sameTcp[0].vars?['proto'], 'TCP');
      expect(sameTcp[0].vars?['portA'], '80');
      expect(sameTcp[0].vars?['portB'], '80');

      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', protocol: PortProtocol.tcp, port: '53'),
          row(id: 'b', protocol: PortProtocol.udp, port: '53'),
        ]),
        isEmpty,
      );
      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', protocol: PortProtocol.both, port: '53'),
          row(id: 'b', protocol: PortProtocol.udp, port: '53'),
        ]).length,
        1,
      );
      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', node: 'web01', port: '80'),
          row(id: 'b', node: 'web02', port: '80'),
        ]),
        isEmpty,
      );
      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', node: '', port: '80'),
          row(id: 'b', node: 'app-01', port: '80'),
        ]).length,
        1,
      );
      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', node: 'app-*', port: '80'),
          row(id: 'b', node: 'app-01', port: '80'),
        ]).length,
        1,
      );

      final rangeConflict = validatePortPlan(<PortRow>[
        row(id: 'a', port: '30000-30100'),
        row(id: 'b', port: '30100-30200'),
      ]);
      expect(rangeConflict.length, 1);
      expect(rangeConflict[0].vars?['portA'], '30000-30100');
      expect(rangeConflict[0].vars?['portB'], '30100-30200');
      expect(
        validatePortPlan(<PortRow>[
          row(id: 'a', port: '30000-30100'),
          row(id: 'b', port: '30101-30200'),
        ]),
        isEmpty,
      );
    });
  });

  group('PortPlanning 风险提示与预设', () {
    test('临时端口、过大范围与公网风险', () {
      final eph = checkPortWarnings(<PortRow>[row(port: '32768-60999')]);
      expect(
        eph.any(
          (x) =>
              x.text.contains('32768–60999') &&
              x.vars?['list'] == '测试服务（32768-60999）',
        ),
        isTrue,
      );
      expect(
        eph.any((x) => x.text.contains('覆盖') && x.vars?['count'] == 28232),
        isTrue,
      );

      final large = checkPortWarnings(<PortRow>[row(port: '1000-3000')]);
      expect(
        large.any((x) => x.text.contains('端口范围过大') && x.vars?['count'] == 2001),
        isTrue,
      );

      final pub = checkPortWarnings(<PortRow>[
        row(expose: PortExpose.public, port: '3306'),
      ]);
      expect(
        pub.any(
          (x) =>
              x.text.contains('公网暴露高危端口') &&
              '${x.vars?['list']}'.contains('3306'),
        ),
        isTrue,
      );

      final ssh = checkPortWarnings(<PortRow>[
        row(expose: PortExpose.public, port: '22'),
      ]);
      expect(ssh.any((x) => x.text.contains('公网暴露 SSH（22）')), isTrue);

      final wide = checkPortWarnings(<PortRow>[
        row(expose: PortExpose.public, port: '8000-8300'),
      ]);
      expect(
        wide.any(
          (x) => x.text.contains('公网暴露大范围端口') && x.vars?['count'] == 301,
        ),
        isTrue,
      );

      final internal = checkPortWarnings(<PortRow>[
        row(expose: PortExpose.internal, port: '3306'),
      ]);
      expect(internal, isEmpty);
    });

    test('预设均合法且切换后结果变化', () {
      expect(kPortPresets.length, 5);
      for (final p in kPortPresets) {
        final rows = rowsFromPreset(p.key);
        expect(validatePortPlan(rows), isEmpty);
        expect(rows.length, greaterThan(0));
      }
      final db = rowsFromPreset('database');
      expect(
        buildMarkdownTable(db),
        contains('| MySQL | TCP | 3306 | db-* | 内网 |'),
      );
      expect(summarizePortPlan(db).warningCount, 0);
      final k8s = rowsFromPreset('kubernetes');
      expect(summarizePortPlan(k8s).totalPorts, 2772);
      expect(
        checkPortWarnings(k8s)
            .any((x) => x.text.contains('端口范围过大') && x.vars?['count'] == 2768),
        isTrue,
      );
      final web = rowsFromPreset('web');
      expect(
        buildMarkdownTable(web),
        contains('| Nginx HTTPS | TCP | 443 | * | 公网 |'),
      );
    });

    test('Markdown 表格转义竖线', () {
      final md = buildMarkdownTable(<PortRow>[
        row(service: 'A|B', note: '多行\n说明'),
      ]);
      expect(md, contains('| A\\|B | TCP | 8080 | * | 内网 | 多行 说明 |'));
    });
  });
}
