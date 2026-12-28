import 'dart:convert';
import 'dart:typed_data';

import 'package:develop_assistant/ui/tools/ops/config_generator/config_core.dart'
    as netcfg;
import 'package:develop_assistant/ui/tools/ops/dmesg_filter/dmesg_core.dart'
    as dmesg;
import 'package:develop_assistant/ui/tools/ops/fstab_gen/fstab_core.dart'
    as fstab;
import 'package:develop_assistant/ui/tools/ops/lsblk_parser/lsblk_core.dart'
    as lsblk;
import 'package:develop_assistant/ui/tools/ops/quota_planner/quota_core.dart'
    as quota;
import 'package:develop_assistant/ui/tools/ops/ssh_key_gen/ssh_key_core.dart'
    as sshkey;
import 'package:develop_assistant/ui/tools/ops/sshd_gen/sshd_core.dart' as sshd;
import 'package:develop_assistant/ui/tools/ops/sysctl_gen/sysctl_core.dart'
    as sysctl;
import 'package:develop_assistant/ui/tools/ops/systemd_gen/systemd_core.dart'
    as systemd;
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
  group('fstab 挂载配置生成器', () {
    test('预设与解析', () {
      expect(fstab.kFstabPresets.map((p) => p.key), <String>[
        'system',
        'data',
        'nfs',
        'tmpfs',
        'bind',
      ]);
      final sys = fstab.fstabPresetEntries('system');
      expect(sys, hasLength(3));
      expect(fstab.fstabPresetEntries('nope'), isEmpty);
      expect(fstab.kDefaultFstabEntry.fsType, fstab.FstabFsType.ext4);
      final parsed = fstab.parseFstab(
        '# c\n\n/dev/sdb1 /data ext4 defaults,noatime 0 2\n/dev/sdc1 none swap sw 0 0\n',
      );
      expect(parsed, hasLength(2));
      expect(parsed[0].mountPoint, '/data');
      expect(parsed[0].options, 'defaults,noatime');
      expect(parsed[1].fsType, fstab.FstabFsType.swap);
    });

    test('校验与生成', () {
      final sys = fstab.fstabPresetEntries('system');
      expect(fstab.validateFstab(sys), isEmpty);
      final text = fstab.buildFstab(sys);
      expect(text, contains('# /etc/fstab'));
      expect(text, contains('UUID='));
      final bad = fstab.kDefaultFstabEntry.copy()
        ..mountPoint = 'relative'
        ..options = 'defaults, bad';
      expect(fstab.validateFstab(<fstab.FstabEntry>[bad]), isNotEmpty);
      final cmds = fstab.buildApplyCommands(sys);
      expect(cmds, contains('sudo mount -a'));
      expect(cmds, contains('findmnt --verify --verbose'));
    });
  });

  group('sysctl 参数生成器', () {
    test('预设与选择', () {
      expect(sysctl.kSysctlPresets.map((p) => p.key), <String>[
        'basic',
        'web',
        'db',
        'k8s',
        'security',
      ]);
      expect(sysctl.kSysctlParamMap.containsKey('net.ipv4.ip_forward'), isTrue);
      final merged = sysctl.applySysctlPreset(<String, String>{
        'net.ipv4.ip_forward': '1',
      }, sysctl.kSysctlPresets.first);
      expect(merged.length, greaterThan(1));
      expect(merged['net.ipv4.ip_forward'], '1');
    });

    test('校验与输出', () {
      expect(
        sysctl.validateSysctlValue('net.core.somaxconn', ''),
        contains('不能为空'),
      );
      expect(
        sysctl.validateSysctlValue('net.core.somaxconn', '1\n2'),
        contains('换行'),
      );
      expect(
        sysctl.validateSysctlValue('net.ipv4.ip_local_port_range', '32768'),
        contains('格式'),
      );
      expect(
        sysctl.validateSysctlValue(
          'net.ipv4.ip_local_port_range',
          '60000 30000',
        ),
        contains('1 <= start < end'),
      );
      expect(
        sysctl.validateSysctlValue(
          'net.ipv4.ip_local_port_range',
          '1024 65000',
        ),
        isNull,
      );
      expect(
        sysctl.buildSysctlConfig(<String, String>{}),
        contains('# 尚未选择任何参数'),
      );
      expect(sysctl.buildSysctlCommand(<String, String>{}), 'sysctl -w');
      final selected = <String, String>{'net.ipv4.ip_forward': '1'};
      final cfg = sysctl.buildSysctlConfig(selected);
      expect(cfg, contains('# /etc/sysctl.d/99-tuning.conf'));
      expect(cfg, contains('net.ipv4.ip_forward = 1'));
      expect(
        sysctl.buildSysctlCommand(selected),
        'sysctl -w net.ipv4.ip_forward="1"',
      );
      expect(
        sysctl.validateSysctlSelection(<String, String>{
          'net.ipv4.ip_forward': '',
        }),
        isNotEmpty,
      );
    });
  });

  group('systemd 服务生成器', () {
    test('名称清洗与模板', () {
      expect(systemd.systemdUnitName('foo'), 'foo.service');
      expect(systemd.systemdUnitName('my app/1'), 'my-app-1.service');
      expect(systemd.systemdUnitName(''), 'myapp.service');
      expect(systemd.kSystemdTemplates.map((t) => t.key), <String>[
        'node',
        'python',
        'oneshot',
      ]);
      final one = systemd.systemdTemplateConfig('oneshot');
      expect(one.type, systemd.SystemdType.oneshot);
    });

    test('校验与生成', () {
      final def = systemd.kDefaultSystemdConfig;
      expect(systemd.validateSystemd(def), isEmpty);
      expect(
        systemd.validateSystemd(def.copyWith(name: '')),
        contains('服务名不能为空'),
      );
      expect(
        systemd.validateSystemd(def.copyWith(description: '')),
        contains('Description 不能为空'),
      );
      expect(
        systemd.validateSystemd(def.copyWith(execStart: '')),
        contains('ExecStart 不能为空'),
      );
      expect(
        systemd.validateSystemd(def.copyWith(execStart: 'node app.js')),
        contains('ExecStart 必须使用绝对路径'),
      );
      expect(
        systemd.validateSystemd(
          def.copyWith(
            type: systemd.SystemdType.oneshot,
            restart: systemd.RestartPolicy.always,
          ),
        ),
        anyElement(contains('Type=oneshot')),
      );
      expect(
        systemd.validateSystemd(def.copyWith(limitNofile: 'abc')),
        contains('LimitNOFILE 必须是数字或 软限:硬限'),
      );
      expect(
        systemd.validateSystemd(def.copyWith(restartSec: 'abc')),
        contains('RestartSec 必须是秒数或带 s / min 的时长'),
      );
      final unit = systemd.buildSystemdUnitFile(def);
      expect(unit, contains('[Unit]'));
      expect(unit, contains('[Service]'));
      expect(unit, contains('[Install]'));
      expect(unit, contains('StandardOutput=journal'));
      expect(unit, contains('StandardError=journal'));
      final one = systemd.systemdTemplateConfig('oneshot');
      expect(
        systemd.buildSystemdUnitFile(one),
        contains('RemainAfterExit=yes'),
      );
      final cmds = systemd.buildSystemdInstallCommands(def);
      expect(
        cmds,
        contains(
          'sudo tee /etc/systemd/system/${systemd.systemdUnitName(def.name)} > /dev/null',
        ),
      );
      expect(cmds, contains('sudo systemctl daemon-reload'));
      expect(cmds, contains('sudo systemctl enable --now'));
      expect(cmds, contains('journalctl -u'));
      expect(systemd.RestartPolicy.onFailure.value, 'on-failure');
    });
  });

  group('quota 配额规划器', () {
    test('默认输入计算', () {
      final p = quota.computeQuotaPlan(quota.kDefaultQuotaInput);
      expect(p.quotaTotalGB, 1000);
      expect(p.neededPhysicalGB, 1100);
      expect(p.requiredFiles, 1000000);
      expect(p.avgUsageGB, closeTo(488.28125, 1e-6));
      expect(p.inodeAvailable, 1100 * 65536);
      expect(p.inodeMargin, 1100 * 65536 - 1000000);
      expect(p.capacityFiles, 2048000);
      expect(p.capacityEnough, isTrue);
      expect(p.inodeEnough, isTrue);
      expect(p.verdict, quota.QuotaVerdict.ok);
    });

    test('校验与命令', () {
      final def = quota.kDefaultQuotaInput;
      expect(quota.validateQuotaInput(def), isEmpty);
      expect(
        quota.validateQuotaInput(def.copyWith(users: 0)),
        contains('用户数必须是大于 0 的整数'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(quotaPerUserGB: 0)),
        contains('单用户容量配额必须大于 0'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(reservePct: 95)),
        contains('容量预留比例应在 0-90 之间'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(filesPerUser: 0)),
        contains('单用户文件数必须是大于 0 的整数'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(avgFileSizeKB: 0)),
        contains('平均文件大小必须大于 0'),
      );
      expect(
        quota.validateQuotaInput(
          def.copyWith(inodeMode: quota.InodeMode.manual, inodeLimit: 0),
        ),
        contains('手动 inode 上限必须是大于 0 的整数'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(mountPoint: 'data')),
        contains('挂载点必须以 / 开头'),
      );
      expect(
        quota.validateQuotaInput(def.copyWith(device: 'dev/sdb1')),
        contains('设备路径必须以 / 开头'),
      );
      expect(quota.suggestedBytesPerInode(1), 16384);
      expect(quota.suggestedBytesPerInode(999999), 1048576);
      expect(quota.suggestedBytesPerInode(512) % 4096, 0);
      final ext4 = quota.buildQuotaCommands(def);
      expect(ext4, contains('mkfs.ext4 -i '));
      expect(ext4, contains('mount -o remount,usrquota,grpquota /data'));
      expect(ext4, contains('quotacheck -cum /data && quotaon -vug /data'));
      expect(ext4, contains('setquota -u <用户>'));
      expect(ext4, contains('repquota -a | grep /data'));
      final xfs = quota.buildQuotaCommands(def.copyWith(fs: quota.QuotaFs.xfs));
      expect(xfs, contains('mkfs.xfs -f /dev/sdb1'));
      expect(xfs, contains("xfs_quota -x -c 'enable' /data"));
      expect(xfs, contains("xfs_quota -x -c 'report -uh' /data"));
      expect(quota.formatQuotaGB(1000.0), contains('1000'));
    });
  });

  group('dmesg 日志过滤器', () {
    test('关键字与级别解析', () {
      expect(dmesg.kDmesgKeywordGroups, hasLength(7));
      expect(dmesg.kDmesgTotalKeywords, 23);
      expect(
        dmesg.countDmesgKeywords(
          enabledGroups: dmesg.kDmesgAllGroupKeys,
          customKeywords: '',
        ),
        23,
      );
      expect(
        dmesg.parseDmesgLogLevel('<4>[  200.1] usb 1-1: reset').level,
        'warn',
      );
      expect(dmesg.parseDmesgLogLevel('<4>[  200.1] usb 1-1: reset').rank, 4);
      expect(
        dmesg.parseDmesgLogLevel('kern  :warn  : [  300.0] e1000e').level,
        'warn',
      );
      expect(dmesg.parseDmesgLogLevel('<3>[  201.2] I/O error').level, 'err');
      expect(dmesg.parseDmesgLogLevel('plain message').level, isNull);
    });

    test('过滤、去重与命令', () {
      final opts = dmesg.kDefaultDmesgFilterOptions;
      final r = dmesg.filterDmesg(dmesg.kDmesgSample, opts);
      expect(r.totalLines, 10);
      expect(r.duplicateRemoved, 1);
      expect(r.uniqueLines, r.matchedLines - 1);
      final ext = r.entries
          .where((e) => e.raw.contains('EXT4-fs error'))
          .toList();
      expect(ext, hasLength(1));
      expect(ext.first.count, 2);
      expect(dmesg.parseDmesgCustomKeywords('foo, bar\nbaz'), <String>[
        'foo',
        'bar',
        'baz',
      ]);
      expect(
        dmesg.buildDmesgHighlightPattern(
          dmesg.kDefaultDmesgFilterOptions.copyWith(enabledGroups: <String>[]),
        ),
        isNull,
      );
      expect(
        dmesg.buildDmesgCommand(
          dmesg.kDefaultDmesgFilterOptions.copyWith(enabledGroups: <String>[]),
        ),
        contains('请至少选择一个关键字分组'),
      );
      final cmd = dmesg.buildDmesgCommand(opts);
      expect(cmd, contains("dmesg -T | grep -Ei '"));
      expect(cmd, contains('dmesg -T --level=err,warn'));
      expect(cmd, contains("awk '!seen[\$0]++'"));
      expect(cmd, contains('dmesg -T -w'));
      final errOnly = dmesg.filterDmesg(
        dmesg.kDmesgSample,
        opts.copyWith(minLevel: dmesg.DmesgLevelFilter.err),
      );
      expect(errOnly.entries.every((e) => e.level == 'err'), isTrue);
    });
  });

  group('lsblk 解析器', () {
    test('解析样本与统计', () {
      final r = lsblk.parseLsblk(lsblk.kLsblkSample);
      expect(r.errors, isEmpty);
      expect(r.nodes, hasLength(5));
      expect(
        r.nodes.map((n) => n.name),
        containsAll(<String>['sda', 'sda1', 'sda2', 'sda3', 'sdb']),
      );
      expect(r.stats.total, 5);
      expect(r.stats.disks, 2);
      expect(r.stats.parts, 3);
      expect(r.stats.lvms, 0);
      expect(r.stats.mounted, 1);
      expect(r.stats.unmounted, 1);
      expect(
        r.issues.map((i) => i.code),
        containsAll(<lsblk.LsblkIssueCode>[
          lsblk.LsblkIssueCode.emptyDisk,
          lsblk.LsblkIssueCode.unmounted,
          lsblk.LsblkIssueCode.noFs,
        ]),
      );
    });

    test('错误与输出', () {
      expect(
        lsblk.parseLsblk('').errors,
        contains('未找到 lsblk 表头行（需包含 NAME 以及 TYPE/FSTYPE/SIZE 等列名）'),
      );
      expect(
        lsblk.parseLsblk('NAME SIZE TYPE FSTYPE MOUNTPOINTS\n').errors,
        contains('未解析到设备行，请确认粘贴了完整的 lsblk 输出'),
      );
      final r = lsblk.parseLsblk(lsblk.kLsblkSample);
      final table = lsblk.formatLsblkDeviceTable(r.nodes);
      expect(table, contains('NAME'));
      expect(table.split('\n').first, contains('TYPE'));
      expect(table, contains('sda'));
      final disk = r.nodes.firstWhere((n) => n.name == 'sda');
      final cmds = lsblk.getLsblkDeviceCommands(disk);
      expect(cmds, contains('sudo fdisk -l /dev/sda'));
      expect(cmds, contains('sudo parted /dev/sda print'));
      final luks = lsblk.LsblkNode(
        name: 'sdc1',
        size: '10G',
        type: 'part',
        fstype: 'crypto_LUKS',
        fsver: '',
        label: '',
        uuid: '',
        mountpoints: const <String>[],
        depth: 1,
        parent: 'sdc',
        rawName: 'sdc1',
      );
      expect(
        lsblk.getLsblkDeviceCommands(luks),
        contains('sudo cryptsetup open /dev/sdc1 cryptdata'),
      );
      final lvm = lsblk.LsblkNode(
        name: 'vg-lv',
        size: '10G',
        type: 'lvm',
        fstype: 'xfs',
        fsver: '',
        label: '',
        uuid: '',
        mountpoints: const <String>['/data'],
        depth: 0,
        parent: null,
        rawName: 'vg-lv',
      );
      final lvmCmds = lsblk.getLsblkDeviceCommands(lvm);
      expect(
        lvmCmds,
        contains(
          'sudo lvextend -l +100%FREE /dev/vg-lv && sudo xfs_growfs /data',
        ),
      );
      final part = lsblk.LsblkNode(
        name: 'sdd1',
        size: '10G',
        type: 'part',
        fstype: '',
        fsver: '',
        label: '',
        uuid: '',
        mountpoints: const <String>[],
        depth: 1,
        parent: 'sdd',
        rawName: 'sdd1',
      );
      expect(
        lsblk.getLsblkDeviceCommands(part),
        contains('sudo mkfs.ext4 /dev/sdd1'),
      );
    });
  });

  group('sshd 配置生成器', () {
    test('默认配置与生成', () {
      const def = sshd.kDefaultSshdConfig;
      expect(sshd.validateSshd(def), isEmpty);
      final cfg = sshd.buildSshdConfig(def);
      expect(cfg, contains('# /etc/ssh/sshd_config.d/99-custom.conf'));
      expect(cfg, contains('PermitRootLogin prohibit-password'));
      expect(cfg, contains('PasswordAuthentication no'));
      expect(cfg, contains('Subsystem sftp internal-sftp'));
      expect(cfg, contains('# AllowUsers user1 user2'));
      expect(sshd.kSshdPresets.map((p) => p.key), <String>[
        'hardened',
        'key-only',
        'intranet',
      ]);
      expect(sshd.kSshdPermitRootOptions.length, 4);
      expect(sshd.SshdLogLevel.verbose.value, 'VERBOSE');
      expect(
        sshd.SshdSftpSubsystem.libexecOpenssh.value,
        '/usr/libexec/openssh/sftp-server',
      );
    });

    test('校验与命令', () {
      const def = sshd.kDefaultSshdConfig;
      List<String> errs(sshd.SshdConfig c) => sshd
          .validateSshd(c)
          .where((i) => i.isError)
          .map((i) => i.message)
          .toList();
      List<String> warns(sshd.SshdConfig c) => sshd
          .validateSshd(c)
          .where((i) => !i.isError)
          .map((i) => i.message)
          .toList();
      expect(errs(def.copyWith(port: 0)), contains('端口必须是 1-65535 的整数'));
      expect(
        errs(def.copyWith(listenAddress: 'bad ip')),
        contains('ListenAddress 格式不正确'),
      );
      expect(
        errs(def.copyWith(maxAuthTries: 20)),
        contains('MaxAuthTries 建议为 1-10'),
      );
      expect(
        warns(def.copyWith(maxAuthTries: 8)),
        contains('MaxAuthTries 大于 6 会放宽暴力破解尝试空间'),
      );
      expect(
        errs(def.copyWith(maxSessions: 0)),
        contains('MaxSessions 必须大于等于 1'),
      );
      expect(
        errs(def.copyWith(clientAliveInterval: -1)),
        contains('ClientAliveInterval 不能为负数'),
      );
      expect(
        errs(def.copyWith(clientAliveCountMax: -1)),
        contains('ClientAliveCountMax 不能为负数'),
      );
      expect(
        errs(def.copyWith(loginGraceTime: 'abc')),
        contains('LoginGraceTime 格式不正确（如 30s / 2m）'),
      );
      expect(
        errs(def.copyWith(banner: 'issue.net')),
        contains('Banner 必须是绝对路径'),
      );
      expect(
        errs(def.copyWith(allowUsers: 'a, b')),
        contains('用户/组列表条目用空格分隔，不要用逗号'),
      );
      expect(
        errs(def.copyWith(permitEmptyPasswords: true)),
        contains('禁止 PermitEmptyPasswords yes'),
      );
      expect(
        warns(
          def.copyWith(
            pubkeyAuthentication: false,
            passwordAuthentication: false,
            kbdInteractiveAuthentication: false,
          ),
        ),
        contains('公钥、密码、键盘交互认证全部关闭，将无法登录'),
      );
      expect(
        warns(def.copyWith(permitRootLogin: sshd.SshdPermitRootLogin.yes)),
        contains('允许 root 密码登录风险很高，建议改为 prohibit-password 或 no'),
      );
      expect(
        warns(def.copyWith(passwordAuthentication: true)),
        contains('开启密码登录会面临暴力破解风险，建议仅使用密钥'),
      );
      expect(
        warns(def.copyWith(x11Forwarding: true)),
        contains('X11 转发会扩大攻击面，如非必要建议关闭'),
      );
      expect(
        warns(def.copyWith(allowTcpForwarding: sshd.SshdForwardMode.yes)),
        contains('允许任意 TCP 转发可被用作隧道，建议限制为 local 或 no'),
      );
      expect(
        warns(def.copyWith(allowAgentForwarding: true)),
        contains('Agent 转发会暴露本机密钥，建议关闭'),
      );
      expect(warns(def.copyWith(useDNS: true)), contains('UseDNS yes 会拖慢登录速度'));
      expect(
        warns(def.copyWith(gssapiAuthentication: true)),
        contains('GSSAPI 认证一般不需要，建议关闭'),
      );
      expect(
        warns(def.copyWith(passwordAuthentication: true, usePAM: false)),
        contains('密码认证通常需要 UsePAM yes'),
      );
      final cmds = sshd.buildSshdTestCommands(def);
      expect(
        cmds,
        contains('sudo sshd -t -f /etc/ssh/sshd_config.d/99-custom.conf'),
      );
      expect(cmds, contains('sudo sshd -T | grep -Ei'));
      expect(
        cmds,
        contains('sudo systemctl reload sshd || sudo systemctl reload ssh'),
      );
      expect(cmds, contains('ssh -p 22'));
      expect(cmds, contains("ss -tlnp | grep ':22'"));
    });
  });

  group('网络设备配置生成器', () {
    test('设备与主机名', () {
      expect(netcfg.kNetDeviceList.map((d) => d.keyName), <String>[
        'cisco-router',
        'cisco-switch',
        'huawei-router',
        'huawei-switch',
        'h3c-switch',
      ]);
      expect(netcfg.kNetConfigTypeList.map((c) => c.keyName), <String>[
        'basic',
        'vlan',
        'ospf',
        'bgp',
        'acl',
        'nat',
      ]);
      expect(
        netcfg.netVendorOf(netcfg.NetDeviceKey.ciscoRouter),
        netcfg.NetVendor.cisco,
      );
      expect(
        netcfg.netVendorOf(netcfg.NetDeviceKey.huaweiSwitch),
        netcfg.NetVendor.huawei,
      );
      expect(
        netcfg.netVendorOf(netcfg.NetDeviceKey.h3cSwitch),
        netcfg.NetVendor.h3c,
      );
      expect(netcfg.netIsSwitch(netcfg.NetDeviceKey.ciscoSwitch), isTrue);
      expect(netcfg.netIsSwitch(netcfg.NetDeviceKey.huaweiRouter), isFalse);
      expect(netcfg.sanitizeNetHostname('R 1/主'), 'R1');
      expect(
        netcfg.sanitizeNetHostname('', netcfg.NetDeviceKey.ciscoSwitch),
        'SW1',
      );
      expect(netcfg.sanitizeNetHostname(''), 'R1');
    });

    test('生成各厂商配置', () {
      final cisco = netcfg.generateNetConfig(
        netcfg.NetDeviceKey.ciscoSwitch,
        netcfg.NetConfigType.basic,
        '',
      );
      expect(cisco, contains('hostname SW1'));
      expect(cisco, contains('spanning-tree mode rapid-pvst'));
      expect(cisco, contains('vlan 10'));
      final router = netcfg.generateNetConfig(
        netcfg.NetDeviceKey.ciscoRouter,
        netcfg.NetConfigType.nat,
        'edge',
      );
      expect(router, contains('hostname edge'));
      expect(router, contains('ip nat inside source list NAT-INSIDE'));
      final huawei = netcfg.generateNetConfig(
        netcfg.NetDeviceKey.huaweiRouter,
        netcfg.NetConfigType.ospf,
        'hw',
      );
      expect(huawei, contains('sysname hw'));
      expect(huawei, contains('ospf 1 router-id 1.1.1.1'));
      final h3c = netcfg.generateNetConfig(
        netcfg.NetDeviceKey.h3cSwitch,
        netcfg.NetConfigType.vlan,
        'sw',
      );
      expect(h3c, contains('sysname sw'));
      expect(h3c, contains('port trunk permit vlan 10 20 99'));
      final acl = netcfg.generateNetConfig(
        netcfg.NetDeviceKey.huaweiSwitch,
        netcfg.NetConfigType.acl,
        'a',
      );
      expect(acl, contains('acl 3000'));
    });
  });

  group('SSH 密钥生成器', () {
    test('默认选项与文件名', () {
      expect(sshkey.kDefaultSshKeyOptions.kind, sshkey.SshKeyKind.ed25519);
      expect(sshkey.sshKeyFileName(sshkey.SshKeyKind.ed25519), 'id_ed25519');
      expect(sshkey.sshKeyFileName(sshkey.SshKeyKind.rsa), 'id_rsa');
      expect(sshkey.sshKeyFileName(sshkey.SshKeyKind.ecdsa), 'id_ecdsa');
      expect(
        sshkey.sshKeyFileName(
          sshkey.SshKeyKind.ecdsa,
          sshkey.SshEcdsaCurve.p384,
        ),
        'id_ecdsa_p384',
      );
      expect(sshkey.sshCryptoAvailable(), isTrue);
    });

    test('Ed25519 公钥推导符合 RFC 8032 向量', () {
      List<int> hex(String s) => <int>[
        for (var i = 0; i < s.length; i += 2)
          int.parse(s.substring(i, i + 2), radix: 16),
      ];
      String toHex(List<int> b) =>
          b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
      const seedHex =
          '9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60';
      const pubHex =
          'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a';
      final pub = sshkey.ed25519PublicKey(hex(seedHex));
      expect(toHex(pub), pubHex);
    });

    test('OpenSSH 私钥容器格式与指纹', () {
      final pubBlob = <int>[0, 0, 0, 11, ...'ssh-ed25519'.codeUnits];
      final pem = sshkey.buildOpenSshPrivateKey(
        pubBlob,
        'ssh-ed25519',
        <Uint8List>[Uint8List(4), Uint8List(8)],
        'me@host',
      );
      expect(pem.startsWith('-----BEGIN OPENSSH PRIVATE KEY-----\n'), isTrue);
      expect(
        pem.trimRight().endsWith('-----END OPENSSH PRIVATE KEY-----'),
        isTrue,
      );
      final raw = base64Decode(
        pem
            .replaceAll(RegExp(r'-----[^-]+-----'), '')
            .replaceAll(RegExp(r'\s+'), ''),
      );
      expect(String.fromCharCodes(raw.sublist(0, 15)), 'openssh-key-v1\u0000');
      final text = String.fromCharCodes(raw);
      expect(text, contains('ssh-ed25519'));
      expect(text, contains('me@host'));
      expect(text, isNot(contains('aes256-ctr')));
      final fp = sshkey.fingerprintOfBlob(<int>[1, 2, 3, 4]);
      expect(fp.startsWith('SHA256:'), isTrue);
      expect(fp, isNot(contains('=')));
    });

    test('生成密钥对', () async {
      final ed = await sshkey.generateSshKey(
        const sshkey.SshKeyOptions(comment: 'me@host'),
      );
      expect(ed.kind, sshkey.SshKeyKind.ed25519);
      expect(ed.keyType, 'ssh-ed25519');
      expect(ed.publicKey, startsWith('ssh-ed25519 '));
      expect(ed.publicKey, endsWith(' me@host'));
      expect(ed.privateKey, contains('BEGIN OPENSSH PRIVATE KEY'));
      expect(ed.fingerprint, startsWith('SHA256:'));
      expect(ed.bits, 256);
      final ec = await sshkey.generateSshKey(
        const sshkey.SshKeyOptions(
          kind: sshkey.SshKeyKind.ecdsa,
          ecdsaCurve: sshkey.SshEcdsaCurve.p256,
        ),
      );
      expect(ec.keyType, 'ecdsa-sha2-nistp256');
      expect(ec.bits, 256);
      expect(ec.publicKey, startsWith('ecdsa-sha2-nistp256 '));
      expect(ec.privateKey, contains('BEGIN OPENSSH PRIVATE KEY'));
      final rsa = await sshkey.generateSshKey(
        sshkey.sshKeyOptionsForAlgo(sshkey.SshKeyAlgo.rsa2048, 'ops@host'),
      );
      expect(rsa.kind, sshkey.SshKeyKind.rsa);
      expect(rsa.keyType, 'ssh-rsa');
      expect(rsa.bits, 2048);
      expect(rsa.publicKey, startsWith('ssh-rsa '));
      expect(rsa.publicKey, endsWith(' ops@host'));
      expect(rsa.fingerprint, startsWith('SHA256:'));
    });
  });
}
