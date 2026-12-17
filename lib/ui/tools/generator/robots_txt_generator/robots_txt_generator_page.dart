import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../generator_common.dart';
import 'robots_txt_gen.dart';
import 'robots_txt_generator_lang.dart';
import 'robots_txt_strings.dart';

class _RuleEntry {
  _RuleEntry({required this.id, required this.kind, required this.path});

  final int id;
  RobotsRuleKind kind;
  final TextEditingController path;
}

class RobotsTxtGeneratorPage extends StatefulWidget {
  const RobotsTxtGeneratorPage({super.key});

  @override
  State<RobotsTxtGeneratorPage> createState() => _RobotsTxtGeneratorPageState();
}

class _RobotsTxtGeneratorPageState extends State<RobotsTxtGeneratorPage> {
  var _nextId = 2;
  String _userAgent = '*';
  final List<_RuleEntry> _rules = <_RuleEntry>[
    _RuleEntry(
      id: 1,
      kind: RobotsRuleKind.disallow,
      path: TextEditingController(text: '/admin/'),
    ),
  ];
  final TextEditingController _crawlDelay = TextEditingController();
  final TextEditingController _sitemaps = TextEditingController();
  final TextEditingController _previewCtrl = TextEditingController();

  @override
  void dispose() {
    for (final rule in _rules) {
      rule.path.dispose();
    }
    _crawlDelay.dispose();
    _sitemaps.dispose();
    _previewCtrl.dispose();
    super.dispose();
  }

  void _addRule(RobotsRuleKind kind) {
    setState(() {
      _rules.add(
        _RuleEntry(
          id: _nextId++,
          kind: kind,
          path: TextEditingController(
            text: kind == RobotsRuleKind.disallow ? '/private/' : '/public/',
          ),
        ),
      );
    });
  }

  void _removeRule(int id) {
    final index = _rules.indexWhere((r) => r.id == id);
    if (index < 0) return;
    final removed = _rules.removeAt(index);
    removed.path.dispose();
    setState(() {});
  }

  void _clearRules() {
    for (final rule in _rules) {
      rule.path.dispose();
    }
    setState(_rules.clear);
  }

  void _applyPreset(RobotsPreset preset) {
    for (final rule in _rules) {
      rule.path.dispose();
    }
    _rules
      ..clear()
      ..addAll(
        preset.rules.map(
          (r) => _RuleEntry(
            id: _nextId++,
            kind: r.kind,
            path: TextEditingController(text: r.path),
          ),
        ),
      );
    _userAgent = preset.userAgent;
    _crawlDelay.text = preset.crawlDelay == null
        ? ''
        : '${preset.crawlDelay!.round()}';
    setState(() {});
  }

  Future<void> _copy(String text) async {
    if (text.isEmpty) return;
    await copyGeneratorText(context, text, 'robots.txt');
  }

  @override
  Widget build(BuildContext context) {
    final s = rts;
    final text = toolText(kRobotsTxtGeneratorLang);
    var preview = '';
    String? errorText;
    final delayRaw = _crawlDelay.text.trim();
    final delay = delayRaw.isEmpty ? null : double.tryParse(delayRaw);
    try {
      preview = buildRobotsTxt(
        RobotsBuildOptions(
          userAgent: _userAgent,
          rules: _rules
              .map((r) => RobotsRule(kind: r.kind, path: r.path.text))
              .toList(growable: false),
          sitemaps: _sitemaps.text
              .split('\n')
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty)
              .toList(growable: false),
          crawlDelay: delay,
        ),
      );
    } on RobotsGenException catch (error) {
      errorText = s.error(error);
    }

    if (_previewCtrl.text != preview) {
      _previewCtrl.value = TextEditingValue(text: preview);
    }

    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: s.userAgent,
                  child: ToolDropdown<String>(
                    key: const Key('robots-user-agent'),
                    value: _userAgent,
                    width: 260,
                    options: [
                      for (final ua in kRobotsUserAgents)
                        (s.userAgentLabel(ua), ua),
                    ],
                    onChanged: (value) => setState(() => _userAgent = value),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.userAgentHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.rules,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('robots-add-disallow'),
                      onPressed: () => _addRule(RobotsRuleKind.disallow),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: Text(s.addDisallow),
                    ),
                    TextButton.icon(
                      key: const Key('robots-add-allow'),
                      onPressed: () => _addRule(RobotsRuleKind.allow),
                      icon: const Icon(Icons.add_rounded, size: 15),
                      label: Text(s.addAllow),
                    ),
                    TextButton(
                      key: const Key('robots-clear-rules'),
                      onPressed: _rules.isEmpty ? null : _clearRules,
                      child: Text(s.clearRules),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_rules.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      s.noRules,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                for (final rule in _rules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        ToolDropdown<RobotsRuleKind>(
                          key: Key('robots-kind-${rule.id}'),
                          value: rule.kind,
                          width: 110,
                          options: [
                            (s.disallow, RobotsRuleKind.disallow),
                            (s.allow, RobotsRuleKind.allow),
                          ],
                          onChanged: (value) =>
                              setState(() => rule.kind = value),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ToolField(
                            fieldKey: Key('robots-path-${rule.id}'),
                            controller: rule.path,
                            hint: s.pathHint,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(
                          key: Key('robots-remove-${rule.id}'),
                          tooltip: s.clearRules,
                          onPressed: () => _removeRule(rule.id),
                          icon: const Icon(Icons.delete_outline_rounded),
                          color: AppColors.error,
                          iconSize: 17,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 190,
                      child: LabeledField(
                        label: s.crawlDelay,
                        child: ToolField(
                          fieldKey: const Key('robots-crawl-delay'),
                          controller: _crawlDelay,
                          hint: s.seconds,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: Text(
                        s.crawlDelayHint,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                MonoField(
                  fieldKey: const Key('robots-sitemaps'),
                  label: s.sitemap,
                  hint: s.sitemapHint,
                  controller: _sitemaps,
                  onCopy: () => _copy(_sitemaps.text),
                  copyTooltip: s.copy,
                  minLines: 2,
                  maxLines: 4,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Text(
                  s.presets,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < kRobotsPresets.length; i++)
                      OutlinedButton(
                        key: Key('robots-preset-$i'),
                        onPressed: () => _applyPreset(kRobotsPresets[i]),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(color: AppColors.outline),
                          textStyle: TextStyle(fontSize: 12, fontFamily: appTextFontFamily(context)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        child: Text(s.presetName(kRobotsPresets[i].id)),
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
                    Expanded(
                      child: Text(
                        s.preview,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('robots-copy'),
                      onPressed: preview.isEmpty ? null : () => _copy(preview),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(s.copy),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                MonoField(
                  fieldKey: const Key('robots-preview'),
                  label: 'robots.txt',
                  hint: s.preview,
                  controller: _previewCtrl,
                  onCopy: () => _copy(preview),
                  copyTooltip: s.copy,
                  minLines: 6,
                  maxLines: 14,
                  readOnly: true,
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: errorText,
                    lineKey: const Key('robots-error'),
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
