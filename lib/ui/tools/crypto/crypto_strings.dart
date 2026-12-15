import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 加解密类工具共用的界面文案（内容、密钥、偏移量、模式……）。
///
/// 工具自己的名称与卖点在各自目录的 `<tool>_lang.dart` 里，这里只放所有加解密
/// 工具长得一模一样的那部分骨架文字。
abstract class CryptoStrings {
  const CryptoStrings();

  static CryptoStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get encrypt;
  String get decrypt;

  String get contentLabel;
  String get contentHint;
  String get resultLabel;
  String get resultHint;

  String get keyLabel;
  String get ivLabel;
  String get modeLabel;
  String get paddingLabel;
  String get formatLabel;

  /// 密钥长度不限时的提示（RC4）。
  String get anyKeyHint;

  /// 密钥下方的小字：`需 16 / 24 / 32 字节`。
  String keyHint(String lengths);

  /// 偏移量下方的小字：`需 16 字节，ECB 模式不用`。
  String ivHint(int bytes);

  String get copy;
  String get copied;
  String get clear;

  /// 没填内容就点了按钮。
  String get noContent;

  /// 没填密钥就点了按钮。
  String get noKey;

  /// 密钥长度不对，`{0}` 是允许的长度（如 `16 / 24 / 32`），`{1}` 是当前长度。
  String badKey(String lengths, int actual);

  /// 偏移量长度不对，`{0}` 是需要的字节数，`{1}` 是当前字节数。
  String badIv(int expected, int actual);

  /// 密文 / 明文解析失败（HEX 或 Base64 不合法）。
  String get badInput;

  /// 处理失败，`{0}` 是具体原因。
  String failed(String message);

  // ---- 古典密码（凯撒 / 维吉尼亚 / 栅栏 / 希尔 / Cisco Type 7）特有的参数文案 ----

  /// 凯撒密码的位移量。
  String get shiftLabel;
  String get shiftHint;

  /// 栅栏密码的栏数。
  String get railsLabel;
  String get railsHint;

  /// Cisco Type 7 的盐偏移。
  String get saltLabel;
  String get saltHint;

  /// 维吉尼亚密钥提示：仅英文字母。
  String get letterKeyHint;

  /// 希尔密钥提示：4 或 9 个字母。
  String get hillKeyHint;

  // ---- 非对称（RSA）特有的公钥 / 私钥文案 ----

  /// 公钥输入框标题。
  String get publicKeyLabel;

  /// 公钥输入框提示：粘贴 PEM。
  String get publicKeyHint;

  /// 私钥输入框标题。
  String get privateKeyLabel;

  /// 私钥输入框提示：粘贴 PEM。
  String get privateKeyHint;

  // ---- SM2 专属文案 ----

  /// SM2 内容框提示：明文或 HEX 密文。
  String get sm2ContentHint;

  /// SM2 公钥标题（04||X||Y HEX）。
  String get sm2PublicKeyLabel;

  /// SM2 公钥提示。
  String get sm2PublicKeyHint;

  /// SM2 私钥标题（64 位 HEX）。
  String get sm2PrivateKeyLabel;

  /// SM2 私钥提示。
  String get sm2PrivateKeyHint;

  /// 「由私钥推导公钥」按钮文案。
  String get sm2DeriveLabel;

  /// 「生成密钥对」按钮文案。
  String get sm2GenerateLabel;

  /// SM2 结果框提示（密文为 HEX）。
  String get sm2ResultHint;

  // ---- ZUC 专属文案 ----

  /// ZUC 算法下拉的标题。
  String get zucAlgorithmLabel;

  /// ZUC-128 密钥提示（32 位 HEX）。
  String get zucKeyHint128;

  /// ZUC-256 密钥提示（64 位 HEX）。
  String get zucKeyHint256;

  /// ZUC-128 偏移量提示（32 位 HEX）。
  String get zucIvHint128;

  /// ZUC-256 偏移量提示（46 位 HEX）。
  String get zucIvHint256;
}

/// 当前语言的加解密通用文案。
CryptoStrings get cryptoT => CryptoStrings.of(appLanguage);

class _ZhHans extends CryptoStrings {
  const _ZhHans();

