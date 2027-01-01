import 'package:develop_assistant/ui/tools/ops/ss_netstat_parser/ss_netstat_parser_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SsNetstatParser 解析', () {
    test('默认 ss 示例解析与统计', () {
      final res = parseOutput(kDefaultInput);
      expect(res.format, OutputFormat.ss);
      expect(res.connections, hasLength(12));
      expect(res.skippedLines, 0);

      final st = computeStats(res.connections);
      expect(st.total, 12);
      expect(st.listenPorts, 6);
      expect(st.established, 2);
      expect(st.uniqueProcesses, 8);
      expect(st.udpCount, 1);
      expect(st.missingProcess, 0);
      expect(st.stateCounts, <String, int>{
        'LISTEN': 6,
        'ESTABLISHED': 2,
        'CLOSE-WAIT': 2,
        'TIME-WAIT': 1,
        'UNCONN': 1,
      });

      final nginx80 = res.connections.firstWhere(
        (c) => c.localPort == 80 && c.state == 'LISTEN',
      );
      expect(nginx80.process, 'nginx');
      expect(nginx80.pidList, <int>[2045, 2046]);
      expect(nginx80.processes, hasLength(2));
      expect(nginx80.processes[0].fd, 6);
    });

    test('地址与状态归一化', () {
      final a1 = parseAddress('0.0.0.0:22');
      expect(a1.address, '0.0.0.0');
      expect(a1.port, 22);
      final a2 = parseAddress('[::]:443');
      expect(a2.address, '::');
      expect(a2.port, 443);
      final a3 = parseAddress(':::22');
      expect(a3.address, '::');
      expect(a3.port, 22);
      final a4 = parseAddress('*:53');
      expect(a4.address, '*');
      expect(a4.port, 53);
      final a5 = parseAddress('0.0.0.0:*');
      expect(a5.address, '0.0.0.0');
      expect(a5.port, isNull);
      final a6 = parseAddress('127.0.0.1%lo:53');
      expect(a6.address, '127.0.0.1');
      expect(a6.port, 53);
      expect(normalizeState('ESTAB'), 'ESTABLISHED');
      expect(normalizeState('LISTENING'), 'LISTEN');
      expect(normalizeState('CLOSE_WAIT'), 'CLOSE-WAIT');
      expect(normalizeState('TIME_WAIT'), 'TIME-WAIT');
    });

    test('ss 无 Netid 输出', () {
      const line =
          'LISTEN 0 128 0.0.0.0:22 0.0.0.0:* users:(("sshd",pid=1234,fd=3))';
      final p = parseLine(line);
      expect(p, isNotNull);
      expect(p!.conn.proto, 'tcp');
      expect(p.conn.state, 'LISTEN');
      expect(p.conn.localPort, 22);
      expect(p.conn.pid, 1234);
      expect(p.conn.process, 'sshd');
      expect(parseOutput(line).format, OutputFormat.ss);
    });

    test('Linux netstat 示例解析', () {
      final res = parseOutput(kNetstatSample);
      expect(res.format, OutputFormat.netstat);
      expect(res.connections, hasLength(8));
      final udp = res.connections.firstWhere((c) => c.localPort == 53);
      expect(udp.proto, 'udp');
      expect(udp.state, 'UNCONN');
      expect(udp.process, 'systemd-resolve');
      expect(udp.pid, 901);
      final closeWait = res.connections.firstWhere(
        (c) => c.state == 'CLOSE-WAIT',
      );
      expect(closeWait.process, 'nginx: worker process');
      expect(closeWait.pid, 2046);
      final avahi = res.connections.firstWhere((c) => c.localPort == 5353);
      expect(avahi.process, 'avahi-daemon: running [web01.local]');
    });

    test('Windows netstat -ano 示例解析', () {
      final res = parseOutput(kWindowsSample);
      expect(res.format, OutputFormat.windows);
      expect(res.connections, hasLength(8));
      final tcp135 = res.connections.firstWhere((c) => c.localPort == 135);
      expect(tcp135.state, 'LISTEN');
      expect(tcp135.pid, 1024);
      expect(tcp135.process, '');
      final udp53 = res.connections.firstWhere(
        (c) => c.proto == 'udp' && c.localPort == 53,
      );
      expect(udp53.state, 'UNCONN');
      expect(udp53.pid, 2040);
      final timeWait = res.connections.firstWhere(
        (c) => c.state == 'TIME-WAIT',
      );
      expect(timeWait.localPort, 22);
      expect(timeWait.remotePort, 49780);
      expect(res.format, OutputFormat.windows);
    });

    test('跳过无法识别行与非法校验', () {
      final res = parseOutput('$kSsSample\nthis is not a valid line at all\n');
      expect(res.connections, hasLength(12));
      expect(res.skippedLines, 1);
      expect(validateInput(''), <String>['请粘贴 ss 或 netstat 输出']);
      expect(validateInput('   '), <String>['请粘贴 ss 或 netstat 输出']);
      expect(
        validateInput('hello world foo bar baz').join(' '),
        contains('未识别到有效的连接记录'),
      );
      expect(validateInput(kDefaultInput), <String>[]);
    });
  });

  group('SsNetstatParser 风险、过滤与命令', () {
    test('默认输入的风险分析', () {
      final conns = parseOutput(kDefaultInput).connections;
      final risks = analyzeRisks(conns);
      final text = risks.map((r) => r.text).join('\n');
      expect(text, contains('端口 {port}（{service}）'));
      final exposed = risks.where((r) => r.level == RiskLevel.high).toList();
      expect(exposed, hasLength(2));
      final ports = exposed.map((r) => r.vars!['port'] as int).toList()..sort();
      expect(ports, <int>[2375, 6379]);
      expect(exposed[0].vars!['service'] as String, isNotEmpty);
      expect(text, contains('LISTEN 连接 Recv-Q 非空'));
      expect(text, contains('CLOSE-WAIT 连接'));
      expect(text, contains('连接队列积压'));
      expect(text, isNot(contains('TIME-WAIT 连接')));
      expect(overallRiskLevel(risks), RiskLevel.high);
    });

    test('TIME-WAIT 过多与缺少进程提示', () {
      final lines = List<String>.generate(
        10,
        (i) => 'tcp TIME-WAIT 0 0 10.0.0.5:80 10.0.0.8:${40000 + i}',
      ).join('\n');
      final res = parseOutput(lines);
      expect(res.connections, hasLength(10));
      final risks = analyzeRisks(res.connections);
      final text = risks.map((r) => r.text).join('\n');
      expect(text, contains('TIME-WAIT 连接'));
      expect(text, contains('缺少进程信息'));
      expect(overallRiskLevel(risks), RiskLevel.medium);
    });

    test('状态与关键字过滤', () {
      final conns = parseOutput(kDefaultInput).connections;
      expect(filterConnections(conns, 'ALL', ''), hasLength(12));
      expect(filterConnections(conns, 'LISTEN', ''), hasLength(6));
      expect(filterConnections(conns, 'CLOSE-WAIT', ''), hasLength(2));
      expect(filterConnections(conns, 'UDP', ''), hasLength(1));
      expect(filterConnections(conns, 'ALL', '6379'), hasLength(1));
      expect(filterConnections(conns, 'ALL', 'nginx'), hasLength(6));
      expect(filterConnections(conns, 'ALL', '3300'), hasLength(1));
      expect(filterConnections(conns, 'LISTEN', '127.0.0.1'), hasLength(1));
      expect(filterConnections(conns, 'ALL', 'no-such-thing'), hasLength(0));
    });

    test('TSV 导出与排查命令', () {
      final conns = parseOutput(kDefaultInput).connections;
      final tsv = buildTsv(conns);
      final rows = tsv.split('\n');
      expect(rows, hasLength(13));
      expect(
        rows[0],
        '协议\t状态\t本地地址\t本地端口\t远端地址\t远端端口\tRecv-Q\tSend-Q\t进程\tPID',
      );
      expect(rows[1], contains('tcp\tLISTEN\t0.0.0.0\t22'));
      expect(rows[1], contains('sshd\t1234'));

      final cmd = buildTroubleshootCommands(conns[0]);
      expect(cmd, contains("ss -lntp 'sport = :22'"));
      expect(cmd, contains('lsof -i :22 -nP'));
      expect(cmd, contains('ps -fp 1234'));
      expect(cmd, contains('/proc/1234/exe'));
      expect(cmd, contains("pgrep -a 'sshd'"));
      expect(cmd, contains('sudo kill -15 1234'));
    });

    test('缺少 PID 时不生成 kill 命令', () {
      final p = parseLine('tcp 0 0 0.0.0.0:80 0.0.0.0:* LISTEN');
      expect(p, isNotNull);
      expect(p!.conn.pid, isNull);
      final cmd = buildTroubleshootCommands(p.conn);
      expect(cmd, contains('缺少 PID'));
      expect(cmd, isNot(contains('kill -15')));
      expect(cmd, contains("ss -lntp 'sport = :80'"));
    });
  });
}
