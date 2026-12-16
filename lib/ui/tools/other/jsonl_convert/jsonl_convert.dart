/// JSONL 转换核心：JSON 数组（或单个 JSON 值）↔ JSONL（每行一条 JSON）。
///
/// 纯 Dart 实现，不依赖 Flutter / 浏览器 API，方便直接单测。
library;

import 'dart:convert';

/// JSONL → JSON 的输出缩进。
enum JsonlIndent { two, four, tab }

/// 界面里按顺序展示的全部缩进选项。
const List<JsonlIndent> kJsonlIndentList = <JsonlIndent>[
  JsonlIndent.two,
  JsonlIndent.four,
  JsonlIndent.tab,
];

const JsonlIndent kDefaultJsonlIndent = JsonlIndent.two;

/// 缩进选项对应的空白字符串。
String jsonlIndentUnit(JsonlIndent indent) => switch (indent) {
  JsonlIndent.two => '  ',
  JsonlIndent.four => '    ',
  JsonlIndent.tab => '\t',
};

/// 去掉 UTF-8 BOM（Windows 编辑器与导出文件的常见前缀）。
String stripJsonlBom(String source) =>
    source.isNotEmpty && source.codeUnitAt(0) == 0xfeff
    ? source.substring(1)
    : source;

List<String> _splitLines(String source) => source.split(RegExp(r'\r\n|\r|\n'));

/// JSONL 转换错误码：界面按语言包翻译成提示文案。
enum JsonlErrorCode {
  /// 内容为空。
  empty,

  /// JSON 方向：整段解析失败。
  jsonParse,

  /// JSON 方向：空数组。
  emptyArray,

  /// JSONL 方向：某行不是有效 JSON。
  lineParse,

  /// JSONL 方向：空行（未忽略空行时）。
  blankLine,

  /// JSONL 方向：整段其实是一个 JSON 数组（用错方向）。
  jsonArrayInput,
}

/// JSONL 转换错误，带错误码、原始信息与出错行号（1 起）。
class JsonlConvertException implements Exception {
  const JsonlConvertException(this.code, {this.detail = '', this.line = 0});

  final JsonlErrorCode code;
  final String detail;
  final int line;

  @override
  String toString() {
    final where = line > 0 ? ' line $line' : '';
    final extra = detail.isEmpty ? '' : ' $detail';
    return 'JsonlConvertException(${code.name}$where$extra)';
  }
}

String _parseErrorText(Object error) {
  final text = error.toString();
  if (text.startsWith('FormatException: ')) return text.substring(17);
  if (text.startsWith('Exception: ')) return text.substring(11);
  return text;
}

/// 一次转换的结果。
class JsonlConvertResult {
  const JsonlConvertResult({
    required this.text,
    required this.count,
    this.single = false,
  });

  /// 结果文本。
  final String text;

  /// 记录条数（数组元素数 / JSONL 行数）。
  final int count;

  /// JSON → JSONL 时顶层是单个值（非数组）。
  final bool single;
}

/// JSON 数组（或单个 JSON 值）→ JSONL。
///
/// - 数组：每个元素序列化为一行紧凑 JSON；
/// - 非数组：整个值作为一行输出（JSONL 允许任意 JSON 值作为一行）。
JsonlConvertResult jsonToJsonl(String source) {
  final text = stripJsonlBom(source).trim();
  if (text.isEmpty) {
    throw const JsonlConvertException(JsonlErrorCode.empty);
  }
  final Object? parsed;
  try {
    parsed = jsonDecode(text);
  } on Object catch (error) {
    throw JsonlConvertException(
      JsonlErrorCode.jsonParse,
      detail: _parseErrorText(error),
    );
  }
  final isArray = parsed is List;
  final items = isArray ? parsed : <Object?>[parsed];
  if (items.isEmpty) {
    throw const JsonlConvertException(JsonlErrorCode.emptyArray);
  }
  final output = items.map((value) => jsonEncode(value)).join('\n');
  return JsonlConvertResult(
    text: output,
    count: items.length,
    single: !isArray,
  );
}

/// JSONL → JSON 数组（格式化输出，末尾带换行）。
///
/// - 每行独立解析，报错时给出具体行号；
/// - 整段可解析为 JSON 数组时提示用「JSON → JSONL」，避免用错方向。
JsonlConvertResult jsonlToJson(
  String source, {
  JsonlIndent indent = kDefaultJsonlIndent,
  bool skipBlank = true,
}) {
  final raw = stripJsonlBom(source);
  if (raw.trim().isEmpty) {
    throw const JsonlConvertException(JsonlErrorCode.empty);
  }

  Object? whole;
  var wholeParsed = false;
  try {
    whole = jsonDecode(raw.trim());
    wholeParsed = true;
  } on Object {
    wholeParsed = false;
  }
  if (wholeParsed && whole is List) {
    throw const JsonlConvertException(JsonlErrorCode.jsonArrayInput);
  }

  final values = <Object?>[];
  final lines = _splitLines(raw);
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) {
      if (!skipBlank) {
        throw JsonlConvertException(JsonlErrorCode.blankLine, line: i + 1);
      }
      continue;
    }
    try {
      values.add(jsonDecode(line));
    } on Object catch (error) {
      throw JsonlConvertException(
        JsonlErrorCode.lineParse,
        detail: _parseErrorText(error),
        line: i + 1,
      );
    }
  }
  if (values.isEmpty) {
    throw const JsonlConvertException(JsonlErrorCode.empty);
  }
  final encoded = JsonEncoder.withIndent(jsonlIndentUnit(indent))
      .convert(values);
  return JsonlConvertResult(text: '$encoded\n', count: values.length);
}

/// 输入内容形态。
enum JsonlInputKind { empty, json, jsonl, invalid }

/// 输入识别结果（仅用于界面提示，不参与转换）。
class JsonlInputInfo {
  const JsonlInputInfo({required this.kind, required this.count, this.isArray});

  final JsonlInputKind kind;
  final int count;

  /// kind 为 json 时：是否是 JSON 数组。
  final bool? isArray;
}

/// 识别输入内容形态。
///
/// 优先按整段 JSON 判断，失败再逐行判断（多行 JSON 数组 → json；
/// 多行独立对象 → jsonl）。
JsonlInputInfo detectJsonlInput(String source) {
  final text = stripJsonlBom(source).trim();
  if (text.isEmpty) {
    return const JsonlInputInfo(kind: JsonlInputKind.empty, count: 0);
  }
  try {
    final value = jsonDecode(text);
    if (value is List) {
      return JsonlInputInfo(
        kind: JsonlInputKind.json,
        count: value.length,
        isArray: true,
      );
    }
    return const JsonlInputInfo(
      kind: JsonlInputKind.json,
      count: 1,
      isArray: false,
    );
  } on Object {
    // 不是整段 JSON，继续按 JSONL 逐行判断。
  }
  final lines = _splitLines(text)
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.isEmpty) {
    return const JsonlInputInfo(kind: JsonlInputKind.empty, count: 0);
  }
  for (final line in lines) {
    try {
      jsonDecode(line);
    } on Object {
      return const JsonlInputInfo(kind: JsonlInputKind.invalid, count: 0);
    }
  }
  return JsonlInputInfo(kind: JsonlInputKind.jsonl, count: lines.length);
}

/// 示例：JSON 数组（含嵌套对象与数组）。
const String kJsonlSampleJson = '''[
  { "id": 1, "name": "张三", "score": 92.5, "tags": ["vip", "new"] },
  { "id": 2, "name": "李四", "score": 88, "tags": [] },
  { "id": 3, "name": "王五", "score": 76.5, "tags": ["vip"] }
]''';