  @override
  String get encrypt => '加密';
  @override
  String get decrypt => '解密';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '要加密的明文，或要解密的密文';
  @override
  String get resultLabel => '结果';
  @override
  String get resultHint => '结果会显示在这里';
  @override
  String get keyLabel => '密钥';
  @override
  String get ivLabel => '偏移量';
  @override
  String get modeLabel => '模式';
  @override
  String get paddingLabel => '填充';
  @override
  String get formatLabel => '编码';
  @override
  String get anyKeyHint => '任意長度（1~256 位元組）';
  @override
  String keyHint(String lengths) => '需 $lengths 字节';
  @override
  String ivHint(int bytes) => '需 $bytes 字节，ECB 模式不用';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清空';
  @override
  String get noContent => '请先填写内容';
  @override
  String get noKey => '请先填写密钥';
  @override
  String badKey(String lengths, int actual) => '密钥需 $lengths 字节，当前 $actual 字节';
  @override
  String badIv(int expected, int actual) => '偏移量需 $expected 字节，当前 $actual 字节';
  @override
  String get badInput => '内容不是合法的 HEX / Base64';
  @override
  String failed(String message) => '处理失败：$message';
  @override
  String get shiftLabel => '位移量';
  @override
  String get shiftHint => '整数，按 26 位循环，可为负';
  @override
  String get railsLabel => '栏数';
  @override
  String get railsHint => '不小于 1 的整数';
  @override
  String get saltLabel => '盐偏移';
  @override
  String get saltHint => '0~15，留空则随机';
  @override
  String get letterKeyHint => '仅英文字母，例如 LEMON';
  @override
  String get hillKeyHint => '4 个字母（2×2）或 9 个字母（3×3），例如 HILL';

  @override
  String get publicKeyLabel => '公钥';
  @override
  String get publicKeyHint => '粘贴 -----BEGIN PUBLIC KEY----- PEM（加密用）';
  @override
  String get privateKeyLabel => '私钥';
  @override
  String get privateKeyHint => '粘贴 -----BEGIN PRIVATE KEY----- PEM（解密用）';
  @override
  String get sm2ContentHint => '明文，或待解密的 HEX 密文';
  @override
  String get sm2PublicKeyLabel => '公钥';
  @override
  String get sm2PublicKeyHint => '04 开头的未压缩点 HEX（130 字符）';
  @override
  String get sm2PrivateKeyLabel => '私钥';
  @override
  String get sm2PrivateKeyHint => '64 位 HEX，1 ~ n-1';
  @override
  String get sm2DeriveLabel => '由私钥推导公钥';
  @override
  String get sm2GenerateLabel => '生成密钥对';
  @override
  String get sm2ResultHint => '密文（HEX）或明文';
  @override
  String get zucAlgorithmLabel => '算法';
  @override
  String get zucKeyHint128 => '32 位 HEX（16 字节）';
  @override
  String get zucKeyHint256 => '64 位 HEX（32 字节）';
  @override
  String get zucIvHint128 => '32 位 HEX（16 字节）';
  @override
  String get zucIvHint256 => '46 位 HEX（23 字节）';
}

class _ZhHant extends CryptoStrings {
  const _ZhHant();

  @override
  String get encrypt => '加密';
  @override
  String get decrypt => '解密';
  @override
  String get contentLabel => '內容';
  @override
  String get contentHint => '要加密的明文，或要解密的密文';
  @override
  String get resultLabel => '結果';
  @override
  String get resultHint => '結果會顯示在這裡';
  @override
  String get keyLabel => '金鑰';
  @override
  String get ivLabel => '偏移量';
  @override
  String get modeLabel => '模式';
  @override
  String get paddingLabel => '填充';
  @override
  String get formatLabel => '編碼';
  @override
  String get anyKeyHint => 'Any length (1-256 bytes)';
  @override
  String keyHint(String lengths) => '需 $lengths 位元組';
  @override
  String ivHint(int bytes) => '需 $bytes 位元組，ECB 模式不用';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清空';
  @override
  String get noContent => '請先填寫內容';
  @override
  String get noKey => '請先填寫金鑰';
  @override
  String badKey(String lengths, int actual) =>
      '金鑰需 $lengths 位元組，目前 $actual 位元組';
  @override
  String badIv(int expected, int actual) => '偏移量需 $expected 位元組，目前 $actual 位元組';
  @override
  String get badInput => '內容不是合法的 HEX / Base64';
  @override
  String failed(String message) => '處理失敗：$message';
  @override
  String get shiftLabel => '位移量';
  @override
  String get shiftHint => '整數，按 26 位循環，可為負';
  @override
  String get railsLabel => '欄數';
  @override
  String get railsHint => '不小於 1 的整數';
  @override
  String get saltLabel => '鹽偏移';
  @override
  String get saltHint => '0~15，留空則隨機';
  @override
  String get letterKeyHint => '僅英文字母，例如 LEMON';
  @override
  String get hillKeyHint => '4 個字母（2×2）或 9 個字母（3×3），例如 HILL';

