import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import 'config_convert.dart';
import 'config_convert_lang.dart';
import 'config_convert_strings.dart';

/// 配置转换页：在 JSON / YAML / TOML / INI / XML / Properties 之间互转。
class ConfigConvertPage extends StatefulWidget {
  const ConfigConvertPage({super.key});

  @override
  State<ConfigConvertPage> createState() => _ConfigConvertPageState();
}

class _ConfigConvertPageState extends State<ConfigConvertPage> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _output = TextEditingController();

  late ConfigFormat _inputFormat;
  late ConfigFormat _outputFormat;
  ConfigConversion _conversion = const ConfigConversion.empty();

  @override
  void initState() {
    super.initState();
    _inputFormat = getDefaultConfigInputFormat();
    _outputFormat = getDefaultConfigOutputFormat();
  }

  @override
  void dispose() {
    _input.dispose();
    _output.dispose();
    super.dispose();
  }

  void _refresh() {
    final next = convertConfigText(_input.text, _inputFormat, _outputFormat);
    _output.text = next.output;
    setState(() => _conversion = next);
  }

  void _clear() {
    _input.clear();
    _output.clear();
    setState(() => _conversion = const ConfigConversion.empty());
    FocusScope.of(context).unfocus();
  }

  Future<void> _copy(String label) async {
    final text = _output.text;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final s = cs;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${s.copied} $label'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = cs;
    final text = toolText(kConfigConvertLang);
    final conversion = _conversion;
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    s.banner,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    LabeledField(
                      label: s.inputFormat,
                      child: ToolChoiceBar<ConfigFormat>(
                        keyPrefix: 'config-input-format',
                        value: _inputFormat,
                        options: [
                          for (final format in kConfigFormats)
                            (format, format.label),
                        ],
                        onChanged: (value) {
                          setDefaultConfigInputFormat(value);
                          _inputFormat = value;
                          _refresh();
                        },
                      ),
                    ),
                    LabeledField(
                      label: s.outputFormat,
                      child: ToolChoiceBar<ConfigFormat>(
                        keyPrefix: 'config-output-format',
                        value: _outputFormat,
                        options: [
                          for (final format in kConfigFormats)
                            (format, format.label),
                        ],
                        onChanged: (value) {
                          setDefaultConfigOutputFormat(value);
                          _outputFormat = value;
                          _refresh();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ConfigTextArea(
                  fieldKey: const Key('config-input'),
                  label: s.inputLabel,
                  hint: s.inputHint,
                  controller: _input,
                  copyTooltip: s.copy,
                  onChanged: (_) => _refresh(),
                  onCopy: () => _copy(s.inputLabel),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('config-clear'),
                      onPressed: _clear,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: Text(s.clear),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: BorderSide(color: AppColors.outline),
                        textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                if (conversion.hasError) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: conversion.parseError
                        ? s.parseError(conversion.error!)
                        : s.failed(conversion.error!),
                    lineKey: const Key('config-error'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          _ConfigTextArea(
            fieldKey: const Key('config-output'),
            label: s.outputLabel,
            hint: s.outputHint,
            controller: _output,
            copyTooltip: s.copy,
            readOnly: true,
            onCopy: () => _copy(s.outputLabel),
          ),
        ],
      ),
    );
  }
}

class _ConfigTextArea extends StatelessWidget {
  const _ConfigTextArea({
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.controller,
    required this.copyTooltip,
    this.readOnly = false,
    this.onChanged,
    required this.onCopy,
  });

  final Key fieldKey;
  final String label;
  final String hint;
  final TextEditingController controller;
  final String copyTooltip;
  final bool readOnly;
  final ValueChanged<String>? onChanged;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const Spacer(),
            IconButton(
              tooltip: copyTooltip,
              onPressed: onCopy,
              visualDensity: VisualDensity.compact,
              iconSize: 15,
              color: AppColors.textSecondary,
              icon: const Icon(Icons.copy_rounded),
            ),
          ],
        ),
        TextField(
          key: fieldKey,
          controller: controller,
          readOnly: readOnly,
          onChanged: onChanged,
          minLines: 10,
          maxLines: 16,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.textPrimary,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              fontFamily: 'monospace',
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
