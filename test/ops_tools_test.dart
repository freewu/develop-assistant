import 'package:develop_assistant/ui/tools/generator/fail2ban_gen/fail2ban_core.dart'
    as f2b;
import 'package:develop_assistant/ui/tools/generator/firewall_gen/firewall_core.dart'
    as fw;
import 'package:develop_assistant/ui/tools/generator/sudoers_gen/sudoers_core.dart'
    as sudo;
import 'package:develop_assistant/ui/tools/other/backup_window_calc/backup_window_core.dart'
    as backup;
import 'package:develop_assistant/ui/tools/other/disk_iops_calc/disk_iops_core.dart'
    as iops;
import 'package:develop_assistant/ui/tools/other/k8s_resource_calc/k8s_resource_core.dart';
import 'package:develop_assistant/ui/tools/other/log_capacity_calc/log_capacity_core.dart'
    as logcap;
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('K8s 资源规划', () {
    test('默认输入计算结果', () {
      final r = calcK8s(kDefaultK8sInput);
      expect(r.usableCpuPerNode, closeTo(13.9, 1e-9));
      expect(r.usableMemPerNode, closeTo(50.2, 1e-9));
      expect(r.podsByCpu, 27);
      expect(r.podsByMem, 50);
      expect(r.podsPerNode, 27);
      expect(r.bottleneck, K8sBottleneck.cpu);
      expect(r.capacity, 81);
      expect(r.minNodes, 2);
      expect(r.recommendedNodes, 3);
      expect(r.totalReqCpu, closeTo(15, 1e-9));
      expect(r.totalReqMem, closeTo(30, 1e-9));
      expect(r.totalLimCpu, closeTo(30, 1e-9));
      expect(r.totalLimMem, closeTo(60, 1e-9));
      expect(r.cpuOversell, closeTo(2, 1e-9));
      expect(r.memOversell, closeTo(2, 1e-9));
      expect(r.qos, K8sQos.burstable);
      expect(r.clusterCpu, closeTo(41.7, 1e-9));
      expect(r.clusterMem, closeTo(150.6, 1e-9));
      expect(r.cpuUtilPct, closeTo(35.97, 0.01));
      expect(r.memUtilPct, closeTo(19.92, 0.01));
      expect(r.slotUtilPct, closeTo(37.04, 0.01));
      expect(validateK8s(kDefaultK8sInput), isEmpty);
    });

    test('瓶颈判断与节点数', () {
      final mem = calcK8s(kDefaultK8sInput.copyWith(reqMem: 2));
      expect(mem.podsByMem, 25);
      expect(mem.bottleneck, K8sBottleneck.mem);

      final cap = calcK8s(kDefaultK8sInput.copyWith(maxPods: 10));
      expect(cap.podsPerNode, 10);
      expect(cap.minNodes, 3);
      expect(cap.recommendedNodes, 4);
      expect(cap.bottleneck, K8sBottleneck.maxPods);

      final tie = calcK8s(
        kDefaultK8sInput.copyWith(reqCpu: 13.9, reqMem: 50.2),
      );
      expect(tie.podsByCpu, 1);
      expect(tie.podsByMem, 1);
      expect(tie.bottleneck, K8sBottleneck.cpu);
    });

    test('校验与 YAML', () {
      expect(validateK8s(kDefaultK8sInput.copyWith(nodes: 0)), isNotEmpty);
      expect(validateK8s(kDefaultK8sInput.copyWith(limCpu: 0.1)), isNotEmpty);
      final yaml = buildDeploymentYaml(kDefaultK8sInput, K8sQos.burstable);
      expect(yaml, contains('kind: Deployment'));
      expect(yaml, contains('replicas: 30'));
      expect(yaml, contains('cpu: "500m"'));
      expect(yaml, contains('memory: "1Gi"'));
      expect(yaml, contains('# QoS: Burstable'));
      expect(k8sQosLabel(K8sQos.guaranteed), 'Guaranteed');
      expect(k8sQosLabel(K8sQos.bestEffort), 'BestEffort');
    });

    test('风险检查', () {
      final risks = checkK8sRisks(
        kDefaultK8sInput,
        calcK8s(kDefaultK8sInput),
      );
      expect(overallK8sRisk(risks), RiskLevel.medium);
      expect(
        risks.any((x) => x.text.contains('max-pods')),
        isTrue,
      );
    });
  });

  group('日志容量与保留估算', () {
    test('默认输入计算结果', () {
      const inp = logcap.kDefaultLogCapacityInput;
      final r = logcap.calcLogCapacity(inp);
      expect(r.dailyRawGb, closeTo(50, 1e-9));
      expect(r.dailySingleStoredGb, closeTo(13.75, 1e-9));
      expect(r.dailyTotalGb, closeTo(27.5, 1e-9));
      expect(r.totalRawGb, closeTo(1500, 1e-9));
      expect(r.storageGb, closeTo(825, 1e-9));
      expect(r.avgWriteMbps, closeTo(50 * 1000 / 86400, 1e-9));
      expect(r.monthlyGb, closeTo(825, 1e-9));
      expect(r.effectiveRatio, closeTo(1.81818, 1e-4));
      expect(r.shardsPerDay, 1);
      expect(r.avgShardGb, closeTo(13.75, 1e-9));
      expect(r.primaryShardsTotal, 30);
      expect(r.totalShardsWithReplicas, 60);
      expect(r.nodeBareTb, closeTo(4, 1e-9));
      expect(r.nodeEffectiveTb, closeTo(3.4, 1e-9));
      expect(r.minNodes, 1);
      expect(r.clusterBareTb, closeTo(4, 1e-9));
      expect(r.clusterEffectiveTb, closeTo(3.4, 1e-9));
      expect(r.clusterUsagePct, closeTo(24.2647, 1e-3));
      expect(r.rotatePerDay, 6);
      expect(r.rotateFiles, 42);
      expect(r.localDiskGb, closeTo(13.75, 1e-9));
      expect(logcap.validateLogCapacity(inp), isEmpty);
    });

    test('大流量场景与风险', () {
      final inp = logcap.kDefaultLogCapacityInput.copyWith(
        singleHostDailyGb: 50,
        hosts: 10,
      );
      final r = logcap.calcLogCapacity(inp);
      expect(r.dailyRawGb, closeTo(500, 1e-9));
      expect(r.storageGb, closeTo(8250, 1e-9));
      expect(r.minNodes, 3);
      expect(r.clusterBareTb, closeTo(12, 1e-9));
      expect(r.clusterEffectiveTb, closeTo(10.2, 1e-9));
      expect(r.clusterUsagePct, closeTo(80.882, 1e-3));
      expect(r.shardsPerDay, 5);
      expect(r.avgShardGb, closeTo(27.5, 1e-9));
      final risks = logcap.checkLogRisks(inp, r);
      expect(logcap.overallLogRisk(risks), logcap.RiskLevel.high);
      expect(logcap.formatGb(825), '825 GB');
      expect(logcap.formatGb(1500), '1.5 TB');
      expect(logcap.formatRate(50 * 1000 / 86400), '0.58 MB/s');
    });

    test('配置模板与校验', () {
      const inp = logcap.kDefaultLogCapacityInput;
      final r = logcap.calcLogCapacity(inp);
      final ilm = logcap.buildEsIlm(inp);
      expect(ilm, contains('PUT _ilm/policy/app-logs'));
      expect(ilm, contains('"max_primary_shard_size": "30gb"'));
      expect(ilm, contains('"min_age": "30d"'));
      final lr = logcap.buildLogrotate(inp, r.rotateFiles);
      expect(lr, contains('maxsize 1000M'));
      expect(lr, contains('rotate 42'));
      final loki = logcap.buildLokiConfig(inp, inp.replicas);
      expect(loki, contains('retention_period: 720h'));
      expect(loki, contains('2 份副本'));
      expect(
        logcap.validateLogCapacity(
          inp.copyWith(hosts: 0, watermarkPct: 120),
        ),
        isNotEmpty,
      );
    });
  });

  group('备份窗口与 RPO/RTO', () {
    test('默认增量策略', () {
      const inp = backup.kDefaultBackupInput;
      final r = backup.calcBackup(inp);
      expect(r.effectiveRatioPct, closeTo(40, 1e-9));
      expect(r.fullDataGb, closeTo(400, 1e-9));
      expect(r.fullDurationMin, closeTo(48.333, 1e-3));
      expect(r.incDataGb, closeTo(20, 1e-9));
      expect(r.incDurationMin, closeTo(16.667, 1e-3));
      expect(r.backupIntervalHours, closeTo(24, 1e-9));
      expect(r.actualRpoHours, closeTo(24, 1e-9));
      expect(r.maxDataLossGb, closeTo(50, 1e-9));
      expect(r.rpoOk, isTrue);
      expect(r.restoreChainGb, closeTo(520, 1e-9));
      expect(r.restoreChainFull, 1);
      expect(r.restoreChainInc, 6);
      expect(r.estimatedRtoMin, closeTo(58.89, 0.01));
      expect(r.rtoOk, isTrue);
      expect(r.windowUsagePct, closeTo(10.07, 0.01));
      expect(r.windowOk, isTrue);
      expect(r.minBandwidthMbps, closeTo(14.34, 0.01));
      expect(r.retentionFullCount, 5);
      expect(r.retentionIncCount, 25);
      expect(r.retentionTotalGb, closeTo(2500, 1e-6));
      expect(r.retentionWithBufferGb, closeTo(3000, 1e-6));
      expect(r.maxSingleBackupGb, closeTo(400, 1e-9));
      expect(backup.validateBackup(inp), isEmpty);
    });

    test('全量策略', () {
      final inp = backup.kDefaultBackupInput.copyWith(
        mode: backup.BackupMode.full,
        retentionDays: 7,
        freqPerDay: 1,
      );
      final r = backup.calcBackup(inp);
      expect(r.restoreChainFull, 1);
      expect(r.restoreChainInc, 0);
      expect(r.restoreChainGb, closeTo(400, 1e-9));
      expect(r.retentionFullCount, 7);
      expect(r.retentionIncCount, 0);
      expect(r.retentionTotalGb, closeTo(2800, 1e-6));
      expect(r.fullBackupCountPerCycle, 1);
    });

    test('校验与格式化', () {
      expect(
        backup.validateBackup(backup.kDefaultBackupInput.copyWith(dataTb: 0)),
        contains('数据集大小必须大于 0'),
      );
      expect(backup.formatBackupGb(825), '825.0 GB');
      expect(backup.formatBackupGb(1500), '1.50 TB');
    });
  });

  group('磁盘 IOPS / RAID 性能', () {
    test('阵列布局', () {
      final r0 = iops.calcLayout(iops.RaidLevel.raid0, 4, 4000, 4);
      expect(r0.dataDisks, 4);
      expect(r0.parityDisks, 0);
      expect(r0.readParallel, 4);
      expect(r0.writePenalty, 1);
      final r1 = iops.calcLayout(iops.RaidLevel.raid1, 4, 4000, 4);
      expect(r1.dataDisks, 2);
      expect(r1.parityDisks, 2);
      expect(r1.readParallel, 4);
      expect(r1.writeParallel, 2);
      final r5 = iops.calcLayout(iops.RaidLevel.raid5, 4, 4000, 4);
      expect(r5.dataDisks, 3);
      expect(r5.parityDisks, 1);
      expect(r5.readParallel, 3);
      expect(r5.writePenalty, 4);
      final r6 = iops.calcLayout(iops.RaidLevel.raid6, 6, 4000, 4);
      expect(r6.dataDisks, 4);
      expect(r6.parityDisks, 2);
      expect(r6.writePenalty, 6);
      final r10 = iops.calcLayout(iops.RaidLevel.raid10, 6, 4000, 4);
      expect(r10.dataDisks, 3);
      expect(r10.parityDisks, 3);
      expect(r10.readParallel, 6);
      expect(r10.writeParallel, 3);
      final r50 = iops.calcLayout(iops.RaidLevel.raid50, 10, 1000, 5);
      expect(r50.groups, 2);
      expect(r50.dataDisks, 8);
      expect(r50.parityDisks, 2);
      expect(r50.spareDisks, 0);
      final r60 = iops.calcLayout(iops.RaidLevel.raid60, 10, 1000, 4);
      expect(r60.groups, 2);
      expect(r60.dataDisks, 4);
      expect(r60.parityDisks, 4);
      expect(r60.spareDisks, 2);
    });

    test('默认 RAID5 性能', () {
      const inp = iops.kDefaultIopsInput;
      final r = iops.calcIops(inp);
      expect(r.maxReadIops, closeTo(270, 1e-9));
      expect(r.maxWriteIops, closeTo(67.5, 1e-9));
      expect(r.mixedIops, closeTo(142.105, 1e-3));
      expect(r.seqReadMbps, closeTo(540, 1e-9));
      expect(r.seqWriteMbps, closeTo(540, 1e-9));
      expect(r.mixedSeqMbps, closeTo(540, 1e-9));
      expect(r.random4kMbps, closeTo(0.555, 1e-3));
      expect(r.readLatencyMs, closeTo(8.3, 1e-9));
      expect(r.writeLatencyMs, closeTo(16.6, 1e-9));
      expect(r.rebuildHours, closeTo(13.889, 1e-3));
      expect(iops.calcIops(inp.copyWith(readPct: 100)).mixedIops, closeTo(270, 1e-9));
      expect(iops.calcIops(inp.copyWith(readPct: 0)).mixedIops, closeTo(67.5, 1e-9));
      expect(iops.validateIops(inp), isEmpty);
      expect(
        iops.validateIops(inp.copyWith(disks: 2, level: iops.RaidLevel.raid5)),
        contains('RAID5 至少需要 3 块磁盘'),
      );
    });
  });

  group('防火墙规则生成器', () {
    test('iptables 默认脚本', () {
      const cfg = fw.kDefaultFwConfig;
      final script = fw.buildFirewallScript(cfg);
      expect(script, contains('#!/usr/bin/env bash'));
      expect(script, contains('iptables -P INPUT DROP'));
      expect(script, contains('iptables -A INPUT -i lo -j ACCEPT'));
      expect(script, contains('-m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT'));
      expect(script, contains('--hitcount 10 --name SSH -j DROP'));
      expect(script, contains('--dport 22 -j ACCEPT'));
      expect(script, contains('--dport 80 -j ACCEPT'));
      expect(script, contains('--icmp-type echo-request -j ACCEPT'));
      expect(script, contains('--log-prefix "IPT-DROP: " --log-level 4'));
      expect(script, contains('iptables -A INPUT -j DROP'));
      expect(script, isNot(contains('NFT-DROP')));
    });

    test('nftables 脚本与持久化命令', () {
      final cfg = fw.kDefaultFwConfig.copyWith(backend: fw.FirewallBackend.nftables);
      final script = fw.buildFirewallScript(cfg);
      expect(script, contains('#!/usr/sbin/nft -f'));
      expect(script, contains('flush ruleset'));
      expect(script, contains('table inet filter {'));
      expect(script, contains('type filter hook input priority 0; policy drop;'));
      expect(script, contains('iif "lo" accept'));
      expect(script, contains('ct state established,related accept'));
      expect(script, contains('meter ssh_ratelimit { ip saddr limit rate over 10/minute } drop'));
      expect(script, contains('tcp dport 22 accept'));
      expect(script, contains('ip protocol icmp accept'));
      final cmds = fw.buildPersistenceCommands(fw.FirewallBackend.nftables);
      expect(cmds, contains('sudo nft -c -f ruleset.nft'));
      expect(cmds, contains('sudo systemctl enable --now nftables'));
      final icmds = fw.buildPersistenceCommands(fw.FirewallBackend.iptables);
      expect(icmds, contains('sudo iptables-save | sudo tee /root/iptables.rules.bak'));
    });

    test('预设与校验风险', () {
      final web = fw.applyFirewallPreset(fw.kFirewallPresets.first, fw.FirewallBackend.iptables);
      expect(web.defaultPolicy, fw.DefaultPolicy.drop);
      expect(fw.validateFirewall(web), isEmpty);
      expect(fw.validateFirewall(web.copyWith(sshPort: '70000')), isNotEmpty);
      final open = fw.applyFirewallPreset(
        fw.kFirewallPresets.firstWhere((p) => p.key == 'open'),
        fw.FirewallBackend.iptables,
      );
      expect(fw.overallFirewallRisk(fw.checkFirewallRisks(open)), fw.FirewallRiskLevel.high);
    });
  });

  group('fail2ban 配置生成器', () {
    test('默认 jail.local 与命令', () {
      const cfg = f2b.kDefaultF2bConfig;
      final conf = f2b.buildJailLocal(cfg);
      expect(conf, contains('[DEFAULT]'));
      expect(conf, contains('ignoreip = 127.0.0.1/8 ::1'));
      expect(conf, contains('bantime = 1h'));
      expect(conf, contains('findtime = 10m'));
      expect(conf, contains('maxretry = 5'));
      expect(conf, contains('banaction = iptables-multiport'));
      expect(conf, contains('[sshd]'));
      expect(conf, contains('logpath = /var/log/auth.log'));
      expect(conf, isNot(contains('bantime.increment')));
      expect(conf, isNot(contains('nginx')));
      final cmds = f2b.buildF2bCommands(cfg);
      expect(cmds, contains('sudo fail2ban-client -t'));
      expect(cmds, contains('sudo fail2ban-client status sshd'));
      expect(cmds, contains('unbanip'));
      expect(cmds, contains('fail2ban-regex /var/log/auth.log sshd'));
    });

    test('日志路径与 systemd', () {
      const def = f2b.kDefaultF2bConfig;
      expect(
        f2b.buildJailLocal(def.copyWith(sshLogPreset: f2b.SshLogPreset.rhel)),
        contains('logpath = /var/log/secure'),
      );
      final sys = f2b.buildJailLocal(def.copyWith(sshLogPreset: f2b.SshLogPreset.systemd));
      expect(sys, contains('backend = systemd'));
      expect(sys, isNot(contains('/var/log/secure')));
      expect(f2b.sshLogPath(f2b.SshLogPreset.systemd), '');
    });

    test('校验与风险', () {
      const def = f2b.kDefaultF2bConfig;
      expect(f2b.validateF2b(def), isEmpty);
      expect(f2b.validateF2b(def.copyWith(bantimeValue: 0)), contains('封禁时长必须大于 0'));
      expect(f2b.validateF2b(def.copyWith(findtimeValue: 0)), contains('检测窗口必须大于 0'));
      expect(f2b.validateF2b(def.copyWith(maxretry: 0)), contains('最大失败次数必须大于 0'));
      expect(
        f2b.validateF2b(def.copyWith(jails: const f2b.F2bJails(sshd: false, nginxHttpAuth: false, nginxLimitReq: false, nginxBotsearch: false))),
        contains('至少需要启用一个 Jail'),
      );
      expect(f2b.validateF2b(def.copyWith(sshPort: '')), contains('启用 sshd Jail 时 SSH 端口不能为空'));
      expect(f2b.validateF2b(def.copyWith(sshPort: 'ssh\n22')), contains('SSH 端口不能包含换行'));
      expect(
        f2b.validateF2b(def.copyWith(jails: def.jails.copyWith(nginxHttpAuth: true), webPort: '')),
        contains('启用 Nginx 相关 Jail 时 Web 端口不能为空'),
      );
      expect(f2b.kF2bPresets.map((p) => p.key), containsAll(<String>['ssh', 'ssh-nginx', 'centos', 'strict']));
    });
  });

  group('sudoers 配置生成器', () {
    test('主机与命令解析', () {
      expect(sudo.parseHosts('').isAll, isTrue);
      expect(sudo.parseHosts('  ').isAll, isTrue);
      final web = sudo.parseHosts('web01, web02');
      expect(web.lines, <String>['web01', 'web02']);
      expect(web.isAll, isFalse);
      expect(sudo.parseHosts('ALL, web01').isAll, isTrue);
      expect(sudo.parseHosts('web01, bad host').invalid, <String>['bad host']);

      final parsed = sudo.parseCommands('# c\n\n/bin/systemctl   restart nginx\nrelative/path\n/bin/a, b\n');
      expect(parsed.commands, <String>['/bin/systemctl restart nginx']);
      expect(parsed.invalidPaths, <String>['relative/path']);
      expect(parsed.invalidChars, <String>['/bin/a, b']);
    });

    test('别名与校验', () {
      expect(sudo.aliasPrefix('app-ops'), 'APP_OPS');
      expect(sudo.aliasPrefix('foo.bar'), 'FOO_BAR');
      expect(sudo.aliasPrefix('123'), 'P_123');
      expect(sudo.aliasPrefix('---'), 'POLICY');
      const def = sudo.kDefaultSudoersInput;
      expect(sudo.validateSudoers(def), isEmpty);
      expect(sudo.validateSudoers(def.copyWith(target: '')), contains('授权对象不能为空'));
      expect(
        sudo.validateSudoers(def.copyWith(targetType: sudo.SudoTargetType.group, target: '%ops')),
        anyElement(contains('无需带 %')),
      );
      expect(sudo.validateSudoers(def.copyWith(target: 'bad name')), anyElement(contains('格式无效')));
      expect(sudo.validateSudoers(def.copyWith(runas: '')), contains('Runas 执行身份不能为空'));
      final conf = sudo.buildSudoers(def);
      expect(conf, contains('Cmnd_Alias APP_OPS_CMDS'));
      expect(conf, contains('deploy APP_OPS_HOSTS=(root) APP_OPS_CMDS'));
      expect(conf, contains('Host_Alias APP_OPS_HOSTS = web01, web02'));
      expect(sudo.buildSudoersCommands(def), contains('visudo -cf /etc/sudoers.d/app-ops'));
    });

    test('预设与风险', () {
      expect(sudo.kSudoersPresets.map((p) => p.key), <String>['nginx', 'restart', 'logreaders', 'check']);
      final restart = sudo.kSudoersPresets[1].input;
      expect(sudo.buildSudoers(restart), contains('NOPASSWD:'));
      final risky = sudo.buildSudoers;
      expect(risky, isNotNull);
      final risks = sudo.checkSudoRisks(
        sudo.kDefaultSudoersInput.copyWith(
          mode: sudo.SudoCommandMode.all,
          nopasswd: true,
          setenv: true,
        ),
      );
      expect(sudo.overallSudoRisk(risks), sudo.SudoRiskLevel.high);
      expect(risks.map((r) => r.text), anyElement(contains('全部命令')));
    });
  });
}
