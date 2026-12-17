import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../codec_strings.dart';
import '../codec_workbench.dart';
import '../jwt_codec.dart';
import 'jwt_lang.dart';

/// JWT 解析页：把 token 拆成 header / payload / 签名三段展示。
///
/// 只做结构与 base64url 解码，**不校验签名**，也不联网。
class JwtPage extends StatefulWidget {
  const JwtPage({super.key});

  @override
  State<JwtPage> createState() => _JwtPageState();
}

class _JwtPageState extends State<JwtPage> {
  final TextEditingController _token = TextEditingController();

  JwtDecoded? _decoded;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  void _decode() {
    final text = _token.text.trim();
    if (text.isEmpty) {
      setState(() {
        _decoded = null;
        _error = cs.emptyInput;
      });
      return;
    }
    try {
      final decoded = decodeJwt(text);
      setState(() {
        _decoded = decoded;
        _error = null;
      });
    } on Object catch (error) {
      setState(() {
        _decoded = null;
        _error = cs.failed(
          error is FormatException ? error.message : error.toString(),
        );
      });
    }
  }

  void _clear() {
    _token.clear();
    setState(() {
      _decoded = null;
      _error = null;
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _copy(String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(cs.copied),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final text = toolText(kJwtLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            cs.inputLabel,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 5),
          TextField(
            key: const Key('jwt-input'),
            controller: _token,
            minLines: 3,
            maxLines: 6,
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
              hintText:
                  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxIn0.x',
              hintStyle: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontFamily: 'monospace',
              ),
              contentPadding: const EdgeInsets.all(12),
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const Key('jwt-decode'),
                onPressed: _decode,
                icon: const Icon(Icons.arrow_downward_rounded, size: 16),
                label: Text(cs.decode),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  textStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    fontFamily: appTextFontFamily(context),
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('jwt-clear'),
                onPressed: _clear,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: Text(cs.clear),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  textStyle: TextStyle(fontSize: 12.5, fontFamily: appTextFontFamily(context)),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              key: const Key('jwt-error'),
              style: TextStyle(
                color: AppColors.error,
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ],
          if (_decoded != null) ...[
            const SizedBox(height: 6),
            _JwtSection(
              title: 'Header',
              body: prettyJwtPart(_decoded!.header),
              onCopy: () => _copy(_decoded!.header.raw),
            ),
            _JwtSection(
              title: 'Payload',
              body: prettyJwtPart(_decoded!.payload),
              onCopy: () => _copy(_decoded!.payload.raw),
            ),
            _JwtSection(
              title: 'Signature',
              body: _decoded!.signatureHex.isEmpty
                  ? '（空，alg 可能是 none）'
                  : _decoded!.signatureHex,
              onCopy: () => _copy(_decoded!.signatureHex),
            ),
            _JwtClaims(payload: _decoded!.payload),
          ],
        ],
      ),
    );
  }
}

/// 一段解析结果：小标题 + 等宽文本 + 复制按钮。
class _JwtSection extends StatelessWidget {
  const _JwtSection({
    required this.title,
    required this.body,
    required this.onCopy,
  });

  final String title;
  final String body;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: cs.copy,
                onPressed: onCopy,
                iconSize: 15,
                visualDensity: VisualDensity.compact,
                color: AppColors.textSecondary,
                icon: const Icon(Icons.copy_rounded),
              ),
            ],
          ),
          SelectableText(
            body,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

/// payload 里的时间声明（iat / nbf / exp）换算成本地时间。
class _JwtClaims extends StatelessWidget {
  const _JwtClaims({required this.payload});

  final JwtPart payload;

  static const List<String> _claims = <String>['iat', 'nbf', 'exp'];

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final claim in _claims) {
      final time = jwtClaimTime(payload, claim);
      if (time == null) continue;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  claim,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                _formatTime(time),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                ),
              ),
              if (claim == 'exp') ...[
                const SizedBox(width: 8),
                _ExpiryBadge(expireAt: time),
              ],
            ],
          ),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Claims（本地时间）',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );
  }

  static String _formatTime(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
}

/// 「已过期 / 还有效」小标签。
class _ExpiryBadge extends StatelessWidget {
  const _ExpiryBadge({required this.expireAt});

  final DateTime expireAt;

  @override
  Widget build(BuildContext context) {
    final expired = expireAt.isBefore(DateTime.now());
    final color = expired ? AppColors.error : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        expired ? '已过期' : '有效',
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
