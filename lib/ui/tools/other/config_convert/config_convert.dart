/// 配置格式互转核心（纯 Dart，不依赖 Flutter）。
///
/// 支持 JSON / YAML / TOML / INI / XML / Properties 之间互转：
/// - 输入先统一解析为 Dart 原生对象，再序列化成目标格式；
/// - XML 约定：属性键前缀 `@_`、文本键 `#text`、重复子元素成数组；
/// - 解析 / 序列化失败抛出 [FormatException]，由界面转换成用户提示。
library;

import 'dart:convert';

import 'package:xml/xml.dart';
import 'package:yaml/yaml.dart';

/// 支持的配置格式。
enum ConfigFormat { ini, json, xml, yaml, toml, properties }

extension ConfigFormatX on ConfigFormat {
  /// 界面展示名（格式名不随语言变化）。
  String get label => switch (this) {
    ConfigFormat.ini => 'INI',
    ConfigFormat.json => 'JSON',
    ConfigFormat.xml => 'XML',
    ConfigFormat.yaml => 'YAML',
    ConfigFormat.toml => 'TOML',
    ConfigFormat.properties => 'Properties',
  };
}

/// 界面里按顺序展示的全部配置格式。
const List<ConfigFormat> kConfigFormats = <ConfigFormat>[
  ConfigFormat.ini,
  ConfigFormat.json,
  ConfigFormat.xml,
  ConfigFormat.yaml,
  ConfigFormat.toml,
  ConfigFormat.properties,
];

const ConfigFormat kConfigDefaultInputFormat = ConfigFormat.json;
const ConfigFormat kConfigDefaultOutputFormat = ConfigFormat.yaml;

ConfigFormat _defaultInputFormat = kConfigDefaultInputFormat;
ConfigFormat _defaultOutputFormat = kConfigDefaultOutputFormat;

/// 默认输入格式（保存在内存里，重启后回到 JSON）。
ConfigFormat getDefaultConfigInputFormat() => _defaultInputFormat;

void setDefaultConfigInputFormat(ConfigFormat format) {
  _defaultInputFormat = format;
}

/// 默认输出格式（保存在内存里，重启后回到 YAML）。
ConfigFormat getDefaultConfigOutputFormat() => _defaultOutputFormat;

void setDefaultConfigOutputFormat(ConfigFormat format) {
  _defaultOutputFormat = format;
}

/// 扩展名 → 配置格式（识别不了返回 null）。
const Map<String, ConfigFormat> kConfigFormatByExt = <String, ConfigFormat>{
  'ini': ConfigFormat.ini,
  'conf': ConfigFormat.ini,
  'cfg': ConfigFormat.ini,
  'json': ConfigFormat.json,
  'json5': ConfigFormat.json,
  'xml': ConfigFormat.xml,
  'yaml': ConfigFormat.yaml,
  'yml': ConfigFormat.yaml,
  'toml': ConfigFormat.toml,
  'properties': ConfigFormat.properties,
  'props': ConfigFormat.properties,
};

/// 按文件名后缀猜测配置格式，识别不了返回 null。
ConfigFormat? guessConfigFormat(String filename) {
  final dot = filename.lastIndexOf('.');
  if (dot < 0 || dot == filename.length - 1) return null;
  final ext = filename.substring(dot + 1).toLowerCase();
  return kConfigFormatByExt[ext];
}

/// 解析配置文本为 Dart 原生对象（Map / List / String / num / bool / null）。
Object? parseConfig(String data, ConfigFormat format) => switch (format) {
  ConfigFormat.ini => iniToJson(data),
  ConfigFormat.json => jsonDecode(data),
  ConfigFormat.xml => xmlToJson(data),
  ConfigFormat.yaml => yamlToJson(data),
  ConfigFormat.toml => tomlToJson(data),
  ConfigFormat.properties => propertiesToJson(data),
};

/// 把 Dart 原生对象序列化为目标配置格式。
String serializeConfig(Object? data, ConfigFormat format) => switch (format) {
  ConfigFormat.ini => jsonToIni(data),
  ConfigFormat.json => const JsonEncoder.withIndent('\t').convert(data),
  ConfigFormat.xml => jsonToXml(data),
  ConfigFormat.yaml => jsonToYaml(data),
  ConfigFormat.toml => jsonToToml(data),
  ConfigFormat.properties => jsonToProperties(data),
};

/// 一次配置转换的结果。
class ConfigConversion {
  const ConfigConversion({
    required this.output,
    this.error,
    this.parseError = false,
  });

  const ConfigConversion.empty()
    : output = '',
      error = null,
      parseError = false;

  const ConfigConversion.failed(String message, {this.parseError = false})
    : output = '',
      error = message;

  /// 转换后的文本（失败或输入为空时为空串）。
  final String output;

  /// 错误信息（成功或输入为空时为 null）。
  final String? error;

  /// 错误是否发生在解析输入阶段（否则是输出序列化阶段）。
  final bool parseError;

  bool get hasError => error != null;
}