  @override
  String get publicKeyLabel => '公鑰';
  @override
  String get publicKeyHint => '貼上 -----BEGIN PUBLIC KEY----- PEM（加密用）';
  @override
  String get privateKeyLabel => '私鑰';
  @override
  String get privateKeyHint => '貼上 -----BEGIN PRIVATE KEY----- PEM（解密用）';
  @override
  String get sm2ContentHint => '明文，或待解密的 HEX 密文';
  @override
  String get sm2PublicKeyLabel => '公鑰';
  @override
  String get sm2PublicKeyHint => '04 開頭的未壓縮點 HEX（130 字元）';
  @override
  String get sm2PrivateKeyLabel => '私鑰';
  @override
  String get sm2PrivateKeyHint => '64 位 HEX，1 ~ n-1';
  @override
  String get sm2DeriveLabel => '由私鑰推導公鑰';
  @override
  String get sm2GenerateLabel => '產生密鑰對';
  @override
  String get sm2ResultHint => '密文（HEX）或明文';
  @override
  String get zucAlgorithmLabel => '演算法';
  @override
  String get zucKeyHint128 => '32 位 HEX（16 位元組）';
  @override
  String get zucKeyHint256 => '64 位 HEX（32 位元組）';
  @override
  String get zucIvHint128 => '32 位 HEX（16 位元組）';
  @override
  String get zucIvHint256 => '46 位 HEX（23 位元組）';
}

class _En extends CryptoStrings {
  const _En();

  @override
  String get encrypt => 'Encrypt';
  @override
  String get decrypt => 'Decrypt';
  @override
  String get contentLabel => 'Content';
  @override
  String get contentHint => 'Plain text to encrypt, or cipher text to decrypt';
  @override
  String get resultLabel => 'Result';
  @override
  String get resultHint => 'The result shows up here';
  @override
  String get keyLabel => 'Key';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'Mode';
  @override
  String get paddingLabel => 'Padding';
  @override
  String get formatLabel => 'Format';
  @override
  String get anyKeyHint => '任意の長さ（1〜256 バイト）';
  @override
  String keyHint(String lengths) => 'Needs $lengths bytes';
  @override
  String ivHint(int bytes) => 'Needs $bytes bytes, unused in ECB';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String get noContent => 'Enter the content first';
  @override
  String get noKey => 'Enter the key first';
  @override
  String badKey(String lengths, int actual) =>
      'Key must be $lengths bytes, got $actual';
  @override
  String badIv(int expected, int actual) =>
      'IV must be $expected bytes, got $actual';
  @override
  String get badInput => 'Content is not valid HEX / Base64';
  @override
  String failed(String message) => 'Failed: $message';
  @override
  String get shiftLabel => 'Shift';
  @override
  String get shiftHint => 'Integer, wraps at 26, may be negative';
  @override
  String get railsLabel => 'Rails';
  @override
  String get railsHint => 'Integer >= 1';
  @override
  String get saltLabel => 'Salt';
  @override
  String get saltHint => '0-15, random when empty';
  @override
  String get letterKeyHint => 'Letters only, e.g. LEMON';
  @override
  String get hillKeyHint => '4 letters (2x2) or 9 letters (3x3), e.g. HILL';

