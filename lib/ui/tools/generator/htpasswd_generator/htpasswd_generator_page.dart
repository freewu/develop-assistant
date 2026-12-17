import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../generator_common.dart';
import '../generator_strings.dart';
import '../htpasswd_gen.dart';
import 'htpasswd_generator_lang.dart';

/// htpasswd 生成页。
class HtpasswdGeneratorPage extends StatefulWidget {
  const HtpasswdGeneratorPage({super.key});

  @override
  State<HtpasswdGeneratorPage> createState() => _HtpasswdGeneratorPageState();
}

class _HtpasswdGeneratorPageState extends State<HtpasswdGeneratorPage> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _salt = TextEditingController();
  final TextEditingController _output = TextEditingController();

  HtpasswdMethod _method = kDefaultHtpasswdMethod;
  int _rounds = kDefaultBcryptRounds;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _salt.dispose();
    _output.dispose();
    super.dispose();
  }

  void _generate() {
    final s = GeneratorStrings.of(appLanguage);
    try {
      final salt = _salt.text.trim();
      final line = buildHtpasswdLine(
        _username.text,
        _password.text,
        HtpasswdOptions(
          method: _method,
          rounds: _method == HtpasswdMethod.bcrypt ? _rounds : null,
          salt: _method == HtpasswdMethod.apr1 && salt.isNotEmpty ? salt : null,
        ),
      );
      _output.text = line;
      setState(() => _error = null);
    } on HtpasswdError catch (error) {
      _output.clear();
      setState(() => _error = s.htError(error.kind));
    } on Object catch (error) {
      _output.clear();
      setState(() => _error = error.toString());
    }
  }

  void _clear() {
    _username.clear();
    _password.clear();
    _salt.clear();
    _output.clear();
    setState(() => _error = null);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final text = toolText(kHtpasswdGeneratorLang);
    final rounds = <int>[
      for (var n = kBcryptRoundsMin; n <= kBcryptRoundsMax; n++) n,
    ];
    return GeneratorToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.htBanner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: s.htMethod,
                        child: ToolDropdown<HtpasswdMethod>(
                          key: const Key('htpasswd-method'),
                          value: _method,
                          width: 220,
                          options: [
                            for (final method in HtpasswdMethod.values)
                              (s.htMethodLabel(method), method),
                          ],
                          onChanged: (value) => setState(() {
                            _method = value;
                            _error = null;
                          }),
                        ),
                      ),
                    ),
                    if (_method == HtpasswdMethod.bcrypt)
                      SizedBox(
                        width: 170,
                        child: LabeledField(
                          label: s.htRounds,
                          child: ToolDropdown<int>(
                            key: const Key('htpasswd-rounds'),
                            value: _rounds,
                            width: 170,
                            options: [for (final n in rounds) ('$n', n)],
                            onChanged: (value) =>
                                setState(() => _rounds = value),
                          ),
                        ),
                      ),
                    if (_method == HtpasswdMethod.apr1)
                      SizedBox(
                        width: 200,
                        child: LabeledField(
                          label: s.htSalt,
                          child: ToolField(
                            key: const Key('htpasswd-salt'),
                            controller: _salt,
                            hint: s.htSaltHint,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 240,
                      child: LabeledField(
                        label: s.htUsername,
                        child: ToolField(
                          key: const Key('htpasswd-username'),
                          controller: _username,
                          hint: 'admin',
                          monospace: false,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: LabeledField(
                        label: s.htPassword,
                        child: ToolField(
                          key: const Key('htpasswd-password'),
                          controller: _password,
                          hint: '••••••••',
                          monospace: false,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                        ),
                      ),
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
                      key: const Key('htpasswd-generate'),
                      label: s.htGenerate,
                      icon: Icons.key_rounded,
                      color: AppColors.primary,
                      onTap: _generate,
                    ),
                    TextButton.icon(
                      key: const Key('htpasswd-clear'),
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
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  ErrorLine(
                    message: _error!,
                    lineKey: const Key('htpasswd-error'),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  s.htCommandHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          MonoField(
            label: s.output,
            hint: s.htOutputHint,
            controller: _output,
            copyTooltip: s.copy,
            minLines: 3,
            maxLines: 6,
            readOnly: true,
            fieldKey: const Key('htpasswd-output'),
            onCopy: () => copyGeneratorText(context, _output.text, s.output),
          ),
        ],
      ),
    );
  }
}
