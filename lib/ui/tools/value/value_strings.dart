import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';
import 'ppi_core.dart';

/// 值计算类工具共用的界面文案（校验类、进制补码、PPI 等）。
///
/// 工具名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里放手写标签、
/// 提示语与错误提示，五种语言齐全。
abstract class ValueStrings {
  const ValueStrings();

  static ValueStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  // ---- 通用 ----
  String get inputFormat;
  String get hex;
  String get ascii;
  String get clear;
  String get copy;
  String get copied;
  String get uppercase;
  String get contentLabel;
  String get contentHint;
  String get emptyResult;
  String get badHexInput;

  // ---- 结果行 ----
  String get hexResult;
  String get decResult;
  String get octResult;
  String get binResult;
  String get dataLength;
  String byteCount(int n);

  // ---- 期望值比对（BCC / LRC / CRC） ----
  String get expectedLabel;
  String get expectedHint;
  String get checkPass;
  String checkFail(String expected);
  String get expectedFormatError;
  String get expectedIdle;

  String get bccInputHintHex;
  String get bccInputHintAscii;
  String get lrcInputHintHex;
  String get lrcInputHintAscii;
  String get crcInputHintHex;
  String get crcInputHintAscii;
  String get lrcSumMode;
  String get lrcTwosMode;

  // ---- CRC ----
  String get algorithmLabel;
  String get crcWidthLabel;
  String get crcPolyLabel;
  String get crcInitLabel;
  String get crcReflectLabel;
  String get crcXorOutLabel;
  String get crcCheckLabel;
  String get yes;
  String get no;

  // ---- 原码 / 反码 / 补码 ----
  String get complementEncodeTab;
  String get complementDecodeTab;
  String get bitWidth;
  String get bitsUnit;
  String signedRange(String range);
  String unsignedRange(String range);
  String get decimalInteger;
  String encodeHint(String range);
  String get smLabel;
  String get ocLabel;
  String get tcBinLabel;
  String get tcHexLabel;
  String get encodingType;
  String get typeHex;
  String get typeBinary;
  String get typeSm;
  String get typeOc;
  String get typeTc;
  String get decimalResult;
  String decodeHexHint(int bits, int maxHex);
  String decodeBinHint(int bits, String kindName);
  String smOcUnavailable(int bits);
  String get bitWidthError;
  String get decimalIntError;
  String outOfRange(int bits, String range);
  String get encodingEmpty;
  String get hexInputError;
  String hexOverflow(int bits, int maxHex);
  String get binInputError;
  String binOverflow(int bits);
  String get complementNote;

  // ---- PPI ----
  String get ppiWidth;
  String get ppiHeight;
  String get ppiDiag;
  String get ppiPresets;
  String get ppiPresetPhone;
  String get ppiPresetPad;
  String get ppiPresetLaptop;
  String get ppiPresetMonitor;
  String get ppiPresetUltrawide;
  String get ppiStdLabel;
  String get ppiPentileLabel;
  String get ppiRgbSubLabel;
  String get ppiPentileSubLabel;
  String get ppiWidthInchLabel;
  String get ppiHeightInchLabel;
  String get ppiTotalPxLabel;
  String get ppiMegapixelLabel;
  String get ppiRatioLabel;
  String get ppiNumbersError;
  String get ppiSizeError;
  String get ppiDiagError;
  String get ppiHint;
}

/// 当前语言的值计算通用文案。
ValueStrings get valueT => ValueStrings.of(appLanguage);

/// 按当前语言拼 PPI 预设的下拉文案，如 `手机 · 1080×1920 · 5.5″`。
String ppiPresetLabel(ScreenPreset preset) {
  final kind = switch (preset.kind) {
    'phone' => valueT.ppiPresetPhone,
    'pad' => valueT.ppiPresetPad,
    'laptop' => valueT.ppiPresetLaptop,
    'ultrawide' => valueT.ppiPresetUltrawide,
    _ => valueT.ppiPresetMonitor,
  };
  return '$kind · ${preset.widthPx}×${preset.heightPx} · ${preset.diagInch}″';
}

class _ZhHans extends ValueStrings {
  const _ZhHans();

  @override
  String get inputFormat => '输入格式:';
  @override
  String get hex => 'HEX';
  @override
  String get ascii => 'ASCII / 文本';
  @override
  String get clear => '清除';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get uppercase => '结果大写显示';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '输入内容，结果自动更新';
  @override
  String get emptyResult => '输入内容后自动计算';
  @override
  String get badHexInput => '十六进制输入格式有误（1-2 位十六进制，支持空格 / 逗号 / 0x 分隔）';

  @override
  String get hexResult => '十六进制';
  @override
  String get decResult => '十进制';
  @override
  String get octResult => '八进制';
  @override
  String get binResult => '二进制';
  @override
  String get dataLength => '数据长度';
  @override
  String byteCount(int n) => '$n 字节';

