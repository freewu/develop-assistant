import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../hash_digest.dart';
import '../hash_strings.dart';
import '../hash_widgets.dart';
import '../keccak_core.dart';
import 'sha3_hash_lang.dart';

/// SHA3 / SHAKE 哈希页：一次算出 SHA3 家族与可指定长度的 SHAKE 输出。
class Sha3HashPage extends StatelessWidget {
  const Sha3HashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSha3HashLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _Sha3Body(),
    );
  }
}

class _Sha3Body extends StatefulWidget {
  const _Sha3Body();

  @override
  State<_Sha3Body> createState() => _Sha3BodyState();
}

class _Sha3BodyState extends State<_Sha3Body> {
  static const int _defaultShakeBits = 256;
  static const int _shakeMin = 8;
  static const int _shakeMax = 8192;

  final TextEditingController _input = TextEditingController();
  final TextEditingController _shakeBitsInput = TextEditingController(
    text: '$_defaultShakeBits',
  );

  List<HashEntry> _entries = const <HashEntry>[];
  bool _uppercase = false;
  int _shakeBits = _defaultShakeBits;
  bool _shakeBitsError = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_compute);
    _shakeBitsInput.addListener(_onShakeBitsChanged);
  }

  @override
  void dispose() {
    _input.removeListener(_compute);
    _shakeBitsInput.removeListener(_onShakeBitsChanged);
    _input.dispose();
    _shakeBitsInput.dispose();
    super.dispose();
  }

  List<HashEntry> _calc(String text, int bits) => <HashEntry>[
    (id: 'sha3_224', hex: sha3224(text)),
    (id: 'sha3_256', hex: sha3256(text)),
    (id: 'sha3_384', hex: sha3384(text)),
    (id: 'sha3_512', hex: sha3512(text)),
    (id: 'shake128', hex: shake128(text, bits)),
    (id: 'shake256', hex: shake256(text, bits)),
  ];

  void _compute() {
    final text = _input.text;
    setState(() {
      _entries = text.trim().isEmpty
          ? const <HashEntry>[]
          : _calc(text, _shakeBits);
    });
  }

  void _onShakeBitsChanged() {
    final raw = _shakeBitsInput.text.trim();
    final bits = int.tryParse(raw);
    final valid =
        bits != null && bits >= _shakeMin && bits <= _shakeMax && bits % 8 == 0;
    setState(() {
      _shakeBitsError = !valid;
      if (valid) {
        _shakeBits = bits;
        final text = _input.text;
        if (text.trim().isNotEmpty) {
          _entries = _calc(text, bits);
        }
      }
    });
  }

  void _clear() {
    _input.clear();
    _shakeBitsInput.text = '$_defaultShakeBits';
    FocusScope.of(context).unfocus();
  }

  void _fill(String password) {
    _input.text = password;
    _input.selection = TextSelection.collapsed(offset: password.length);
  }

  Future<void> _copy(String label, String value) async {
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${hashT.copied} $label'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  String _labelOf(String id) => switch (id) {
    'sha3_224' => 'SHA3-224',
    'sha3_256' => 'SHA3-256',
    'sha3_384' => 'SHA3-384',
    'sha3_512' => 'SHA3-512',
    'shake128' => 'SHAKE128 ($_shakeBits bit)',
    'shake256' => 'SHAKE256 ($_shakeBits bit)',
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MonoField(
          fieldKey: const Key('sha3-input'),
          label: hashT.contentLabel,
          hint: hashT.contentHint,
          controller: _input,
          copyTooltip: hashT.copy,
          onCopy: () => _copy(hashT.contentLabel, _input.text),
          minLines: 4,
          maxLines: 10,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            HashClearButton(key: const Key('sha3-clear'), onPressed: _clear),
            HashUppercaseChip(
              key: const Key('sha3-uppercase'),
              value: _uppercase,
              onChanged: (value) => setState(() => _uppercase = value),
            ),
            Tooltip(
              message: hashT.shakeTip,
              child: Text(
                hashT.shakeLenLabel,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            SizedBox(
              width: 110,
              child: ToolField(
                key: const Key('sha3-shake-bits'),
                controller: _shakeBitsInput,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
            ),
          ],
        ),
        if (_shakeBitsError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              hashT.shakeBitsInvalid,
              key: const Key('sha3-shake-error'),
              style: TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
        const SizedBox(height: 12),
        HashQuickPick(keyPrefix: 'sha3', onPick: _fill),
        const SizedBox(height: 14),
        if (_entries.isEmpty)
          Padding(
            key: const Key('sha3-empty'),
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              hashT.emptyResult,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          )
        else
          for (final entry in _entries)
            HashResultRow(
              keyPrefix: 'sha3',
              id: entry.id,
              label: _labelOf(entry.id),
              value: _uppercase ? entry.hex.toUpperCase() : entry.hex,
              onCopy: () => _copy(
                _labelOf(entry.id),
                _uppercase ? entry.hex.toUpperCase() : entry.hex,
              ),
            ),
      ],
    );
  }
}
