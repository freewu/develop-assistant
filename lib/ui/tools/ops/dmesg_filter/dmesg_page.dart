import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'dmesg_core.dart';
import 'dmesg_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '关键字分组': <String>[
    '關鍵字分組',
    'Keyword groups',
    'キーワードグループ',
    'Grupos de palabras clave',
  ],
  '个关键字': <String>['個關鍵字', 'keywords', 'キーワード', 'palabras clave'],
  '全部选中': <String>['全部選取', 'Select all', 'すべて選択', 'Seleccionar todo'],
  '全部取消': <String>['全部取消', 'Select none', 'すべて解除', 'Deseleccionar todo'],
  '内存与 OOM': <String>['記憶體與 OOM', 'Memory & OOM', 'メモリと OOM', 'Memoria y OOM'],
  '进程被内核杀掉、内存不足': <String>[
    '行程被核心終止、記憶體不足',
    'Processes killed by kernel, out of memory',
    'カーネルに殺されたプロセス、メモリ不足',
    'Procesos matados por el núcleo, falta de memoria',
  ],
  '磁盘与 IO 错误': <String>[
    '磁碟與 IO 錯誤',
    'Disk & IO errors',
    'ディスクと I/O エラー',
    'Errores de disco y E/S',
  ],
  '扇区错误、文件系统损坏、控制器超时': <String>[
    '磁區錯誤、檔案系統損壞、控制器逾時',
    'Sector errors, filesystem corruption, controller timeouts',
    'セクターエラー、ファイルシステム破損、コントローラタイムアウト',
    'Errores de sector, corrupción de FS, timeouts del controlador',
  ],
  '网络链路': <String>['網路鏈路', 'Network links', 'ネットワークリンク', 'Enlaces de red'],
  '网卡 up/down、链路抖动、bond 切换': <String>[
    '網卡 up/down、鏈路抖動、bond 切換',
    'NIC up/down, link flaps, bond failover',
    'NIC の up/down、リンク変動、bond 切り替え',
    'NIC up/down, fluctuación de enlace, conmutación bond',
  ],
  '内核异常与调用栈': <String>[
    '核心異常與呼叫堆疊',
    'Kernel exceptions & call traces',
    'カーネル例外と呼び出しトレース',
    'Excepciones del núcleo y trazas',
  ],
  'BUG、Oops、panic、WARNING': <String>[
    'BUG、Oops、panic、WARNING',
    'BUG, Oops, panic, WARNING',
    'BUG、Oops、panic、WARNING',
    'BUG, Oops, panic, WARNING',
  ],
  '硬件与温度': <String>[
    '硬體與溫度',
    'Hardware & thermal',
    'ハードウェアと温度',
    'Hardware y temperatura',
  ],
  'MCE、EDAC 纠错、温度告警、CPU 降频': <String>[
    'MCE、EDAC 糾錯、溫度告警、CPU 降頻',
    'MCE, EDAC errors, thermal warnings, CPU throttling',
    'MCE、EDAC 訂正、温度警告、CPU スロットリング',
    'MCE, errores EDAC, avisos térmicos, limitación de CPU',
  ],
  '驱动与固件': <String>[
    '驅動與韌體',
    'Drivers & firmware',
    'ドライバとファームウェア',
    'Controladores y firmware',
  ],
  '固件加载失败、未知设备、模块告警': <String>[
    '韌體載入失敗、未知裝置、模組告警',
    'Firmware load failures, unknown devices, module warnings',
    'ファームウェア読み込み失敗、不明なデバイス、モジュール警告',
    'Fallos de carga de firmware, dispositivos desconocidos, avisos de módulo',
  ],
  'USB 与热插拔': <String>[
    'USB 與熱插拔',
    'USB & hotplug',
    'USB とホットプラグ',
    'USB y conexión en caliente',
  ],
  'USB 反复重连、设备识别异常': <String>[
    'USB 反覆重連、裝置識別異常',
    'USB reconnect loops, device recognition errors',
    'USB の再接続ループ、デバイス認識エラー',
    'Bucles de reconexión USB, errores de reconocimiento',
  ],
  '自定义关键字（换行或逗号分隔，配合「正则」可写捕获模式）': <String>[
    '自訂關鍵字（換行或逗號分隔，搭配「正規表示式」可寫捕獲模式）',
    'Custom keywords (newline or comma separated; enable Regex for capture patterns)',
    'カスタムキーワード（改行またはカンマ区切り、正規表現モードでパターン可）',
    'Palabras clave personalizadas (separadas por líneas o comas; usa Regex para patrones)',
  ],
  '例如：eth0|enp3s0 或 nvme0n1': <String>[
    '例如：eth0|enp3s0 或 nvme0n1',
    'e.g. eth0|enp3s0 or nvme0n1',
    '例: eth0|enp3s0 または nvme0n1',
    'p. ej. eth0|enp3s0 o nvme0n1',
  ],
  '正则模式': <String>['正規表示式模式', 'Regex mode', '正規表現モード', 'Modo regex'],
  '相同内容去重': <String>[
    '相同內容去重',
    'Deduplicate identical lines',
    '同一内容を重複排除',
    'Eliminar líneas idénticas',
  ],
  '全部级别': <String>['全部層級', 'All levels', 'すべてのレベル', 'Todos los niveles'],
  'warn 及以上': <String>[
    'warn 及以上',
    'warn and above',
    'warn 以上',
    'warn y superiores',
  ],
  'err 及以上': <String>['err 及以上', 'err and above', 'err 以上', 'err y superiores'],
  '日志内容': <String>['日誌內容', 'Log content', 'ログ内容', 'Contenido del registro'],
  '填入示例': <String>['填入範例', 'Load sample', 'サンプルを読み込む', 'Cargar ejemplo'],
  '清空日志': <String>['清除日誌', 'Clear log', 'ログをクリア', 'Limpiar registro'],
  '粘贴 dmesg -T 或 journalctl -k 的输出': <String>[
    '貼上 dmesg -T 或 journalctl -k 的輸出',
    'Paste dmesg -T or journalctl -k output',
    'dmesg -T または journalctl -k の出力を貼り付け',
    'Pega la salida de dmesg -T o journalctl -k',
  ],
  '过滤结果': <String>[
    '過濾結果',
    'Filtered results',
    'フィルタ結果',
    'Resultados filtrados',
  ],
  '总行数': <String>['總行數', 'Lines', '総行数', 'Líneas'],
  '匹配': <String>['符合', 'Matched', '一致', 'Coincidencias'],
  '去重后': <String>['去重後', 'After dedup', '重複排除後', 'Tras deduplicar'],
  '去掉重复': <String>[
    '移除重複',
    'Duplicates removed',
    '重複を除去',
    'Duplicados eliminados',
  ],
  '内置关键字': <String>[
    '內建關鍵字',
    'built-in keywords',
    '組み込みキーワード',
    'palabras clave integradas',
  ],
  '请粘贴日志内容': <String>[
    '請貼上日誌內容',
    'Paste log content',
    'ログ内容を貼り付けてください',
    'Pega el contenido del registro',
  ],
  '没有匹配到任何日志行': <String>[
    '沒有符合任何日誌列',
    'No matching log lines',
    '一致するログ行はありません',
    'No hay líneas coincidentes',
  ],
  '在服务器上直接过滤': <String>[
    '在伺服器上直接過濾',
    'Filter directly on the server',
    'サーバー上で直接フィルタ',
    'Filtrar directamente en el servidor',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  'dmesg 缓冲区大小有限，机器跑久了历史日志会被覆盖；需要回溯请用 journalctl -k -b -1（上一次启动）或 rsyslog 落盘的 /var/log/kern.log。':
      <String>[
        'dmesg 緩衝區大小有限，機器跑久了歷史日誌會被覆蓋；需要回溯請用 journalctl -k -b -1（上一次開機）或 rsyslog 落盤的 /var/log/kern.log。',
        'dmesg buffer is limited and old logs get overwritten; use journalctl -k -b -1 (previous boot) or /var/log/kern.log from rsyslog for history.',
        'dmesg のバッファは有限で古いログは上書きされます。履歴は journalctl -k -b -1（前回起動）や rsyslog の /var/log/kern.log を使います。',
        'El búfer de dmesg es limitado y sobrescribe registros antiguos; usa journalctl -k -b -1 (arranque anterior) o /var/log/kern.log de rsyslog.',
      ],
  '使用说明': <String>['使用說明', 'Usage notes', '使用上の注意', 'Notas de uso'],
  '级别前缀兼容两种格式：<4> 这种原始标记，以及 dmesg -x 输出的 kern:err: 形式。': <String>[
    '層級前綴相容兩種格式：<4> 這種原始標記，以及 dmesg -x 輸出的 kern:err: 形式。',
    'Supports two level formats: raw markers like <4> and the kern:err: form printed by dmesg -x.',
    'レベル接頭辞は <4> 形式と、dmesg -x の kern:err: 形式の両方に対応します。',
    'Admite dos formatos de nivel: marcas como <4> y la forma kern:err: de dmesg -x.',
  ],
  '默认不区分大小写；勾选「正则模式」后自定义关键字会按正则解释，写错会静默不匹配，注意先小范围验证。': <String>[
    '預設不區分大小寫；勾選「正規表示式模式」後自訂關鍵字會依正規表示式解釋，寫錯會靜默不符，請先小範圍驗證。',
    'Case-insensitive by default; in Regex mode custom keywords are treated as regex and invalid patterns silently do not match—verify on a small sample first.',
    '既定では大文字小文字を区別しません。正規表現モードでは不正なパターンが静かに一致しなくなるため、少数で検証してください。',
    'No distingue mayúsculas por defecto; en modo Regex los patrones inválidos no coinciden en silencio, verifica con una muestra.',
  ],
  '去重按「去掉时间戳后的内容」判断，适合被刷屏的重复报错；排查首次出现时间时应关闭去重。': <String>[
    '去重依「去掉時間戳後的內容」判斷，適合被洗版的重複報錯；排查首次出現時間時應關閉去重。',
    'Dedup compares content after stripping timestamps, useful for repeated noisy errors; disable it when tracking first occurrence time.',
    '重複排除はタイムスタンプを除いた内容で判定します。最初の発生時刻を調べる際は無効にします。',
    'La deduplicación compara tras quitar marcas de tiempo; desactívala para ver la primera aparición.',
  ],
  '看到 Out of memory / Killed process 说明内核真的杀过进程，需同时检查 cgroup 限制与 swap。':
      <String>[
        '看到 Out of memory / Killed process 表示核心真的殺過行程，需同時檢查 cgroup 限制與 swap。',
        'Out of memory / Killed process means the kernel actually killed a process; check cgroup limits and swap as well.',
        'Out of memory / Killed process は実際にプロセスが殺された証拠です。cgroup 制限と swap も確認します。',
        'Out of memory / Killed process indica que el núcleo mató un proceso; revisa límites de cgroup y swap.',
      ],
  '看到 I/O error 与 EXT4-fs error 应尽快备份数据并做坏道检测，不要只重启了事。': <String>[
    '看到 I/O error 與 EXT4-fs error 應儘快備份資料並做壞軌檢測，不要只重開了事。',
    'I/O error and EXT4-fs error call for immediate backups and bad-sector checks, not just a reboot.',
    'I/O error と EXT4-fs error は直ちにバックアップと不良セクタ確認を行い、再起動だけで済ませないでください。',
    'I/O error y EXT4-fs error exigen copias inmediatas y revisar sectores defectuosos, no solo reiniciar.',
  ],
  '看到 Call Trace / BUG: / general protection fault 属于内核异常，建议升级内核或驱动，并保留完整日志。':
      <String>[
        '看到 Call Trace / BUG: / general protection fault 屬於核心異常，建議升級核心或驅動，並保留完整日誌。',
        'Call Trace / BUG: / general protection fault indicate kernel faults; upgrade kernel or drivers and keep the full logs.',
        'Call Trace / BUG: / general protection fault はカーネル例外です。カーネルやドライバを更新し、完全なログを保存してください。',
        'Call Trace / BUG: / general protection fault indican fallos del núcleo; actualiza núcleo o controladores y conserva los registros completos.',
      ],
});