  @override
  String get expectedLabel => '期望值:';
  @override
  String get expectedHint => '如 00 / 0x5A (十六进制)';
  @override
  String get checkPass => '✓ 校验通过';
  @override
  String checkFail(String expected) => '✗ 校验不通过 (期望 $expected)';
  @override
  String get expectedFormatError => '期望值格式错误 (需 1-2 位十六进制)';
  @override
  String get expectedIdle => '填入期望值 (十六进制) 后自动比对';

  @override
  String get bccInputHintHex => '输入需要计算 BCC 校验值的十六进制数据 (如: 01 03 00 00 00 02)';
  @override
  String get bccInputHintAscii =>
      '输入文本 (按 UTF-8 编码为字节参与计算, 如: ABC -> XOR = 0x40)';
  @override
  String get lrcInputHintHex => '输入需要计算 LRC 校验值的十六进制数据 (如: 01 03 00 00 00 02)';
  @override
  String get lrcInputHintAscii => '输入文本 (按 UTF-8 编码为字节参与计算, 如: ABC)';
  @override
  String get crcInputHintHex => '输入需要计算 CRC 的十六进制数据 (如: 01 03 00 00 00 02)';
  @override
  String get crcInputHintAscii => '输入文本 (按 UTF-8 编码为字节参与计算)';
  @override
  String get lrcSumMode => '累加和 (SUM)';
  @override
  String get lrcTwosMode => '补码 (Modbus)';

  @override
  String get algorithmLabel => '算法:';
  @override
  String get crcWidthLabel => '位宽';
  @override
  String get crcPolyLabel => '多项式';
  @override
  String get crcInitLabel => '初始值';
  @override
  String get crcReflectLabel => '输入/输出反射';
  @override
  String get crcXorOutLabel => '输出异或';
  @override
  String get crcCheckLabel => '校验值 (123456789)';
  @override
  String get yes => '是';
  @override
  String get no => '否';

  @override
  String get complementEncodeTab => '十进制 → 原/反/补码';
  @override
  String get complementDecodeTab => '编码 → 十进制';
  @override
  String get bitWidth => '位宽';
  @override
  String get bitsUnit => 'bit';
  @override
  String signedRange(String range) => '有符号 $range';
  @override
  String unsignedRange(String range) => '无符号 $range';
  @override
  String get decimalInteger => '十进制整数';
  @override
  String encodeHint(String range) => '输入十进制整数 (范围 $range)';
  @override
  String get smLabel => '原码 (二进制)';
  @override
  String get ocLabel => '反码 (二进制)';
  @override
  String get tcBinLabel => '补码 (二进制)';
  @override
  String get tcHexLabel => '补码 (十六进制)';
  @override
  String get encodingType => '编码类型';
  @override
  String get typeHex => '十六进制';
  @override
  String get typeBinary => '二进制串';
  @override
  String get typeSm => '原码';
  @override
  String get typeOc => '反码';
  @override
  String get typeTc => '补码';
  @override
  String get decimalResult => '十进制结果';
  @override
  String decodeHexHint(int bits, int maxHex) =>
      '输入 $bits 位补码十六进制 (可带 0x, 最多 $maxHex 位)';
  @override
  String decodeBinHint(int bits, String kindName) =>
      '输入 $bits 位$kindName二进制 (可少于 $bits 位, 高位补 0)';
  @override
  String smOcUnavailable(int bits) =>
      '−2^${bits - 1} 超出原码 / 反码表示范围 (±(2^${bits - 1}−1))';
  @override
  String get bitWidthError => '位宽需在 1~64 之间';
  @override
  String get decimalIntError => '请输入十进制整数';
  @override
  String outOfRange(int bits, String range) => '超出 $bits 位有符号范围 [$range]';
  @override
  String get encodingEmpty => '请输入编码内容';
  @override
  String get hexInputError => '请输入十六进制数';
  @override
  String hexOverflow(int bits, int maxHex) => '超出 $bits 位宽 (最多 $maxHex 位十六进制)';
  @override
  String get binInputError => '请输入二进制串 (0/1)';
  @override
  String binOverflow(int bits) => '超出 $bits 位宽 (最多 $bits 位二进制)';
  @override
  String get complementNote =>
      '说明: 正数的原码 / 反码 / 补码相同; 负数的补码 = 反码 + 1。最左位为符号位 (0 正 / 1 负)。'
      '原码与反码可表示范围仅 ±(2^(N−1)−1), 因此 −2^(N−1) 只有补码表示。';

