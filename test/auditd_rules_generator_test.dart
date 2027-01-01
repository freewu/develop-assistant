import 'package:flutter_test/flutter_test.dart';

import 'package:develop_assistant/ui/tools/ops/auditd_rules_generator/auditd_rules_generator_core.dart';

AuditInput cfg([AuditInputPatch patch = const AuditInputPatch()]) =>
    patch.apply(kDefaultAuditInput);

int countLines(String s, String prefix) =>
    s.split('\n').where((l) => l.startsWith(prefix)).length;

AuditInput byPresetKey(String key) {
  final preset = kAuditPresets.firstWhere((p) => p.key == key);
  return preset.patch.apply(kDefaultAuditInput);
}

void main() {
  group('AuditdRulesGenerator 纯逻辑', () {
    test('默认输入生成与原站一致的规则头部与全局控制', () {
      final out = buildAuditRules(kDefaultAuditInput);
      expect(out, contains('# /etc/audit/rules.d/audit.rules'));
      expect(out, contains('# 由 GeekIt 极客在线工具箱「auditd 审计规则生成器」生成'));
      expect(out, contains('# 架构：x86_64（b64 + b32 兼容）'));
      expect(out, contains('# 加载：sudo augenrules --load && sudo auditctl -l'));
      expect(out, contains('# 注意：watch 与 path 规则引用的路径必须真实存在，否则加载会失败'));
      expect(
        out,
        contains(
          '-D\n-b 8192\n-f 1\n-r 0\n--backlog_wait_time 60000\n--loginuid-immutable',
        ),
      );
      expect(countLines(out, '-w '), 17);
      expect(out, contains('-w /etc/passwd -p wa -k identity'));
      expect(out, contains('-w /etc/audit/rules.d/ -p wa -k auditd'));
      expect(out, isNot(contains('/var/log/lastlog')));
      expect(
        out,
        contains(
          '-a always,exit -F arch=b64 -S adjtimex -S settimeofday -S clock_settime -k time-change',
        ),
      );
      expect(
        out,
        contains(
          '-a always,exit -F arch=b32 -S mount -S umount2 -F auid>=1000 -F auid!=4294967295 -k mount',
        ),
      );
      expect(
        out,
        contains(
          '-a always,exit -F path=/usr/bin/sudo -F perm=x -F auid>=1000 -F auid!=4294967295 -k privileged',
        ),
      );
      expect(countLines(out, '-a always,exit -F path='), 19);
      expect(out, isNot(contains('-S ptrace')));
      expect(out, isNot(contains('-e 2')));
    });

    test('默认校验为 0 错误 1 警告', () {
      final issues = validateAuditInput(kDefaultAuditInput);
      expect(
        issues.where((x) => x.level == IssueLevel.error).toList(),
        hasLength(0),
      );
      expect(
        issues.where((x) => x.level == IssueLevel.warning).toList(),
        hasLength(1),
      );
      expect(issues[0].text, contains('特权命令执行规则通过 path + perm=x 监控'));
    });

    test('场景预设计数与输出随预设变化', () {
      final compliance = byPresetKey('compliance');
      expect(compliance.watchIds, hasLength(20));
      expect(compliance.syscallIds, hasLength(9));
      final out = buildAuditRules(compliance);
      expect(out, contains('-b 32768'));
      expect(out.endsWith('-e 2'), isTrue);
      expect(out, contains('-S ptrace -S unshare -S setns'));
      expect(
        validateAuditInput(
          compliance,
        ).any((x) => x.level == IssueLevel.warning && x.text.contains('-e 2')),
        isTrue,
      );

      final minimal = byPresetKey('minimal');
      expect(minimal.watchIds, hasLength(6));
      expect(minimal.syscallIds, <String>['identity']);
      final minOut = buildAuditRules(minimal);
      expect(countLines(minOut, '-w '), 6);
      expect(minOut, isNot(contains('-k privileged')));
      expect(minOut, isNot(contains('-k time-change')));

      final container = byPresetKey('container');
      expect(container.watchIds, hasLength(21));
      expect(
        buildAuditRules(container),
        contains('-w /var/run/docker.sock -p wa -k container'),
      );
    });

    test('架构切换与关闭开关', () {
      final b64 = buildAuditRules(
        cfg(
          const AuditInputPatch(
            arch: AuditArch.x86_64B64,
            clearRules: false,
            loginuidImmutable: false,
          ),
        ),
      );
      expect(b64, contains('# 架构：x86_64（仅 b64）'));
      expect(b64, isNot(contains('arch=b32')));
      expect(b64, isNot(contains('\n-D\n')));
      expect(b64, isNot(contains('--loginuid-immutable')));
      expect(b64, contains('arch=b64'));
      final arm = buildAuditRules(
        cfg(const AuditInputPatch(arch: AuditArch.aarch64)),
      );
      expect(arm, contains('# 架构：aarch64 / arm64（仅 b64）'));
    });

    test('自定义 watch、自定义规则与顺序', () {
      final inp = cfg(
        const AuditInputPatch(
          customWatches: <CustomWatch>[
            CustomWatch(path: '/etc/myapp/', perm: 'wa', key: 'myapp'),
          ],
          customRules: '# my rule\n-w /etc/myapp/conf -p wa -k myapp',
          lockRules: true,
        ),
      );
      final out = buildAuditRules(inp);
      expect(out, contains('-w /etc/myapp/ -p wa -k myapp'));
      expect(
        out,
        contains(
          '# ===== 自定义规则 =====\n# my rule\n-w /etc/myapp/conf -p wa -k myapp\n-e 2',
        ),
      );
      expect(out.endsWith('-e 2'), isTrue);
    });

    test('校验错误分支', () {
      expect(
        validateAuditInput(cfg(const AuditInputPatch(backlog: 0))).any(
          (x) => x.level == IssueLevel.error && x.text.contains('64 到 4194304'),
        ),
        isTrue,
      );
      expect(
        validateAuditInput(cfg(const AuditInputPatch(failureMode: 9)))
            .any((x) => x.text.contains('只能为 0、1 或 2')),
        isTrue,
      );
      expect(
        validateAuditInput(cfg(const AuditInputPatch(rateLimit: -1)))
            .any((x) => x.text.contains('0 到 10000')),
        isTrue,
      );
      expect(
        validateAuditInput(cfg(const AuditInputPatch(backlogWait: -5)))
            .any((x) => x.text.contains('等待时间')),
        isTrue,
      );
      final badWatch = validateAuditInput(
        cfg(
          const AuditInputPatch(
            customWatches: <CustomWatch>[
              CustomWatch(path: '', perm: 'wa', key: 'x'),
              CustomWatch(path: 'relative/path', perm: 'wa', key: 'x'),
              CustomWatch(path: '/etc/passwd', perm: 'wa', key: 'x'),
              CustomWatch(path: '/etc/ok', perm: 'zz', key: 'bad key'),
            ],
          ),
        ),
      );
      final texts = badWatch
          .where((x) => x.level == IssueLevel.error)
          .map((x) => x.text)
          .join(' | ');
      expect(texts, contains('路径不能为空'));
      expect(texts, contains('必须以 / 开头'));
      expect(texts, contains('watch 路径重复'));
      expect(texts, contains('权限无效'));
      expect(texts, contains('key 无效'));

      final badRules = validateAuditInput(
        cfg(const AuditInputPatch(customRules: '-D\n-e 2\n-D\nfoo bar')),
      );
      final rt = badRules
          .where((x) => x.level == IssueLevel.error)
          .map((x) => x.text)
          .join(' | ');
      expect(rt, contains('不要重复添加 -D 或 -e 2'));
      expect(rt, contains('仅支持 -w、-a、-A、-W'));

      final badPriv = validateAuditInput(
        cfg(
          const AuditInputPatch(
            privilegedPaths:
                'relative\n/usr/bin/sudo\n/usr/bin/sudo\n/usr/bin/bad path',
          ),
        ),
      );
      final pt = badPriv
          .where((x) => x.level == IssueLevel.error)
          .map((x) => x.text)
          .join(' | ');
      expect(pt, contains('必须是绝对路径'));
      expect(pt, contains('特权命令路径重复'));

      final emptyPriv = validateAuditInput(
        cfg(const AuditInputPatch(privilegedPaths: '')),
      );
      expect(
        emptyPriv.any(
          (x) => x.level == IssueLevel.warning && x.text.contains('路径列表为空'),
        ),
        isTrue,
      );
      final noRules = validateAuditInput(
        cfg(
          const AuditInputPatch(
            watchIds: <String>[],
            syscallIds: <String>[],
            customWatches: <CustomWatch>[],
          ),
        ),
      );
      expect(noRules.any((x) => x.text.contains('未选择任何 watch')), isTrue);
      expect(noRules.any((x) => x.text.contains('未选择任何系统调用')), isTrue);
    });

    test('路径解析与部署/查询命令', () {
      final parsed = parsePrivilegedPaths(
        '/usr/bin/sudo\n\n# c\n/usr/bin/su\n/usr/bin/sudo\nbad',
      );
      expect(parsed.paths, <String>['/usr/bin/sudo', '/usr/bin/su']);
      expect(parsed.dup, <String>['/usr/bin/sudo']);
      expect(parsed.invalid, <String>['bad']);

      final deploy = buildDeployCommands(kDefaultAuditInput);
      expect(deploy, contains('for p in /etc/passwd'));
      expect(deploy, contains('/usr/bin/sudo'));
      expect(deploy, contains('sudo augenrules --load'));
      expect(deploy, contains('sudo auditctl -l'));
      expect(
        buildDeployCommands(cfg(const AuditInputPatch(lockRules: true))),
        contains('已启用 -e 2 锁定规则'),
      );

      final query = buildQueryCommands(kDefaultAuditInput);
      expect(query, contains('sudo ausearch -k privileged'));
      expect(query, contains('sudo ausearch -k identity'));
      expect(query, contains('sudo aureport -l --failed --summary'));
      expect(
        buildQueryCommands(
          cfg(
            const AuditInputPatch(
              watchIds: <String>[],
              syscallIds: <String>[],
              customWatches: <CustomWatch>[],
            ),
          ),
        ),
        isNot(contains('privileged')),
      );
    });

    test('风险检查与说明条目', () {
      final risks = checkAuditRisks(kDefaultAuditInput);
      expect(risks.length, 1);
      expect(risks[0].level, RiskLevel.low);
      expect(overallAuditRisk(risks), RiskLevel.low);
      final high = checkAuditRisks(
        cfg(
          const AuditInputPatch(
            failureMode: 2,
            clearRules: false,
            rateLimit: 100,
          ),
        ),
      );
      expect(overallAuditRisk(high), RiskLevel.high);
      expect(high.any((x) => x.text.contains('失败模式 2')), isTrue);
      expect(high.any((x) => x.text.contains('-D')), isTrue);
      expect(high.any((x) => x.text.contains('速率限制')), isTrue);
      expect(kAuditNotes.length, greaterThanOrEqualTo(5));
      expect(kAuditNotes.join(' '), contains('augenrules --load'));
    });
  });
}
