/// URL 百分号编解码，对应浏览器的四个 API：
///
/// - `encodeURIComponent` → [encodeUrlComponent]（连 `/ ? & =` 都编码）
/// - `encodeURI` → [encodeUrlWhole]（保留 URL 结构字符）
/// - `decodeURIComponent` → [decodeUrlComponent]
/// - `decodeURI` → [decodeUrlWhole]
library;

/// 编码范围：与浏览器的两个 API 对应。
enum UrlScope {
  /// `encodeURIComponent`：连 `/ ? & =` 等保留字符一起编码。
  component,

  /// `encodeURI`：保留 URL 结构字符，只编码中文、空格等。
  whole,
}

/// 等价于 `encodeURIComponent`：编码所有保留字符。
String encodeUrlComponent(String text) => Uri.encodeComponent(text);

/// 等价于 `encodeURI`：保留 `;/?:@&=+$,#` 等结构字符。
String encodeUrlWhole(String text) => Uri.encodeFull(text);

/// 等价于 `decodeURIComponent`；非法转义会抛 [FormatException]。
String decodeUrlComponent(String text) => Uri.decodeComponent(text);

/// 等价于 `decodeURI`；非法转义会抛 [FormatException]。
String decodeUrlWhole(String text) => Uri.decodeFull(text);