  @override
  String get ppiWidth => '宽度 (像素)';
  @override
  String get ppiHeight => '高度 (像素)';
  @override
  String get ppiDiag => '对角线 (英寸)';
  @override
  String get ppiPresets => '常用预设';
  @override
  String get ppiPresetPhone => '手机';
  @override
  String get ppiPresetPad => '平板';
  @override
  String get ppiPresetLaptop => '笔记本';
  @override
  String get ppiPresetMonitor => '显示器';
  @override
  String get ppiPresetUltrawide => '带鱼屏';
  @override
  String get ppiStdLabel => '标准 RGB PPI';
  @override
  String get ppiPentileLabel => 'Pentile 等效 PPI';
  @override
  String get ppiRgbSubLabel => 'RGB 子像素密度';
  @override
  String get ppiPentileSubLabel => 'Pentile 子像素密度';
  @override
  String get ppiWidthInchLabel => '物理宽度';
  @override
  String get ppiHeightInchLabel => '物理高度';
  @override
  String get ppiTotalPxLabel => '总像素';
  @override
  String get ppiMegapixelLabel => '百万像素';
  @override
  String get ppiRatioLabel => '宽高比';
  @override
  String get ppiNumbersError => '分辨率与尺寸必须为有效数字';
  @override
  String get ppiSizeError => '分辨率宽高必须为正整数';
  @override
  String get ppiDiagError => '屏幕尺寸必须大于 0 英寸';
  @override
  String get ppiHint => '修改任一项立即重算';
}

class _ZhHant extends ValueStrings {
  const _ZhHant();

  @override
  String get inputFormat => '輸入格式:';
  @override
  String get hex => 'HEX';
  @override
  String get ascii => 'ASCII / 文字';
  @override
  String get clear => '清除';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get uppercase => '結果大寫顯示';
  @override
  String get contentLabel => '內容';
  @override
  String get contentHint => '輸入內容，結果自動更新';
  @override
  String get emptyResult => '輸入內容後自動計算';
  @override
  String get badHexInput => '十六進位輸入格式有誤（1-2 位十六進位，支援空格 / 逗號 / 0x 分隔）';

  @override
  String get hexResult => '十六進位';
  @override
  String get decResult => '十進位';
  @override
  String get octResult => '八進位';
  @override
  String get binResult => '二進位';
  @override
  String get dataLength => '資料長度';
  @override
  String byteCount(int n) => '$n 位元組';

  @override
  String get expectedLabel => '期望值:';
  @override
  String get expectedHint => '如 00 / 0x5A (十六進位)';
  @override
  String get checkPass => '✓ 校驗通過';
  @override
  String checkFail(String expected) => '✗ 校驗不通過 (期望 $expected)';
  @override
  String get expectedFormatError => '期望值格式錯誤 (需 1-2 位十六進位)';
  @override
  String get expectedIdle => '填入期望值 (十六進位) 後自動比對';

  @override
  String get bccInputHintHex => '輸入需要計算 BCC 校驗值的十六進位資料 (如: 01 03 00 00 00 02)';
  @override
  String get bccInputHintAscii =>
      '輸入文字 (按 UTF-8 編碼為位元組參與計算, 如: ABC -> XOR = 0x40)';
  @override
  String get lrcInputHintHex => '輸入需要計算 LRC 校驗值的十六進位資料 (如: 01 03 00 00 00 02)';
  @override
  String get lrcInputHintAscii => '輸入文字 (按 UTF-8 編碼為位元組參與計算, 如: ABC)';
  @override
  String get crcInputHintHex => '輸入需要計算 CRC 的十六進位資料 (如: 01 03 00 00 00 02)';
  @override
  String get crcInputHintAscii => '輸入文字 (按 UTF-8 編碼為位元組參與計算)';
  @override
  String get lrcSumMode => '累加和 (SUM)';
  @override
  String get lrcTwosMode => '補碼 (Modbus)';

  @override
  String get algorithmLabel => '演算法:';
  @override
  String get crcWidthLabel => '位寬';
  @override
  String get crcPolyLabel => '多項式';
  @override
  String get crcInitLabel => '初始值';
  @override
  String get crcReflectLabel => '輸入/輸出反射';
  @override
  String get crcXorOutLabel => '輸出異或';
  @override
  String get crcCheckLabel => '校驗值 (123456789)';
  @override
  String get yes => '是';
  @override
  String get no => '否';

