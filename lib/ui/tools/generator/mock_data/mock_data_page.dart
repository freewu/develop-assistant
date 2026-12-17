import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../generator_common.dart';
import '../generator_strings.dart';
import '../mock_data.dart';
import 'mock_data_lang.dart';

/// Mock 数据生成页。
class MockDataPage extends StatefulWidget {
  const MockDataPage({super.key});

  @override
  State<MockDataPage> createState() => _MockDataPageState();
}

class _MockDataPageState extends State<MockDataPage> {
  final TextEditingController _template = TextEditingController(
    text: kSampleTemplate,
  );
  final TextEditingController _count = TextEditingController();
  final TextEditingController _table = TextEditingController();
  final TextEditingController _output = TextEditingController();

  late MockFormat _format;
  bool _createTable = false;
  bool _csvHeader = true;
  String? _error;
  int? _rowCount;

  @override
  void initState() {
    super.initState();
    _format = getDefaultFormat();
    _count.text = '${getDefaultCount()}';
    _table.text = getDefaultTable();
  }

  @override
  void dispose() {
    _template.dispose();
    _count.dispose();
    _table.dispose();
    _output.dispose();
    super.dispose();
  }

  void _generate() {
    final s = GeneratorStrings.of(appLanguage);
    if (_template.text.trim().isEmpty) {
      _output.clear();
      setState(() {
        _error = s.mockEmptyTemplate;
        _rowCount = null;
      });
      return;
    }
    final rawCount = num.tryParse(_count.text.trim()) ?? kDefaultCount;
    final count = clampCount(rawCount);
    final table = normalizeTable(_table.text);
    _count.text = '$count';
    _table.text = table;
    setDefaultFormat(_format);
    setDefaultCount(count);
    setDefaultTable(table);
    final result = generateOutput(
      _template.text,
      GenInput(
        format: _format,
        count: count,
        tableName: table,
        createTable: _createTable,
        csvHeader: _csvHeader,
      ),
    );
    if (!result.ok) {
      _output.clear();
      setState(() {
        _error = switch (result.code) {
          'root' => s.mockRootError,
          _ => s.mockParseError,
        };
        _rowCount = null;
      });
      return;
    }
    _output.text = result.text ?? '';
    setState(() {
      _error = null;
      _rowCount = result.rows?.length ?? 0;
    });
  }

  void _clear() {
    _template.text = kSampleTemplate;
    _output.clear();
    setState(() {
      _error = null;
      _rowCount = null;
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final s = GeneratorStrings.of(appLanguage);
    final text = toolText(kMockDataLang);
    return GeneratorToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.mockBanner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MonoField(
                  label: s.mockTemplate,
                  hint: s.mockTemplateHint,
                  controller: _template,
                  copyTooltip: s.copy,
                  minLines: 10,
                  maxLines: 16,
                  fieldKey: const Key('mock-template'),
                  onCopy: () => copyGeneratorText(
                    context,
                    _template.text,
                    s.mockTemplate,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    LabeledField(
                      label: s.mockFormat,
                      child: ToolChoiceBar<MockFormat>(
                        keyPrefix: 'mock-format',
                        value: _format,
                        options: [
                          for (final def in kFormatList) (def.value, def.label),
                        ],
                        onChanged: (value) => setState(() => _format = value),
                      ),
                    ),
                    SizedBox(
                      width: 130,
                      child: LabeledField(
                        label: s.mockCount,
                        child: ToolField(
                          key: const Key('mock-count'),
                          controller: _count,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    if (_format == MockFormat.sql)
                      SizedBox(
                        width: 190,
                        child: LabeledField(
                          label: s.mockTable,
                          child: ToolField(
                            key: const Key('mock-table'),
                            controller: _table,
                            hint: kDefaultTable,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ),
                    if (_format == MockFormat.csv)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: GeneratorToggle(
                          key: const Key('mock-csv-header'),
                          label: s.mockCsvHeader,
                          value: _csvHeader,
                          onChanged: (v) => setState(() => _csvHeader = v),
                        ),
                      ),
                    if (_format == MockFormat.sql)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: GeneratorToggle(
                          key: const Key('mock-create-table'),
                          label: s.mockCreateTable,
                          value: _createTable,
                          onChanged: (v) => setState(() => _createTable = v),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ActionButton(
                      key: const Key('mock-generate'),
                      label: s.mockGenerate,
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.primary,
                      onTap: _generate,
                    ),
                    TextButton.icon(
                      key: const Key('mock-clear'),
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
                  ErrorLine(message: _error!, lineKey: const Key('mock-error')),
                ],
                if (_error == null && _rowCount != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    s.mockStats(_rowCount!),
                    key: const Key('mock-stats'),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          MonoField(
            label: s.output,
            hint: s.mockOutputHint,
            controller: _output,
            copyTooltip: s.copy,
            minLines: 12,
            maxLines: 24,
            readOnly: true,
            fieldKey: const Key('mock-output'),
            onCopy: () => copyGeneratorText(context, _output.text, s.output),
          ),
        ],
      ),
    );
  }
}
