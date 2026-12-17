import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/app_select.dart';
import '../../widgets/mono_field.dart';
import '../../widgets/tool_scaffold.dart';
import 'formatter_strings.dart';

/// 格式化工具的页面外壳：标题栏 + 居中限宽的内容区（见 [ToolScaffold]）。
class FormatterToolPage extends StatelessWidget {
  const FormatterToolPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ToolScaffold(title: title, subtitle: subtitle, child: child);
}

/// 一次格式化操作的结果：输出文本与可选的说明（体积变化、指纹校验等）。
class FormatterOutcome {
  const FormatterOutcome(this.text, {this.note});

  final String text;

  /// 显示在结果上方的灰色 / 绿色说明行，如「体积: 100 B → 70 B (节省 30%)」。
  final String? note;
}

/// 工作台上的一颗操作按钮（格式化 / 压缩 / 解密……）。
class FormatterAction {
  const FormatterAction({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.color,
    required this.run,
  });

  final Key buttonKey;
  final String label;
  final IconData icon;
  final Color color;

  /// 把输入框文本转成结果；抛出异常时显示错误行。
  final FormatterOutcome Function(String input) run;
}

/// 格式化工具通用的两栏工作台：输入框 → 选项行 → 操作按钮 → 说明 / 错误 → 输出框。
class FormatterWorkbench extends StatefulWidget {
  const FormatterWorkbench({
    super.key,
    required this.inputHint,
    required this.outputHint,
    required this.actions,
    this.options,
  });

  final String inputHint;
  final String outputHint;

  /// 操作按钮，按顺序展示；清空按钮自动追加在最后。
  final List<FormatterAction> actions;

  /// 选项区（缩进下拉、模式胶囊……），为空时不占高度。
  final Widget? options;

  @override
  State<FormatterWorkbench> createState() => _FormatterWorkbenchState();
}

class _FormatterWorkbenchState extends State<FormatterWorkbench> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _output = TextEditingController();

  String? _error;
  String? _note;

  @override
  void dispose() {
    _input.dispose();
    _output.dispose();
    super.dispose();
  }

  void _run(FormatterAction action) {
    final text = _input.text;
    if (text.trim().isEmpty) {
      setState(() {
        _error = fs.emptyInput;
        _note = null;
      });
      return;
    }
    try {
      final outcome = action.run(text);
      _output.text = outcome.text;
      setState(() {
        _error = null;
        _note = outcome.note;
      });
    } on Object catch (error) {
      _output.clear();
      setState(() {
        _error = fs.failed(describeError(error));
        _note = null;
      });
    }
  }

  void _clear() {
    _input.clear();
    _output.clear();
    setState(() {
      _error = null;
      _note = null;
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _copy(String label, TextEditingController controller) async {
    final text = controller.text;
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${fs.copied} $label'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoField(
          fieldKey: const Key('formatter-input'),
          label: fs.inputLabel,
          hint: widget.inputHint,
          controller: _input,
          copyTooltip: fs.copy,
          onCopy: () => _copy(fs.inputLabel, _input),
        ),
        if (widget.options != null) ...[
          const SizedBox(height: 10),
          widget.options!,
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final action in widget.actions)
              ActionButton(
                key: action.buttonKey,
                label: action.label,
                icon: action.icon,
                color: action.color,
                onTap: () => _run(action),
              ),
            TextButton.icon(
              key: const Key('formatter-clear'),
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text(fs.clear),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          ErrorLine(message: _error!, lineKey: const Key('formatter-error')),
        ],
        if (_note != null && _error == null) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _note!,
                  key: const Key('formatter-note'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('formatter-output'),
          label: fs.outputLabel,
          hint: widget.outputHint,
          controller: _output,
          copyTooltip: fs.copy,
          onCopy: () => _copy(fs.outputLabel, _output),
          readOnly: true,
        ),
      ],
    );
  }
}

/// 工具页常见的「标签 + 下拉」选项组，宽度按需给。
class FormatterOption<T> extends StatelessWidget {
  const FormatterOption({
    super.key,
    required this.label,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.width = 170,
  });

  final String label;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AppSelect<T>(
        label: label,
        value: value,
        items: values,
        labelOf: labelOf,
        onChanged: onChanged,
      ),
    );
  }
}

/// 布尔选项开关（保留空行 / 移除注释 / 单行输出……）。
class FormatterToggle extends StatelessWidget {
  const FormatterToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 19),
      child: FilterChip(
        label: Text(label),
        selected: value,
        onSelected: onChanged,
        labelStyle: TextStyle(
          fontSize: 12,
          color: value ? AppColors.primary : AppColors.textSecondary,
        ),
        selectedColor: AppColors.primaryContainer,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: value ? AppColors.primary : AppColors.outline),
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
