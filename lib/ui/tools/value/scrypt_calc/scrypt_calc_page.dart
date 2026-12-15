import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../hash/hash_widgets.dart';
import '../kdf_core.dart';
import '../kdf_strings.dart';
import 'scrypt_calc_lang.dart';

const List<(String, int)> _kNOptions = <(String, int)>[
  ('1024 (2^10)', 1024),
  ('2048 (2^11)', 2048),
  ('4096 (2^12)', 4096),
  ('8192 (2^13)', 8192),
  ('16384 (2^14)', 16384),
  ('32768 (2^15)', 32768),
  ('65536 (2^16)', 65536),
];

/// Scrypt 派生密钥：口令、盐与 N / r / p 参数派生密钥。
class ScryptCalcPage extends StatelessWidget {
  const ScryptCalcPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = toolText(kValueScryptCalcLang);
    return ToolScaffold(
      title: info.name,
      subtitle: info.tagline,
      child: const _ScryptBody(),
    );
  }
}

class _ScryptBody extends StatefulWidget {
  const _ScryptBody();

  @override
  State<_ScryptBody> createState() => _ScryptBodyState();
}

class _ScryptBodyState extends State<_ScryptBody> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _salt = TextEditingController(
    text: randomSaltHex(),
  );
  final TextEditingController _r = TextEditingController(text: '8');
  final TextEditingController _p = TextEditingController(text: '1');
  final TextEditingController _dkLen = TextEditingController(text: '32');
  final TextEditingController _output = TextEditingController();

  int _n = 16384;
  bool _uppercase = false;
  bool _busy = false;
  String _hex = '';
  String? _error;
  int _costMs = 0;

  @override
  void dispose() {
    _password.dispose();
    _salt.dispose();
    _r.dispose();
    _p.dispose();
    _dkLen.dispose();
    _output.dispose();
    super.dispose();
  }

  String _format(String hex) => _uppercase ? hex.toUpperCase() : hex;

  void _syncOutput() {
    final text = _hex.isEmpty ? '' : _format(_hex);
    _output.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> _calc() async {
    final password = _password.text;
    final salt = _salt.text.trim();
    if (password.trim().isEmpty) {
      setState(() {
        _error = kdfT.passwordRequired;
        _hex = '';
        _costMs = 0;
        _syncOutput();
      });
      return;
    }
    if (salt.isEmpty) {
      setState(() {
        _error = kdfT.saltRequired;
        _hex = '';
        _costMs = 0;
        _syncOutput();
      });
      return;
    }
    final r = int.tryParse(_r.text.trim());
    final p = int.tryParse(_p.text.trim());
    final dkLen = int.tryParse(_dkLen.text.trim());
    if (r == null || r < 1 || r > 32 || p == null || p < 1 || p > 16) {
      setState(() {
        _error = '参数 r / p 超出范围';
        _hex = '';
        _costMs = 0;
        _syncOutput();
      });
      return;
    }
    if (dkLen == null || dkLen < 16 || dkLen > 256) {
      setState(() {
        _error = kdfT.derivedBytesInvalid;
        _hex = '';
        _costMs = 0;
        _syncOutput();
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    // 先让计算中的状态渲染一帧，再执行同步 scrypt。
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    final watch = Stopwatch()..start();
    try {
      final hex = scryptDerive(password, salt, n: _n, r: r, p: p, dkLen: dkLen);
      watch.stop();
      setState(() {
        _busy = false;
        _hex = hex;
        _costMs = watch.elapsedMilliseconds;
        _error = null;
        _syncOutput();
      });
    } catch (e) {
      setState(() {
        _busy = false;
        _hex = '';
        _costMs = 0;
        _error = describeError(e);
        _syncOutput();
      });
    }
  }

  void _clear() {
    _password.clear();
    setState(() {
      _hex = '';
      _error = null;
      _costMs = 0;
      _syncOutput();
    });
    FocusScope.of(context).unfocus();
  }

  void _randomSalt() {
    _salt.text = randomSaltHex();
    _salt.selection = TextSelection.collapsed(offset: _salt.text.length);
  }

  Future<void> _copyResult() async {
    final text = _output.text;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${kdfT.copied} ${kdfT.derivedKeyLabel}'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KiB';
    }
    return '$bytes ${kdfT.bytesUnit}';
  }

  @override
  Widget build(BuildContext context) {
    final r = int.tryParse(_r.text.trim()) ?? 8;
    final memoryBytes = 128 * _n * (r > 0 ? r : 8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _tag(kdfT.passwordLabel),
            _tag(kdfT.saltLabel),
            _tag(kdfT.scryptParamsTip),
            _tag('${kdfT.memoryUsage}: ${_formatBytes(memoryBytes)}'),
          ],
        ),
        const SizedBox(height: 10),
        ToolCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FieldRow(
                children: <Widget>[
                  LabeledField(
                    label: kdfT.passwordLabel,
                    child: SizedBox(
                      width: 260,
                      child: ToolField(
                        key: const Key('scrypt-password'),
                        controller: _password,
                        hint: kdfT.scryptPasswordHint,
                      ),
                    ),
                  ),
                  LabeledField(
                    label: kdfT.saltLabel,
                    child: SizedBox(
                      width: 300,
                      child: ToolField(
                        key: const Key('scrypt-salt'),
                        controller: _salt,
                        hint: kdfT.scryptSaltHint,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('scrypt-random-salt'),
                    onPressed: _randomSalt,
                    icon: const Icon(Icons.casino_rounded, size: 16),
                    label: Text(kdfT.randomSalt),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FieldRow(
                children: <Widget>[
                  LabeledField(
                    label: 'N',
                    child: KeyedSubtree(
                      key: const Key('scrypt-n'),
                      child: ToolDropdown<int>(
                        value: _n,
                        width: 160,
                        options: _kNOptions,
                        onChanged: (value) => setState(() => _n = value),
                      ),
                    ),
                  ),
                  LabeledField(
                    label: 'r',
                    child: SizedBox(
                      width: 90,
                      child: ToolField(
                        key: const Key('scrypt-r'),
                        controller: _r,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  LabeledField(
                    label: 'p',
                    child: SizedBox(
                      width: 90,
                      child: ToolField(
                        key: const Key('scrypt-p'),
                        controller: _p,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ),
                  LabeledField(
                    label: '${kdfT.derivedLengthLabel} (${kdfT.bytesUnit})',
                    child: SizedBox(
                      width: 120,
                      child: ToolField(
                        key: const Key('scrypt-dklen'),
                        controller: _dkLen,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ErrorLine(
              message: _error!,
              lineKey: const Key('scrypt-error'),
            ),
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.icon(
              key: const Key('scrypt-compute'),
              onPressed: _busy ? null : _calc,
              icon: _busy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded, size: 18),
              label: Text(_busy ? kdfT.calculating : kdfT.deriveButton),
            ),
            HashUppercaseChip(
              key: const Key('scrypt-uppercase'),
              value: _uppercase,
              onChanged: (value) {
                setState(() {
                  _uppercase = value;
                  _syncOutput();
                });
              },
            ),
            HashClearButton(key: const Key('scrypt-clear'), onPressed: _clear),
            if (_costMs > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  kdfT.costMs(_costMs),
                  key: const Key('scrypt-cost'),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('scrypt-result'),
          label: kdfT.derivedKeyLabel,
          hint: kdfT.scryptResultHint,
          controller: _output,
          readOnly: true,
          copyTooltip: kdfT.copy,
          onCopy: _copyResult,
          minLines: 5,
          maxLines: 10,
        ),
      ],
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11.5,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