/// 把输入文本从 [from] 格式转换成 [to] 格式。
///
/// 输入为空、解析结果为空对象 `{}` 或空字符串时返回空结果（无错误），
/// 与 magic-tools 的配置转换行为保持一致。
ConfigConversion convertConfigText(
  String input,
  ConfigFormat from,
  ConfigFormat to,
) {
  if (input.trim().isEmpty) return const ConfigConversion.empty();
  final Object? parsed;
  try {
    parsed = parseConfig(input, from);
  } on Object catch (error) {
    return ConfigConversion.failed(_describe(error), parseError: true);
  }
  if ((parsed is Map && parsed.isEmpty) ||
      (parsed is String && parsed.isEmpty)) {
    return const ConfigConversion.empty();
  }
  try {
    return ConfigConversion(output: serializeConfig(parsed, to));
  } on Object catch (error) {
    return ConfigConversion.failed(_describe(error));
  }
}

String _describe(Object error) {
  final text = error.toString();
  if (text.startsWith('FormatException: ')) return text.substring(17);
  if (text.startsWith('Exception: ')) return text.substring(11);
  return text;
}

// ---------------------------------------------------------------------------
// XML <==> JSON
// ---------------------------------------------------------------------------

/// 去掉 `<!-- -->` 注释（配置互转不保留注释）。
String _stripXmlComments(String text) =>
    text.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

/// XML 文本 → Dart 对象。
///
/// 属性名加 `@_` 前缀，文本 / CDATA 放 `#text`，重复子元素自动成数组；
/// 所有文本值保持字符串（配置值语义，`01` 不会被转成数字）。
Map<String, Object?> xmlToJson(String data) {
  final cleaned = _stripXmlComments(data);
  if (cleaned.trim().isEmpty) return <String, Object?>{};
  final document = XmlDocument.parse(cleaned);
  final root = document.rootElement;
  return <String, Object?>{root.name.local: _xmlElementToValue(root)};
}

Object? _xmlElementToValue(XmlElement element) {
  final attrs = element.attributes;
  final childElements = element.childElements.toList();
  if (childElements.isEmpty) {
    final text = _xmlNodeText(element).trim();
    if (attrs.isEmpty) return text;
    final map = <String, Object?>{
      for (final attr in attrs) '@_${attr.name.local}': attr.value,
    };
    if (text.isNotEmpty) map['#text'] = text;
    return map;
  }
  final map = <String, Object?>{
    for (final attr in attrs) '@_${attr.name.local}': attr.value,
  };
  final text = _xmlNodeText(element, onlyDirect: true).trim();
  if (text.isNotEmpty) map['#text'] = text;
  for (final child in childElements) {
    final key = child.name.local;
    final value = _xmlElementToValue(child);
    if (!map.containsKey(key)) {
      map[key] = value;
      continue;
    }
    final existing = map[key];
    if (existing is List) {
      existing.add(value);
    } else {
      map[key] = <Object?>[existing, value];
    }
  }
  return map;
}

String _xmlNodeText(XmlElement element, {bool onlyDirect = false}) {
  final buffer = StringBuffer();
  for (final node in element.children) {
    if (node is XmlText) {
      buffer.write(node.value);
    } else if (node is XmlCDATA) {
      buffer.write(node.value);
    } else if (!onlyDirect && node is XmlElement) {
      buffer.write(_xmlNodeText(node));
    }
  }
  return buffer.toString();
}

/// Dart 对象 → XML 文本。
String jsonToXml(Object? data) {
  if (data is! Map && data is! List) return _xmlScalar(data);
  final lines = <String>[];
  if (data is Map && data.length == 1) {
    final entry = data.entries.first;
    lines.addAll(_xmlElements('${entry.key}', entry.value, 0));
  } else if (data is Map) {
    lines.addAll(_xmlElements('root', data, 0));
  } else if (data is List) {
    lines.addAll(_xmlElements('root', data, 0));
  }
  if (lines.isEmpty) return '';
  return '${lines.join('\n')}\n';
}

List<String> _xmlElements(String tag, Object? value, int depth) {
  if (value is List) {
    final out = <String>[];
    for (final item in value) {
      out.addAll(_xmlElements(tag, item, depth));
    }
    return out;
  }
  return <String>[_xmlElement(tag, value, depth)];
}

String _xmlElement(String tag, Object? value, int depth) {
  final attrs = <String, String>{};
  String? text;
  final children = <MapEntry<String, Object?>>[];
  if (value is Map) {
    for (final entry in value.entries) {
      final key = '${entry.key}';
      if (key.startsWith('@_')) {
        attrs[key.substring(2)] = _xmlScalar(entry.value);
      } else if (key == '#text') {
        text = _xmlScalar(entry.value);
      } else {
        children.add(MapEntry<String, Object?>(key, entry.value));
      }
    }
  } else {
    text = _xmlScalar(value);
  }

  final attrText = attrs.entries
      .map((e) => ' ${e.key}="${_xmlEscapeAttr(e.value)}"')
      .join();
  final expanded = <String>[];
  for (final child in children) {
    expanded.addAll(_xmlElements(child.key, child.value, depth + 1));
  }
  if (expanded.isEmpty) {
    final content = text ?? '';
    if (content.isEmpty) return '<$tag$attrText/>';
    return '<$tag$attrText>${_xmlEscapeText(content)}</$tag>';
  }
  final pad = ' ' * (depth + 1);
  final buffer = StringBuffer('<$tag$attrText>\n');
  if (text != null && text.isNotEmpty) {
    buffer.write('$pad${_xmlEscapeText(text)}\n');
  }
  for (final child in expanded) {
    buffer.write('$pad$child\n');
  }
  buffer.write('${' ' * depth}</$tag>');
  return buffer.toString();
}

