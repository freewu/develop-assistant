import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_theme.dart';
import '../../widgets/mono_field.dart';
import '../../widgets/tool_scaffold.dart';
import 'crypto_strings.dart';

/// 古典 / 文本类密码工具共用的页面：内容 + 一个文本参数 → 加密 / 解密。
///
/// 凯撒（位移量）、维吉尼亚与希尔（密钥）、栅栏（栏数）、Cisco Type 7（盐偏移）
/// 的界面完全一样，只有文案与算法不同，所以页面写在这里，各工具目录里只留薄薄一层。
class TextCipherToolPage extends StatelessWidget {
  const TextCipherToolPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.paramLabel,
    required this.paramHint,
    required this.paramInitial,
    required this.encrypt,
    required this.decrypt,
    this.paramOptional = false,
    this.inputHint,
  });

  final String title;
  final String? subtitle;

  /// 参数输入框上方的小标题与下方提示。
  final String paramLabel;
  final String paramHint;

  /// 参数初始值（空串表示默认留空）。
  final String paramInitial;

  /// 参数允许留空（如 Type 7 的盐偏移留空即随机）。
  final bool paramOptional;

  /// 加密：内容 + 参数 → 结果。
  final String Function(String input, String param) encrypt;

  /// 解密：内容 + 参数 → 结果。
  final String Function(String input, String param) decrypt;

  final String? inputHint;

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: title,
      subtitle: subtitle,
      child: _TextCipherBody(
        paramLabel: paramLabel,
        paramHint: paramHint,
        paramInitial: paramInitial,
        paramOptional: paramOptional,
        encrypt: encrypt,
        decrypt: decrypt,
        inputHint: inputHint,
      ),
    );
  }
}

class _TextCipherBody extends StatefulWidget {
  const _TextCipherBody({
    required this.paramLabel,
    required this.paramHint,
    required this.paramInitial,
    required this.paramOptional,
    required this.encrypt,
    required this.decrypt,
    required this.inputHint,
  });

  final String paramLabel;
  final String paramHint;
  final String paramInitial;
  final bool paramOptional;
  final String Function(String input, String param) encrypt;
  final String Function(String input, String param) decrypt;
  final String? inputHint;

  @override
  State<_TextCipherBody> createState() => _TextCipherBodyState();
}

class _TextCipherBodyState extends State<_TextCipherBody> {
  final TextEditingController _content = TextEditingController();
  final TextEditingController _result = TextEditingController();
  late final TextEditingController _param = TextEditingController(
    text: widget.paramInitial,
  );

  /// 上一次操作的错误，成功时清空。
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    _result.dispose();
    _param.dispose();
    super.dispose();
  }

  void _run(String Function(String input, String param) transform) {
    final text = _content.text;
    if (text.trim().isEmpty) {
      setState(() => _error = cryptoT.noContent);
      return;
    }
    final param = _param.text.trim();
    if (!widget.paramOptional && param.isEmpty) {
      setState(() => _error = cryptoT.noKey);
      return;
    }
    try {
      _result.text = transform(text, param);
      setState(() => _error = null);
    } on Object catch (error) {
      setState(() => _error = cryptoT.failed(describeError(error)));
    }
  }

  void _clear() {
    _content.clear();
    _result.clear();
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
          content: Text('${cryptoT.copied} $label'),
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
          fieldKey: const Key('text-cipher-input'),
          label: cryptoT.contentLabel,
          hint: widget.inputHint ?? cryptoT.contentHint,
          controller: _content,
          copyTooltip: cryptoT.copy,
          onCopy: () => _copy(cryptoT.contentLabel, _content),
        ),
        const SizedBox(height: 12),
        _paramField(),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ActionButton(
              key: const Key('text-cipher-encrypt'),
              label: cryptoT.encrypt,
              icon: Icons.lock_rounded,
              color: AppColors.primary,
              onTap: () => _run(widget.encrypt),
            ),
            ActionButton(
              key: const Key('text-cipher-decrypt'),
              label: cryptoT.decrypt,
              icon: Icons.lock_open_rounded,
              color: AppColors.secondary,
              onTap: () => _run(widget.decrypt),
            ),
            TextButton.icon(
              key: const Key('text-cipher-clear'),
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline_rounded, size: 16),
              label: Text(cryptoT.clear),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          ErrorLine(message: _error!, lineKey: const Key('text-cipher-error')),
        ],
        const SizedBox(height: 10),
        MonoField(
          fieldKey: const Key('text-cipher-output'),
          label: cryptoT.resultLabel,
          hint: cryptoT.resultHint,
          controller: _result,
          copyTooltip: cryptoT.copy,
          onCopy: () => _copy(cryptoT.resultLabel, _result),
        ),
      ],
    );
  }

  /// 参数行：小标题 + 单行输入框 + 提示。
  Widget _paramField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.paramLabel,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 240,
          child: TextField(
            key: const Key('text-cipher-param'),
            controller: _param,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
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
        ),
        const SizedBox(height: 4),
        Text(
          widget.paramHint,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
        ),
      ],
    );
  }
}
