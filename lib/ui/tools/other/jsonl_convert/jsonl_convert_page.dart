import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import 'jsonl_convert.dart';
import 'jsonl_convert_lang.dart';
import 'jsonl_convert_strings.dart';

enum _Direction { toJsonl, toJson }

enum _Side { json, jsonl }

/// JSONL 转换页：JSON 数组 / 单个值与 JSONL 互转。
class JsonlConvertPage extends StatefulWidget {
  const JsonlConvertPage({super.key});

  @override
  State<JsonlConvertPage> createState() => _JsonlConvertPageState();
}

class _JsonlConvertPageState extends State<JsonlConvertPage> {
  final TextEditingController _json = TextEditingController();
  final TextEditingController _jsonl = TextEditingController();

  JsonlIndent _indent = kDefaultJsonlIndent;
  bool _skipBlank = true;
  _Side? _side;
  String _stat = '';
  String? _notice;
  String? _error;

  @override
  void dispose() {
    _json.dispose();
    _jsonl.dispose();
    super.dispose();
  }

  String _dirLabel(_Direction dir) {
    final s = js;
    return dir == _Direction.toJsonl ? s.toJsonlLabel : s.toJsonLabel;
  }

  String _resultText() {
    if (_side == null) return '';
    return _side == _Side.json ? _json.text : _jsonl.text;
  }

  String _hintFor(String text, JsonlConvertStrings s) {
    final info = detectJsonlInput(text);
    return switch (info.kind) {
      JsonlInputKind.empty => '',
      JsonlInputKind.invalid => s.detectInvalid,
      JsonlInputKind.jsonl => s.detectJsonl(info.count),
      JsonlInputKind.json =>
        info.isArray == true
            ? s.detectJsonArray(info.count)
            : s.detectJsonObject,
    };
  }

  String _errorText(JsonlConvertException error, JsonlConvertStrings s) {
    return switch (error.code) {
      JsonlErrorCode.empty => s.errorEmpty(),
      JsonlErrorCode.emptyArray => s.errorEmptyArray(),
      JsonlErrorCode.jsonParse => s.errorJsonParse(error.detail),
      JsonlErrorCode.lineParse => s.errorLineParse(error.line, error.detail),
      JsonlErrorCode.blankLine => s.errorBlankLine(error.line),
      JsonlErrorCode.jsonArrayInput => s.errorJsonArrayInput,
    };
  }

  void _convert(_Direction dir) {
    final s = js;
    final primary = dir == _Direction.toJsonl ? _json.text : _jsonl.text;
    final other = dir == _Direction.toJsonl ? _jsonl.text : _json.text;
    final useOther = primary.trim().isEmpty && other.trim().isNotEmpty;
    final src = useOther ? other : primary;
    if (src.trim().isEmpty) {
      setState(() {
        _error = s.errorEmptyInput;
        _stat = '';
        _notice = null;
        _side = null;
      });
      return;
    }

    var real = useOther
        ? (dir == _Direction.toJsonl ? _Direction.toJson : _Direction.toJsonl)
        : dir;
    final info = detectJsonlInput(src);
    if (real == _Direction.toJson && info.isArray == true) {
      real = _Direction.toJsonl;
    }
    if (real == _Direction.toJsonl && info.kind == JsonlInputKind.jsonl) {
      real = _Direction.toJson;
    }
    String? notice;
    if (real != dir) {
      final kindLabel = info.isArray == true
          ? s.kindJsonArray
          : info.kind == JsonlInputKind.jsonl
          ? s.kindJsonl
          : s.kindJsonObject;
      notice = s.autoDirection(kindLabel, _dirLabel(real));
    }

    try {
      final result = real == _Direction.toJsonl
          ? jsonToJsonl(src)
          : jsonlToJson(src, indent: _indent, skipBlank: _skipBlank);
      if (real == _Direction.toJsonl) {
        _jsonl.text = result.text;
      } else {
        _json.text = result.text;
      }
      final direction = _dirLabel(real);
      final tip = result.single
          ? s.convertedSingle(direction)
          : s.converted(result.count, direction);
      setState(() {
        _side = real == _Direction.toJsonl ? _Side.jsonl : _Side.json;
        _stat = tip;
        _notice = notice;
        _error = null;
      });
    } on JsonlConvertException catch (error) {
      setState(() {
        _error = _errorText(error, s);
        _stat = '';
        _notice = null;
        _side = null;
      });
    }
  }

