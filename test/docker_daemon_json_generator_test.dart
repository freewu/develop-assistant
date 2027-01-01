import 'package:develop_assistant/ui/tools/ops/docker_daemon_json_generator/docker_daemon_json_generator_core.dart';
import 'package:flutter_test/flutter_test.dart';

DockerDaemonInput _cfg(DockerDaemonInput Function(DockerDaemonInput) patch) =>
    patch(kDefaultDockerDaemonInput);

String _err(DockerDaemonInput inp) => validateDockerDaemon(inp).join(' | ');

DockerDaemonInput _preset(int index) => kDockerDaemonPresets[index].patch;

void main() {
  group('DockerDaemonJsonGenerator 解析与校验', () {
    test('行与词元解析', () {
      expect(parseLines(' https://a.com \n\n https://b.com '), <String>[
        'https://a.com',
        'https://b.com',
      ]);
      expect(parseTokens('223.5.5.5, 119.29.29.29 8.8.8.8'), <String>[
        '223.5.5.5',
        '119.29.29.29',
        '8.8.8.8',
      ]);
      expect(
        parseUlimit('65535:65535'),
        const Ulimit(soft: 65535, hard: 65535),
      );
      expect(parseUlimit('1024'), const Ulimit(soft: 1024, hard: 1024));
      expect(parseUlimit('200:100'), isNull);
    });

    test('CIDR 解析与包含关系', () {
      final parsed = parseCidr('172.17.0.1/16')!;
      expect(parsed.prefix, 16);
      expect(parsed.start, parseCidr('172.17.0.0/16')!.start);
      expect(parseCidr('10.20.0.0/33'), isNull);
      expect(parseCidr('bad'), isNull);
      expect(cidrContains('172.17.0.1/16', '172.17.0.0/16'), isTrue);
      expect(cidrContains('172.17.0.1/16', '172.17.1.0/24'), isTrue);
      expect(cidrContains('172.17.0.1/16', '172.18.0.0/16'), isFalse);
      expect(parseLines(''), isEmpty);
    });

    test('默认输入校验通过', () {
      expect(validateDockerDaemon(kDefaultDockerDaemonInput), isEmpty);
    });

    test('数据目录与日志校验', () {
      expect(
        _err(_cfg((c) => c.copyWith(dataRoot: ''))),
        contains('数据目录（data-root）不能为空'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(dataRoot: 'var/lib/docker'))),
        contains('必须是绝对路径'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(dataRoot: '/var/lib/ docker'))),
        contains('不能包含空白字符'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(maxSize: '100'))),
        contains('max-size 格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(maxFile: '0'))),
        contains('max-file 必须为正整数'),
      );
      expect(
        validateDockerDaemon(
          _cfg(
            (c) => c.copyWith(logDriver: LogDriver.journald, maxSize: 'bad'),
          ),
        ),
        isEmpty,
      );
    });

    test('网桥与地址池校验', () {
      expect(
        _err(_cfg((c) => c.copyWith(bip: '172.17.0.1'))),
        contains('bip）格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(fixedCidr: 'bad'))),
        contains('fixed-cidr）格式无效'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(bip: '172.17.0.1/16', fixedCidr: '172.18.0.0/16'),
          ),
        ),
        contains('fixed-cidr 必须包含在 bip'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(bip: '172.17.0.1/16', fixedCidr: '172.17.0.0/16'),
          ),
        ),
        '',
      );
      expect(
        _err(
          _cfg((c) => c.copyWith(disableBridge: true, bip: '172.17.0.1/16')),
        ),
        contains('不能再配置 bip 与 fixed-cidr'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(addressPoolBase: 'bad'))),
        contains('默认地址池 base 格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(addressPoolBase: '10.20.0.0/16'))),
        contains('需同时填写子网大小 size'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(
              addressPoolBase: '10.20.0.0/16',
              addressPoolSize: '12',
            ),
          ),
        ),
        contains('16 到 32 之间的整数'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(
              addressPoolBase: '10.20.0.0/24',
              addressPoolSize: '20',
            ),
          ),
        ),
        contains('不能小于 base 的前缀长度'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(
              bip: '10.20.0.1/16',
              addressPoolBase: '10.20.0.0/16',
              addressPoolSize: '24',
            ),
          ),
        ),
        contains('网段重叠'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(addressPoolSize: '24'))),
        contains('需先填写 base 网段'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(
              addressPoolBase: '10.20.0.0/16',
              addressPoolSize: '24',
            ),
          ),
        ),
        '',
      );
    });

    test('镜像源、DNS 与资源限制校验', () {
      expect(
        _err(_cfg((c) => c.copyWith(registryMirrors: 'docker.m.daocloud.io'))),
        contains('必须以 http:// 或 https:// 开头'),
      );
      expect(
        _err(
          _cfg(
            (c) => c.copyWith(registryMirrors: 'https://a.com\nhttps://b.com'),
          ),
        ),
        '',
      );
      expect(
        _err(_cfg((c) => c.copyWith(insecureRegistries: 'http://reg:5000'))),
        contains('不安全仓库格式无效'),
      );
      expect(
        _err(
          _cfg(
            (c) =>
                c.copyWith(insecureRegistries: 'reg.internal:5000\n10.0.0.0/8'),
          ),
        ),
        '',
      );
      expect(
        _err(_cfg((c) => c.copyWith(dns: '223.5.5.5, 300.1.1.1'))),
        contains('DNS 服务器格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(dnsSearch: 'bad/domain'))),
        contains('DNS 搜索域格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(maxConcurrentDownloads: '0'))),
        contains('最大并发下载必须为正整数'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(maxConcurrentUploads: 'abc'))),
        contains('最大并发上传必须为正整数'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(metricsAddr: '127.0.0.1'))),
        contains('metrics-addr 格式无效'),
      );
      expect(_err(_cfg((c) => c.copyWith(metricsAddr: '127.0.0.1:9323'))), '');
    });

    test('default-ulimits 校验', () {
      expect(
        _err(_cfg((c) => c.copyWith(enableUlimits: true, ulimits: ''))),
        contains('default-ulimits 的值不能为空'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(enableUlimits: true, ulimits: 'a:b'))),
        contains('default-ulimits 格式无效'),
      );
      expect(
        _err(_cfg((c) => c.copyWith(enableUlimits: true, ulimits: '100:50'))),
        contains('Soft 不能大于 Hard'),
      );
      expect(
        _err(
          _cfg((c) => c.copyWith(enableUlimits: true, ulimits: '65535:65535')),
        ),
        '',
      );
    });
  });

  group('DockerDaemonJsonGenerator 配置与命令生成', () {
    test('默认输入输出与原站默认结果一致', () {
      final out = buildDaemonJson(kDefaultDockerDaemonInput);
      expect(
        out,
        <String>[
          '{',
          '  "data-root": "/var/lib/docker",',
          '  "storage-driver": "overlay2",',
          '  "log-driver": "json-file",',
          '  "log-opts": {',
          '    "max-size": "100m",',
          '    "max-file": "3"',
          '  },',
          '  "live-restore": true',
          '}',
        ].join('\n'),
      );
    });

    test('切换参数后配置变化', () {
      final out = buildDaemonConfig(
        _cfg(
          (c) => c.copyWith(
            storageDriver: StorageDriver.btrfs,
            cgroupDriver: CgroupDriver.systemd,
            logDriver: LogDriver.local,
          ),
        ),
      );
      expect(out['storage-driver'], 'btrfs');
      expect(out['exec-opts'], <String>['native.cgroupdriver=systemd']);
      expect(out['log-driver'], 'local');

      final journald = buildDaemonConfig(
        _cfg(
          (c) => c.copyWith(
            logDriver: LogDriver.journald,
            maxSize: '100m',
            maxFile: '3',
          ),
        ),
      );
      expect(journald['log-opts'], isNull);

      final noRotation = buildDaemonConfig(
        _cfg((c) => c.copyWith(maxSize: '', maxFile: '')),
      );
      expect(noRotation['log-opts'], isNull);

      final noLive = buildDaemonConfig(
        _cfg((c) => c.copyWith(liveRestore: false)),
      );
      expect(noLive['live-restore'], isNull);

      final net = buildDaemonConfig(
        _cfg(
          (c) => c.copyWith(
            bip: '172.30.0.1/16',
            fixedCidr: '172.30.0.0/16',
            disableBridge: false,
            iptables: false,
            ipForward: false,
            ipMasq: false,
            userlandProxy: false,
            addressPoolBase: '10.30.0.0/16',
            addressPoolSize: '24',
            registryMirrors: 'https://mirror.example.com',
            insecureRegistries: 'reg.internal:5000\n10.0.0.0/8',
            dns: '1.1.1.1, 8.8.8.8',
            dnsSearch: 'example.internal',
            maxConcurrentDownloads: '5',
            maxConcurrentUploads: '6',
            metricsAddr: '127.0.0.1:9323',
            noNewPrivileges: true,
            enableUlimits: true,
            ulimits: '65535:65535',
            experimental: true,
          ),
        ),
      );
      expect(net['bip'], '172.30.0.1/16');
      expect(net['fixed-cidr'], '172.30.0.0/16');
      expect(net['default-address-pools'], <Map<String, Object?>>[
        <String, Object?>{'base': '10.30.0.0/16', 'size': 24},
      ]);
      expect(net['iptables'], false);
      expect(net['ip-forward'], false);
      expect(net['ip-masq'], false);
      expect(net['userland-proxy'], false);
      expect(net['registry-mirrors'], <String>['https://mirror.example.com']);
      expect(net['insecure-registries'], <String>[
        'reg.internal:5000',
        '10.0.0.0/8',
      ]);
      expect(net['dns'], <String>['1.1.1.1', '8.8.8.8']);
      expect(net['dns-search'], <String>['example.internal']);
      expect(net['max-concurrent-downloads'], 5);
      expect(net['max-concurrent-uploads'], 6);
      expect(net['metrics-addr'], '127.0.0.1:9323');
      expect(net['no-new-privileges'], true);
      expect(net['default-ulimits'], <String, Object?>{
        'nofile': <String, Object?>{
          'Name': 'nofile',
          'Hard': 65535,
          'Soft': 65535,
        },
      });
      expect(net['experimental'], true);
    });

    test('五套预设的配置差异与合法性', () {
      expect(kDockerDaemonPresets.length, 5);
      for (final p in kDockerDaemonPresets) {
        expect(validateDockerDaemon(p.patch), isEmpty);
      }
      final logrotate = buildDaemonConfig(_preset(1));
      expect((logrotate['log-opts'] as Map<String, String>)['max-file'], '5');

      final k8s = buildDaemonConfig(_preset(2));
      expect(k8s['exec-opts'], <String>['native.cgroupdriver=systemd']);
      expect(k8s['userland-proxy'], false);
      expect(k8s['default-address-pools'], <Map<String, Object?>>[
        <String, Object?>{'base': '10.20.0.0/16', 'size': 24},
      ]);

      final mirror = buildDaemonJson(_preset(3));
      expect(mirror, contains('"registry-mirrors"'));
      expect(mirror, contains('https://docker.m.daocloud.io'));

      final sec = buildDaemonConfig(_preset(4));
      expect(sec['log-driver'], 'local');
      expect(sec['no-new-privileges'], true);
      expect(sec['metrics-addr'], '127.0.0.1:9323');
      expect(sec['experimental'], true);
    });

    test('部署与排查命令', () {
      final dep = buildDaemonDeployCommands(kDefaultDockerDaemonInput);
      expect(
        dep,
        contains('sudo cp /etc/docker/daemon.json /etc/docker/daemon.json.bak'),
      );
      expect(
        dep,
        contains(
          'sudo dockerd --validate --config-file /etc/docker/daemon.json',
        ),
      );
      expect(dep, contains('无需迁移数据目录'));
      expect(
        dep,
        contains(
          'sudo systemctl daemon-reload && sudo systemctl restart docker',
        ),
      );
      expect(dep, contains('docker info --format'));
      expect(
        dep,
        contains('cp /etc/docker/daemon.json.bak /etc/docker/daemon.json'),
      );

      final moved = buildDaemonDeployCommands(
        _cfg((c) => c.copyWith(dataRoot: '/data/docker')),
      );
      expect(moved, contains('sudo rsync -aP /var/lib/docker/ /data/docker/'));

      final chk = buildDaemonCheckCommands(
        _cfg((c) => c.copyWith(dataRoot: '/data/docker')),
      );
      expect(chk, contains('sudo du -sh /data/docker'));
      expect(
        chk,
        contains('grep -R "ExecStart" /etc/systemd/system/docker.service.d/'),
      );
      expect(chk, contains('journalctl -u docker -n 100 --no-pager'));
      expect(
        buildDaemonCheckCommands(),
        contains('sudo du -sh /var/lib/docker'),
      );
    });
  });

  group('DockerDaemonJsonGenerator 风险检查', () {
    test('默认输入仅低风险', () {
      final risks = checkDockerRisks(kDefaultDockerDaemonInput);
      expect(risks.every((x) => x.level == RiskLevel.low), isTrue);
      expect(risks.any((x) => x.text.contains('live-restore')), isTrue);
      expect(overallDockerRisk(risks), RiskLevel.low);
    });

    test('高风险与中风险项', () {
      final noProxy = checkDockerRisks(
        _cfg((c) => c.copyWith(iptables: false, userlandProxy: false)),
      );
      expect(
        noProxy.any(
          (x) =>
              x.level == RiskLevel.high &&
              x.text.contains('同时关闭 iptables 与 userland-proxy'),
        ),
        isTrue,
      );
      expect(overallDockerRisk(noProxy), RiskLevel.high);

      final none = checkDockerRisks(
        _cfg((c) => c.copyWith(logDriver: LogDriver.none)),
      );
      expect(
        none.any(
          (x) => x.level == RiskLevel.high && x.text.contains('日志驱动 none'),
        ),
        isTrue,
      );

      final ipt = checkDockerRisks(_cfg((c) => c.copyWith(iptables: false)));
      expect(
        ipt.any(
          (x) => x.level == RiskLevel.medium && x.text.contains('关闭 iptables'),
        ),
        isTrue,
      );

      final vfs = checkDockerRisks(
        _cfg((c) => c.copyWith(storageDriver: StorageDriver.vfs)),
      );
      expect(
        vfs.any((x) => x.level == RiskLevel.medium && x.text.contains('vfs')),
        isTrue,
      );

      final noRot = checkDockerRisks(_cfg((c) => c.copyWith(maxFile: '')));
      expect(
        noRot.any(
          (x) => x.level == RiskLevel.medium && x.text.contains('未完整配置日志轮转'),
        ),
        isTrue,
      );

      final moved = checkDockerRisks(
        _cfg((c) => c.copyWith(dataRoot: '/data/docker')),
      );
      expect(
        moved.any(
          (x) =>
              x.level == RiskLevel.medium && x.vars?['path'] == '/data/docker',
        ),
        isTrue,
      );

      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(disableBridge: true)))
            .any((x) => x.text.contains('bridge: none')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(ipForward: false)))
            .any((x) => x.text.contains('关闭 ip-forward')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(ipMasq: false)))
            .any((x) => x.text.contains('关闭 ip-masq')),
        isTrue,
      );
      expect(
        checkDockerRisks(
          _cfg((c) => c.copyWith(registryMirrors: 'http://mirror.example.com')),
        ).any((x) => x.level == RiskLevel.medium && x.text.contains('明文')),
        isTrue,
      );
      expect(
        checkDockerRisks(
          _cfg((c) => c.copyWith(insecureRegistries: 'reg.internal:5000')),
        ).any(
          (x) =>
              x.level == RiskLevel.medium &&
              x.text.contains('insecure-registries'),
        ),
        isTrue,
      );
      expect(
        checkDockerRisks(
          _cfg((c) => c.copyWith(metricsAddr: '0.0.0.0:9323')),
        ).any((x) => x.level == RiskLevel.medium && x.text.contains('非回环地址')),
        isTrue,
      );
      expect(
        checkDockerRisks(
          _cfg((c) => c.copyWith(cgroupDriver: CgroupDriver.cgroupfs)),
        ).any((x) => x.text.contains('cgroupfs')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(logDriver: LogDriver.journald)))
            .any((x) => x.text.contains('不写入本地文件')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(noNewPrivileges: true)))
            .any((x) => x.text.contains('no-new-privileges')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(enableUlimits: true)))
            .any((x) => x.text.contains('default-ulimits')),
        isTrue,
      );
      expect(
        checkDockerRisks(_cfg((c) => c.copyWith(experimental: true)))
            .any((x) => x.text.contains('experimental')),
        isTrue,
      );
      expect(
        checkDockerRisks(
          _cfg((c) => c.copyWith(metricsAddr: '127.0.0.1:9323')),
        ).any(
          (x) =>
              x.level == RiskLevel.low && x.text.contains('已开启 metrics-addr'),
        ),
        isTrue,
      );
      expect(overallDockerRisk(const <DockerRisk>[]), RiskLevel.low);
    });
  });
}