  @override
  String get publicKeyLabel => 'Public key';
  @override
  String get publicKeyHint =>
      'Paste a -----BEGIN PUBLIC KEY----- PEM (for encryption)';
  @override
  String get privateKeyLabel => 'Private key';
  @override
  String get privateKeyHint =>
      'Paste a -----BEGIN PRIVATE KEY----- PEM (for decryption)';
  @override
  String get sm2ContentHint => 'Plaintext, or a hex ciphertext to decrypt';
  @override
  String get sm2PublicKeyLabel => 'Public key';
  @override
  String get sm2PublicKeyHint =>
      'Uncompressed point hex starting with 04 (130 chars)';
  @override
  String get sm2PrivateKeyLabel => 'Private key';
  @override
  String get sm2PrivateKeyHint => '64 hex chars, 1 .. n-1';
  @override
  String get sm2DeriveLabel => 'Derive public key';
  @override
  String get sm2GenerateLabel => 'Generate key pair';
  @override
  String get sm2ResultHint => 'Ciphertext (hex) or plaintext';
  @override
  String get zucAlgorithmLabel => 'Algorithm';
  @override
  String get zucKeyHint128 => '32 hex chars (16 bytes)';
  @override
  String get zucKeyHint256 => '64 hex chars (32 bytes)';
  @override
  String get zucIvHint128 => '32 hex chars (16 bytes)';
  @override
  String get zucIvHint256 => '46 hex chars (23 bytes)';
}

class _Ja extends CryptoStrings {
  const _Ja();

  @override
  String get encrypt => '暗号化';
  @override
  String get decrypt => '復号';
  @override
  String get contentLabel => '内容';
  @override
  String get contentHint => '暗号化する平文、または復号する暗号文';
  @override
  String get resultLabel => '結果';
  @override
  String get resultHint => '結果はここに表示されます';
  @override
  String get keyLabel => '鍵';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'モード';
  @override
  String get paddingLabel => 'パディング';
  @override
  String get formatLabel => 'エンコード';
  @override
  String get anyKeyHint => 'Cualquier longitud (1-256 bytes)';
  @override
  String keyHint(String lengths) => '$lengths バイト必要';
  @override
  String ivHint(int bytes) => '$bytes バイト必要、ECB では不要';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String get noContent => '内容を入力してください';
  @override
  String get noKey => '鍵を入力してください';
  @override
  String badKey(String lengths, int actual) =>
      '鍵は $lengths バイト必要です（現在 $actual バイト）';
  @override
  String badIv(int expected, int actual) =>
      'IV は $expected バイト必要です（現在 $actual バイト）';
  @override
  String get badInput => '内容が HEX / Base64 として不正です';
  @override
  String failed(String message) => '失敗しました：$message';
  @override
  String get shiftLabel => 'シフト量';
  @override
  String get shiftHint => '整数（26 で循環、負も可）';
  @override
  String get railsLabel => 'レール数';
  @override
  String get railsHint => '1 以上の整数';
  @override
  String get saltLabel => 'ソルト';
  @override
  String get saltHint => '0〜15、空ならランダム';
  @override
  String get letterKeyHint => '英字のみ、例: LEMON';
  @override
  String get hillKeyHint => '4 文字（2×2）または 9 文字（3×3）、例: HILL';

  @override
  String get publicKeyLabel => '公開鍵';
  @override
  String get publicKeyHint => '-----BEGIN PUBLIC KEY----- の PEM を貼り付け（暗号化用）';
  @override
  String get privateKeyLabel => '秘密鍵';
  @override
  String get privateKeyHint => '-----BEGIN PRIVATE KEY----- の PEM を貼り付け（復号用）';
  @override
  String get sm2ContentHint => '平文、または復号する HEX 暗号文';
  @override
  String get sm2PublicKeyLabel => '公開鍵';
  @override
  String get sm2PublicKeyHint => '04 で始まる非圧縮点 HEX（130 文字）';
  @override
  String get sm2PrivateKeyLabel => '秘密鍵';
  @override
  String get sm2PrivateKeyHint => '64 桁の HEX、1 ~ n-1';
  @override
  String get sm2DeriveLabel => '公開鍵を導出';
  @override
  String get sm2GenerateLabel => '鍵ペアを生成';
  @override
  String get sm2ResultHint => '暗号文（HEX）または平文';
  @override
  String get zucAlgorithmLabel => 'アルゴリズム';
  @override
  String get zucKeyHint128 => '32 桁の HEX（16 バイト）';
  @override
  String get zucKeyHint256 => '64 桁の HEX（32 バイト）';
  @override
  String get zucIvHint128 => '32 桁の HEX（16 バイト）';
  @override
  String get zucIvHint256 => '46 桁の HEX（23 バイト）';
}