  @override
  String get complementEncodeTab => '十進位 → 原/反/補碼';
  @override
  String get complementDecodeTab => '編碼 → 十進位';
  @override
  String get bitWidth => '位寬';
  @override
  String get bitsUnit => 'bit';
  @override
  String signedRange(String range) => '有符號 $range';
  @override
  String unsignedRange(String range) => '無符號 $range';
  @override
  String get decimalInteger => '十進位整數';
  @override
  String encodeHint(String range) => '輸入十進位整數 (範圍 $range)';
  @override
  String get smLabel => '原碼 (二進位)';
  @override
  String get ocLabel => '反碼 (二進位)';
  @override
  String get tcBinLabel => '補碼 (二進位)';
  @override
  String get tcHexLabel => '補碼 (十六進位)';
  @override
  String get encodingType => '編碼類型';
  @override
  String get typeHex => '十六進位';
  @override
  String get typeBinary => '二進位串';
  @override
  String get typeSm => '原碼';
  @override
  String get typeOc => '反碼';
  @override
  String get typeTc => '補碼';
  @override
  String get decimalResult => '十進位結果';
  @override
  String decodeHexHint(int bits, int maxHex) =>
      '輸入 $bits 位補碼十六進位 (可帶 0x, 最多 $maxHex 位)';
  @override
  String decodeBinHint(int bits, String kindName) =>
      '輸入 $bits 位$kindName二進位 (可少於 $bits 位, 高位補 0)';
  @override
  String smOcUnavailable(int bits) =>
      '−2^${bits - 1} 超出原碼 / 反碼表示範圍 (±(2^${bits - 1}−1))';
  @override
  String get bitWidthError => '位寬需在 1~64 之間';
  @override
  String get decimalIntError => '請輸入十進位整數';
  @override
  String outOfRange(int bits, String range) => '超出 $bits 位有符號範圍 [$range]';
  @override
  String get encodingEmpty => '請輸入編碼內容';
  @override
  String get hexInputError => '請輸入十六進位數';
  @override
  String hexOverflow(int bits, int maxHex) => '超出 $bits 位寬 (最多 $maxHex 位十六進位)';
  @override
  String get binInputError => '請輸入二進位串 (0/1)';
  @override
  String binOverflow(int bits) => '超出 $bits 位寬 (最多 $bits 位二進位)';
  @override
  String get complementNote =>
      '說明: 正數的原碼 / 反碼 / 補碼相同; 負數的補碼 = 反碼 + 1。最左位為符號位 (0 正 / 1 負)。'
      '原碼與反碼可表示範圍僅 ±(2^(N−1)−1), 因此 −2^(N−1) 只有補碼表示。';

  @override
  String get ppiWidth => '寬度 (像素)';
  @override
  String get ppiHeight => '高度 (像素)';
  @override
  String get ppiDiag => '對角線 (英寸)';
  @override
  String get ppiPresets => '常用預設';
  @override
  String get ppiPresetPhone => '手機';
  @override
  String get ppiPresetPad => '平板';
  @override
  String get ppiPresetLaptop => '筆電';
  @override
  String get ppiPresetMonitor => '顯示器';
  @override
  String get ppiPresetUltrawide => '超寬螢幕';
  @override
  String get ppiStdLabel => '標準 RGB PPI';
  @override
  String get ppiPentileLabel => 'Pentile 等效 PPI';
  @override
  String get ppiRgbSubLabel => 'RGB 子像素密度';
  @override
  String get ppiPentileSubLabel => 'Pentile 子像素密度';
  @override
  String get ppiWidthInchLabel => '物理寬度';
  @override
  String get ppiHeightInchLabel => '物理高度';
  @override
  String get ppiTotalPxLabel => '總像素';
  @override
  String get ppiMegapixelLabel => '百萬像素';
  @override
  String get ppiRatioLabel => '寬高比';
  @override
  String get ppiNumbersError => '解析度與尺寸必須為有效數字';
  @override
  String get ppiSizeError => '解析度寬高必須為正整數';
  @override
  String get ppiDiagError => '螢幕尺寸必須大於 0 英寸';
  @override
  String get ppiHint => '修改任一項立即重算';
}

class _En extends ValueStrings {
  const _En();

  @override
  String get inputFormat => 'Input format:';
  @override
  String get hex => 'HEX';
  @override
  String get ascii => 'ASCII / text';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get uppercase => 'Uppercase result';
  @override
  String get contentLabel => 'Content';
  @override
  String get contentHint => 'Type content; results update as you type';
  @override
  String get emptyResult => 'Enter content to compute';
  @override
  String get badHexInput =>
      'Invalid hex input (1-2 hex digits per byte, separated by space / comma / 0x)';

  @override
  String get hexResult => 'Hexadecimal';
  @override
  String get decResult => 'Decimal';
  @override
  String get octResult => 'Octal';
  @override
  String get binResult => 'Binary';
  @override
  String get dataLength => 'Data length';
  @override
  String byteCount(int n) => '$n bytes';

  @override
  String get expectedLabel => 'Expected:';
  @override
  String get expectedHint => 'e.g. 00 / 0x5A (hex)';
  @override
  String get checkPass => '✓ Match';
  @override
  String checkFail(String expected) => '✗ Mismatch (expected $expected)';
  @override
  String get expectedFormatError => 'Invalid expected value (1-2 hex digits)';
  @override
  String get expectedIdle => 'Enter an expected value (hex) to compare';

  @override
  String get bccInputHintHex =>
      'Hex data to compute BCC (e.g. 01 03 00 00 00 02)';
  @override
  String get bccInputHintAscii =>
      'Text input (UTF-8 bytes; e.g. ABC -> XOR = 0x40)';
  @override
  String get lrcInputHintHex =>
      'Hex data to compute LRC (e.g. 01 03 00 00 00 02)';
  @override
  String get lrcInputHintAscii => 'Text input (UTF-8 bytes; e.g. ABC)';
  @override
  String get crcInputHintHex =>
      'Hex data to compute CRC (e.g. 01 03 00 00 00 02)';
  @override
  String get crcInputHintAscii => 'Text input (UTF-8 bytes)';
  @override
  String get lrcSumMode => 'Sum';
  @override
  String get lrcTwosMode => "Two's complement (Modbus)";