String _xmlScalar(Object? value) => switch (value) {
  null => '',
  bool b => b ? 'true' : 'false',
  _ => '$value',
};

String _xmlEscapeText(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

String _xmlEscapeAttr(String value) =>
    _xmlEscapeText(value).replaceAll('"', '&quot;');

// ---------------------------------------------------------------------------
// YAML <==> JSON
// ---------------------------------------------------------------------------

Object? yamlToJson(String data) {
  final doc = loadYaml(data);
  return _yamlToPlain(doc);
}

Object? _yamlToPlain(Object? node) {
  if (node is YamlMap) {
    final out = <String, Object?>{};
    for (final entry in node.entries) {
      out['${entry.key}'] = _yamlToPlain(entry.value);
    }
    return out;
  }
  if (node is YamlList) {
    return <Object?>[for (final item in node) _yamlToPlain(item)];
  }
  if (node is Map) {
    final out = <String, Object?>{};
    for (final entry in node.entries) {
      out['${entry.key}'] = _yamlToPlain(entry.value);
    }
    return out;
  }
  if (node is List) {
    return <Object?>[for (final item in node) _yamlToPlain(item)];
  }
  return node;
}

String jsonToYaml(Object? data) {
  final lines = _yamlLines(data, 0);
  if (lines.isEmpty) return '';
  return '${lines.join('\n')}\n';
}

List<String> _yamlLines(Object? value, int indent) {
  final pad = ' ' * indent;
  final lines = <String>[];
  if (value is Map) {
    for (final entry in value.entries) {
      final key = _yamlKey('${entry.key}');
      final child = entry.value;
      if (child is Map && child.isNotEmpty) {
        lines.add('$pad$key:');
        lines.addAll(_yamlLines(child, indent + 2));
      } else if (child is List && child.isNotEmpty) {
        lines.add('$pad$key:');
        lines.addAll(_yamlLines(child, indent + 2));
      } else {
        lines.add('$pad$key: ${_yamlInline(child)}');
      }
    }
    return lines;
  }
  if (value is List) {
    for (final item in value) {
      if (item is Map && item.isNotEmpty) {
        final childLines = _yamlLines(item, indent + 2);
        lines.add('$pad- ${childLines.first.substring(indent + 2)}');
        lines.addAll(childLines.skip(1));
      } else if (item is List && item.isNotEmpty) {
        lines.add('$pad-');
        lines.addAll(_yamlLines(item, indent + 2));
      } else {
        lines.add('$pad- ${_yamlInline(item)}');
      }
    }
    return lines;
  }
  return <String>['$pad${_yamlInline(value)}'];
}

String _yamlInline(Object? value) {
  if (value is Map) return '{}';
  if (value is List) return '[]';
  return _yamlScalar(value);
}

String _yamlKey(String key) {
  if (key.isEmpty) return "''";
  if (_yamlPlainSafe(key, isKey: true)) return key;
  return _yamlDoubleQuote(key);
}

String _yamlScalar(Object? value) {
  if (value == null) return 'null';
  if (value is bool) return value ? 'true' : 'false';
  if (value is num) return '$value';
  final text = '$value';
  if (_yamlPlainSafe(text)) return text;
  return _yamlDoubleQuote(text);
}

bool _yamlPlainSafe(String text, {bool isKey = false}) {
  if (text.isEmpty) return false;
  if (text != text.trim()) return false;
  if (text.contains('\n') || text.contains('\r') || text.contains('\t')) {
    return false;
  }
  if (RegExp(r'[\x00-\x1f\x7f]').hasMatch(text)) return false;
  final first = text[0];
  if ('-?:,[]{}#&*!|>\'"%@`'.contains(first)) return false;
  if (text.contains(': ') || text.contains(' #')) return false;
  if (text.endsWith(':')) return false;
  if (isKey && (text.contains(':') || text.contains('#'))) return false;
  final lower = text.toLowerCase();
  const reserved = <String>{
    'null',
    '~',
    'true',
    'false',
    'yes',
    'no',
    'on',
    'off',
  };
  if (reserved.contains(lower)) return false;
  if (RegExp(r'^[+-]?(\d[\d_,]*)(\.\d+)?([eE][+-]?\d+)?$').hasMatch(text)) {
    return false;
  }
  return true;
}

String _yamlDoubleQuote(String text) {
  final buffer = StringBuffer('"');
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case '"':
        buffer.write(r'\"');
      case '\\':
        buffer.write(r'\\');
      case '\n':
        buffer.write(r'\n');
      case '\r':
        buffer.write(r'\r');
      case '\t':
        buffer.write(r'\t');
      default:
        if (rune < 0x20 || rune == 0x7f) {
          buffer.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          buffer.write(ch);
        }
    }
  }
  buffer.write('"');
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// INI <==> JSON
// ---------------------------------------------------------------------------

