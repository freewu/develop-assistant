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
import '../hmac_digest.dart';
import 'hmac_hash_lang.dart';

/// HMAC 计算页：输入内容与密钥，一次算出 8 种 HMAC 摘要。
class HmacHashPage extends StatelessWidget {
  const HmacHashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kHmacHashLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _HmacBody(),
    );
  }
}

class _HmacBody extends StatefulWidget {
  const _HmacBody();

  @override
  State<_HmacBody> createState() => _HmacBodyState();
}

class _HmacBodyState extends State<_HmacBody> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _key = TextEditingController();

  List<HashEntry> _entries = const <HashEntry>[];
  bool _uppercase = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_compute);
    _key.addListener(_compute);
  }

  @override
  void dispose() {
    _input.removeListener(_compute);
    _key.removeListener(_compute);
    _input.dispose();
    _key.dispose();
    super.dispose();
  }

  void _compute() {
    final message = _input.text.trim();
    final key = _key.text.trim();
    setState(() {
      _entries = message.isEmpty
          ? const <HashEntry>[]
          : computeHmacs(message, key);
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
    'md5' => 'HMAC-MD5',
    'sha1' => 'HMAC-SHA1',
    'ripemd160' => 'HMAC-RipeMD160',
    'sha256' => 'HMAC-SHA256',
    'sha3' => 'HMAC-SHA3',
    'sha224' => 'HMAC-SHA224',
    'sha384' => 'HMAC-SHA384',
    'sha512' => 'HMAC-SHA512',
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HashQuickPick(keyPrefix: 'hmac', onPick: _fill),
        const SizedBox(height: 12),
        MonoField(
          fieldKey: const Key('hmac-input'),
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
            HashClearButton(key: const Key('hmac-clear'), onPressed: _clear),
            HashUppercaseChip(
              key: const Key('hmac-uppercase'),
              value: _uppercase,
              onChanged: (value) => setState(() => _uppercase = value),
            ),
            SizedBox(
              width: 240,
              child: ToolField(
                key: const Key('hmac-key'),
                controller: _key,
                hint: hashT.keyHint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_entries.isEmpty)
          Padding(
            key: const Key('hmac-empty'),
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
              keyPrefix: 'hmac',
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