  @override
  String get algorithmLabel => 'Algorithm:';
  @override
  String get crcWidthLabel => 'Width';
  @override
  String get crcPolyLabel => 'Polynomial';
  @override
  String get crcInitLabel => 'Init';
  @override
  String get crcReflectLabel => 'Refin / Refout';
  @override
  String get crcXorOutLabel => 'Xorout';
  @override
  String get crcCheckLabel => 'Check (123456789)';
  @override
  String get yes => 'Yes';
  @override
  String get no => 'No';

  @override
  String get complementEncodeTab => 'Decimal → SM / 1\'s / 2\'s';
  @override
  String get complementDecodeTab => 'Encoding → decimal';
  @override
  String get bitWidth => 'Bit width';
  @override
  String get bitsUnit => 'bit';
  @override
  String signedRange(String range) => 'Signed $range';
  @override
  String unsignedRange(String range) => 'Unsigned $range';
  @override
  String get decimalInteger => 'Decimal integer';
  @override
  String encodeHint(String range) => 'Enter a decimal integer (range $range)';
  @override
  String get smLabel => 'Sign-magnitude (binary)';
  @override
  String get ocLabel => "One's complement (binary)";
  @override
  String get tcBinLabel => "Two's complement (binary)";
  @override
  String get tcHexLabel => "Two's complement (hex)";
  @override
  String get encodingType => 'Encoding type';
  @override
  String get typeHex => 'Hexadecimal';
  @override
  String get typeBinary => 'Binary string';
  @override
  String get typeSm => 'Sign-magnitude';
  @override
  String get typeOc => "One's complement";
  @override
  String get typeTc => "Two's complement";
  @override
  String get decimalResult => 'Decimal result';
  @override
  String decodeHexHint(int bits, int maxHex) =>
      'Enter $bits-bit two\'s-complement hex (0x optional, up to $maxHex digits)';
  @override
  String decodeBinHint(int bits, String kindName) =>
      'Enter a $bits-bit $kindName binary string (shorter is zero-padded)';
  @override
  String smOcUnavailable(int bits) =>
      '−2^${bits - 1} is outside the sign-magnitude / one\'s-complement range (±(2^${bits - 1}−1))';
  @override
  String get bitWidthError => 'Bit width must be 1–64';
  @override
  String get decimalIntError => 'Enter a decimal integer';
  @override
  String outOfRange(int bits, String range) =>
      'Out of $bits-bit signed range [$range]';
  @override
  String get encodingEmpty => 'Enter an encoded value';
  @override
  String get hexInputError => 'Enter a hexadecimal number';
  @override
  String hexOverflow(int bits, int maxHex) =>
      'Exceeds $bits-bit width (up to $maxHex hex digits)';
  @override
  String get binInputError => 'Enter a binary string (0/1)';
  @override
  String binOverflow(int bits) => 'Exceeds $bits-bit width (up to $bits bits)';
  @override
  String get complementNote =>
      'Notes: positive numbers have identical sign-magnitude / one\'s complement / two\'s complement forms. '
      'For negatives, two\'s complement = one\'s complement + 1. The leftmost bit is the sign bit (0 positive, 1 negative). '
      'Sign-magnitude and one\'s complement only cover ±(2^(N−1)−1), so −2^(N−1) only has a two\'s-complement form.';

  @override
  String get ppiWidth => 'Width (px)';
  @override
  String get ppiHeight => 'Height (px)';
  @override
  String get ppiDiag => 'Diagonal (inch)';
  @override
  String get ppiPresets => 'Presets';
  @override
  String get ppiPresetPhone => 'Phone';
  @override
  String get ppiPresetPad => 'Tablet';
  @override
  String get ppiPresetLaptop => 'Laptop';
  @override
  String get ppiPresetMonitor => 'Monitor';
  @override
  String get ppiPresetUltrawide => 'Ultrawide';
  @override
  String get ppiStdLabel => 'Standard RGB PPI';
  @override
  String get ppiPentileLabel => 'Pentile equivalent PPI';
  @override
  String get ppiRgbSubLabel => 'RGB subpixel density';
  @override
  String get ppiPentileSubLabel => 'Pentile subpixel density';
  @override
  String get ppiWidthInchLabel => 'Physical width';
  @override
  String get ppiHeightInchLabel => 'Physical height';
  @override
  String get ppiTotalPxLabel => 'Total pixels';
  @override
  String get ppiMegapixelLabel => 'Megapixels';
  @override
  String get ppiRatioLabel => 'Aspect ratio';
  @override
  String get ppiNumbersError => 'Resolution and size must be valid numbers';
  @override
  String get ppiSizeError => 'Width and height must be positive';
  @override
  String get ppiDiagError => 'Diagonal size must be greater than 0';
  @override
  String get ppiHint => 'Results update instantly';
}

