import 'package:develop_assistant/ui/tools/ops/swap_ulimit_planner/swap_ulimit_planner_core.dart';
import 'package:flutter_test/flutter_test.dart';

SwapUlimitInput _mk({
  double? ramGb,
  SwapScenario? scenario,
  double? swappiness,
  double? customSwapGb,
  double? currentSwapGb,
  SwapKind? swapKind,
  String? swapPath,
  bool? enableSwap,
  bool? hibernate,
  double? concurrency,
  double? fdPerConn,
  double? fdRedundancy,
  double? nprocTarget,
  String? limitsTarget,
  bool? memlockUnlimited,
}) => kDefaultSwapInput.copyWith(
  ramGb: ramGb,
  scenario: scenario,
  swappiness: swappiness,
  customSwapGb: customSwapGb,
  currentSwapGb: currentSwapGb,
  swapKind: swapKind,
  swapPath: swapPath,
  enableSwap: enableSwap,
  hibernate: hibernate,
  concurrency: concurrency,
  fdPerConn: fdPerConn,
  fdRedundancy: fdRedundancy,
  nprocTarget: nprocTarget,
  limitsTarget: limitsTarget,
  memlockUnlimited: memlockUnlimited,
);

SwapPreset _preset(String key) => kSwapPresets.firstWhere((p) => p.key == key);

