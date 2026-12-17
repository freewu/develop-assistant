import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../generator_common.dart';
import '../generator_strings.dart';
import '../gitignore_gen.dart';
import 'gitignore_generator_lang.dart';

/// .gitignore 生成页。
class GitignoreGeneratorPage extends StatefulWidget {
  const GitignoreGeneratorPage({super.key});

  @override
  State<GitignoreGeneratorPage> createState() => _GitignoreGeneratorPageState();
}

class _GitignoreGeneratorPageState extends State<GitignoreGeneratorPage> {
  final TextEditingController _custom = TextEditingController();
  final TextEditingController _output = TextEditingController();

  List<String> _selected = <String>[];
  bool _header = true;
  bool _groupComments = true;
  bool _sortOrder = true;
  bool _dedupe = true;

  @override
  void initState() {
    super.initState();
    _custom.addListener(_onCustomChanged);
  }

  @override
  void dispose() {
    _custom.removeListener(_onCustomChanged);
    _custom.dispose();
    _output.dispose();
    super.dispose();
  }

  void _onCustomChanged() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _custom.clear();
    setState(() {
      _selected = <String>[];
    });
  }

  GitignoreOptions get _options => GitignoreOptions(
    header: _header,
    groupComments: _groupComments,
    sortLibraryOrder: _sortOrder,
    dedupe: _dedupe,
  );

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final text = toolText(kGitignoreGeneratorLang);
    final plan = buildGitignore(_selected, _custom.text, _options);
    _output.text = plan.content;
    final selectedSet = _selected.toSet();
    final hasEmpty = plan.errors.contains('gi-empty');
    return GeneratorToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.giBanner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.giPresets),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in kGitignorePresets)
                      Builder(
                        builder: (context) {
                          final presetSet = preset.ids.toSet();
                          final active =
                              selectedSet.length == presetSet.length &&
                              selectedSet.containsAll(presetSet);
                          return ChoiceChip(
                            key: Key('gi-preset-${preset.id}'),
                            label: Text(s.giPresetName(preset.id)),
                            selected: active,
                            onSelected: (_) => setState(() {
                              _selected = applyPresetSelection(preset);
                            }),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: active
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                            selectedColor: AppColors.primaryContainer,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.outline,
                            ),
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.giTemplates),
                for (final category in kGitignoreCategories) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 6),
                    child: Text(
                      s.giCategory(category.key),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final tpl in kGitignoreTemplates)
                        if (tpl.category == category.key)
                          GeneratorToggle(
                            key: Key('gi-template-${tpl.id}'),
                            label: tpl.label,
                            value: selectedSet.contains(tpl.id),
                            onChanged: (_) => setState(() {
                              _selected = toggleTemplate(_selected, tpl.id);
                            }),
                          ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.giCustom),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    GeneratorToggle(
                      key: const Key('gi-opt-header'),
                      label: s.giHeader,
                      value: _header,
                      onChanged: (v) => setState(() => _header = v),
                    ),
                    GeneratorToggle(
                      key: const Key('gi-opt-group'),
                      label: s.giGroupComments,
                      value: _groupComments,
                      onChanged: (v) => setState(() => _groupComments = v),
                    ),
                    GeneratorToggle(
                      key: const Key('gi-opt-sort'),
                      label: s.giSortOrder,
                      value: _sortOrder,
                      onChanged: (v) => setState(() => _sortOrder = v),
                    ),
                    GeneratorToggle(
                      key: const Key('gi-opt-dedupe'),
                      label: s.giDedupe,
                      value: _dedupe,
                      onChanged: (v) => setState(() => _dedupe = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                MonoField(
                  label: s.giCustom,
                  hint: s.giCustomHint,
                  controller: _custom,
                  copyTooltip: s.copy,
                  minLines: 3,
                  maxLines: 7,
                  fieldKey: const Key('gi-custom'),
                  onCopy: () =>
                      copyGeneratorText(context, _custom.text, s.giCustom),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('gi-generate'),
                      label: s.giGenerate,
                      icon: Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      onTap: () => setState(() {}),
                    ),
                    TextButton.icon(
                      key: const Key('gi-clear'),
                      onPressed: _clear,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: Text(s.clear),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (hasEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ErrorLine(
                message: s.giEmpty,
                lineKey: const Key('gi-error'),
              ),
            ),
          for (var i = 0; i < plan.warnings.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      s.giWarning(plan.warnings[i]),
                      key: Key('gi-warning-$i'),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!hasEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                s.giStats(
                  plan.templateCount,
                  plan.ruleCount,
                  plan.commentCount,
                  plan.duplicateCount,
                ),
                key: const Key('gi-stats'),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ),
          ],
          MonoField(
            label: s.output,
            hint: s.giEmpty,
            controller: _output,
            copyTooltip: s.copy,
            minLines: 12,
            maxLines: 24,
            readOnly: true,
            fieldKey: const Key('gi-output'),
            onCopy: () => copyGeneratorText(context, _output.text, s.output),
          ),
        ],
      ),
    );
  }
}
