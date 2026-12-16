import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../formatter_strings.dart';
import '../formatter_workbench.dart';
import '../sql_format.dart';
import 'sql_formatter_lang.dart';

/// SQL 格式化页：方言 / 关键字大小写 / 对齐风格。
class SqlFormatterPage extends StatefulWidget {
  const SqlFormatterPage({super.key});

  @override
  State<SqlFormatterPage> createState() => _SqlFormatterPageState();
}

class _SqlFormatterPageState extends State<SqlFormatterPage> {
  SqlLanguage _language = SqlLanguage.mysql;
  SqlKeywordCase _keywordCase = SqlKeywordCase.upper;
  SqlIndentStyle _indentStyle = SqlIndentStyle.standard;

  String _caseLabel(SqlKeywordCase value) => switch (value) {
    SqlKeywordCase.preserve => fs.sqlCasePreserve,
    SqlKeywordCase.upper => fs.sqlCaseUpper,
    SqlKeywordCase.lower => fs.sqlCaseLower,
  };

  String _styleLabel(SqlIndentStyle value) => switch (value) {
    SqlIndentStyle.standard => fs.sqlStyleStandard,
    SqlIndentStyle.tabularLeft => fs.sqlStyleTabularLeft,
    SqlIndentStyle.tabularRight => fs.sqlStyleTabularRight,
  };

  @override
  Widget build(BuildContext context) {
    final text = toolText(kSqlFormatterLang);
    return FormatterToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: FormatterWorkbench(
        inputHint: fs.sqlInputHint,
        outputHint: fs.outputHint,
        options: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            FormatterOption<SqlLanguage>(
              label: fs.sqlDialect,
              value: _language,
              values: SqlLanguage.values,
              labelOf: (value) => value.name,
              onChanged: (value) => setState(() => _language = value),
              width: 160,
            ),
            FormatterOption<SqlKeywordCase>(
              label: fs.sqlKeywordCase,
              value: _keywordCase,
              values: SqlKeywordCase.values,
              labelOf: _caseLabel,
              onChanged: (value) => setState(() => _keywordCase = value),
              width: 160,
            ),
            FormatterOption<SqlIndentStyle>(
              label: fs.sqlIndentStyle,
              value: _indentStyle,
              values: SqlIndentStyle.values,
              labelOf: _styleLabel,
              onChanged: (value) => setState(() => _indentStyle = value),
              width: 180,
            ),
          ],
        ),
        actions: [
          FormatterAction(
            buttonKey: const Key('sql-format'),
            label: fs.sqlFormat,
            icon: Icons.auto_fix_high_rounded,
            color: AppColors.primary,
            run: (input) => FormatterOutcome(
              formatSql(
                input,
                options: SqlFormatOptions(
                  language: _language,
                  keywordCase: _keywordCase,
                  indentStyle: _indentStyle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
