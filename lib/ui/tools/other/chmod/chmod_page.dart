import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'chmod_core.dart';
import 'chmod_lang.dart';
import 'chmod_strings.dart';

class ChmodPage extends StatefulWidget {
  const ChmodPage({super.key});

  @override
  State<ChmodPage> createState() => _ChmodPageState();
}

class _ChmodPageState extends State<ChmodPage> {
  final _parseCtrl = TextEditingController(text: '755');
  final _nameCtrl = TextEditingController(text: 'file');
  ChmodPerm _perm = const ChmodPerm();
  String? _notice;
  bool _noticeOk = false;

  @override
  void dispose() {
    _parseCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _setBit(String target, int bit, bool checked) {
    int update(int value) => checked ? (value | bit) : (value & ~bit);
    setState(() {
      _perm = switch (target) {
        'user' => _perm.copyWith(user: update(_perm.user)),
        'group' => _perm.copyWith(group: update(_perm.group)),
        _ => _perm.copyWith(other: update(_perm.other)),
      };
    });
  }

  void _setSpecial(int bit, bool checked) {
    setState(() {
      _perm = _perm.copyWith(
        special: checked ? (_perm.special | bit) : (_perm.special & ~bit),
      );
    });
  }

  void _parse() {
    final s = chmodS;
    try {
      final r = parseChmod(_parseCtrl.text);
      setState(() {
        _perm = r.perm;
        _noticeOk = true;
        _notice = s.parseOk(modeDigits(r.perm), lsSymbol(r.perm));
      });
    } on ChmodParseException catch (e) {
      final msg = e.code == 'empty' ? s.emptyError : s.invalidError(e.token);
      setState(() {
        _noticeOk = false;
        _notice = s.parseFailed(msg);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = chmodS;
    final t = toolText(kChmodLang);
    final perm = _perm;
    final meanings = describeChmod(perm);
    final cmd = chmodCommand(perm, _nameCtrl.text);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtherBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  label: s.parseLabel,
                  child: ToolField(
                    fieldKey: const Key('chmod-parse-input'),
                    controller: _parseCtrl,
                    hint: s.parseHint,
                    onChanged: (_) => _parse(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ActionButton(
                      key: const Key('chmod-parse-run'),
                      label: s.parseButton,
                      icon: Icons.search_rounded,
                      color: AppColors.primary,
                      onTap: _parse,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.parseSynced,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_notice != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _notice!,
                    key: const Key('chmod-notice'),
                    style: TextStyle(
                      color: _noticeOk ? AppColors.primary : AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.configTitle),
                Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  children: [
                    _group('user', s.targetUser, perm.user),
                    _group('group', s.targetGroup, perm.group),
                    _group('other', s.targetOther, perm.other),
                    _specialGroup(perm.special),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _meaningHeader(s),
                      Divider(height: 12, color: AppColors.outline),
                      for (final m in meanings) _meaningRow(s, m),
                    ],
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
                LabeledField(
                  label: s.filename,
                  child: ToolField(
                    fieldKey: const Key('chmod-filename'),
                    controller: _nameCtrl,
                    hint: 'file',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 10),
                ResultRow(
                  label: s.commandLabel,
                  value: cmd,
                  valueKey: const Key('chmod-command'),
                  copyTooltip: s.copied,
                  onCopy: () => copyOtherText(context, cmd, s.copied),
                  labelWidth: 112,
                ),
                ResultRow(
                  label: s.symbolicCommandLabel,
                  value: symbolicCommand(perm, _nameCtrl.text),
                  valueKey: const Key('chmod-symbolic-command'),
                  copyTooltip: s.copied,
                  onCopy: () => copyOtherText(
                    context,
                    symbolicCommand(perm, _nameCtrl.text),
                    s.copied,
                  ),
                  labelWidth: 112,
                ),
                ResultRow(
                  label: s.lsLabel,
                  value: lsSymbol(perm),
                  valueKey: const Key('chmod-ls'),
                  copyTooltip: s.copied,
                  onCopy: () =>
                      copyOtherText(context, lsSymbol(perm), s.copied),
                  labelWidth: 112,
                ),
                ResultRow(
                  label: s.numericLabel,
                  value: modeDigits(perm),
                  valueKey: const Key('chmod-numeric'),
                  copyTooltip: s.copied,
                  onCopy: () =>
                      copyOtherText(context, modeDigits(perm), s.copied),
                  labelWidth: 112,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherSectionTitle(s.tableTitle),
                for (var i = 0; i < 8; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: SelectableText(
                            '$i',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: SelectableText(
                            bitsToChars(i),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            [
                              if (i & 4 != 0) s.read,
                              if (i & 2 != 0) s.write,
                              if (i & 1 != 0) s.exec,
                            ].join(' + ').ifEmpty(s.noPerm),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  s.specialNote,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(String target, String title, int bits) {
    final s = chmodS;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _check('$target-r', '${s.read} r', bits & 4 != 0, 4, target),
              _check('$target-w', '${s.write} w', bits & 2 != 0, 2, target),
              _check('$target-x', '${s.exec} x', bits & 1 != 0, 1, target),
            ],
          ),
        ],
      ),
    );
  }

  Widget _specialGroup(int special) {
    final s = chmodS;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.special,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _specialCheck('chmod-s-4', 'setuid (4)', special & 4 != 0, 4),
              _specialCheck('chmod-s-2', 'setgid (2)', special & 2 != 0, 2),
              _specialCheck('chmod-s-1', 'sticky (1)', special & 1 != 0, 1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _check(String key, String label, bool value, int bit, String target) =>
      FilterChip(
        key: Key('chmod-$key'),
        label: Text(label),
        selected: value,
        onSelected: (v) => _setBit(target, bit, v),
        visualDensity: VisualDensity.compact,
      );

  Widget _specialCheck(String key, String label, bool value, int bit) =>
      FilterChip(
        key: Key(key),
        label: Text(label),
        selected: value,
        onSelected: (v) => _setSpecial(bit, v),
        visualDensity: VisualDensity.compact,
      );

  Widget _meaningHeader(ChmodStrings s) {
    final style = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Expanded(flex: 2, child: Text(s.colTarget, style: style)),
        SizedBox(width: 46, child: Text(s.colNumeric, style: style)),
        SizedBox(width: 54, child: Text(s.colSymbol, style: style)),
        Expanded(flex: 3, child: Text(s.colMeaning, style: style)),
        Expanded(flex: 2, child: Text(s.colSpecial, style: style)),
      ],
    );
  }

  Widget _meaningRow(ChmodStrings s, ChmodMeaning m) {
    final target = switch (m.target) {
      'user' => s.targetUser,
      'group' => s.targetGroup,
      _ => s.targetOther,
    };
    final meaning = [
      if (m.read) s.read,
      if (m.write) s.write,
      if (m.exec) s.exec,
    ].join(' / ');
    final style = TextStyle(color: AppColors.textPrimary, fontSize: 12.5);
    final special = switch (m.special) {
      'setuid' => 'setuid',
      'setgid' => 'setgid',
      'sticky' => 'sticky',
      _ => '—',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              target,
              key: Key('chmod-row-${m.target}'),
              style: style,
            ),
          ),
          SizedBox(width: 46, child: SelectableText('${m.bits}', style: style)),
          SizedBox(
            width: 54,
            child: SelectableText(
              m.chars,
              style: style.copyWith(fontFamily: 'monospace'),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(meaning.isEmpty ? s.noPerm : meaning, style: style),
          ),
          Expanded(flex: 2, child: Text(special, style: style)),
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
