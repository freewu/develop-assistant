import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/tool_scaffold.dart';
import '../hash_digest.dart';
import '../hash_strings.dart';
import 'hash_value_lang.dart';

/// Hash 值计算页：边输入边算出 MD5 / SHA / SHA3 / SM3 等全部摘要。
class HashValuePage extends StatelessWidget {
  const HashValuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kHashValueLang);
    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: const _HashBody(),
    );
  }
}

class _HashBody extends StatefulWidget {
  const _HashBody();

  @override
  State<_HashBody> createState() => _HashBodyState();
}

class _HashBodyState extends State<_HashBody> {
  final TextEditingController _input = TextEditingController();

  /// 当前输入的摘要结果，输入框为空时为空列表。
  List<HashEntry> _entries = const <HashEntry>[];

  /// 结果是否以大写展示。
  bool _uppercase = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(_recompute);
  }

  @override
  void dispose() {
    _input.removeListener(_recompute);
    _input.dispose();
    super.dispose();
  }

  void _recompute() {
    final text = _input.text;
    setState(() {
      _entries = text.isEmpty ? const <HashEntry>[] : computeHashes(text);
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

  /// 摘要结果在界面上的标签：MD5 的两种长度走文案，其余直接写算法名。
  String _labelOf(String id) => switch (id) {
    'md5-16' => hashT.md516Label,
    'md5' => hashT.md532Label,
    'ripemd160' => 'RipeMD-160',
    'sha1' => 'SHA-1',
    'sha224' => 'SHA-224',
    'sha256' => 'SHA-256',
    'sha384' => 'SHA-384',
    'sha512' => 'SHA-512',
    'sha3' => 'SHA3-512',
    'sm3' => 'SM3',
    _ => id,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoField(
          fieldKey: const Key('hash-input'),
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
          children: [
            TextButton.icon(
              key: const Key('hash-clear'),
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text(hashT.clear),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(
                  fontSize: 12.5,
                  fontFamily: appTextFontFamily(context),
                ),
              ),
            ),
            FilterChip(
              key: const Key('hash-uppercase'),
              label: Text(hashT.uppercase),
              selected: _uppercase,
              onSelected: (value) => setState(() => _uppercase = value),
              labelStyle: TextStyle(
                fontSize: 12,
                color: _uppercase ? AppColors.primary : AppColors.textSecondary,
              ),
              selectedColor: AppColors.primaryContainer,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: _uppercase ? AppColors.primary : AppColors.outline,
              ),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _QuickPasswords(onPick: _fill),
        const SizedBox(height: 14),
        if (_entries.isEmpty)
          Padding(
            key: const Key('hash-empty'),
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              hashT.emptyResult,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
          )
        else
          for (final entry in _entries)
            _DigestRow(
              id: entry.id,
              label: _labelOf(entry.id),
              value: _uppercase ? entry.hex.toUpperCase() : entry.hex,
              copyTooltip: hashT.copy,
              onCopy: () => _copy(
                _labelOf(entry.id),
                _uppercase ? entry.hex.toUpperCase() : entry.hex,
              ),
            ),
      ],
    );
  }
}

/// 「常用弱口令」一行，点一下就把该口令填进输入框。
class _QuickPasswords extends StatelessWidget {
  const _QuickPasswords({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          hashT.quickLabel,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        for (final password in kDefaultPasswordList)
          ActionChip(
            key: Key('hash-pick-$password'),
            label: Text(password),
            onPressed: () => onPick(password),
            labelStyle: TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
            ),
            backgroundColor: AppColors.surface,
            side: BorderSide(color: AppColors.outline),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

/// 单条摘要：算法名 + 只读十六进制值 + 复制按钮。
class _DigestRow extends StatelessWidget {
  const _DigestRow({
    required this.id,
    required this.label,
    required this.value,
    required this.copyTooltip,
    required this.onCopy,
  });

  final String id;
  final String label;
  final String value;
  final String copyTooltip;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              key: Key('hash-result-$id'),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.45,
                fontFamily: 'monospace',
              ),
            ),
          ),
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
    );
  }
}
