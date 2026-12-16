import 'dart:convert';

import 'xml_format.dart';

export 'xml_format.dart' show formatSvg, minifySvg;

/// SVG 处理模式。
enum SvgMode { pretty, min }

/// SVG 优化结果：文本与前后 UTF-8 字节数。
class SvgOptimizeResult {
  const SvgOptimizeResult({
    required this.data,
    required this.beforeBytes,
    required this.afterBytes,
  });

  final String data;
  final int beforeBytes;
  final int afterBytes;
}

/// 美化 / 压缩 SVG，并统计前后字节数。
SvgOptimizeResult optimizeSvg(
  String source, {
  SvgMode mode = SvgMode.min,
  int indentSize = 2,
}) {
  final data = switch (mode) {
    SvgMode.pretty => formatSvg(source, indentSize: indentSize),
    SvgMode.min => minifySvg(source),
  };
  return SvgOptimizeResult(
    data: data,
    beforeBytes: utf8.encode(source).length,
    afterBytes: utf8.encode(data).length,
  );
}
