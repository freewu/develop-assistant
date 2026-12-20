import 'package:develop_assistant/services/command_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// 数据源回归测试：内置数据库能打开，且关键查询路径都通。
///
/// 数据库由 `tool/fetch_commands.py` 生成，这里只校验结构与结果，不写死具体
/// 命令文案（重新抓取数据后测试仍应通过）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CommandStore store;

  setUpAll(() async {
    store = await CommandStore.instance();
  });

  tearDownAll(() => store.dispose());

  test('打开内置数据库并读出元信息', () {
    expect(store.totalSheets, greaterThan(50));
    expect(store.totalCommands, greaterThan(10000));
    expect(store.meta.source, contains('tool.geek.cab'));
    expect(store.meta.generatedAt, isNotEmpty);
  });

  test('领域与手册列表按领域过滤', () {
    final categories = store.categories();
    expect(categories, isNotEmpty);
    expect(categories.first.sheetCount, greaterThan(0));

    final all = store.cheatSheets();
    expect(all.length, store.totalSheets);

    final system = store.cheatSheets(categoryKey: 'system');
    expect(system, isNotEmpty);
    expect(system.every((sheet) => sheet.categoryKey == 'system'), isTrue);
  });

  test('详情页给出手册、分组、命令与出处', () {
    final sheet = store.cheatSheetBySlug('git-ops-commands');
    expect(sheet, isNotNull);
    expect(store.cheatSheetById(sheet!.id)?.slug, sheet.slug);

    final detail = store.detail(sheet.id);
    expect(detail, isNotNull);
    expect(detail!.groups, isNotEmpty);
    expect(detail.commandCount, greaterThan(100));
    expect(detail.about, isNotEmpty);
    expect(detail.groups.first.commands.first.command, isNotEmpty);
  });

  test('详情页内搜索只保留命中的命令', () {
    final sheet = store.cheatSheetBySlug('git-ops-commands')!;
    final detail = store.detail(sheet.id, query: 'fetch')!;
    expect(detail.groups, isNotEmpty);
    final commands = detail.groups.expand((group) => group.commands);
    expect(commands, isNotEmpty);
    expect(
      commands.every(
        (entry) =>
            entry.command.toLowerCase().contains('fetch') ||
            entry.description.toLowerCase().contains('fetch'),
      ),
      isTrue,
    );
  });

  test('补充抓取的 ADB 速查已并入「系统与 Shell」', () {
    // 站点分类页没有列这部速查，靠 fetch_commands.py 的 EXTRA_SHEETS 补进来。
    final sheet = store.cheatSheetBySlug('adb-commands');
    expect(sheet, isNotNull);
    expect(sheet!.icon, 'smartphone');
    expect(sheet.categoryKey, 'system');
    expect(sheet.commandCount, greaterThan(20));
    expect(sheet.groupCount, greaterThan(4));

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('Android Debug Bridge'));
    expect(
      detail.groups.any(
        (group) => group.commands.any((c) => c.command == 'adb devices'),
      ),
      isTrue,
    );
    // 分页里的后端命令也要在库里（首页只渲染前 10 条）。
    expect(
      store
          .search('adb shell pm list packages')
          .where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('部分手册在界面上使用简短名称', () {
    expect(store.cheatSheetBySlug('systemctl-commands')!.name, 'systemctl');
    expect(store.cheatSheetBySlug('adb-commands')!.name, 'adb');
    expect(store.cheatSheetBySlug('wireshark-filters')!.name, 'Wireshark');
  });

  test('自定义整理的 awk 速查已并入「文本处理与查找」', () {
    final sheet = store.cheatSheetBySlug('awk-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'awk');
    expect(sheet.categoryKey, 'text');
    expect(sheet.url, 'https://www.runoob.com/linux/linux-comm-awk.html');
    expect(sheet.commandCount, 94);
    expect(sheet.groupCount, 11);

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('Aho'));
    expect(
      detail.groups.any(
        (group) =>
            group.commands.any((c) => c.command.contains(r"print $1, $2")),
      ),
      isTrue,
    );
    expect(
      store.search(r"awk '{sum += $1}").where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('自定义整理的 grep 速查已并入「文本处理与查找」', () {
    final sheet = store.cheatSheetBySlug('grep-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'grep');
    expect(sheet.categoryKey, 'text');
    expect(sheet.url, 'https://wangchujiang.com/linux-command/c/grep.html');
    expect(sheet.commandCount, 68);
    expect(sheet.groupCount, 6);

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('global search regular expression'));
    expect(
      detail.groups.any(
        (group) => group.commands.any(
          (c) => c.command == 'grep "match_pattern" file_name',
        ),
      ),
      isTrue,
    );
    expect(
      store.search('grep -b -o "not"').where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('自定义整理的 supervisor 速查已并入「系统与 Shell」', () {
    final sheet = store.cheatSheetBySlug('supervisor-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'supervisor');
    expect(sheet.categoryKey, 'system');
    expect(sheet.url, 'https://my.oschina.net/u/9103348/blog/17985637');
    expect(sheet.commandCount, 51);
    expect(sheet.groupCount, 7);
    expect(sheet.icon, 'server-cog');

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('用 Python 开发'));
    expect(detail.recipes, isNotEmpty);
    expect(detail.faqs, isNotEmpty);
    expect(detail.highlights, isNotEmpty);
    expect(
      detail.groups.any(
        (group) => group.commands.any(
          (c) => c.command == 'sudo supervisorctl reread',
        ),
      ),
      isTrue,
    );
    expect(
      store.search('autorestart=unexpected').where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('自定义整理的 tc 速查已并入「系统与 Shell」', () {
    final sheet = store.cheatSheetBySlug('tc-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'tc');
    expect(sheet.categoryKey, 'system');
    expect(sheet.url, 'https://juejin.cn/post/7592548677743935534');
    expect(sheet.commandCount, 127);
    expect(sheet.groupCount, 11);
    expect(sheet.icon, 'router');

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('Traffic Control'));
    expect(detail.recipes, isNotEmpty);
    expect(detail.faqs, isNotEmpty);
    expect(detail.highlights, isNotEmpty);
    expect(
      detail.groups.any(
        (group) => group.commands.any(
          (c) => c.command == 'tc qdisc add dev eth0 root handle 1: htb default 30',
        ),
      ),
      isTrue,
    );
    expect(
      store
          .search('tc qdisc add dev eth0 root handle 1: htb default 999')
          .where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('自定义整理的 nc 速查已并入「网络诊断与抓包」', () {
    final sheet = store.cheatSheetBySlug('nc-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'nc');
    expect(sheet.categoryKey, 'netdiag');
    expect(sheet.url, 'https://www.cnblogs.com/zha0gongz1/p/12230026.html');
    expect(sheet.commandCount, 125);
    expect(sheet.groupCount, 11);
    expect(sheet.icon, 'plug');

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('Netcat'));
    expect(detail.recipes, isNotEmpty);
    expect(detail.faqs, isNotEmpty);
    expect(detail.highlights, isNotEmpty);
    expect(
      detail.groups.any(
        (group) => group.commands.any(
          (c) => c.command == 'nc -v -z 96.44.174.9 80-1024',
        ),
      ),
      isTrue,
    );
    expect(
      store
          .search('nc -lvnp 4444')
          .where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('自定义整理的 Linux 性能速查已并入「系统与 Shell」', () {
    final sheet = store.cheatSheetBySlug('linux-perf-commands');
    expect(sheet, isNotNull);
    expect(sheet!.name, 'Linux 性能');
    expect(sheet.categoryKey, 'system');
    expect(sheet.url, 'https://zhuanlan.zhihu.com/p/358956587');
    expect(sheet.commandCount, 251);
    expect(sheet.groupCount, 12);
    expect(sheet.icon, 'circle-gauge');

    final detail = store.detail(sheet.id)!;
    expect(detail.about, contains('性能'));
    expect(detail.recipes, isNotEmpty);
    expect(detail.faqs, isNotEmpty);
    expect(detail.highlights, isNotEmpty);
    expect(
      detail.groups.any(
        (group) => group.commands.any((c) => c.command == 'mpstat -P ALL 1'),
      ),
      isTrue,
    );
    expect(
      store
          .search('perf record -F 99 -a -g -- sleep 30')
          .where((hit) => hit.sheetId == sheet.id),
      isNotEmpty,
    );
  });

  test('按名称搜索命令集', () {
    final sheets = store.searchSheets('git');
    expect(sheets, isNotEmpty);
    expect(sheets.any((sheet) => sheet.slug == 'git-ops-commands'), isTrue);
    expect(sheets.every((sheet) => sheet.name.contains('Git')), isTrue);
    expect(store.searchSheets('zzz-no-such-command'), isEmpty);
    // 通配符同样按字面量处理。
    expect(store.searchSheets('%'), isEmpty);
  });

  test('全局搜索跨手册并带上出处', () {
    final hits = store.search('docker ps');
    expect(hits, isNotEmpty);
    expect(hits.first.command, contains('docker'));
    expect(hits.first.sheetName, isNotNull);
    expect(hits.first.groupName, isNotNull);
  });

  test('搜索里的通配符按字面量处理', () {
    // `%` / `_` 是 LIKE 的通配符；不转义的话它们会匹配全部命令。
    expect(store.search('%').length, lessThan(store.totalCommands ~/ 4));
    expect(store.search('_').length, lessThan(store.totalCommands ~/ 2));
    expect(store.search('zzz-no-such-command'), isEmpty);
  });
}