Map<String, Object?> iniToJson(String data) {
  final root = <String, Object?>{};
  var current = root;
  final lines = data.split(RegExp(r'\r?\n'));
  for (var index = 0; index < lines.length; index++) {
    final raw = lines[index];
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith(';') || line.startsWith('#')) continue;
    if (line.startsWith('[')) {
      if (!line.endsWith(']')) {
        throw FormatException('INI 第 ${index + 1} 行分区未闭合');
      }
      final name = line.substring(1, line.length - 1).trim();
      if (name.isEmpty) {
        throw FormatException('INI 第 ${index + 1} 行分区名为空');
      }
      current = root;
      for (final part in name.split('.')) {
        final key = part.trim();
        if (key.isEmpty) {
          throw FormatException('INI 第 ${index + 1} 行分区名为空');
        }
        final existing = current[key];
        if (existing is Map<String, Object?>) {
          current = existing;
        } else if (existing == null) {
          final next = <String, Object?>{};
          current[key] = next;
          current = next;
        } else {
          throw FormatException('INI 第 ${index + 1} 行分区 "$name" 与已有配置冲突');
        }
      }
      continue;
    }
    var sep = line.indexOf('=');
    if (sep < 0) sep = line.indexOf(':');
    if (sep < 0) {
      throw FormatException('INI 第 ${index + 1} 行缺少 =');
    }
    final key = line.substring(0, sep).trim();
    if (key.isEmpty) {
      throw FormatException('INI 第 ${index + 1} 行键名为空');
    }
    final rawValue = line.substring(sep + 1).trim();
    final value = _iniParseValue(rawValue);
    if (key.endsWith('[]')) {
      final realKey = key.substring(0, key.length - 2).trim();
      final existing = current[realKey];
      if (existing is List<Object?>) {
        existing.add(value);
      } else {
        current[realKey] = <Object?>[value];
      }
    } else {
      current[key] = value;
    }
  }
  return root;
}

Object? _iniParseValue(String raw) {
  if (raw.length >= 2 &&
      ((raw.startsWith('"') && raw.endsWith('"')) ||
          (raw.startsWith("'") && raw.endsWith("'")))) {
    final body = raw.substring(1, raw.length - 1);
    if (raw.startsWith('"')) {
      return body
          .replaceAll(r'\n', '\n')
          .replaceAll(r'\r', '\r')
          .replaceAll(r'\t', '\t')
          .replaceAll(r'\"', '"')
          .replaceAll(r'\\', r'\');
    }
    return body;
  }
  final lower = raw.toLowerCase();
  if (lower == 'true') return true;
  if (lower == 'false') return false;
  if (lower == 'null') return null;
  if (RegExp(r'^[+-]?\d+$').hasMatch(raw)) {
    final parsed = int.tryParse(raw);
    if (parsed != null) return parsed;
  }
  if (RegExp(r'^[+-]?(\d+\.\d*|\.\d+)([eE][+-]?\d+)?$').hasMatch(raw)) {
    final parsed = double.tryParse(raw);
    if (parsed != null) return parsed;
  }
  return raw;
}

String jsonToIni(Object? data) {
  if (data is! Map) {
    throw const FormatException('INI 顶层需要是对象');
  }
  final buffer = StringBuffer();
  _iniWriteSection(data, const <String>[], buffer, root: true);
  final text = buffer.toString();
  return text.isEmpty ? '' : text;
}

void _iniWriteSection(
  Map<dynamic, dynamic> table,
  List<String> path,
  StringBuffer buffer, {
  bool root = false,
}) {
  if (!root) {
    if (buffer.isNotEmpty) buffer.writeln();
    buffer.writeln('[${path.join('.')}]');
  }
  final scalars = <MapEntry<String, Object?>>[];
  final sections = <MapEntry<String, Map<dynamic, dynamic>>>[];
  for (final entry in table.entries) {
    final key = '${entry.key}';
    final value = entry.value;
    if (value is Map) {
      sections.add(MapEntry<String, Map<dynamic, dynamic>>(key, value));
    } else {
      scalars.add(MapEntry<String, Object?>(key, value));
    }
  }
  for (final entry in scalars) {
    final value = entry.value;
    if (value is List) {
      if (value.every((item) => item is! Map && item is! List)) {
        for (final item in value) {
          buffer.writeln('${entry.key}[]=${_iniSerializeValue(item)}');
        }
      } else {
        buffer.writeln('${entry.key}=${_iniSerializeValue(jsonEncode(value))}');
      }
    } else {
      buffer.writeln('${entry.key}=${_iniSerializeValue(value)}');
    }
  }
  for (final entry in sections) {
    _iniWriteSection(entry.value, <String>[...path, entry.key], buffer);
  }
}

String _iniSerializeValue(Object? value) {
  if (value is num || value is bool) return '$value';
  if (value == null) return 'null';
  final text = '$value';
  if (text.isEmpty) return '""';
  final lower = text.toLowerCase();
  final looksNonString =
      lower == 'true' ||
      lower == 'false' ||
      lower == 'null' ||
      RegExp(r'^[+-]?\d+$').hasMatch(text) ||
      RegExp(r'^[+-]?(\d+\.\d*|\.\d+)([eE][+-]?\d+)?$').hasMatch(text);
  if (!looksNonString && RegExp(r'^[A-Za-z0-9_./:-]+$').hasMatch(text)) {
    return text;
  }
  return _doubleQuote(text);
}

String _doubleQuote(String text) {
  final buffer = StringBuffer('"');
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case '"':
        buffer.write(r'\"');
      case '\\':
        buffer.write(r'\\');
      case '\n':
        buffer.write(r'\n');
      case '\r':
        buffer.write(r'\r');
      case '\t':
        buffer.write(r'\t');
      default:
        if (rune < 0x20) {
          buffer.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          buffer.write(ch);
        }
    }
  }
  buffer.write('"');
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// Properties <==> JSON
// ---------------------------------------------------------------------------

