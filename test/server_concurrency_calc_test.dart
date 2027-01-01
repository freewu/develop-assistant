import 'package:develop_assistant/ui/tools/ops/server_concurrency_calc/server_concurrency_calc_core.dart';
import 'package:flutter_test/flutter_test.dart';

CapacityInput _cfg({
  double? dailyPv,
  double? peakFactor,
  double? responseTimeMs,
  double? responseSizeKb,
  double? requestBodyKb,
  bool? keepAlive,
  double? keepAliveTimeoutSec,
  double? requestsPerConnection,
  double? safetyMarginPct,
  double? instanceMaxConnections,
  double? nicBandwidthMbps,
  double? targetUtilizationPct,
  double? cpuCores,
  bool? highAvailability,
}) => kDefaultCapacityInput.copyWith(
  dailyPv: dailyPv,
  peakFactor: peakFactor,
  responseTimeMs: responseTimeMs,
  responseSizeKb: responseSizeKb,
  requestBodyKb: requestBodyKb,
  keepAlive: keepAlive,
  keepAliveTimeoutSec: keepAliveTimeoutSec,
  requestsPerConnection: requestsPerConnection,
  safetyMarginPct: safetyMarginPct,
  instanceMaxConnections: instanceMaxConnections,
  nicBandwidthMbps: nicBandwidthMbps,
  targetUtilizationPct: targetUtilizationPct,
  cpuCores: cpuCores,
  highAvailability: highAvailability,
);

CapacityPreset _preset(String key) =>
    kCapacityPresets.firstWhere((p) => p.key == key);

