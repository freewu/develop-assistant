import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../generator_common.dart';
import '../generator_strings.dart';
import '../cron_rules.dart';
import 'cron_rules_lang.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _formatDateTime(DateTime d) =>
    '${d.year}-${_two(d.month)}-${_two(d.day)} '
    '${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';

/// Cron 表达式构建 / 解析页。
class CronRulesPage extends StatefulWidget {
  const CronRulesPage({super.key});

  @override
  State<CronRulesPage> createState() => _CronRulesPageState();
}

class _CronRulesPageState extends State<CronRulesPage> {
  final TextEditingController _parseInput = TextEditingController();

  CronFormatValue _format = CronFormatValue.standard;
  Map<CronFieldKey, CronFieldValue> _values = defaultCronValues();

  String _cacheKey = '';
  ParsedCronRule? _rule;
  List<DateTime> _next = const <DateTime>[];
  String? _parseError;

  @override
  void dispose() {
    _parseInput.dispose();
    super.dispose();
  }

  void _ensureParsed(String expr, GeneratorStrings s) {
    final key = '${_format.name}|${s.cronLocale.name}|$expr';
    if (key == _cacheKey) return;
    _cacheKey = key;
    try {
      final rule = parseCronExpr(expr, _format, locale: s.cronLocale);
      _rule = rule;
      _parseError = null;
      _next = nextCronTimes(rule, count: 10);
    } on CronParseException catch (error) {
      _rule = null;
      _next = const <DateTime>[];
      _parseError = error.message;
    } on Object catch (error) {
      _rule = null;
      _next = const <DateTime>[];
      _parseError = error.toString();
    }
  }

