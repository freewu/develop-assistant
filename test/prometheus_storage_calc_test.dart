import 'package:develop_assistant/ui/tools/ops/prometheus_storage_calc/prometheus_storage_calc_core.dart';
import 'package:flutter_test/flutter_test.dart';

PromStorageInput _cfg({
  double? series,
  double? scrapeInterval,
  double? bytesPerSample,
  double? retentionDays,
  double? diskMargin,
  String? tsdbPath,
  double? diskCapacityGb,
  double? instances,
}) => kDefaultPromStorageInput.copyWith(
  series: series,
  scrapeInterval: scrapeInterval,
  bytesPerSample: bytesPerSample,
  retentionDays: retentionDays,
  diskMargin: diskMargin,
  tsdbPath: tsdbPath,
  diskCapacityGb: diskCapacityGb,
  instances: instances,
);

PromStoragePreset _preset(String key) =>
    kPromStoragePresets.firstWhere((p) => p.key == key);

void main() {
  group('PrometheusStorageCalc 计算', () {
    test('默认输入估算结果对齐原站', () {
      final r = calculatePromStorage(kDefaultPromStorageInput);
      expect(r.samplesPerSec, closeTo(6666.6667, 1e-3));
      expect(r.dailySamples, closeTo(576000000, 0.5));
      expect(r.dailyBytes, closeTo(864000000, 0.5));
      expect(r.dailyGb, closeTo(0.864, 1e-6));
      expect(r.retentionGb, closeTo(12.96, 1e-6));
      expect(r.suggestedDiskGb, closeTo(16.2, 1e-6));
      expect(r.diskUsagePct, closeTo(8.1, 1e-6));
      expect(r.supportDays, closeTo(185.185, 0.01));
      expect(r.recommendedRetentionSizeGb, 170);
      expect(r.writeRateMBps, closeTo(0.01, 1e-6));
      expect(r.monthlyGb, closeTo(25.92, 1e-6));
      expect(r.yearlyGb, closeTo(315.36, 1e-6));
      expect(r.totalDiskGb, closeTo(16.2, 1e-6));
      expect(r.headMemoryMb, closeTo(307.2, 1e-6));
    });

    test('格式化函数', () {
      expect(fmtSampleRate(6666.666666), '6,666.7');
      expect(fmtDailySize(0.864), '884.7 MB');
      expect(fmtDailySize(2.5), '2.50 GB');
      expect(fmtDailySize(0), '0 MB');
      expect(fmtNumber(576000000), '576,000,000');
      expect(fmtPercent(8.1), '8.1');
    });

    test('切换高频采集 5s 预设后结果变化', () {
      final fast = _preset('fast');
      final inp = fast.patch.applyTo(kDefaultPromStorageInput);
      expect(validatePromStorage(inp), isEmpty);
      final r = calculatePromStorage(inp);
      expect(r.samplesPerSec, closeTo(100000, 1e-3));
      expect(r.dailySamples, closeTo(8640000000, 0.5));
      expect(r.dailyGb, closeTo(12.96, 1e-6));
      expect(r.retentionGb, closeTo(194.4, 1e-6));
      expect(r.suggestedDiskGb, closeTo(243, 1e-6));
      expect(r.diskUsagePct, closeTo(24.3, 1e-6));
      expect(r.recommendedRetentionSizeGb, 850);
    });

    test('HA 双实例预设的总磁盘按实例数放大', () {
      final ha = _preset('ha');
      final inp = ha.patch.applyTo(kDefaultPromStorageInput);
      final r = calculatePromStorage(inp);
      expect(r.totalDiskGb, closeTo(r.suggestedDiskGb * 2, 1e-6));
      expect(
        checkPromStorageRisks(
          inp,
          r,
        ).any((x) => x.text.contains('{n} 个 Prometheus 实例')),
        isFalse,
      );
    });

    test('所有预设均合法且计算结果有限', () {
      expect(kPromStoragePresets.length, 5);
      for (final p in kPromStoragePresets) {
        final inp = p.patch.applyTo(kDefaultPromStorageInput);
        expect(validatePromStorage(inp), isEmpty);
        final r = calculatePromStorage(inp);
        expect(r.suggestedDiskGb.isFinite, isTrue);
        expect(r.suggestedDiskGb, greaterThan(0));
      }
    });
  });

  group('PrometheusStorageCalc 校验', () {
    test('默认输入无错误', () {
      expect(validatePromStorage(kDefaultPromStorageInput), isEmpty);
    });

    test('非法输入给出中文错误', () {
      expect(
        validatePromStorage(_cfg(series: 0)).join(' '),
        contains('活跃时间序列数必须大于 0'),
      );
      expect(
        validatePromStorage(_cfg(series: double.nan)).join(' '),
        contains('活跃时间序列数必须大于 0'),
      );
      expect(
        validatePromStorage(_cfg(series: 1.5)).join(' '),
        contains('活跃时间序列数必须为整数'),
      );
      expect(
        validatePromStorage(_cfg(scrapeInterval: 0)).join(' '),
        contains('采集间隔必须大于 0 秒'),
      );
      expect(
        validatePromStorage(_cfg(scrapeInterval: 7200)).join(' '),
        contains('采集间隔不应超过 3600 秒'),
      );
      expect(
        validatePromStorage(_cfg(bytesPerSample: 0)).join(' '),
        contains('每样本占用字节数必须大于 0'),
      );
      expect(
        validatePromStorage(_cfg(bytesPerSample: 20)).join(' '),
        contains('每样本占用字节数不应超过 10'),
      );
      expect(
        validatePromStorage(_cfg(retentionDays: 0)).join(' '),
        contains('保留天数必须大于 0'),
      );
      expect(
        validatePromStorage(_cfg(diskMargin: -1)).join(' '),
        contains('磁盘安全余量不能小于 0'),
      );
      expect(
        validatePromStorage(_cfg(diskMargin: 95)).join(' '),
        contains('磁盘安全余量不应超过 90%'),
      );
      expect(
        validatePromStorage(_cfg(tsdbPath: '')).join(' '),
        contains('TSDB 数据目录不能为空'),
      );
      expect(
        validatePromStorage(_cfg(tsdbPath: 'var/lib/prometheus')).join(' '),
        contains('TSDB 数据目录必须为绝对路径'),
      );
      expect(
        validatePromStorage(_cfg(diskCapacityGb: 0)).join(' '),
        contains('单节点可用磁盘容量必须大于 0'),
      );
      expect(
        validatePromStorage(_cfg(instances: 0)).join(' '),
        contains('Prometheus 实例数不能小于 1'),
      );
      expect(
        validatePromStorage(_cfg(instances: 1.5)).join(' '),
        contains('Prometheus 实例数必须为整数'),
      );
    });

    test('边界值', () {
      expect(
        validatePromStorage(
          _cfg(scrapeInterval: 3600, diskMargin: 0, bytesPerSample: 10),
        ),
        isEmpty,
      );
      expect(
        validatePromStorage(
          _cfg(scrapeInterval: 0.5, diskMargin: 90, bytesPerSample: 0.5),
        ),
        isEmpty,
      );
    });
  });

  group('PrometheusStorageCalc 风险与建议', () {
    test('默认输入提示单实例无高可用', () {
      final r = calculatePromStorage(kDefaultPromStorageInput);
      final risks = checkPromStorageRisks(kDefaultPromStorageInput, r);
      expect(risks.length, 1);
      expect(risks[0].text, contains('当前按 {n} 个 Prometheus 实例估算'));
      expect(risks[0].vars?['n'], 1);
      expect(overallPromRisk(risks), PromRiskLevel.medium);
      expect(kPromRiskLabel[PromRiskLevel.high], '高');
    });

    test('各类风险分支', () {
      List<PromRisk> check(PromStorageInput patch) =>
          checkPromStorageRisks(patch, calculatePromStorage(patch));

      expect(
        check(_cfg(series: 2000000)).any((x) => x.text.contains('高基数场景')),
        isTrue,
      );
      expect(
        check(_cfg(scrapeInterval: 5))
            .any((x) => x.text.contains('采集间隔仅 {interval} 秒')),
        isTrue,
      );
      expect(
        check(_cfg(bytesPerSample: 3)).any((x) => x.text.contains('偏离常见经验范围')),
        isTrue,
      );
      expect(
        check(_cfg(bytesPerSample: 0.5))
            .any((x) => x.text.contains('偏离常见经验范围')),
        isTrue,
      );
      expect(
        check(_cfg(diskMargin: 10)).any(
          (x) => x.level == PromRiskLevel.high && x.text.contains('磁盘安全余量仅'),
        ),
        isTrue,
      );
      expect(
        check(_cfg(retentionDays: 120)).any((x) => x.text.contains('长期保留')),
        isTrue,
      );
      expect(
        check(_cfg(diskCapacityGb: 10)).any(
          (x) => x.level == PromRiskLevel.high && x.text.contains('已超过单节点可用容量'),
        ),
        isTrue,
      );
      expect(
        check(_cfg(diskCapacityGb: 18))
            .any((x) => x.text.contains('已超过 85% 安全阈值')),
        isTrue,
      );
      expect(
        check(_cfg(instances: 2))
            .any((x) => x.text.contains('{n} 个 Prometheus 实例')),
        isFalse,
      );
      expect(
        overallPromRisk(const <PromRisk>[
          PromRisk(level: PromRiskLevel.low, text: 'x'),
        ]),
        PromRiskLevel.low,
      );
      expect(
        overallPromRisk(const <PromRisk>[
          PromRisk(level: PromRiskLevel.low, text: 'x'),
          PromRisk(level: PromRiskLevel.high, text: 'y'),
        ]),
        PromRiskLevel.high,
      );
    });
  });

  group('PrometheusStorageCalc 配置与命令生成', () {
    test('默认启动参数对齐原站', () {
      final out = buildPromStartupArgs(
        kDefaultPromStorageInput,
        calculatePromStorage(kDefaultPromStorageInput),
      );
      expect(
        out,
        contains('# Prometheus 启动参数建议（systemd ExecStart 或容器 args 均可参考）'),
      );
      expect(out, contains('--config.file=/etc/prometheus/prometheus.yml'));
      expect(out, contains('--storage.tsdb.path=/var/lib/prometheus'));
      expect(out, contains('--storage.tsdb.retention.time=15d'));
      expect(out, contains('--storage.tsdb.retention.size=170GB'));
      expect(out, contains('--storage.tsdb.wal-compression'));
      expect(out, contains('--web.enable-lifecycle'));
      expect(out, contains('retention.size=170GB 为单节点磁盘 85% 安全上限'));
      expect(out, contains('若预计保留期数据 16.2 GB 超过磁盘'));
    });

    test('启动参数随输入变化', () {
      final inp = _cfg(
        retentionDays: 90,
        diskCapacityGb: 1000,
        tsdbPath: '/data/prometheus',
      );
      final out = buildPromStartupArgs(inp, calculatePromStorage(inp));
      expect(out, contains('--storage.tsdb.path=/data/prometheus'));
      expect(out, contains('--storage.tsdb.retention.time=90d'));
      expect(out, contains('--storage.tsdb.retention.size=850GB'));
    });

    test('告警规则与分析命令', () {
      const inp = kDefaultPromStorageInput;
      final r = calculatePromStorage(inp);
      final alerts = buildPromAlertRules(inp, r);
      expect(alerts, contains('PrometheusTSDBDiskFullIn7Days'));
      expect(
        alerts,
        contains(
          'predict_linear(node_filesystem_avail_bytes{mountpoint="/var/lib/prometheus"}[6h], 7 * 86400) < 0',
        ),
      );
      expect(alerts, contains('PrometheusTSDBDiskUsageHigh'));
      expect(alerts, contains('> 85'));
      expect(alerts, contains('PrometheusTSDBHighSeriesGrowth'));
      expect(alerts, contains('prometheus_tsdb_head_series'));
      expect(alerts, contains('PrometheusTSDBCompactionFailed'));
      expect(alerts, contains('prometheus_tsdb_compactions_failed_total'));

      final cmd = buildPromAnalysisCommands(inp, r);
      expect(cmd, contains('promtool tsdb analyze /var/lib/prometheus'));
      expect(cmd, contains('du -sh /var/lib/prometheus'));
      expect(cmd, contains('prometheus_tsdb_head_series'));
      expect(cmd, contains('prometheus_tsdb_head_samples_appended_total'));
      expect(cmd, contains('prometheus_tsdb_storage_blocks_bytes'));
      expect(cmd, contains('topk(20, count by (__name__)'));
    });

    test('估算结果摘要文本', () {
      final summary = buildPromSummary(
        kDefaultPromStorageInput,
        calculatePromStorage(kDefaultPromStorageInput),
      );
      expect(summary, contains('每秒样本数: 6,666.7 samples/s'));
      expect(summary, contains('日增数据量: 884.7 MB / 天'));
      expect(summary, contains('单实例建议磁盘: 16.2 GB'));
      expect(summary, contains('推荐 --storage.tsdb.retention.size=170GB'));
    });
  });
}