class DmesgFilterPage extends StatefulWidget {
  const DmesgFilterPage({super.key});

  @override
  State<DmesgFilterPage> createState() => _DmesgFilterPageState();
}

class _DmesgFilterPageState extends State<DmesgFilterPage> {
  final _logCtrl = TextEditingController();
  final _customCtrl = TextEditingController();
  DmesgFilterOptions _opts = kDefaultDmesgFilterOptions;

  @override
  void dispose() {
    _logCtrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  void _patch(DmesgFilterOptions next) => setState(() => _opts = next);

  void _toggleGroup(String key, bool checked) {
    final next = checked
        ? <String>{..._opts.enabledGroups, key}.toList()
        : _opts.enabledGroups.where((k) => k != key).toList();
    _patch(_opts.copyWith(enabledGroups: next));
  }

  Color _levelColor(String? level) => switch (level) {
    'emerg' || 'alert' => AppColors.error,
    'crit' => AppColors.orange,
    'err' => AppColors.error,
    'warn' => AppColors.warning,
    'notice' => AppColors.primary,
    _ => AppColors.textSecondary,
  };

  InlineSpan _highlightLine(String line, RegExp? pattern) {
    final base = TextStyle(
      fontFamily: 'monospace',
      fontSize: 12,
      color: AppColors.textPrimary,
      height: 1.5,
    );
    if (pattern == null) return TextSpan(text: line, style: base);
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(line)) {
      if (m.start > last) {
        spans.add(TextSpan(text: line.substring(last, m.start), style: base));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: base.copyWith(
            color: AppColors.onPrimary,
            backgroundColor: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      last = m.end;
    }
    if (last < line.length) {
      spans.add(TextSpan(text: line.substring(last), style: base));
    }
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kDmesgFilterLang);
    final result = filterDmesg(_logCtrl.text, _opts);
    final commands = buildDmesgCommand(_opts);
    final highlight = buildDmesgHighlightPattern(_opts);
    final keywordCount = countDmesgKeywords(
      enabledGroups: _opts.enabledGroups,
      customKeywords: _opts.customKeywords,
    );
    final logText = _logCtrl.text;
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: t.tagline),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OtherSectionTitle(
                        '${l.t('关键字分组')} · $keywordCount ${l.t('个关键字')}',
                      ),
                    ),
                    OpsSmallButton(
                      key: const Key('dmesg-select-all'),
                      label: l.t('全部选中'),
                      onTap: () => _patch(
                        _opts.copyWith(enabledGroups: kDmesgAllGroupKeys),
                      ),
                    ),
                    const SizedBox(width: 6),
                    OpsSmallButton(
                      key: const Key('dmesg-select-none'),
                      label: l.t('全部取消'),
                      onTap: () => _patch(
                        _opts.copyWith(enabledGroups: const <String>[]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                for (final g in kDmesgKeywordGroups)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: OpsCheckTile(
                                key: Key('dmesg-group-${g.key}'),
                                label:
                                    '${l.t(g.label)} · ${l.t(g.desc)} (${g.keywords.length})',
                                checked: _opts.enabledGroups.contains(g.key),
                                onChanged: (v) => _toggleGroup(g.key, v),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 28),
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: <Widget>[
                              for (final kw in g.keywords)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _opts.enabledGroups.contains(g.key)
                                        ? AppColors.primaryContainer
                                        : AppColors.surfaceHigh,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: AppColors.outline,
                                    ),
                                  ),
                                  child: Text(
                                    kw,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10.5,
                                      color: _opts.enabledGroups.contains(g.key)
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                LabeledField(
                  label: l.t('自定义关键字（换行或逗号分隔，配合「正则」可写捕获模式）'),
                  child: OpsTextArea(
                    controller: _customCtrl,
                    hint: l.t('例如：eth0|enp3s0 或 nvme0n1'),
                    fieldKey: const Key('dmesg-custom'),
                    maxLines: 2,
                    onChanged: (v) => _patch(_opts.copyWith(customKeywords: v)),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    OpsCheckTile(
                      key: const Key('dmesg-regex'),
                      label: l.t('正则模式'),
                      checked: _opts.regexMode,
                      onChanged: (v) => _patch(_opts.copyWith(regexMode: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('dmesg-dedup'),
                      label: l.t('相同内容去重'),
                      checked: _opts.dedup,
                      onChanged: (v) => _patch(_opts.copyWith(dedup: v)),
                    ),
                    opsChoiceBar<DmesgLevelFilter>(
                      value: _opts.minLevel,
                      keyPrefix: 'dmesg-level',
                      options: <(DmesgLevelFilter, String)>[
                        (DmesgLevelFilter.all, l.t('全部级别')),
                        (DmesgLevelFilter.warn, l.t('warn 及以上')),
                        (DmesgLevelFilter.err, l.t('err 及以上')),
                      ],
                      onChanged: (v) => _patch(_opts.copyWith(minLevel: v)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: OtherSectionTitle(l.t('日志内容'))),
                    OpsSmallButton(
                      key: const Key('dmesg-sample'),
                      label: l.t('填入示例'),
                      onTap: () => setState(() => _logCtrl.text = kDmesgSample),
                    ),
                    const SizedBox(width: 6),
                    OpsSmallButton(
                      key: const Key('dmesg-clear'),
                      label: l.t('清空日志'),
                      onTap: () => setState(() => _logCtrl.clear()),
                    ),
                  ],
                ),
                OpsTextArea(
                  controller: _logCtrl,
                  hint: l.t('粘贴 dmesg -T 或 journalctl -k 的输出'),
                  fieldKey: const Key('dmesg-log'),
                  maxLines: 8,
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          if (logText.trim().isNotEmpty || result.matchedLines > 0) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('过滤结果')),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      _stat(
                        '${l.t('总行数')} ${result.totalLines}',
                        const Key('dmesg-total'),
                      ),
                      _stat(
                        '${l.t('匹配')} ${result.matchedLines}',
                        const Key('dmesg-matched'),
                      ),
                      _stat(
                        '${l.t('去重后')} ${result.uniqueLines}',
                        const Key('dmesg-unique'),
                      ),
                      _stat(
                        '${l.t('去掉重复')} ${result.duplicateRemoved}',
                        const Key('dmesg-dup'),
                      ),
                      _stat(
                        '$kDmesgTotalKeywords ${l.t('内置关键字')}',
                        const Key('dmesg-keywords'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (result.entries.isEmpty)
                    Text(
                      logText.trim().isEmpty
                          ? l.t('请粘贴日志内容')
                          : l.t('没有匹配到任何日志行'),
                      key: const Key('dmesg-empty'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 420),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: ListView.separated(
                        key: const Key('dmesg-entries'),
                        shrinkWrap: true,
                        itemCount: result.entries.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: AppColors.outline),
                        itemBuilder: (_, i) {
                          final e = result.entries[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (e.level != null) ...<Widget>[
                                  Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _levelColor(e.level)
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      e.level!,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: _levelColor(e.level),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                if (e.count > 1)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Text(
                                      '×${e.count}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: Text.rich(
                                    _highlightLine(e.raw, highlight),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('在服务器上直接过滤')),
                OpsCodeBlock(
                  text: commands,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('dmesg-command'),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    'dmesg 缓冲区大小有限，机器跑久了历史日志会被覆盖；需要回溯请用 journalctl -k -b -1（上一次启动）或 rsyslog 落盘的 /var/log/kern.log。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('使用说明')),
                for (final line in const <String>[
                  '级别前缀兼容两种格式：<4> 这种原始标记，以及 dmesg -x 输出的 kern:err: 形式。',
                  '默认不区分大小写；勾选「正则模式」后自定义关键字会按正则解释，写错会静默不匹配，注意先小范围验证。',
                  '去重按「去掉时间戳后的内容」判断，适合被刷屏的重复报错；排查首次出现时间时应关闭去重。',
                  '看到 Out of memory / Killed process 说明内核真的杀过进程，需同时检查 cgroup 限制与 swap。',
                  '看到 I/O error 与 EXT4-fs error 应尽快备份数据并做坏道检测，不要只重启了事。',
                  '看到 Call Trace / BUG: / general protection fault 属于内核异常，建议升级内核或驱动，并保留完整日志。',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '· ${l.t(line)}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String text, Key key) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.outline),
    ),
    child: Text(
      text,
      key: key,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
    ),
  );
}