  CronFormatDef get _formatDef => kCronFormatList.firstWhere(
    (def) => def.value == _format,
    orElse: () => kCronFormatList.first,
  );

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final text = toolText(kCronRulesLang);
    final builtExpr = buildCronExpr(_format, _values);
    final parseText = _parseInput.text.trim();
    final parseExpr = parseText.isEmpty ? builtExpr : parseText;
    _ensureParsed(parseExpr, s);
    final rule = _rule;
    final next = _next;
    return GeneratorToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.cronBanner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.cronBuild),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    LabeledField(
                      label: s.cronFormat,
                      child: ToolChoiceBar<CronFormatValue>(
                        keyPrefix: 'cron-format',
                        value: _format,
                        options: [
                          for (final def in kCronFormatList)
                            (def.value, s.cronFormatLabel(def.value)),
                        ],
                        onChanged: (value) => setState(() {
                          _format = value;
                          _values = defaultCronValues();
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  s.cronPresets,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (var i = 0; i < kCronPresets.length; i++)
                      if (!(kCronPresets[i].onlyStandard &&
                          _format == CronFormatValue.linux))
                        ActionChip(
                          key: Key('cron-preset-$i'),
                          label: Text(s.cronPresetLabel(i)),
                          onPressed: () => setState(() {
                            _values = applyPreset(_format, kCronPresets[i]);
                          }),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          backgroundColor: AppColors.surface,
                          side: BorderSide(color: AppColors.outline),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final key in _formatDef.keys)
                      SizedBox(
                        width: 310,
                        child: _CronFieldEditor(
                          key: ValueKey('cron-field-${key.name}'),
                          meta: kCronFieldMeta[key]!,
                          value: _values[key] ?? newFieldValue(),
                          onChanged: (nextValue) => setState(() {
                            _values = <CronFieldKey, CronFieldValue>{
                              ..._values,
                              key: nextValue,
                            };
                          }),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            s.cronExpr,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            key: const Key('cron-copy'),
                            tooltip: s.copy,
                            onPressed: () => copyGeneratorText(
                              context,
                              builtExpr,
                              s.cronExpr,
                            ),
                            visualDensity: VisualDensity.compact,
                            iconSize: 16,
                            color: AppColors.textSecondary,
                            icon: const Icon(Icons.copy_rounded),
                          ),
                        ],
                      ),
                      SelectableText(
                        builtExpr,
                        key: const Key('cron-expr'),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.cronParse),
                LabeledField(
                  label: s.cronParseInput,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ToolField(
                          key: const Key('cron-parse-input'),
                          controller: _parseInput,
                          hint: s.cronParseHint,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ActionButton(
                        key: const Key('cron-parse-btn'),
                        label: s.cronParseBtn,
                        icon: Icons.search_rounded,
                        color: AppColors.primary,
                        onTap: () => setState(() {}),
                      ),
                    ],
                  ),
                ),
                if (_parseError != null) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: _parseError!,
                    lineKey: const Key('cron-error'),
                  ),
                ],
                if (rule != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.cronParsedFields,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final field in rule.fields)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Text(
                            '${s.cronFieldLabel(field.key)} ${field.raw} · ${field.desc}',
                            key: Key('cron-field-desc-${field.key.name}'),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.cronNextTimes,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: next.isEmpty
                        ? Text(
                            s.cronNoNext,
                            key: const Key('cron-next-empty'),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          )
                        : SelectableText(
                            next.map(_formatDateTime).join('\n'),
                            key: const Key('cron-next'),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              height: 1.6,
                              fontFamily: 'monospace',
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 单个 Cron 字段的编辑器（任意 / 范围 / 步长 / 指定值）。
class _CronFieldEditor extends StatefulWidget {
  const _CronFieldEditor({
    super.key,
    required this.meta,
    required this.value,
    required this.onChanged,
  });

  final CronFieldMeta meta;
  final CronFieldValue value;
  final ValueChanged<CronFieldValue> onChanged;

  @override
  State<_CronFieldEditor> createState() => _CronFieldEditorState();
}

class _CronFieldEditorState extends State<_CronFieldEditor> {
  late final TextEditingController _listController;
  late final FocusNode _listFocus;

  @override
  void initState() {
    super.initState();
    _listController = TextEditingController(text: _listText(widget.value.list));
    _listFocus = FocusNode()..addListener(_syncListText);
  }

  @override
  void didUpdateWidget(covariant _CronFieldEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncListText();
  }

  @override
  void dispose() {
    _listFocus.removeListener(_syncListText);
    _listFocus.dispose();
    _listController.dispose();
    super.dispose();
  }

  void _syncListText() {
    if (_listFocus.hasFocus) return;
    final next = _listText(widget.value.list);
    if (_listController.text != next) _listController.text = next;
  }

  String _listText(List<int>? values) {
    if (values == null || values.isEmpty) return '';
    final arr = List<int>.of(values)..sort();
    return arr.join(',');
  }

  int _maxStep(CronFieldKey key) => switch (key) {
    CronFieldKey.second || CronFieldKey.minute => 59,
    CronFieldKey.hour => 23,
    CronFieldKey.day => 31,
    CronFieldKey.month => 12,
    CronFieldKey.week => 7,
    CronFieldKey.year => 10,
  };

  String _optionLabel(CronFieldMeta meta, int value, GeneratorStrings s) =>
      meta.key == CronFieldKey.week
      ? cronWeekOptionLabel(s.cronLocale, value)
      : '$value';

  void _onModeChanged(CronMode mode) {
    final meta = widget.meta;
    final value = widget.value;
    switch (mode) {
      case CronMode.any:
        widget.onChanged(const CronFieldValue());
      case CronMode.range:
        widget.onChanged(
          CronFieldValue(
            mode: CronMode.range,
            from: value.from ?? meta.min,
            to: value.to ?? meta.max,
          ),
        );
      case CronMode.step:
        widget.onChanged(
          CronFieldValue(mode: CronMode.step, step: value.step ?? 1),
        );
      case CronMode.list:
        final list = value.list == null || value.list!.isEmpty
            ? <int>[meta.min]
            : value.list!;
        _listController.text = _listText(list);
        widget.onChanged(CronFieldValue(mode: CronMode.list, list: list));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final meta = widget.meta;
    final value = widget.value;
    final allValues = [for (var n = meta.min; n <= meta.max; n++) n];
    final maxStep = _maxStep(meta.key);
    final stepValues = [for (var n = 1; n <= maxStep; n++) n];
    final currentStep = (value.step ?? 1).clamp(1, maxStep).toInt();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.cronFieldLabel(meta.key),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      s.cronFieldTip(meta.key),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              ToolDropdown<CronMode>(
                key: Key('cron-mode-${meta.key.name}'),
                value: value.mode,
                width: 112,
                options: [
                  for (final mode in CronMode.values)
                    (s.cronModeLabel(mode), mode),
                ],
                onChanged: _onModeChanged,
              ),
            ],
          ),
          const SizedBox(height: 8),
          switch (value.mode) {
            CronMode.any => Text(
              s.cronFieldModeAny,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            CronMode.range => Row(
              children: [
                Expanded(
                  child: LabeledField(
                    label: s.cronFrom,
                    child: ToolDropdown<int>(
                      key: Key('cron-from-${meta.key.name}'),
                      value: (value.from ?? meta.min).clamp(meta.min, meta.max),
                      width: 130,
                      options: [
                        for (final n in allValues)
                          (_optionLabel(meta, n, s), n),
                      ],
                      onChanged: (n) => widget.onChanged(
                        CronFieldValue(
                          mode: CronMode.range,
                          from: n,
                          to: value.to ?? meta.max,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LabeledField(
                    label: s.cronTo,
                    child: ToolDropdown<int>(
                      key: Key('cron-to-${meta.key.name}'),
                      value: (value.to ?? meta.max).clamp(meta.min, meta.max),
                      width: 130,
                      options: [
                        for (final n in allValues)
                          (_optionLabel(meta, n, s), n),
                      ],
                      onChanged: (n) => widget.onChanged(
                        CronFieldValue(
                          mode: CronMode.range,
                          from: value.from ?? meta.min,
                          to: n,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            CronMode.step => LabeledField(
              label: s.cronStep,
              child: ToolDropdown<int>(
                key: Key('cron-step-${meta.key.name}'),
                value: currentStep,
                width: 130,
                options: [for (final n in stepValues) ('$n', n)],
                onChanged: (n) => widget.onChanged(
                  CronFieldValue(mode: CronMode.step, step: n),
                ),
              ),
            ),
            CronMode.list => ToolField(
              key: Key('cron-list-${meta.key.name}'),
              controller: _listController,
              hint: s.cronListHint,
              monospace: false,
              onChanged: (text) {
                final parsed = <int>[];
                for (final part in text.split(',')) {
                  final n = int.tryParse(part.trim());
                  if (n != null) {
                    parsed.add(n.clamp(meta.min, meta.max).toInt());
                  }
                }
                widget.onChanged(
                  CronFieldValue(mode: CronMode.list, list: parsed),
                );
              },
            ),
          },
        ],
      ),
    );
  }
}
