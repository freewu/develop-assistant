import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/app_select.dart';
import '../../widgets/mono_field.dart';
import '../../widgets/tool_scaffold.dart';
import 'codec_strings.dart';

/// 编解码工具的页面外壳：标题栏 + 居中限宽的内容区（见 [ToolScaffold]）。
class CodecToolPage extends StatelessWidget {
  const CodecToolPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;

  /// 标题下方的一句话说明，通常取工具卖点。
  final String? subtitle;

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ToolScaffold(title: title, subtitle: subtitle, child: child);
}

/// 编解码工具通用的两栏工作台：左侧输入、右侧输出，中间一排操作按钮。
///
/// [forward] 把输入框的内容写进输出框（编码），[backward] 反过来（解码）。
/// [optionValues] 非空时会在按钮行里显示一个下拉选项，选中的值作为第二个
/// 参数传给两个回调（如 BaseX 的字母表、BCD 的码型）。
class CodecWorkbench<T> extends StatefulWidget {
  const CodecWorkbench({
    super.key,
    required this.forward,
    required this.backward,
    this.forwardLabel,
    this.backwardLabel,
    this.optionLabel,
    this.optionValues,
    this.optionText,
    this.initialOption,
    this.inputHint,
    this.outputHint,
  });

  final String Function(String input, T? option) forward;
  final String Function(String input, T? option) backward;

  /// 按钮文字，默认取通用文案的「编码 / 解码」。
  final String? forwardLabel;
  final String? backwardLabel;

  /// 选项标题与取值；为空表示这个工具没有额外选项。
  final String? optionLabel;
  final List<T>? optionValues;
  final String Function(T value)? optionText;
  final T? initialOption;

  final String? inputHint;
  final String? outputHint;

  @override
  State<CodecWorkbench<T>> createState() => _CodecWorkbenchState<T>();
}

class _CodecWorkbenchState<T> extends State<CodecWorkbench<T>> {
  final TextEditingController _input = TextEditingController();
  final TextEditingController _output = TextEditingController();

  late T? _option = widget.initialOption;

  /// 上一次操作的错误，成功时清空。
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    _output.dispose();
    super.dispose();
  }

  /// 把 [from] 的内容处理后写进 [to]。
  void _apply(
    String Function(String input, T? option) transform,
    TextEditingController from,
    TextEditingController to,
  ) {
    final text = from.text;
    if (text.trim().isEmpty) {
      setState(() => _error = cs.emptyInput);
      return;
    }
    try {
      final result = transform(text, _option);
      to.text = result;
      setState(() => _error = null);
    } on Object catch (error) {
      setState(() => _error = cs.failed(describeError(error)));
    }
  }

  void _clear() {
    _input.clear();
    _output.clear();
    setState(() => _error = null);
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
          content: Text('${cs.copied} $label'),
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
          fieldKey: const Key('codec-input'),
          label: cs.inputLabel,
          hint: widget.inputHint ?? cs.inputHint,
          controller: _input,
          copyTooltip: cs.copy,
          onCopy: () => _copy(cs.inputLabel, _input),
        ),
        const SizedBox(height: 10),
        _buildActions(),
        if (_error != null) ...[
          const SizedBox(height: 8),
          ErrorLine(message: _error!, lineKey: const Key('codec-error')),
        ],
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('codec-output'),
          label: cs.outputLabel,
          hint: widget.outputHint ?? cs.outputHint,
          controller: _output,
          copyTooltip: cs.copy,
          onCopy: () => _copy(cs.outputLabel, _output),
        ),
      ],
    );
  }

  Widget _buildActions() {
    final values = widget.optionValues;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionButton(
          key: const Key('codec-forward'),
          label: widget.forwardLabel ?? cs.encode,
          icon: Icons.arrow_downward_rounded,
          color: AppColors.primary,
          onTap: () => _apply(widget.forward, _input, _output),
        ),
        ActionButton(
          key: const Key('codec-backward'),
          label: widget.backwardLabel ?? cs.decode,
          icon: Icons.arrow_upward_rounded,
          color: AppColors.secondary,
          onTap: () => _apply(widget.backward, _output, _input),
        ),
        if (values != null && values.isNotEmpty)
          SizedBox(
            width: 190,
            child: AppSelect<T>(
              key: const Key('codec-option'),
              value: _option ?? values.first,
              items: values,
              labelOf: widget.optionText ?? (value) => '$value',
              onChanged: (value) => setState(() => _option = value),
            ),
          ),
        TextButton.icon(
          key: const Key('codec-clear'),
          onPressed: _clear,
          icon: const Icon(Icons.delete_outline_rounded, size: 16),
          label: Text(cs.clear),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            textStyle: TextStyle(
              fontSize: 12.5,
              fontFamily: appTextFontFamily(context),
            ),
          ),
        ),
      ],
    );
  }
}