class _Es extends CryptoStrings {
  const _Es();

  @override
  String get encrypt => 'Cifrar';
  @override
  String get decrypt => 'Descifrar';
  @override
  String get contentLabel => 'Contenido';
  @override
  String get contentHint =>
      'Texto plano para cifrar o texto cifrado para descifrar';
  @override
  String get resultLabel => 'Resultado';
  @override
  String get resultHint => 'El resultado aparece aquí';
  @override
  String get keyLabel => 'Clave';
  @override
  String get ivLabel => 'IV';
  @override
  String get modeLabel => 'Modo';
  @override
  String get paddingLabel => 'Relleno';
  @override
  String get formatLabel => 'Formato';
  @override
  String get anyKeyHint => 'Cualquier longitud (1-256 bytes)';
  @override
  String keyHint(String lengths) => 'Necesita $lengths bytes';
  @override
  String ivHint(int bytes) => 'Necesita $bytes bytes, no se usa en ECB';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String get noContent => 'Introduce el contenido primero';
  @override
  String get noKey => 'Introduce la clave primero';
  @override
  String badKey(String lengths, int actual) =>
      'La clave debe tener $lengths bytes, tiene $actual';
  @override
  String badIv(int expected, int actual) =>
      'El IV debe tener $expected bytes, tiene $actual';
  @override
  String get badInput => 'El contenido no es HEX / Base64 válido';
  @override
  String failed(String message) => 'Fallo: $message';
  @override
  String get shiftLabel => 'Desplazamiento';
  @override
  String get shiftHint => 'Entero, cicla en 26, puede ser negativo';
  @override
  String get railsLabel => 'Rieles';
  @override
  String get railsHint => 'Entero >= 1';
  @override
  String get saltLabel => 'Sal';
  @override
  String get saltHint => '0-15, aleatoria si se deja vacío';
  @override
  String get letterKeyHint => 'Solo letras, p. ej. LEMON';
  @override
  String get hillKeyHint => '4 letras (2x2) o 9 letras (3x3), p. ej. HILL';

  @override
  String get publicKeyLabel => 'Clave pública';
  @override
  String get publicKeyHint =>
      'Pega un PEM -----BEGIN PUBLIC KEY----- (para cifrar)';
  @override
  String get privateKeyLabel => 'Clave privada';
  @override
  String get privateKeyHint =>
      'Pega un PEM -----BEGIN PRIVATE KEY----- (para descifrar)';
  @override
  String get sm2ContentHint => 'Texto plano, o un cifrado hex para descifrar';
  @override
  String get sm2PublicKeyLabel => 'Clave pública';
  @override
  String get sm2PublicKeyHint =>
      'Punto sin comprimir en hex que empieza por 04 (130 caracteres)';
  @override
  String get sm2PrivateKeyLabel => 'Clave privada';
  @override
  String get sm2PrivateKeyHint => '64 caracteres hex, 1 .. n-1';
  @override
  String get sm2DeriveLabel => 'Derivar clave pública';
  @override
  String get sm2GenerateLabel => 'Generar par de claves';
  @override
  String get sm2ResultHint => 'Cifrado (hex) o texto plano';
  @override
  String get zucAlgorithmLabel => 'Algoritmo';
  @override
  String get zucKeyHint128 => '32 caracteres hex (16 bytes)';
  @override
  String get zucKeyHint256 => '64 caracteres hex (32 bytes)';
  @override
  String get zucIvHint128 => '32 caracteres hex (16 bytes)';
  @override
  String get zucIvHint256 => '46 caracteres hex (23 bytes)';
}