class _Ja extends ValueStrings {
  const _Ja();

  @override
  String get inputFormat => '入力形式:';
  @override
  String get hex => 'HEX';
  @override
  String get ascii => 'ASCII / テキスト';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get uppercase => '結果を大文字表示';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '入力すると結果が自動で更新されます';
  @override
  String get emptyResult => '内容を入力すると自動計算します';
  @override
  String get badHexInput => '16 進数の形式が不正です（1〜2 桁、スペース / カンマ / 0x 区切りに対応）';

  @override
  String get hexResult => '16 進数';
  @override
  String get decResult => '10 進数';
  @override
  String get octResult => '8 進数';
  @override
  String get binResult => '2 進数';
  @override
  String get dataLength => 'データ長';
  @override
  String byteCount(int n) => '$n バイト';

  @override
  String get expectedLabel => '期待値:';
  @override
  String get expectedHint => '例: 00 / 0x5A（16 進数）';
  @override
  String get checkPass => '✓ 一致';
  @override
  String checkFail(String expected) => '✗ 不一致（期待値 $expected）';
  @override
  String get expectedFormatError => '期待値の形式が不正です（16 進数 1〜2 桁）';
  @override
  String get expectedIdle => '期待値（16 進数）を入れると自動比較します';

  @override
  String get bccInputHintHex => 'BCC を計算する 16 進数データ（例: 01 03 00 00 00 02）';
  @override
  String get bccInputHintAscii => 'テキスト入力（UTF-8 バイトで計算、例: ABC -> XOR = 0x40）';
  @override
  String get lrcInputHintHex => 'LRC を計算する 16 進数データ（例: 01 03 00 00 00 02）';
  @override
  String get lrcInputHintAscii => 'テキスト入力（UTF-8 バイトで計算、例: ABC）';
  @override
  String get crcInputHintHex => 'CRC を計算する 16 進数データ（例: 01 03 00 00 00 02）';
  @override
  String get crcInputHintAscii => 'テキスト入力（UTF-8 バイトで計算）';
  @override
  String get lrcSumMode => '総和 (SUM)';
  @override
  String get lrcTwosMode => '補数 (Modbus)';

  @override
  String get algorithmLabel => 'アルゴリズム:';
  @override
  String get crcWidthLabel => 'ビット幅';
  @override
  String get crcPolyLabel => '多項式';
  @override
  String get crcInitLabel => '初期値';
  @override
  String get crcReflectLabel => '入出力反転';
  @override
  String get crcXorOutLabel => '出力 XOR';
  @override
  String get crcCheckLabel => 'チェック値 (123456789)';
  @override
  String get yes => 'あり';
  @override
  String get no => 'なし';

  @override
  String get complementEncodeTab => '10 進数 → 符号付き/1 の補数/2 の補数';
  @override
  String get complementDecodeTab => '符号化 → 10 進数';
  @override
  String get bitWidth => 'ビット幅';
  @override
  String get bitsUnit => 'bit';
  @override
  String signedRange(String range) => '符号付き $range';
  @override
  String unsignedRange(String range) => '符号なし $range';
  @override
  String get decimalInteger => '10 進整数';
  @override
  String encodeHint(String range) => '10 進整数を入力（範囲 $range）';
  @override
  String get smLabel => '符号付き絶対値（2 進数）';
  @override
  String get ocLabel => '1 の補数（2 進数）';
  @override
  String get tcBinLabel => '2 の補数（2 進数）';
  @override
  String get tcHexLabel => '2 の補数（16 進数）';
  @override
  String get encodingType => '符号化の種類';
  @override
  String get typeHex => '16 進数';
  @override
  String get typeBinary => '2 進数文字列';
  @override
  String get typeSm => '符号付き絶対値';
  @override
  String get typeOc => '1 の補数';
  @override
  String get typeTc => '2 の補数';
  @override
  String get decimalResult => '10 進数の結果';
  @override
  String decodeHexHint(int bits, int maxHex) =>
      '$bits ビットの 2 の補数 16 進数（0x 可、最大 $maxHex 桁）';
  @override
  String decodeBinHint(int bits, String kindName) =>
      '$bits ビットの$kindName 2 進数（$bits 桁未満は上位を 0 埋め）';
  @override
  String smOcUnavailable(int bits) =>
      '−2^${bits - 1} は符号付き絶対値 / 1 の補数の範囲外 (±(2^${bits - 1}−1))';
  @override
  String get bitWidthError => 'ビット幅は 1〜64 の範囲で指定してください';
  @override
  String get decimalIntError => '10 進整数を入力してください';
  @override
  String outOfRange(int bits, String range) => '$bits ビットの符号付き範囲外 [$range]';
  @override
  String get encodingEmpty => '符号化された値を入力してください';
  @override
  String get hexInputError => '16 進数を入力してください';
  @override
  String hexOverflow(int bits, int maxHex) =>
      '$bits ビット幅を超えています（16 進数は最大 $maxHex 桁）';
  @override
  String get binInputError => '2 進数文字列（0/1）を入力してください';
  @override
  String binOverflow(int bits) => '$bits ビット幅を超えています（最大 $bits 桁）';
  @override
  String get complementNote =>
      '注: 正数は符号付き絶対値 / 1 の補数 / 2 の補数が同じです。負数の 2 の補数 = 1 の補数 + 1。'
      '最上位ビットは符号ビット（0 正 / 1 負）。符号付き絶対値と 1 の補数は ±(2^(N−1)−1) までで、'
      '−2^(N−1) は 2 の補数のみで表せます。';

