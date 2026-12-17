import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/result_row.dart';
import '../generator_common.dart';
import '../generator_strings.dart';
import '../password_gen.dart';
import 'password_generator_lang.dart';

/// 密码生成与强度检测页。
class PasswordGeneratorPage extends StatefulWidget {
  const PasswordGeneratorPage({super.key});

  @override
  State<PasswordGeneratorPage> createState() => _PasswordGeneratorPageState();
}

class _PasswordGeneratorPageState extends State<PasswordGeneratorPage> {
  final TextEditingController _password = TextEditingController();

  double _length = 16;
  bool _upper = true;
  bool _lower = true;
  bool _digit = true;
  bool _symbol = true;
  bool _excludeAmbiguous = true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _generate() {
    final value = genPassword(
      PwOptions(
        length: _length.round(),
        upper: _upper,
        lower: _lower,
        digit: _digit,
        symbol: _symbol,
        excludeAmbiguous: _excludeAmbiguous,
      ),
    );
    _password.text = value;
    setState(() {});
  }

  void _clear() {
    _password.clear();
    setState(() {});
    FocusScope.of(context).unfocus();
  }

  Color _levelColor(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => AppColors.error,
    StrengthKey.weak => AppColors.orange,
    StrengthKey.medium => AppColors.warning,
    StrengthKey.strong => AppColors.primary,
    StrengthKey.veryStrong => AppColors.tertiary,
  };

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final text = toolText(kPasswordGeneratorLang);
    final result = _password.text.isEmpty
        ? null
        : passwordStrength(_password.text);
    return GeneratorToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.pwBanner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.pwGenerateCard),
                Row(
                  children: [
                    Text(
                      s.pwLength,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        key: const Key('pw-length'),
                        value: _length,
                        min: 4,
                        max: 64,
                        divisions: 60,
                        activeColor: AppColors.primary,
                        label: '${_length.round()}',
                        onChanged: (value) =>
                            setState(() => _length = value.roundToDouble()),
                      ),
                    ),
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${_length.round()}',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  s.pwCharset,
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
                    GeneratorToggle(
                      key: const Key('pw-option-upper'),
                      label: s.pwUpper,
                      value: _upper,
                      onChanged: (v) => setState(() => _upper = v),
                    ),
                    GeneratorToggle(
                      key: const Key('pw-option-lower'),
                      label: s.pwLower,
                      value: _lower,
                      onChanged: (v) => setState(() => _lower = v),
                    ),
                    GeneratorToggle(
                      key: const Key('pw-option-digit'),
                      label: s.pwDigit,
                      value: _digit,
                      onChanged: (v) => setState(() => _digit = v),
                    ),
                    GeneratorToggle(
                      key: const Key('pw-option-symbol'),
                      label: s.pwSymbol,
                      value: _symbol,
                      onChanged: (v) => setState(() => _symbol = v),
                    ),
                    GeneratorToggle(
                      key: const Key('pw-option-ambiguous'),
                      label: s.pwExcludeAmbiguous,
                      value: _excludeAmbiguous,
                      onChanged: (v) => setState(() => _excludeAmbiguous = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('pw-generate'),
                      label: s.pwGenerate,
                      icon: Icons.refresh_rounded,
                      color: AppColors.primary,
                      onTap: _generate,
                    ),
                    TextButton.icon(
                      key: const Key('pw-clear'),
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
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneratorSectionTitle(s.pwStrengthCard),
                LabeledField(
                  label: s.pwCurrentStrength,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ToolField(
                          key: const Key('pw-output'),
                          controller: _password,
                          hint: s.pwPlaceholder,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      IconButton(
                        key: const Key('pw-copy'),
                        tooltip: s.copy,
                        onPressed: () => copyGeneratorText(
                          context,
                          _password.text,
                          s.result,
                        ),
                        visualDensity: VisualDensity.compact,
                        iconSize: 17,
                        color: AppColors.textSecondary,
                        icon: const Icon(Icons.copy_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (result == null)
                  Text(
                    s.pwStrengthPlaceholder,
                    key: const Key('pw-strength-empty'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  )
                else ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _levelColor(result.level.key)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _levelColor(result.level.key),
                          ),
                        ),
                        child: Text(
                          s.pwLevelLabel(result.level.key),
                          key: const Key('pw-level'),
                          style: TextStyle(
                            color: _levelColor(result.level.key),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${s.pwEntropy}: ${result.entropy.toStringAsFixed(1)} bit',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (result.score + 1) / 5,
                      minHeight: 6,
                      color: _levelColor(result.level.key),
                      backgroundColor: AppColors.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.pwLevelDesc(result.level.key),
                    key: const Key('pw-desc'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.pwOfflineTime(
                      humanSeconds(result.offlineSec, labels: s.durationLabels),
                    ),
                    key: const Key('pw-offline'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.pwOnlineTime(
                      humanSeconds(result.onlineSec, labels: s.durationLabels),
                    ),
                    key: const Key('pw-online'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final check in result.checks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            check.ok
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 14,
                            color: check.ok
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.pwCheckText(check),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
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
