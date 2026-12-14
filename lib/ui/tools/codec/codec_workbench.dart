import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/app_select.dart';
import 'codec_strings.dart';

/// 编解码工具的页面外壳：标题栏 + 居中限宽的内容区。
///
/// 这些页面由工具页的卡片压栈打开，外层 tab 的导航栏仍然保留，所以自带
/// 一个 [AppBar] 提供返回按钮。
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: child,
          ),
        ),
      ),
    );
  }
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
      setState(() => _error = cs.failed(_describe(error)));
    }
  }

  /// 自定义异常直接取其 message；其它异常去掉 `Exception: ` 前缀。
  static String _describe(Object error) {
    final text = error.toString();
    if (text.startsWith('Exception: ')) return text.substring(11);
    if (text.startsWith('FormatException: ')) return text.substring(17);
    return text;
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
        _CodecField(
          key: const Key('codec-input'),
          label: cs.inputLabel,
          hint: widget.inputHint ?? cs.inputHint,
          controller: _input,
          onCopy: () => _copy(cs.inputLabel, _input),
        ),
        const SizedBox(height: 10),
        _buildActions(),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 14,
                color: AppColors.error,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _error!,
                  key: const Key('codec-error'),
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        _CodecField(
          key: const Key('codec-output'),
          label: cs.outputLabel,
          hint: widget.outputHint ?? cs.outputHint,
          controller: _output,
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
        _ActionButton(
          key: const Key('codec-forward'),
          label: widget.forwardLabel ?? cs.encode,
          icon: Icons.arrow_downward_rounded,
          color: AppColors.primary,
          onTap: () => _apply(widget.forward, _input, _output),
        ),
        _ActionButton(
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
            textStyle: const TextStyle(fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// 带标题、等宽字体与复制按钮的多行输入框。
class _CodecField extends StatelessWidget {
  const _CodecField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.onCopy,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const Spacer(),
            IconButton(
              tooltip: cs.copy,
              onPressed: onCopy,
              visualDensity: VisualDensity.compact,
              iconSize: 15,
              color: AppColors.textSecondary,
              icon: const Icon(Icons.copy_rounded),
            ),
          ],
        ),
        TextField(
          controller: controller,
          minLines: 6,
          maxLines: 14,
          style: TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.textPrimary,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.surface,
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              fontFamily: 'monospace',
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