void main() {
  group('SwapUlimitPlanner lib', () {
    test('默认输入的计算结果', () {
      const inp = kDefaultSwapInput;
      final plan = calcPlan(inp);
      expect(plan.recommendedSwapGb, 8);
      expect(plan.plannedSwapGb, 8);
      expect(plan.swapMb, 8192);
      expect(plan.fdRaw, 20000);
      expect(plan.fdWithRedundancy, 24000);
      expect(plan.fdTotal, 25024);
      expect(plan.nofileSoft, 32768);
      expect(plan.nofileHard, 65535);
      expect(plan.nprocSoft, 4096);
      expect(plan.nprocHard, 8192);
      expect(plan.fsNrOpen, 1048576);
      expect(plan.fsFileMax, 1048576);
      expect(currentSwapStatus(inp, plan), '未填写 / 不需要');
      expect(validateSwapInput(inp), isEmpty);
      expect(fmtInt(32768), '32,768');
      expect(fmtGb(8), '8 GB');
    });

    test('默认生成的脚本与配置关键内容', () {
      const inp = kDefaultSwapInput;
      final plan = calcPlan(inp);
      final script = buildSwapScript(inp, plan);
      expect(script, contains('# 规划 Swap 大小：8 GB（8192 MB）'));
      expect(script, contains('sudo fallocate -l 8192M "/swapfile"'));
      expect(script, contains('sudo chmod 600 "/swapfile"'));
      expect(script, contains('grep -qE "^/swapfile[[:space:]]" /etc/fstab'));
      expect(script, contains('sudo sysctl -w vm.swappiness=10'));
      expect(script, contains('swapon --show'));
      expect(buildSysctlConfig(inp, plan), contains('vm.swappiness = 10'));
      expect(buildSysctlConfig(inp, plan), contains('fs.nr_open = 1048576'));
      final limits = buildLimitsConfig(inp, plan);
      expect(limits, contains('* soft nofile 32768'));
      expect(limits, contains('* hard nofile 65535'));
      expect(limits, contains('* hard nproc 8192'));
      expect(limits, isNot(contains('memlock')));
      expect(
        buildSystemdConfig(inp, plan),
        contains('DefaultLimitNOFILE=65535'),
      );
      expect(buildDeploySteps(inp, plan), contains('sudo sysctl --system'));
    });

    test('按内存分档推荐 Swap 与 swappiness', () {
      expect(recommendSwapGb(2, SwapScenario.general, false), closeTo(4, 1e-9));
      expect(recommendSwapGb(8, SwapScenario.general, false), closeTo(8, 1e-9));
      expect(
        recommendSwapGb(64, SwapScenario.general, false),
        closeTo(32, 1e-9),
      );
      expect(
        recommendSwapGb(65, SwapScenario.general, false),
        closeTo(16.3, 1e-9),
      );
      expect(
        recommendSwapGb(128, SwapScenario.general, false),
        closeTo(32, 1e-9),
      );
      expect(
        recommendSwapGb(64, SwapScenario.database, false),
        closeTo(8, 1e-9),
      );
      expect(
        recommendSwapGb(100, SwapScenario.database, false),
        closeTo(8, 1e-9),
      );
      expect(recommendSwapGb(32, SwapScenario.redis, false), closeTo(4, 1e-9));
      expect(recommendSwapGb(32, SwapScenario.k8s, false), closeTo(0, 1e-9));
      expect(
        recommendSwapGb(32, SwapScenario.desktop, false),
        closeTo(16, 1e-9),
      );
      expect(
        recommendSwapGb(32, SwapScenario.desktop, true),
        closeTo(35.2, 1e-9),
      );
      expect(recommendSwappiness(SwapScenario.database), 1);
      expect(recommendSwappiness(SwapScenario.redis), 1);
      expect(recommendSwappiness(SwapScenario.k8s), 0);
      expect(recommendSwappiness(SwapScenario.desktop), 60);
      expect(recommendSwappiness(SwapScenario.general), 10);
    });

    test('预设与参数切换后结果变化', () {
      final k8s = _preset('k8s');
      final k8sInp = _mk(
        ramGb: k8s.patch.ramGb,
        scenario: k8s.patch.scenario,
        swappiness: k8s.patch.swappiness,
        customSwapGb: k8s.patch.customSwapGb,
        currentSwapGb: k8s.patch.currentSwapGb,
        swapKind: k8s.patch.swapKind,
        swapPath: k8s.patch.swapPath,
        enableSwap: k8s.patch.enableSwap,
        hibernate: k8s.patch.hibernate,
        concurrency: k8s.patch.concurrency,
        fdPerConn: k8s.patch.fdPerConn,
        fdRedundancy: k8s.patch.fdRedundancy,
        nprocTarget: k8s.patch.nprocTarget,
        limitsTarget: k8s.patch.limitsTarget,
        memlockUnlimited: k8s.patch.memlockUnlimited,
      );
      final k8sPlan = calcPlan(k8sInp);
      expect(k8sPlan.plannedSwapGb, 0);
      expect(buildSwapScript(k8sInp, k8sPlan), contains('sudo swapoff -a'));
      expect(checkSwapRisks(k8sInp, k8sPlan), isEmpty);

      final dbPatch = _preset('database').patch;
      final db = _mk(
        ramGb: dbPatch.ramGb,
        scenario: dbPatch.scenario,
        swappiness: dbPatch.swappiness,
        swapKind: dbPatch.swapKind,
        swapPath: dbPatch.swapPath,
        concurrency: dbPatch.concurrency,
        fdPerConn: dbPatch.fdPerConn,
        fdRedundancy: dbPatch.fdRedundancy,
        nprocTarget: dbPatch.nprocTarget,
      );
      final dbPlan = calcPlan(db);
      expect(dbPlan.recommendedSwapGb, 8);
      expect(dbPlan.plannedSwapGb, 8);
      expect(
        buildSwapScript(db, dbPlan),
        contains('sudo lvcreate -L 8192M -n swap_lv vg0'),
      );

      final gwPatch = _preset('gateway').patch;
      final gw = _mk(
        ramGb: gwPatch.ramGb,
        scenario: gwPatch.scenario,
        swappiness: gwPatch.swappiness,
        concurrency: gwPatch.concurrency,
        fdPerConn: gwPatch.fdPerConn,
        fdRedundancy: gwPatch.fdRedundancy,
        nprocTarget: gwPatch.nprocTarget,
      );
      final gwPlan = calcPlan(gw);
      expect(gwPlan.fdTotal, 241024);
      expect(gwPlan.nofileSoft, 262144);
      expect(gwPlan.nofileHard, 524288);
      expect(gwPlan.fsNrOpen, 1048576);

      final desktopPatch = _preset('desktop').patch;
      final desktop = _mk(
        ramGb: desktopPatch.ramGb,
        scenario: desktopPatch.scenario,
        swappiness: desktopPatch.swappiness,
        hibernate: desktopPatch.hibernate,
      );
      expect(calcPlan(desktop).recommendedSwapGb, closeTo(35.2, 1e-9));
      expect(currentSwapStatus(desktop, calcPlan(desktop)), contains('需要'));
    });

    test('自定义 Swap 覆盖、分区与 memlock 输出', () {
      final custom = _mk(
        customSwapGb: 4,
        currentSwapGb: 8,
        memlockUnlimited: true,
      );
      final plan = calcPlan(custom);
      expect(plan.plannedSwapGb, 4);
      expect(plan.currentSwapConfigured, isTrue);
      expect(
        buildLimitsConfig(custom, plan),
        contains('* soft memlock unlimited'),
      );
      expect(
        buildSystemdConfig(custom, plan),
        contains('DefaultLimitMEMLOCK=infinity'),
      );
      final risks = checkSwapRisks(custom, plan);
      expect(risks.any((r) => r.text.contains('自定义 Swap')), isTrue);
      expect(risks.any((r) => r.text.contains('当前已配置 Swap')), isTrue);

      final part = _mk(
        swapKind: SwapKind.partition,
        swapPath: '/dev/sdb1',
        swappiness: 0,
      );
      final partPlan = calcPlan(part);
      final partScript = buildSwapScript(part, partPlan);
      expect(partScript, contains('sudo mkswap "/dev/sdb1"'));
      expect(partScript, contains('blkid -s UUID -o value "/dev/sdb1"'));
      expect(
        checkSwapRisks(part, partPlan).any((r) => r.level == RiskLevel.high),
        isTrue,
      );
      expect(overallSwapRisk(checkSwapRisks(part, partPlan)), RiskLevel.high);
    });

    test('校验错误分支', () {
      expect(
        validateSwapInput(_mk(ramGb: double.nan)),
        contains('物理内存必须为大于 0 的数值'),
      );
      expect(validateSwapInput(_mk(ramGb: 5000)), contains('物理内存不应超过 4096 GB'));
      expect(
        validateSwapInput(_mk(swappiness: 101)),
        contains('swappiness 必须为 0–100 的整数'),
      );
      expect(
        validateSwapInput(_mk(customSwapGb: -1)),
        contains('自定义 Swap 大小不能为负数（0 表示按推荐）'),
      );
      expect(
        validateSwapInput(_mk(currentSwapGb: -1)),
        contains('当前已配置 Swap 不能为负数（0 表示未填写）'),
      );
      expect(
        validateSwapInput(_mk(swapPath: 'swapfile')),
        contains('swapfile 路径必须以 / 开头且为绝对路径（例如 /swapfile）'),
      );
      expect(validateSwapInput(_mk(swapPath: '/swapfile/')), hasLength(1));
      expect(
        validateSwapInput(_mk(swapKind: SwapKind.partition, swapPath: '/sdb1')),
        contains('Swap 分区设备路径必须以 /dev/ 开头（例如 /dev/sdb1）'),
      );
      expect(
        validateSwapInput(_mk(swapKind: SwapKind.lvm, swapPath: '/dev/vg0')),
        contains('LVM 逻辑卷路径格式应为 /dev/<vg>/<lv> 或 /dev/mapper/<vg>-<lv>'),
      );
      expect(
        validateSwapInput(
          _mk(swapKind: SwapKind.lvm, swapPath: '/dev/vg0/swap_lv'),
        ),
        isEmpty,
      );
      expect(
        validateSwapInput(_mk(hibernate: true, enableSwap: false)),
        contains('启用休眠时必须启用 Swap'),
      );
      expect(
        validateSwapInput(_mk(hibernate: true, customSwapGb: 4)),
        contains('休眠要求 Swap 容量不小于 1.1× 物理内存'),
      );
      expect(validateSwapInput(_mk(hibernate: true)), isEmpty);
      expect(
        validateSwapInput(_mk(concurrency: 0)),
        contains('最大并发连接数必须为大于 0 的整数'),
      );
      expect(
        validateSwapInput(_mk(fdPerConn: 0)),
        contains('每连接占用 FD 数必须大于 0'),
      );
      expect(
        validateSwapInput(_mk(fdRedundancy: 500)),
        contains('FD 预留冗余必须为 0–300 之间的数值'),
      );
      expect(
        validateSwapInput(_mk(nprocTarget: 0)),
        contains('进程 / 线程数目标必须为大于 0 的整数'),
      );
      expect(
        validateSwapInput(_mk(limitsTarget: '')),
        contains('limits.conf 生效对象不能为空'),
      );
      expect(
        validateSwapInput(_mk(limitsTarget: 'bad target!')),
        contains('limits.conf 生效对象格式无效（仅支持 *、用户名或 @组名）'),
      );
      expect(validateSwapInput(_mk(limitsTarget: '@ops')), isEmpty);
    });

    test('边界条件: 档位封顶与极端并发', () {
      final huge = calcPlan(
        _mk(
          concurrency: 1000000,
          fdPerConn: 2,
          fdRedundancy: 20,
          nprocTarget: 300000,
        ),
      );
      expect(huge.nofileSoft, 1048576);
      expect(huge.nofileHard, 1048576);
      expect(huge.nprocSoft, 262144);
      expect(huge.nprocHard, 262144);
      expect(
        checkSwapRisks(
          _mk(concurrency: 1000000, fdPerConn: 2),
          huge,
        ).any((r) => r.text.contains('nofile soft')),
        isTrue,
      );
      final tiny = calcPlan(
        _mk(concurrency: 1, fdPerConn: 1, fdRedundancy: 0, nprocTarget: 100),
      );
      expect(tiny.fdTotal, 1025);
      expect(tiny.nofileSoft, 2048);
      expect(tiny.nprocSoft, 512);
      expect(tiny.nprocHard, 1024);
    });

    test('风险提示覆盖典型场景', () {
      final zero = _mk(swappiness: 0);
      final zeroPlan = calcPlan(zero);
      expect(
        checkSwapRisks(
          zero,
          zeroPlan,
        ).any((r) => r.text.startsWith('vm.swappiness=0')),
        isTrue,
      );
      final db = _mk(
        scenario: SwapScenario.database,
        swappiness: 60,
        customSwapGb: 16,
      );
      final dbPlan = calcPlan(db);
      final dbRisks = checkSwapRisks(db, dbPlan);
      expect(
        dbRisks.any((r) => r.text.contains('数据库/缓存场景 swappiness')),
        isTrue,
      );
      expect(dbRisks.any((r) => r.text.contains('规划 Swap 为')), isTrue);
      final mem = _mk(memlockUnlimited: true);
      expect(
        checkSwapRisks(
          mem,
          calcPlan(mem),
        ).any((r) => r.text.contains('memlock unlimited')),
        isTrue,
      );
    });
  });
}