void main() {
  group('ServerConcurrencyCalc 计算与校验', () {
    test('默认输入的关键数值', () {
      expect(validateInput(kDefaultCapacityInput), <String>[]);
      final r = calculate(kDefaultCapacityInput);
      expect(fmtNum(r.avgQps, 2), '11.57');
      expect(fmtNum(r.peakQps, 2), '34.72');
      expect(fmtNum(r.activeConcurrency, 1), '6.9');
      expect(fmtNum(r.idleConnections, 1), '17.4');
      expect(fmtInt(r.totalConnections), '24');
      expect(fmtInt(r.plannedConnections), '32');
      expect(fmtNum(r.outboundMbps, 1), '28.4');
      expect(fmtNum(r.inboundMbps, 1), '0.6');
      expect(fmtNum(r.totalMbps, 1), '29');
      expect(fmtNum(r.plannedMbps, 1), '37.7');
      expect(r.effectiveBandwidthMbps, 700);
      expect(r.connServers, 1);
      expect(r.bwServers, 1);
      expect(r.minServers, 1);
      expect(r.servers, 2);
      expect(r.bottleneck, Bottleneck.balanced);
      expect(fmtInt(r.perServerConnections), '16');
      expect(fmtNum(r.perServerPeakQps, 1), '17.4');
      expect(fmtNum(r.perServerMbps, 1), '18.9');
      expect(fmtInt(r.maxQpsPerInstance), '10,000');
      expect(fmtNum(r.connUtilPct, 1), '0.8');
      expect(fmtNum(r.bwUtilPct, 1), '1.9');
      expect(fmtNum(r.dailyTotalGb, 1), '104.4');
      expect(fmtNum(r.monthlyTotalTb, 2), '3.13');
      expect(fmtNum(r.monthlyOutTb, 2), '3.07');
      expect(fmtNum(r.monthlyInTb, 2), '0.06');
    });

    test('切换预设与关键参数后结果变化', () {
      final video = calculate(_preset('video').patch);
      expect(video.bottleneck, Bottleneck.bandwidth);
      expect(video.servers, 3);
      expect(video.connServers, 1);
      expect(video.bwServers, 3);
      expect(video.idleConnections, 0);

      final noHa = calculate(_cfg(highAvailability: false));
      expect(noHa.servers, 1);

      final fast = calculate(_cfg(responseTimeMs: 100));
      expect(fmtNum(fast.activeConcurrency, 1), '3.5');
      expect(fmtNum(fast.maxQpsPerInstance, 0), '20000');

      final smallNic = calculate(
        _cfg(nicBandwidthMbps: 20, targetUtilizationPct: 50),
      );
      expect(smallNic.effectiveBandwidthMbps, 10);
      expect(smallNic.bottleneck, Bottleneck.bandwidth);
    });

    test('Keep-Alive 关闭与边界条件', () {
      final off = calculate(
        _cfg(
          keepAlive: false,
          keepAliveTimeoutSec: 0,
          requestsPerConnection: 0,
        ),
      );
      expect(off.idleConnections, 0);
      expect(fmtInt(off.totalConnections), '7');
      expect(
        validateInput(
          _cfg(
            keepAlive: false,
            keepAliveTimeoutSec: 0,
            requestsPerConnection: 0,
          ),
        ),
        <String>[],
      );

      final min = calculate(
        _cfg(
          peakFactor: 1,
          safetyMarginPct: 0,
          requestBodyKb: 0,
          highAvailability: false,
        ),
      );
      expect(min.servers, 1);
      expect(min.inboundMbps, 0);
      expect(
        validateInput(
          _cfg(peakFactor: 1, safetyMarginPct: 0, requestBodyKb: 0),
        ),
        <String>[],
      );
    });

    test('校验错误分支', () {
      expect(validateInput(_cfg(dailyPv: 0)).join(' '), contains('日均请求量'));
      expect(validateInput(_cfg(peakFactor: 0.5)).join(' '), contains('峰值系数'));
      expect(
        validateInput(_cfg(responseTimeMs: 0)).join(' '),
        contains('响应时间'),
      );
      expect(
        validateInput(_cfg(responseSizeKb: 0)).join(' '),
        contains('响应大小'),
      );
      expect(
        validateInput(_cfg(requestBodyKb: -1)).join(' '),
        contains('请求体大小'),
      );
      expect(
        validateInput(_cfg(safetyMarginPct: 95)).join(' '),
        contains('安全余量'),
      );
      expect(
        validateInput(_cfg(instanceMaxConnections: 0)).join(' '),
        contains('单实例最大并发'),
      );
      expect(
        validateInput(_cfg(nicBandwidthMbps: 0)).join(' '),
        contains('网卡带宽'),
      );
      expect(
        validateInput(_cfg(targetUtilizationPct: 101)).join(' '),
        contains('目标带宽利用率'),
      );
      expect(validateInput(_cfg(cpuCores: 1.5)).join(' '), contains('CPU 核数'));
      expect(
        validateInput(_cfg(keepAliveTimeoutSec: 0)).join(' '),
        contains('Keep-Alive 空闲超时'),
      );
      expect(
        validateInput(_cfg(requestsPerConnection: 0)).join(' '),
        contains('每连接请求数'),
      );
    });

    test('格式化辅助', () {
      expect(fmtNum(29.01, 1), '29');
      expect(fmtNum(0, 1), '0');
      expect(fmtInt(10000), '10,000');
      expect(fmtInt(24.3), '24');
    });
  });

  group('ServerConcurrencyCalc 配置与风险', () {
    test('默认 Nginx / Tomcat / 压测配置', () {
      final r = calculate(kDefaultCapacityInput);
      final nginx = buildNginxConfig(kDefaultCapacityInput, r);
      expect(nginx, contains('# 由 GeekIt 极客在线工具箱「服务器并发与带宽估算器」生成'));
      expect(
        nginx,
        contains('# 单机按 2 台分摊：规划连接约 16，峰值 QPS 约 17.4，带宽约 18.9 Mbps'),
      );
      expect(nginx, contains('worker_rlimit_nofile 2048;'));
      expect(nginx, contains('worker_connections 1024;'));
      expect(nginx, contains('keepalive_timeout 5s;'));
      expect(nginx, contains('multi_accept on;'));

      final tomcat = buildTomcatConfig(kDefaultCapacityInput, r);
      expect(tomcat, contains('server.tomcat.threads.max=200'));
      expect(tomcat, contains('server.tomcat.max-connections=10000'));
      expect(tomcat, contains('server.tomcat.accept-count=200'));
      expect(tomcat, contains('server.tomcat.connection-timeout=5s'));

      final bench = buildBenchmarkCommands(kDefaultCapacityInput, r);
      expect(bench, contains('wrk -t8 -c64 -d60s --latency'));
      expect(bench, contains('ab -n 100000 -c 64 -k'));
      expect(bench, contains('ss -s'));
      expect(bench, contains('nstat -az'));
      expect(bench, contains('sar -n DEV 1 10'));
      expect(bench, contains('iftop -i eth0'));

      final summary = buildResultSummary(kDefaultCapacityInput, r);
      expect(summary, contains('峰值 QPS：34.72'));
      expect(summary, contains('推荐服务器台数：2 台'));
    });

    test('Nginx 参数随规模调整与关闭 Keep-Alive', () {
      final inp = _cfg(keepAlive: false, instanceMaxConnections: 5000);
      final r = calculate(inp);
      final nginx = buildNginxConfig(inp, r);
      expect(nginx, contains('keepalive_timeout 0s;'));
      expect(nginx, isNot(contains('keepalive_timeout 5s;')));
    });

    test('默认风险建议', () {
      final r = calculate(kDefaultCapacityInput);
      final risks = checkRisks(kDefaultCapacityInput, r);
      expect(risks.length, 2);
      expect(risks[0].text, contains('Keep-Alive 空闲连接约 {idle}'));
      expect(risks[0].vars?['idle'], '17');
      expect(risks[0].vars?['active'], '7');
      expect(risks[1].text, contains('最少 {min} 台'));
      expect(risks[1].vars?['min'], 1);
    });

    test('风险分支: 安全余量 / 带宽利用率 / 慢响应 / 大响应 / 高并发 / 瓶颈', () {
      final slow = _cfg(
        safetyMarginPct: 10,
        targetUtilizationPct: 90,
        responseTimeMs: 1500,
        responseSizeKb: 2048,
        peakFactor: 10,
        keepAlive: false,
      );
      final risks = checkRisks(slow, calculate(slow));
      final texts = risks.map((x) => x.text).join('\n');
      expect(texts, contains('安全余量仅'));
      expect(texts, contains('目标带宽利用率'));
      expect(texts, contains('响应时间'));
      expect(texts, contains('大响应体'));
      expect(texts, contains('峰值系数'));
      expect(texts, contains('未启用 Keep-Alive'));
      expect(texts, contains('当前瓶颈为带宽'));

      final noHa = _cfg(highAvailability: false);
      expect(
        checkRisks(noHa, calculate(noHa)).map((x) => x.text).join('\n'),
        contains('未启用高可用'),
      );

      final conns = _cfg(
        responseTimeMs: 5000,
        responseSizeKb: 1,
        requestBodyKb: 0,
        instanceMaxConnections: 10,
        nicBandwidthMbps: 100000,
        highAvailability: false,
      );
      final connRisks = checkRisks(
        conns,
        calculate(conns),
      ).map((x) => x.text).join('\n');
      expect(connRisks, contains('单机连接利用率'));
      expect(connRisks, contains('当前瓶颈为并发连接'));
    });

    test('全部预设默认合法', () {
      expect(kCapacityPresets.length, 5);
      for (final p in kCapacityPresets) {
        expect(validateInput(p.patch), <String>[]);
      }
    });
  });
}
