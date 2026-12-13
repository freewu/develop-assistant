import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_i18n.dart';

/// 复制一条命令到剪贴板并给出提示。
///
/// 列表页的搜索结果与详情页共用：点命令整行、点复制按钮都走这里，
/// 保证「复制成功」的反馈一致。
Future<void> copyCommand(BuildContext context, String command) async {
  await Clipboard.setData(ClipboardData(text: command));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(ct.copied), duration: const Duration(seconds: 1)),
    );
}