Map<String, Object?> propertiesToJson(String data) {
  final result = <String, Object?>{};
  final joined = data
      .replaceAll(RegExp(r'\\\r?\n'), '')
      .split(RegExp(r'\r?\n'));
  for (final rawLine in joined) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#') || trimmed.startsWith('!')) {
      continue;
    }
    final eq = rawLine.indexOf('=');
    final colon = rawLine.indexOf(':');
    int sep = eq;
    if (sep < 0 || (colon >= 0 && colon < sep)) sep = colon;
    String key;
    String value;
    if (sep >= 0) {
      key = rawLine.substring(0, sep).trim();
      value = rawLine.substring(sep + 1).trim();
    } else {
      key = trimmed;
      value = '';
    }
    if (key.isEmpty) continue;
    final unescaped = _propertiesUnescape(value);
    _propertiesSetNested(result, key, unescaped);
  }
  return result;
}

void _propertiesSetNested(
  Map<String, Object?> target,
  String key,
  Object? value,
) {
  final parts = key.split('.');
  if (parts.length == 1) {
    target[parts.first] = value;
    return;
  }
  Map<String, Object?> current = target;
  for (var i = 0; i < parts.length - 1; i++) {
    final part = parts[i];
    final existing = current[part];
    if (existing is Map<String, Object?>) {
      current = existing;
    } else {
      final next = <String, Object?>{};
      current[part] = next;
      current = next;
    }
  }
  current[parts.last] = value;
}