  @override
  String get ppiWidth => '幅 (ピクセル)';
  @override
  String get ppiHeight => '高さ (ピクセル)';
  @override
  String get ppiDiag => '対角線 (インチ)';
  @override
  String get ppiPresets => 'プリセット';
  @override
  String get ppiPresetPhone => 'スマホ';
  @override
  String get ppiPresetPad => 'タブレット';
  @override
  String get ppiPresetLaptop => 'ノート PC';
  @override
  String get ppiPresetMonitor => 'モニター';
  @override
  String get ppiPresetUltrawide => 'ウルトラワイド';
  @override
  String get ppiStdLabel => '標準 RGB PPI';
  @override
  String get ppiPentileLabel => 'Pentile 換算 PPI';
  @override
  String get ppiRgbSubLabel => 'RGB サブピクセル密度';
  @override
  String get ppiPentileSubLabel => 'Pentile サブピクセル密度';
  @override
  String get ppiWidthInchLabel => '物理幅';
  @override
  String get ppiHeightInchLabel => '物理高さ';
  @override
  String get ppiTotalPxLabel => '総ピクセル数';
  @override
  String get ppiMegapixelLabel => 'メガピクセル';
  @override
  String get ppiRatioLabel => 'アスペクト比';
  @override
  String get ppiNumbersError => '解像度とサイズは有効な数値を入力してください';
  @override
  String get ppiSizeError => '解像度の幅と高さは正の値が必要です';
  @override
  String get ppiDiagError => '画面サイズは 0 インチより大きくしてください';
  @override
  String get ppiHint => 'いずれかを変更すると即座に再計算します';
}

class _Es extends ValueStrings {
  const _Es();

  @override
  String get inputFormat => 'Formato de entrada:';
  @override
  String get hex => 'HEX';
  @override
  String get ascii => 'ASCII / texto';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get uppercase => 'Resultado en mayúsculas';
  @override
  String get contentLabel => 'Contenido';
  @override
  String get contentHint =>
      'Escribe el contenido; el resultado se actualiza al instante';
  @override
  String get emptyResult => 'Introduce contenido para calcular';
  @override
  String get badHexInput =>
      'Entrada hex no válida (1-2 dígitos hex por byte, separados por espacio / coma / 0x)';

  @override
  String get hexResult => 'Hexadecimal';
  @override
  String get decResult => 'Decimal';
  @override
  String get octResult => 'Octal';
  @override
  String get binResult => 'Binario';
  @override
  String get dataLength => 'Longitud';
  @override
  String byteCount(int n) => '$n bytes';

  @override
  String get expectedLabel => 'Esperado:';
  @override
  String get expectedHint => 'p. ej. 00 / 0x5A (hex)';
  @override
  String get checkPass => '✓ Coincide';
  @override
  String checkFail(String expected) => '✗ No coincide (esperado $expected)';
  @override
  String get expectedFormatError =>
      'Valor esperado no válido (1-2 dígitos hex)';
  @override
  String get expectedIdle => 'Introduce el valor esperado (hex) para comparar';

  @override
  String get bccInputHintHex =>
      'Datos hex para calcular BCC (p. ej. 01 03 00 00 00 02)';
  @override
  String get bccInputHintAscii =>
      'Texto (bytes UTF-8; p. ej. ABC -> XOR = 0x40)';
  @override
  String get lrcInputHintHex =>
      'Datos hex para calcular LRC (p. ej. 01 03 00 00 00 02)';
  @override
  String get lrcInputHintAscii => 'Texto (bytes UTF-8; p. ej. ABC)';
  @override
  String get crcInputHintHex =>
      'Datos hex para calcular CRC (p. ej. 01 03 00 00 00 02)';
  @override
  String get crcInputHintAscii => 'Texto (bytes UTF-8)';
  @override
  String get lrcSumMode => 'Suma';
  @override
  String get lrcTwosMode => 'Complemento a dos (Modbus)';

