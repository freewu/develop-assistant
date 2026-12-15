/// BCC / LRC 校验的纯算法实现（不依赖 Flutter）。
library;

/// BCC（Block Check Character）：逐字节 XOR 异或累加，起始值 0x00。
int bccXor(List<int> bytes) {
  var result = 0x00;
  for (final b in bytes) {
    result ^= b;
  }
  return result;
}

/// LRC 累加和：逐字节相加取低 8 位（mod 256）。
int lrcSum(List<int> bytes) {
  var sum = 0;
  for (final b in bytes) {
    sum = (sum + b) & 0xff;
  }
  return sum;
}

/// LRC 补码（Modbus）：(-累加和) mod 256。
int lrcTwos(List<int> bytes) {
  final s = lrcSum(bytes);
  return s == 0 ? 0 : 256 - s;
}

/// 按算法（`twos` / `sum`）计算 LRC。
int computeLrc(List<int> bytes, String algo) =>
    algo == 'twos' ? lrcTwos(bytes) : lrcSum(bytes);