String _propertiesUnescape(String value) {
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final ch = value[i];
    if (ch == r'\' && i + 1 < value.length) {
      final next = value[i + 1];
      switch (next) {
        case 'n':
          buffer.write('\n');
          i++;
        case 'r':
          buffer.write('\r');
          i++;
        case 't':
          buffer.write('\t');
          i++;
        case r'\':
          buffer.write(r'\');
          i++;
        case '=':
          buffer.write('=');
          i++;
        case ':':
          buffer.write(':');
          i++;
        default:
          buffer.write(next);
          i++;
      }
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

String jsonToProperties(Object? data) {
  if (data is! Map) return '${data ?? ''}';
  final buffer = StringBuffer();
  _propertiesWrite(data, '', buffer);
  return buffer.toString();
}

void _propertiesWrite(Object? value, String prefix, StringBuffer buffer) {
  if (value is Map) {
    for (final entry in value.entries) {
      final key = '${entry.key}';
      final nextPrefix = prefix.isEmpty ? key : '$prefix.$key';
      _propertiesWrite(entry.value, nextPrefix, buffer);
    }
    return;
  }
  if (value is List) {
    for (var i = 0; i < value.length; i++) {
      final nextPrefix = prefix.isEmpty ? '$i' : '$prefix.$i';
      _propertiesWrite(value[i], nextPrefix, buffer);
    }
    return;
  }
  final text = switch (value) {
    null => 'null',
    _ => _propertiesEscape('$value'),
  };
  buffer.writeln('$prefix = $text');
}

String _propertiesEscape(String text) => text
    .replaceAll(r'\', r'\\')
    .replaceAll('\n', r'\n')
    .replaceAll('\r', r'\r')
    .replaceAll('\t', r'\t');

// ---------------------------------------------------------------------------
// TOML <==> JSON
// ---------------------------------------------------------------------------

Map<String, Object?> tomlToJson(String data) {
  final parser = _TomlParser(data);
  return parser.parse();
}

class _TomlParser {
  _TomlParser(this.src);

  final String src;
  int pos = 0;
  final Map<String, Object?> root = <String, Object?>{};

  int get length => src.length;

  Map<String, Object?> parse() {
    while (true) {
      _skipWsComments();
      if (pos >= length) break;
      if (src[pos] == '[') {
        _parseTableHeader();
      } else {
        _parseKeyValueLine(currentNode);
      }
    }
    return root;
  }

  Never fail(String message) {
    final before = src.substring(0, pos);
    var line = 1;
    var col = 1;
    for (var i = 0; i < before.length; i++) {
      if (before.codeUnitAt(i) == 0x0a) {
        line += 1;
        col = 1;
      } else {
        col += 1;
      }
    }
    throw FormatException('TOML $message（第 $line 行第 $col 列）');
  }

  void _skipWsComments() {
    while (pos < length) {
      final ch = src[pos];
      if (ch == ' ' || ch == '\t' || ch == '\r' || ch == '\n') {
        pos++;
      } else if (ch == '#') {
        while (pos < length && src[pos] != '\n') {
          pos++;
        }
      } else {
        break;
      }
    }
  }

  void _skipSpaces() {
    while (pos < length) {
      final ch = src[pos];
      if (ch == ' ' || ch == '\t') {
        pos++;
      } else {
        break;
      }
    }
  }

  void _parseTableHeader() {
    pos++; // [
    var arrayTable = false;
    if (pos < length && src[pos] == '[') {
      arrayTable = true;
      pos++;
    }
    final path = _parseKeyPath();
    _skipSpaces();
    if (pos >= length || src[pos] != ']') fail('缺少 ]');
    pos++;
    if (arrayTable) {
      if (pos >= length || src[pos] != ']') fail('缺少 ]]');
      pos++;
    }
    _consumeLineRest();
    var parent = root;
    for (var i = 0; i < path.length - 1; i++) {
      final key = path[i];
      final existing = parent[key];
      if (existing == null) {
        final next = <String, Object?>{};
        parent[key] = next;
        parent = next;
      } else if (existing is Map<String, Object?>) {
        parent = existing;
      } else {
        fail('表 "$key" 与已有配置冲突');
      }
    }
    final last = path.last;
    if (arrayTable) {
      final existing = parent[last];
      final List<Object?> list;
      if (existing == null) {
        list = <Object?>[];
        parent[last] = list;
      } else if (existing is List<Object?>) {
        list = existing;
      } else {
        fail('表数组 "$last" 与已有配置冲突');
      }
      final table = <String, Object?>{};
      list.add(table);
      currentNode = table;
    } else {
      final existing = parent[last];
      if (existing == null) {
        final table = <String, Object?>{};
        parent[last] = table;
        currentNode = table;
      } else if (existing is Map<String, Object?>) {
        currentNode = existing;
      } else {
        fail('表 "$last" 与已有配置冲突');
      }
    }
  }

  late Map<String, Object?> currentNode = root;

  void _parseKeyValueLine(Map<String, Object?> target) {
    final path = _parseKeyPath();
    _skipSpaces();
    if (pos >= length || src[pos] != '=') fail('缺少 =');
    pos++;
    _skipSpaces();
    final value = _parseValue();
    _assignDotted(target, path, value);
    _consumeLineRest();
  }

  void _consumeLineRest() {
    _skipSpaces();
    if (pos < length && src[pos] == '#') {
      while (pos < length && src[pos] != '\n') {
        pos++;
      }
    }
    if (pos < length) {
      if (src[pos] == '\r') {
        pos++;
        if (pos < length && src[pos] == '\n') pos++;
      } else if (src[pos] == '\n') {
        pos++;
      } else {
        fail('多余的内容');
      }
    }
  }

  List<String> _parseKeyPath() {
    final segments = <String>[];
    while (true) {
      _skipSpaces();
      if (pos >= length) {
        if (segments.isEmpty) fail('缺少键名');
        break;
      }
      final ch = src[pos];
      if (ch == '=' || ch == ']' || ch == '}' || ch == ',') {
        if (segments.isEmpty) fail('缺少键名');
        break;
      }
      segments.add(_parseKeySegment());
      _skipSpaces();
      if (pos < length && src[pos] == '.') {
        pos++;
        _skipSpaces();
        if (pos >= length) fail('键名不完整');
        continue;
      }
      break;
    }
    return segments;
  }

  String _parseKeySegment() {
    if (pos >= length) fail('缺少键名');
    final ch = src[pos];
    if (ch == '"') return _parseBasicString();
    if (ch == "'") return _parseLiteralString();
    final start = pos;
    while (pos < length) {
      final code = src.codeUnitAt(pos);
      final isBare =
          (code >= 0x30 && code <= 0x39) ||
          (code >= 0x41 && code <= 0x5a) ||
          (code >= 0x61 && code <= 0x7a) ||
          code == 0x5f ||
          code == 0x2d;
      if (!isBare) break;
      pos++;
    }
    if (pos == start) fail('键名非法');
    return src.substring(start, pos);
  }

  void _assignDotted(
    Map<String, Object?> target,
    List<String> path,
    Object? value,
  ) {
    var current = target;
    for (var i = 0; i < path.length - 1; i++) {
      final key = path[i];
      final existing = current[key];
      if (existing == null) {
        final next = <String, Object?>{};
        current[key] = next;
        current = next;
      } else if (existing is Map<String, Object?>) {
        current = existing;
      } else {
        fail('键 "$key" 与已有配置冲突');
      }
    }
    current[path.last] = value;
  }

  Object? _parseValue() {
    _skipSpaces();
    if (pos >= length) fail('缺少值');
    final ch = src[pos];
    if (ch == '"') {
      if (src.startsWith('"""', pos)) return _parseMultilineBasicString();
      return _parseBasicString();
    }
    if (ch == "'") {
      if (src.startsWith("'''", pos)) return _parseMultilineLiteralString();
      return _parseLiteralString();
    }
    if (ch == '[') return _parseArray();
    if (ch == '{') return _parseInlineTable();
    return _parseBareValue();
  }

  String _parseBasicString() {
    pos++;
    final buffer = StringBuffer();
    while (pos < length) {
      final ch = src[pos++];
      if (ch == '"') return buffer.toString();
      if (ch == '\n' || ch == '\r') fail('字符串未闭合');
      if (ch == r'\') {
        if (pos >= length) fail('转义不完整');
        final esc = src[pos++];
        switch (esc) {
          case 'b':
            buffer.write('\b');
          case 't':
            buffer.write('\t');
          case 'n':
            buffer.write('\n');
          case 'f':
            buffer.write('\f');
          case 'r':
            buffer.write('\r');
          case '"':
            buffer.write('"');
          case r'\':
            buffer.write(r'\');
          case 'u':
            buffer.write(_readUnicode(4));
          case 'U':
            buffer.write(_readUnicode(8));
          default:
            fail('未知转义 \\$esc');
        }
      } else {
        buffer.write(ch);
      }
    }
    fail('字符串未闭合');
  }

  String _parseMultilineBasicString() {
    pos += 3;
    if (pos < length && src[pos] == '\n') pos++;
    final buffer = StringBuffer();
    while (pos < length) {
      if (src.startsWith('"""', pos)) {
        pos += 3;
        return buffer.toString();
      }
      final ch = src[pos++];
      if (ch == r'\') {
        if (pos < length && (src[pos] == '\n' || src[pos] == '\r')) {
          while (pos < length && (src[pos] == '\n' || src[pos] == '\r')) {
            pos++;
          }
          while (pos < length && (src[pos] == ' ' || src[pos] == '\t')) {
            pos++;
          }
          continue;
        }
        if (pos >= length) fail('转义不完整');
        final esc = src[pos++];
        switch (esc) {
          case 'b':
            buffer.write('\b');
          case 't':
            buffer.write('\t');
          case 'n':
            buffer.write('\n');
          case 'f':
            buffer.write('\f');
          case 'r':
            buffer.write('\r');
          case '"':
            buffer.write('"');
          case r'\':
            buffer.write(r'\');
          case 'u':
            buffer.write(_readUnicode(4));
          case 'U':
            buffer.write(_readUnicode(8));
          default:
            fail('未知转义 \\$esc');
        }
      } else {
        buffer.write(ch);
      }
    }
    fail('字符串未闭合');
  }

  String _parseLiteralString() {
    pos++;
    final start = pos;
    while (pos < length) {
      final ch = src[pos++];
      if (ch == "'") return src.substring(start, pos - 1);
      if (ch == '\n' || ch == '\r') fail('字符串未闭合');
    }
    fail('字符串未闭合');
  }

  String _parseMultilineLiteralString() {
    pos += 3;
    if (pos < length && src[pos] == '\n') pos++;
    final start = pos;
    while (pos < length) {
      if (src.startsWith("'''", pos)) {
        final result = src.substring(start, pos);
        pos += 3;
        return result;
      }
      pos++;
    }
    fail('字符串未闭合');
  }

  String _readUnicode(int digits) {
    if (pos + digits > length) fail('Unicode 转义不完整');
    final hex = src.substring(pos, pos + digits);
    final value = int.tryParse(hex, radix: 16);
    if (value == null) fail('Unicode 转义非法');
    pos += digits;
    return String.fromCharCode(value);
  }

  List<Object?> _parseArray() {
    pos++;
    final result = <Object?>[];
    while (true) {
      _skipWsComments();
      if (pos >= length) fail('数组未闭合');
      if (src[pos] == ']') {
        pos++;
        return result;
      }
      result.add(_parseValue());
      _skipWsComments();
      if (pos >= length) fail('数组未闭合');
      if (src[pos] == ',') {
        pos++;
        continue;
      }
      if (src[pos] == ']') {
        pos++;
        return result;
      }
      fail('数组元素之间缺少逗号');
    }
  }

  Map<String, Object?> _parseInlineTable() {
    pos++;
    final map = <String, Object?>{};
    while (true) {
      _skipWsComments();
      if (pos >= length) fail('内联表未闭合');
      if (src[pos] == '}') {
        pos++;
        return map;
      }
      final path = _parseKeyPath();
      _skipSpaces();
      if (pos >= length || src[pos] != '=') fail('缺少 =');
      pos++;
      _skipSpaces();
      final value = _parseValue();
      _assignDotted(map, path, value);
      _skipWsComments();
      if (pos >= length) fail('内联表未闭合');
      if (src[pos] == ',') {
        pos++;
        continue;
      }
      if (src[pos] == '}') {
        pos++;
        return map;
      }
      fail('内联表缺少逗号');
    }
  }

  Object? _parseBareValue() {
    final start = pos;
    while (pos < length) {
      final ch = src[pos];
      if (ch == ' ' ||
          ch == '\t' ||
          ch == '\r' ||
          ch == '\n' ||
          ch == ',' ||
          ch == ']' ||
          ch == '}' ||
          ch == '#') {
        break;
      }
      pos++;
    }
    if (pos == start) fail('缺少值');
    final token = src.substring(start, pos);
    if (token == 'true') return true;
    if (token == 'false') return false;
    final clean = token.replaceAll('_', '');
    if (clean.startsWith('0x')) {
      return int.tryParse(clean.substring(2), radix: 16) ?? token;
    }
    if (clean.startsWith('0o')) {
      return int.tryParse(clean.substring(2), radix: 8) ?? token;
    }
    if (clean.startsWith('0b')) {
      return int.tryParse(clean.substring(2), radix: 2) ?? token;
    }
    if (RegExp(r'^[+-]?\d+$').hasMatch(clean)) {
      return int.tryParse(clean) ?? token;
    }
    if (RegExp(r'^[+-]?(\d+\.\d*|\.\d+|\d+)([eE][+-]?\d+)?$').hasMatch(clean)) {
      return double.tryParse(clean) ?? token;
    }
    return token;
  }
}

String jsonToToml(Object? data) {
  if (data is! Map) {
    throw const FormatException('TOML 顶层需要是对象');
  }
  final buffer = StringBuffer();
  _tomlWriteTable(data, const <String>[], buffer);
  return buffer.toString();
}

bool _tomlIsTableArray(Object? value) =>
    value is List && value.isNotEmpty && value.every((item) => item is Map);

void _tomlWriteTable(
  Map<dynamic, dynamic> table,
  List<String> path,
  StringBuffer buffer,
) {
  final scalars = <MapEntry<String, Object?>>[];
  final tables = <MapEntry<String, Object?>>[];
  for (final entry in table.entries) {
    final key = '${entry.key}';
    final value = entry.value;
    if (value is Map || _tomlIsTableArray(value)) {
      tables.add(MapEntry<String, Object?>(key, value));
    } else {
      scalars.add(MapEntry<String, Object?>(key, value));
    }
  }
  for (final entry in scalars) {
    buffer.writeln('${_tomlKey(entry.key)} = ${_tomlValue(entry.value)}');
  }
  for (final entry in tables) {
    final subPath = <String>[...path, entry.key];
    final headerPath = subPath.map(_tomlKey).join('.');
    final value = entry.value;
    if (value is Map) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln('[$headerPath]');
      _tomlWriteTable(value, subPath, buffer);
    } else if (value is List) {
      for (final item in value) {
        if (item is! Map) continue;
        if (buffer.isNotEmpty) buffer.writeln();
        buffer.writeln('[[$headerPath]]');
        _tomlWriteTable(item, subPath, buffer);
      }
    }
  }
}

String _tomlKey(String key) {
  if (RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(key)) return key;
  return _tomlString(key);
}

String _tomlString(String text) {
  final buffer = StringBuffer('"');
  for (final rune in text.runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case '"':
        buffer.write(r'\"');
      case '\\':
        buffer.write(r'\\');
      case '\n':
        buffer.write(r'\n');
      case '\r':
        buffer.write(r'\r');
      case '\t':
        buffer.write(r'\t');
      case '\b':
        buffer.write(r'\b');
      case '\f':
        buffer.write(r'\f');
      default:
        if (rune < 0x20 || rune == 0x7f) {
          buffer.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          buffer.write(ch);
        }
    }
  }
  buffer.write('"');
  return buffer.toString();
}

String _tomlValue(Object? value) {
  if (value == null) {
    throw const FormatException('TOML 不支持 null 值');
  }
  if (value is bool) return value ? 'true' : 'false';
  if (value is num) {
    if (value is double && (value.isNaN || value.isInfinite)) {
      throw const FormatException('TOML 不支持 NaN / Infinity 数值');
    }
    return '$value';
  }
  if (value is String) return _tomlString(value);
  if (value is List) {
    return '[${value.map(_tomlValue).join(', ')}]';
  }
  if (value is Map) {
    final parts = <String>[];
    for (final entry in value.entries) {
      parts.add('${_tomlKey('${entry.key}')} = ${_tomlValue(entry.value)}');
    }
    return '{ ${parts.join(', ')} }';
  }
  return _tomlString('$value');
}