  @override
  String get algorithmLabel => 'Algoritmo:';
  @override
  String get crcWidthLabel => 'Ancho';
  @override
  String get crcPolyLabel => 'Polinomio';
  @override
  String get crcInitLabel => 'Inicial';
  @override
  String get crcReflectLabel => 'Refin / Refout';
  @override
  String get crcXorOutLabel => 'Xorout';
  @override
  String get crcCheckLabel => 'Verificación (123456789)';
  @override
  String get yes => 'Sí';
  @override
  String get no => 'No';

  @override
  String get complementEncodeTab => 'Decimal → SM / C1 / C2';
  @override
  String get complementDecodeTab => 'Codificación → decimal';
  @override
  String get bitWidth => 'Ancho de bits';
  @override
  String get bitsUnit => 'bit';
  @override
  String signedRange(String range) => 'Con signo $range';
  @override
  String unsignedRange(String range) => 'Sin signo $range';
  @override
  String get decimalInteger => 'Entero decimal';
  @override
  String encodeHint(String range) =>
      'Introduce un entero decimal (rango $range)';
  @override
  String get smLabel => 'Signo y magnitud (binario)';
  @override
  String get ocLabel => 'Complemento a uno (binario)';
  @override
  String get tcBinLabel => 'Complemento a dos (binario)';
  @override
  String get tcHexLabel => 'Complemento a dos (hex)';
  @override
  String get encodingType => 'Tipo de codificación';
  @override
  String get typeHex => 'Hexadecimal';
  @override
  String get typeBinary => 'Cadena binaria';
  @override
  String get typeSm => 'Signo y magnitud';
  @override
  String get typeOc => 'Complemento a uno';
  @override
  String get typeTc => 'Complemento a dos';
  @override
  String get decimalResult => 'Resultado decimal';
  @override
  String decodeHexHint(int bits, int maxHex) =>
      'Hex de complemento a dos de $bits bits (0x opcional, hasta $maxHex dígitos)';
  @override
  String decodeBinHint(int bits, String kindName) =>
      'Cadena binaria $kindName de $bits bits (se rellena con 0 a la izquierda)';
  @override
  String smOcUnavailable(int bits) =>
      '−2^${bits - 1} está fuera del rango de signo y magnitud / complemento a uno (±(2^${bits - 1}−1))';
  @override
  String get bitWidthError => 'El ancho de bits debe estar entre 1 y 64';
  @override
  String get decimalIntError => 'Introduce un entero decimal';
  @override
  String outOfRange(int bits, String range) =>
      'Fuera del rango con signo de $bits bits [$range]';
  @override
  String get encodingEmpty => 'Introduce un valor codificado';
  @override
  String get hexInputError => 'Introduce un número hexadecimal';
  @override
  String hexOverflow(int bits, int maxHex) =>
      'Supera el ancho de $bits bits (máximo $maxHex dígitos hex)';
  @override
  String get binInputError => 'Introduce una cadena binaria (0/1)';
  @override
  String binOverflow(int bits) =>
      'Supera el ancho de $bits bits (máximo $bits bits)';
  @override
  String get complementNote =>
      'Notas: los números positivos tienen la misma forma en signo y magnitud, complemento a uno y complemento a dos. '
      'Para negativos, complemento a dos = complemento a uno + 1. El bit más a la izquierda es el de signo (0 positivo, 1 negativo). '
      'Signo y magnitud y complemento a uno solo cubren ±(2^(N−1)−1), por lo que −2^(N−1) solo existe en complemento a dos.';

  @override
  String get ppiWidth => 'Ancho (px)';
  @override
  String get ppiHeight => 'Alto (px)';
  @override
  String get ppiDiag => 'Diagonal (pulgadas)';
  @override
  String get ppiPresets => 'Ajustes predefinidos';
  @override
  String get ppiPresetPhone => 'Móvil';
  @override
  String get ppiPresetPad => 'Tableta';
  @override
  String get ppiPresetLaptop => 'Portátil';
  @override
  String get ppiPresetMonitor => 'Monitor';
  @override
  String get ppiPresetUltrawide => 'Ultrapanorámico';
  @override
  String get ppiStdLabel => 'PPI RGB estándar';
  @override
  String get ppiPentileLabel => 'PPI equivalente Pentile';
  @override
  String get ppiRgbSubLabel => 'Densidad de subpíxeles RGB';
  @override
  String get ppiPentileSubLabel => 'Densidad de subpíxeles Pentile';
  @override
  String get ppiWidthInchLabel => 'Ancho físico';
  @override
  String get ppiHeightInchLabel => 'Alto físico';
  @override
  String get ppiTotalPxLabel => 'Píxeles totales';
  @override
  String get ppiMegapixelLabel => 'Megapíxeles';
  @override
  String get ppiRatioLabel => 'Relación de aspecto';
  @override
  String get ppiNumbersError =>
      'La resolución y el tamaño deben ser números válidos';
  @override
  String get ppiSizeError => 'El ancho y el alto deben ser positivos';
  @override
  String get ppiDiagError => 'La diagonal debe ser mayor que 0';
  @override
  String get ppiHint => 'Los resultados se actualizan al instante';
}