  void _loadSample() {
    _json.text = kJsonlSampleJson;
    _jsonl.clear();
    _side = null;
    _stat = '';
    _notice = null;
    _error = null;
    _convert(_Direction.toJsonl);
  }

  void _clear() {
    _json.clear();
    _jsonl.clear();
    setState(() {
      _side = null;
      _stat = '';
      _notice = null;
      _error = null;
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _copyText(String text) async {
    if (text.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final s = js;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(s.copied), duration: const Duration(seconds: 1)),
      );
  }

  void _onEdited() {
    if (_error == null) {
      setState(() {});
    } else {
      setState(() => _error = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = js;
    final text = toolText(kJsonlConvertLang);
    final jsonHint = _hintFor(_json.text, s);
    final jsonlHint = _hintFor(_jsonl.text, s);
    final canCopy = _side != null && _resultText().trim().isNotEmpty;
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
          const SizedBox(height: 10),
          ToolCard(
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('jsonl-sample'),
                  onPressed: _loadSample,
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: Text(s.loadSample),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(color: AppColors.outline),
                    textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.indent,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ToolDropdown<JsonlIndent>(
                      key: const Key('jsonl-indent'),
                      value: _indent,
                      width: 120,
                      options: [
                        for (final item in kJsonlIndentList)
                          (s.indentLabel(item), item),
                      ],
                      onChanged: (value) => setState(() => _indent = value),
                    ),
                  ],
                ),
                FilterChip(
                  key: const Key('jsonl-skip-blank'),
                  label: Text(s.skipBlank),
                  selected: _skipBlank,
                  onSelected: (value) => setState(() => _skipBlank = value),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: _skipBlank
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: _skipBlank ? AppColors.primary : AppColors.outline,
                  ),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          MonoField(
            fieldKey: const Key('jsonl-json-input'),
            label: s.jsonLabel,
            hint: s.jsonHint,
            controller: _json,
            onCopy: () => _copyText(_json.text),
            copyTooltip: s.copy,
            minLines: 6,
            maxLines: 12,
            onChanged: (_) => _onEdited(),
          ),
          if (jsonHint.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              jsonHint,
              key: const Key('jsonl-json-hint'),
              style: TextStyle(
                color:
                    detectJsonlInput(_json.text).kind == JsonlInputKind.invalid
                    ? AppColors.warning
                    : AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                key: const Key('jsonl-to-jsonl'),
                onPressed: () => _convert(_Direction.toJsonl),
                icon: const Icon(Icons.arrow_downward_rounded, size: 16),
                label: Text(s.toJsonlLabel),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  textStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFamily: appTextFontFamily(context),
                  ),
                ),
              ),
              FilledButton.icon(
                key: const Key('jsonl-to-json'),
                onPressed: () => _convert(_Direction.toJson),
                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                label: Text(s.toJsonLabel),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.onSecondary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  textStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFamily: appTextFontFamily(context),
                  ),
                ),
              ),
              OutlinedButton.icon(
                key: const Key('jsonl-copy'),
                onPressed: canCopy ? () => _copyText(_resultText()) : null,
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: Text(s.copyResult),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: AppColors.outline),
                  textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              OutlinedButton.icon(
                key: const Key('jsonl-clear'),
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
          if (_error != null) ...[
            const SizedBox(height: 8),
            ErrorLine(message: _error!, lineKey: const Key('jsonl-error')),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 8),
            Text(
              _notice!,
              key: const Key('jsonl-notice'),
              style: TextStyle(color: AppColors.primary, fontSize: 11.5),
            ),
          ],
          if (_stat.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _stat,
                    key: const Key('jsonl-stat'),
                    style: TextStyle(color: AppColors.primary, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          MonoField(
            fieldKey: const Key('jsonl-jsonl-input'),
            label: s.jsonlLabel,
            hint: s.jsonlHint,
            controller: _jsonl,
            onCopy: () => _copyText(_jsonl.text),
            copyTooltip: s.copy,
            minLines: 6,
            maxLines: 12,
            onChanged: (_) => _onEdited(),
          ),
          if (jsonlHint.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              jsonlHint,
              key: const Key('jsonl-jsonl-hint'),
              style: TextStyle(
                color:
                    detectJsonlInput(_jsonl.text).kind == JsonlInputKind.invalid
                    ? AppColors.warning
                    : AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            s.footnote,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
