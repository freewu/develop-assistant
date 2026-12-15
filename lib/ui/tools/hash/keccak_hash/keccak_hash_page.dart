import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../hash_digest.dart';
import '../hash_strings.dart';
import '../hash_widgets.dart';
import '../keccak_core.dart';
import 'keccak_hash_lang.dart';

/// Keccak 哈希页：一次算出原始 Keccak-224/256/384/512。
class KeccakHashPage extends StatelessWidget {
  const KeccakHashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kKeccakHashLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _KeccakBody(),
    );
  }
}

class _KeccakBody extends StatefulWidget {
  const _KeccakBody();

  @override
  State<_KeccakBody> createState() => _KeccakBodyState();
}

class _KeccakBodyState extends State<_KeccakBody> {
  final TextEditingController _input = TextEditingController();

  List<HashEntry> _entries = const <HashEntry>[];
  bool _uppercase = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_compute);
  }

  @override
  void dispose() {
    _input.removeListener(_compute);
    _input.dispose();
    super.dispose();
  }

  void _compute() {
    final text = _input.text;
    setState(() {
      _entries = text.trim().isEmpty
          ? const <HashEntry>[]
          : <HashEntry>[
              (id: 'keccak_224', hex: keccak224(text)),
              (id: 'keccak_256', hex: keccak256(text)),
              (id: 'keccak_384', hex: keccak384(text)),
              (id: 'keccak_512', hex: keccak512(text)),
            ];
    });
  }

  void _clear() {
    _input.clear();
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
    'keccak_224' => 'Keccak-224',
    'keccak_256' => 'Keccak-256',
    'keccak_384' => 'Keccak-384',
    'keccak_512' => 'Keccak-512',
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        MonoField(
          fieldKey: const Key('keccak-input'),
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
            HashClearButton(key: const Key('keccak-clear'), onPressed: _clear),
            HashUppercaseChip(
              key: const Key('keccak-uppercase'),
              value: _uppercase,
              onChanged: (value) => setState(() => _uppercase = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        HashQuickPick(keyPrefix: 'keccak', onPick: _fill),
        const SizedBox(height: 14),
        if (_entries.isEmpty)
          Padding(
            key: const Key('keccak-empty'),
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
              keyPrefix: 'keccak',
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
