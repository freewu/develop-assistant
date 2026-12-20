import 'package:flutter/material.dart';

import 'handbook_style.dart';

/// 手册语言品牌图标：Java / Java 8 / Java 27 / PHP / Python / C++ / C / C# / Go / Rust / React / Node.js / Vue / Angular /
/// HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart / Ruby / Erlang / Chrome / VS Code / eBPF / Just 各用对应语言的标志，
/// 白色剪影通过 [color] 按当前主题和卡片配色着色。
class HandbookLanguageIcon extends StatelessWidget {
  const HandbookLanguageIcon({
    super.key,
    required this.slug,
    required this.size,
    required this.color,
  });

  final String slug;
  final double size;
  final Color color;

  static const Map<String, String> _assets = {
    'java': 'assets/handbook/java.png',
    'java8': 'assets/handbook/java.png',
    'java27': 'assets/handbook/java.png',
    'php': 'assets/handbook/php.png',
    'python': 'assets/handbook/python.png',
    'cpp': 'assets/handbook/cpp.png',
    'c': 'assets/handbook/c.png',
    'cs': 'assets/handbook/cs.png',
    'go': 'assets/handbook/go.png',
    'rust': 'assets/handbook/rust.png',
    'react': 'assets/handbook/react.png',
    'nodejs': 'assets/handbook/nodejs.png',
    'vue': 'assets/handbook/vue.png',
    'angular': 'assets/handbook/angular.png',
    'html': 'assets/handbook/html.png',
    'css': 'assets/handbook/css.png',
    'js': 'assets/handbook/js.png',
    'typescript': 'assets/handbook/typescript.png',
    'kotlin': 'assets/handbook/kotlin.png',
    'bash': 'assets/handbook/bash.png',
    'swift': 'assets/handbook/swift.png',
    'mongodb': 'assets/handbook/mongodb.png',
    'postgresql': 'assets/handbook/postgresql.png',
    'mysql': 'assets/handbook/mysql.png',
    'sqlite': 'assets/handbook/sqlite.png',
    'dart': 'assets/handbook/dart.png',
    'ruby': 'assets/handbook/ruby.png',
    'erlang': 'assets/handbook/erlang.png',
    'chrome': 'assets/handbook/chrome.png',
    'vscode': 'assets/handbook/vscode.png',
    'ebpf': 'assets/handbook/ebpf.png',
    'just': 'assets/handbook/just.png',
  };

  /// 当前语言对应的品牌图标资源路径；未知语言返回 null（走兜底图标）。
  String? get assetPath => _assets[slug];

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null) {
      return Icon(handbookIcon(slug), size: size, color: color);
    }
    return Image.asset(
      path,
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
    );
  }
}
