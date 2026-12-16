import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'regex_core.dart';
import 'regex_tester_lang.dart';
import 'regex_tester_strings.dart';

class RegexTesterPage extends StatefulWidget {
  const RegexTesterPage({super.key});

  @override
  State<RegexTesterPage> createState() => _RegexTesterPageState();
}

class _RegexTesterPageState extends State<RegexTesterPage> {
  final _patternCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final Set<String> _flags = <String>{};
  int _presetId = 0;

  @override
  void dispose() {
    _patternCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _notice(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _applyPreset(int id) {
    if (id == 0) return;
    final p = kDefaultRegexPresets.firstWhere((x) => x.id == id);
    setState(() {
      _presetId = id;
      _patternCtrl.text = p.pattern;
      _flags
        ..clear()
        ..addAll(p.flags.split('').where(kRegexFlags.contains));
    });
  }

  void _copyRule() {
    final s = regexS;
    final pattern = _patternCtrl.text;
    if (pattern.isEmpty) {
      _notice(s.ruleRequired);
      return;
    }
    copyOtherText(context, pattern, s.copied);
  }

  void _copyMatched(List<String> lines, List<bool?> results) {
    final s = regexS;
    final matched = <String>[];
    for (var i = 0; i < lines.length; i++) {
      if (results[i] == true) matched.add(lines[i]);
    }
    if (matched.isEmpty) {
      _notice(s.noMatched);
      return;
    }
    copyOtherText(context, matched.join('\n'), s.copied);
  }

  @override
  Widget build(BuildContext context) {
    final s = regexS;
    final t = toolText(kRegexTesterLang);
    final compiled = compileRegex(_patternCtrl.text, _flags);
    final lines = splitRegexLines(_contentCtrl.text);
    final results = [for (final l in lines) lineMatches(compiled.regExp, l)];
    final matchedCount = results.where((r) => r == true).length;
    final times = _flags.contains('g')
        ? matchAllCount(
            compiled.regExp,
            _contentCtrl.text.replaceAll('\r\n', '\n'),
          )
        : null;
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: s.presets,
                  child: Row(
                    children: [
                      Expanded(
                        child: ToolDropdown<int>(
                          key: const Key('regex-preset'),
                          value: _presetId,
                          width: double.infinity,
                          options: [
                            (s.presetPlaceholder, 0),
                            for (final p in kDefaultRegexPresets)
                              (
                                '${s.presetName(p.nameKey)}  ${p.pattern}',
                                p.id,
                              ),
                          ],
                          onChanged: _applyPreset,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ActionButton(
                        key: const Key('regex-copy-rule'),
                        label: s.copyRule,
                        icon: Icons.copy_rounded,
                        color: AppColors.secondary,
                        onTap: _copyRule,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: s.patternLabel,
                  child: ToolField(
                    fieldKey: const Key('regex-pattern'),
                    controller: _patternCtrl,
                    hint: s.patternHint,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (compiled.error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${s.invalidPrefix} ${compiled.error}',
                    key: const Key('regex-error'),
                    style: TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  s.flagsLabel,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final f in kRegexFlags)
                      FilterChip(
                        key: Key('regex-flag-$f'),
                        label: Text(s.flagLabel(f)),
                        selected: _flags.contains(f),
                        onSelected: (v) => setState(() {
                          if (v) {
                            _flags.add(f);
                          } else {
                            _flags.remove(f);
                          }
                        }),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: s.contentLabel,
                  child: ToolField(
                    fieldKey: const Key('regex-content'),
                    controller: _contentCtrl,
                    hint: s.contentHint,
                    maxLines: 10,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionButton(
                      key: const Key('regex-copy-matched'),
                      label: s.copyMatched,
                      icon: Icons.copy_all_rounded,
                      color: AppColors.secondary,
                      onTap: () => _copyMatched(lines, results),
                    ),
                    ActionButton(
                      key: const Key('regex-fill-sample'),
                      label: s.fillSample,
                      icon: Icons.auto_fix_high_rounded,
                      color: AppColors.primary,
                      onTap: () => setState(() {
                        _contentCtrl.text = kRegexSampleText;
                      }),
                    ),
                    ActionButton(
                      key: const Key('regex-clear-content'),
                      label: s.clearContent,
                      icon: Icons.clear_rounded,
                      color: AppColors.error,
                      onTap: () => setState(() => _contentCtrl.clear()),
                    ),
                    ActionButton(
                      key: const Key('regex-clear-regex'),
                      label: s.clearRegex,
                      icon: Icons.backspace_rounded,
                      color: AppColors.error,
                      onTap: () => setState(() {
                        _patternCtrl.clear();
                        _flags.clear();
                        _presetId = 0;
                      }),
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
              children: [
                Row(
                  children: [
                    Expanded(child: OtherSectionTitle(s.linesTitle)),
                    if (compiled.valid && lines.isNotEmpty)
                      _badge(
                        s.matchBadge(matchedCount, lines.length, times),
                        matchedCount > 0,
                      ),
                  ],
                ),
                if (lines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      s.emptyLines,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < lines.length; i++)
                          _lineRow(
                            i,
                            lines[i],
                            compiled.valid ? results[i] : null,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, bool ok) => Container(
    key: const Key('regex-summary'),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: (ok ? AppColors.primary : AppColors.error).withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: ok ? AppColors.primary : AppColors.error,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _lineRow(int index, String line, bool? ok) {
    final Color? tint;
    final Color markColor;
    if (ok == null) {
      tint = null;
      markColor = AppColors.textSecondary;
    } else if (ok) {
      tint = AppColors.primary;
      markColor = AppColors.primary;
    } else {
      tint = AppColors.error;
      markColor = AppColors.error;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tint?.withValues(alpha: 0.10),
        border: Border(
          left: BorderSide(color: tint ?? Colors.transparent, width: 3),
          bottom: BorderSide(color: AppColors.outline, width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '${index + 1}',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ),
          const SizedBox(width: 8),
          if (ok != null) ...[
            SizedBox(
              width: 16,
              child: Text(
                ok ? '✓' : '✕',
                style: TextStyle(
                  color: markColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: SelectableText(
              line.isEmpty ? ' ' : line,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.5,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
