import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// KDF 类工具（PBKDF2 / Scrypt / HKDF）共用的界面文案。
abstract class KdfStrings {
  const KdfStrings();

  static KdfStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get passwordLabel;
  String get passwordHint;
  String get saltLabel;
  String get saltHint;
  String get algorithmLabel;
  String get iterationsLabel;
  String get derivedLengthLabel;
  String get inputLabel;
  String get contentHint;
  String get clear;
  String get copy;
  String get copied;
  String get uppercase;

  // ---- 结果 ----
  String get resultLabel;
  String get derivedKeyLabel;
  String get pbkdf2ResultHint;
  String get scryptResultHint;
  String hkdfResultHint(int bytes, int chars);

  // ---- Scrypt ----
  String get randomSalt;
  String get deriveButton;
  String get calculating;
  String costMs(int ms);
  String get memoryUsage;
  String get scryptPasswordHint;
  String get scryptSaltHint;
  String get scryptParamsTip;

  // ---- HKDF ----
  String get hkdfFormatLabel;
  String get hkdfUtf8;
  String get hkdfHex;
  String get hkdfAlgoLabel;
  String get hkdfOutLenLabel;
  String get hkdfIkmLabel;
  String get hkdfIkmHexHint;
  String get hkdfIkmTextHint;
  String get hkdfSaltLabel;
  String get hkdfSaltHint;
  String get hkdfInfoLabel;
  String get hkdfInfoHint;
  String get hkdfCompute;
  String get hkdfOutLenInvalid;

  // ---- 校验与错误 ----
  String get bitsUnit;
  String get bytesUnit;
  String get passwordRequired;
  String get saltRequired;
  String get ikmRequired;
  String get badHex;
  String get iterationsInvalid;
  String get derivedBitsInvalid;
  String get derivedBytesInvalid;
  String unsupportedAlgo(String algo);
  String get pbkdf2SaltHint;
}

/// 当前语言的 KDF 通用文案。
KdfStrings get kdfT => KdfStrings.of(appLanguage);

class _ZhHans extends KdfStrings {
  const _ZhHans();
  @override
  String get passwordLabel => '口令';
  @override
  String get passwordHint => '输入口令';
  @override
  String get saltLabel => '盐值';
  @override
  String get saltHint => '盐值 (Salt)';
  @override
  String get algorithmLabel => '算法';
  @override
  String get iterationsLabel => '迭代次数';
  @override
  String get derivedLengthLabel => '派生密钥长度';
  @override
  String get inputLabel => '内容';
  @override
  String get contentHint => '输入要计算的内容，结果自动更新';
  @override
  String get clear => '清除';
  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get uppercase => '大写字符显示';
  @override
  String get resultLabel => '计算结果';
  @override
  String get derivedKeyLabel => '派生密钥 (十六进制)';
  @override
  String get pbkdf2ResultHint => '输入内容后自动计算 PBKDF2 结果';
  @override
  String get scryptResultHint => '输入口令并点击计算生成派生密钥';
  @override
  String hkdfResultHint(int bytes, int chars) =>
      'HKDF 输出 ($bytes 字节, $chars 个十六进制字符)';
  @override
  String get randomSalt => '随机盐';
  @override
  String get deriveButton => '计算';
  @override
  String get calculating => '计算中…';
  @override
  String costMs(int ms) => '计算耗时: $ms ms';
  @override
  String get memoryUsage => '内存开销 = 128 · N · r 字节';
  @override
  String get scryptPasswordHint => '口令 (Password)';
  @override
  String get scryptSaltHint => '盐 (Salt, 十六进制字符串或任意文本)';
  @override
  String get scryptParamsTip => 'N / r / p';
  @override
  String get hkdfFormatLabel => '输入格式';
  @override
  String get hkdfUtf8 => 'UTF-8 文本';
  @override
  String get hkdfHex => 'HEX (十六进制)';
  @override
  String get hkdfAlgoLabel => '散列算法';
  @override
  String get hkdfOutLenLabel => '输出长度';
  @override
  String get hkdfIkmLabel => 'IKM (输入密钥材料)';
  @override
  String get hkdfIkmHexHint => 'IKM 的十六进制, 如 0b0b0b0b...';
  @override
  String get hkdfIkmTextHint => 'IKM 密钥材料 (任意文本)';
  @override
  String get hkdfSaltLabel => 'Salt (盐值, 可空)';
  @override
  String get hkdfSaltHint => '盐值, 为空时使用全零(长度=散列长度)';
  @override
  String get hkdfInfoLabel => 'Info (上下文信息, 可空)';
  @override
  String get hkdfInfoHint => '可选的应用上下文信息';
  @override
  String get hkdfCompute => '计算 HKDF';
  @override
  String get hkdfOutLenInvalid => '输出长度须为 1 ~ 8160 字节';
  @override
  String get bitsUnit => '位';
  @override
  String get bytesUnit => '字节';
  @override
  String get passwordRequired => '请输入口令';
  @override
  String get saltRequired => '请输入盐值';
  @override
  String get ikmRequired => 'IKM 不能为空';
  @override
  String get badHex => '无效的 HEX 输入';
  @override
  String get iterationsInvalid => '迭代次数须为 1 ~ 100000 的整数';
  @override
  String get derivedBitsInvalid => '派生长度须为 16 ~ 2048 位且为 8 的倍数';
  @override
  String get derivedBytesInvalid => '派生长度须为 16 ~ 256 字节';
  @override
  String unsupportedAlgo(String algo) => '不支持的散列算法: $algo';
  @override
  String get pbkdf2SaltHint => '盐值 (Salt，可为空)';
}

class _ZhHant extends KdfStrings {
  const _ZhHant();
  @override
  String get passwordLabel => '口令';
  @override
  String get passwordHint => '請輸入口令';
  @override
  String get saltLabel => '鹽值';
  @override
  String get saltHint => '鹽值 (Salt)';
  @override
  String get algorithmLabel => '演算法';
  @override
  String get iterationsLabel => '疊代次數';
  @override
  String get derivedLengthLabel => '派生金鑰長度';
  @override
  String get inputLabel => '內容';
  @override
  String get contentHint => '輸入要計算的內容，結果自動更新';
  @override
  String get clear => '清除';
  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get uppercase => '大寫字元顯示';
  @override
  String get resultLabel => '計算結果';
  @override
  String get derivedKeyLabel => '派生金鑰 (十六進位)';
  @override
  String get pbkdf2ResultHint => '輸入內容後自動計算 PBKDF2 結果';
  @override
  String get scryptResultHint => '輸入口令並點擊計算產生派生金鑰';
  @override
  String hkdfResultHint(int bytes, int chars) =>
      'HKDF 輸出 ($bytes 位元組, $chars 個十六進位字元)';
  @override
  String get randomSalt => '隨機鹽';
  @override
  String get deriveButton => '計算';
  @override
  String get calculating => '計算中…';
  @override
  String costMs(int ms) => '計算耗時: $ms ms';
  @override
  String get memoryUsage => '記憶體開銷 = 128 · N · r 位元組';
  @override
  String get scryptPasswordHint => '口令 (Password)';
  @override
  String get scryptSaltHint => '鹽 (Salt, 十六進位字串或任意文字)';
  @override
  String get scryptParamsTip => 'N / r / p';
  @override
  String get hkdfFormatLabel => '輸入格式';
  @override
  String get hkdfUtf8 => 'UTF-8 文字';
  @override
  String get hkdfHex => 'HEX (十六進位)';
  @override
  String get hkdfAlgoLabel => '雜湊演算法';
  @override
  String get hkdfOutLenLabel => '輸出長度';
  @override
  String get hkdfIkmLabel => 'IKM (輸入金鑰材料)';
  @override
  String get hkdfIkmHexHint => 'IKM 的十六進位, 如 0b0b0b0b...';
  @override
  String get hkdfIkmTextHint => 'IKM 金鑰材料 (任意文字)';
  @override
  String get hkdfSaltLabel => 'Salt (鹽值, 可空)';
  @override
  String get hkdfSaltHint => '鹽值, 為空時使用全零(長度=雜湊長度)';
  @override
  String get hkdfInfoLabel => 'Info (上下文資訊, 可空)';
  @override
  String get hkdfInfoHint => '可選的應用上下文資訊';
  @override
  String get hkdfCompute => '計算 HKDF';
  @override
  String get hkdfOutLenInvalid => '輸出長度須為 1 ~ 8160 位元組';
  @override
  String get bitsUnit => '位';
  @override
  String get bytesUnit => '位元組';
  @override
  String get passwordRequired => '請輸入口令';
  @override
  String get saltRequired => '請輸入鹽值';
  @override
  String get ikmRequired => 'IKM 不能為空';
  @override
  String get badHex => '無效的 HEX 輸入';
  @override
  String get iterationsInvalid => '疊代次數須為 1 ~ 100000 的整數';
  @override
  String get derivedBitsInvalid => '派生長度須為 16 ~ 2048 位且為 8 的倍數';
  @override
  String get derivedBytesInvalid => '派生長度須為 16 ~ 256 位元組';
  @override
  String unsupportedAlgo(String algo) => '不支援的雜湊演算法: $algo';
  @override
  String get pbkdf2SaltHint => '鹽值 (Salt，可為空)';
}

class _En extends KdfStrings {
  const _En();
  @override
  String get passwordLabel => 'Password';
  @override
  String get passwordHint => 'Enter password';
  @override
  String get saltLabel => 'Salt';
  @override
  String get saltHint => 'Salt';
  @override
  String get algorithmLabel => 'Algorithm';
  @override
  String get iterationsLabel => 'Iterations';
  @override
  String get derivedLengthLabel => 'Derived key length';
  @override
  String get inputLabel => 'Content';
  @override
  String get contentHint => 'Enter content; the result updates live';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get uppercase => 'Uppercase output';
  @override
  String get resultLabel => 'Result';
  @override
  String get derivedKeyLabel => 'Derived key (hex)';
  @override
  String get pbkdf2ResultHint => 'Enter content to compute the PBKDF2 result';
  @override
  String get scryptResultHint => 'Enter a password and tap Compute';
  @override
  String hkdfResultHint(int bytes, int chars) =>
      'HKDF output ($bytes bytes, $chars hex chars)';
  @override
  String get randomSalt => 'Random salt';
  @override
  String get deriveButton => 'Compute';
  @override
  String get calculating => 'Computing…';
  @override
  String costMs(int ms) => 'Elapsed: $ms ms';
  @override
  String get memoryUsage => 'Memory cost = 128 · N · r bytes';
  @override
  String get scryptPasswordHint => 'Password';
  @override
  String get scryptSaltHint => 'Salt (hex string or arbitrary text)';
  @override
  String get scryptParamsTip => 'N / r / p';
  @override
  String get hkdfFormatLabel => 'Input format';
  @override
  String get hkdfUtf8 => 'UTF-8 text';
  @override
  String get hkdfHex => 'HEX';
  @override
  String get hkdfAlgoLabel => 'Hash algorithm';
  @override
  String get hkdfOutLenLabel => 'Output length';
  @override
  String get hkdfIkmLabel => 'IKM (input keying material)';
  @override
  String get hkdfIkmHexHint => 'IKM in hex, e.g. 0b0b0b0b...';
  @override
  String get hkdfIkmTextHint => 'IKM keying material (any text)';
  @override
  String get hkdfSaltLabel => 'Salt (optional)';
  @override
  String get hkdfSaltHint => 'Optional; empty uses zero bytes of hash length';
  @override
  String get hkdfInfoLabel => 'Info (context, optional)';
  @override
  String get hkdfInfoHint => 'Optional application context';
  @override
  String get hkdfCompute => 'Compute HKDF';
  @override
  String get hkdfOutLenInvalid => 'Output length must be 1–8160 bytes';
  @override
  String get bitsUnit => 'bits';
  @override
  String get bytesUnit => 'bytes';
  @override
  String get passwordRequired => 'Please enter a password';
  @override
  String get saltRequired => 'Please enter a salt';
  @override
  String get ikmRequired => 'IKM cannot be empty';
  @override
  String get badHex => 'Invalid HEX input';
  @override
  String get iterationsInvalid =>
      'Iterations must be an integer from 1 to 100000';
  @override
  String get derivedBitsInvalid => 'Length must be 16–2048 bits, multiple of 8';
  @override
  String get derivedBytesInvalid => 'Derived length must be 16–256 bytes';
  @override
  String unsupportedAlgo(String algo) => 'Unsupported hash algorithm: $algo';
  @override
  String get pbkdf2SaltHint => 'Salt (optional)';
}

class _Ja extends KdfStrings {
  const _Ja();
  @override
  String get passwordLabel => 'パスワード';
  @override
  String get passwordHint => 'パスワードを入力';
  @override
  String get saltLabel => 'ソルト';
  @override
  String get saltHint => 'ソルト (Salt)';
  @override
  String get algorithmLabel => 'アルゴリズム';
  @override
  String get iterationsLabel => '反復回数';
  @override
  String get derivedLengthLabel => '派生鍵の長さ';
  @override
  String get inputLabel => '内容';
  @override
  String get contentHint => '内容を入力すると結果が自動更新されます';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get uppercase => '大文字で表示';
  @override
  String get resultLabel => '計算結果';
  @override
  String get derivedKeyLabel => '派生鍵 (16 進)';
  @override
  String get pbkdf2ResultHint => '内容を入力すると PBKDF2 の結果を計算します';
  @override
  String get scryptResultHint => 'パスワードを入力して計算を押してください';
  @override
  String hkdfResultHint(int bytes, int chars) =>
      'HKDF 出力 ($bytes バイト, $chars 文字の 16 進)';
  @override
  String get randomSalt => 'ランダムソルト';
  @override
  String get deriveButton => '計算';
  @override
  String get calculating => '計算中…';
  @override
  String costMs(int ms) => '計算時間: $ms ms';
  @override
  String get memoryUsage => 'メモリ使用量 = 128 · N · r バイト';
  @override
  String get scryptPasswordHint => 'パスワード (Password)';
  @override
  String get scryptSaltHint => 'ソルト (16 進文字列または任意のテキスト)';
  @override
  String get scryptParamsTip => 'N / r / p';
  @override
  String get hkdfFormatLabel => '入力形式';
  @override
  String get hkdfUtf8 => 'UTF-8 テキスト';
  @override
  String get hkdfHex => 'HEX (16 進)';
  @override
  String get hkdfAlgoLabel => 'ハッシュアルゴリズム';
  @override
  String get hkdfOutLenLabel => '出力長';
  @override
  String get hkdfIkmLabel => 'IKM (入力鍵材料)';
  @override
  String get hkdfIkmHexHint => 'IKM の 16 進, 例: 0b0b0b0b...';
  @override
  String get hkdfIkmTextHint => 'IKM 鍵材料 (任意のテキスト)';
  @override
  String get hkdfSaltLabel => 'Salt (ソルト, 省略可)';
  @override
  String get hkdfSaltHint => '省略時はハッシュ長の全ゼロを使用';
  @override
  String get hkdfInfoLabel => 'Info (コンテキスト, 省略可)';
  @override
  String get hkdfInfoHint => '任意のアプリケーションコンテキスト';
  @override
  String get hkdfCompute => 'HKDF を計算';
  @override
  String get hkdfOutLenInvalid => '出力長は 1〜8160 バイトの範囲で指定してください';
  @override
  String get bitsUnit => 'bit';
  @override
  String get bytesUnit => 'バイト';
  @override
  String get passwordRequired => 'パスワードを入力してください';
  @override
  String get saltRequired => 'ソルトを入力してください';
  @override
  String get ikmRequired => 'IKM は空にできません';
  @override
  String get badHex => '無効な HEX 入力です';
  @override
  String get iterationsInvalid => '反復回数は 1〜100000 の整数にしてください';
  @override
  String get derivedBitsInvalid => '派生長は 16〜2048 bit で 8 の倍数にしてください';
  @override
  String get derivedBytesInvalid => '派生長は 16〜256 バイトにしてください';
  @override
  String unsupportedAlgo(String algo) => '未対応のハッシュアルゴリズム: $algo';
  @override
  String get pbkdf2SaltHint => 'ソルト (省略可)';
}

class _Es extends KdfStrings {
  const _Es();
  @override
  String get passwordLabel => 'Contraseña';
  @override
  String get passwordHint => 'Introduce una contraseña';
  @override
  String get saltLabel => 'Sal';
  @override
  String get saltHint => 'Sal (Salt)';
  @override
  String get algorithmLabel => 'Algoritmo';
  @override
  String get iterationsLabel => 'Iteraciones';
  @override
  String get derivedLengthLabel => 'Longitud de clave';
  @override
  String get inputLabel => 'Contenido';
  @override
  String get contentHint => 'Introduce el contenido; el resultado se actualiza';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get uppercase => 'Mostrar en mayúsculas';
  @override
  String get resultLabel => 'Resultado';
  @override
  String get derivedKeyLabel => 'Clave derivada (hex)';
  @override
  String get pbkdf2ResultHint => 'Introduce contenido para calcular PBKDF2';
  @override
  String get scryptResultHint => 'Introduce una contraseña y pulsa Calcular';
  @override
  String hkdfResultHint(int bytes, int chars) =>
      'Salida HKDF ($bytes bytes, $chars caracteres hex)';
  @override
  String get randomSalt => 'Sal aleatoria';
  @override
  String get deriveButton => 'Calcular';
  @override
  String get calculating => 'Calculando…';
  @override
  String costMs(int ms) => 'Tiempo: $ms ms';
  @override
  String get memoryUsage => 'Coste de memoria = 128 · N · r bytes';
  @override
  String get scryptPasswordHint => 'Contraseña (Password)';
  @override
  String get scryptSaltHint => 'Sal (cadena hex o texto arbitrario)';
  @override
  String get scryptParamsTip => 'N / r / p';
  @override
  String get hkdfFormatLabel => 'Formato de entrada';
  @override
  String get hkdfUtf8 => 'Texto UTF-8';
  @override
  String get hkdfHex => 'HEX';
  @override
  String get hkdfAlgoLabel => 'Algoritmo hash';
  @override
  String get hkdfOutLenLabel => 'Longitud de salida';
  @override
  String get hkdfIkmLabel => 'IKM (material de clave de entrada)';
  @override
  String get hkdfIkmHexHint => 'IKM en hex, p. ej. 0b0b0b0b...';
  @override
  String get hkdfIkmTextHint => 'Material de clave IKM (cualquier texto)';
  @override
  String get hkdfSaltLabel => 'Salt (sal, opcional)';
  @override
  String get hkdfSaltHint =>
      'Opcional; vacío usa ceros de la longitud del hash';
  @override
  String get hkdfInfoLabel => 'Info (contexto, opcional)';
  @override
  String get hkdfInfoHint => 'Contexto opcional de la aplicación';
  @override
  String get hkdfCompute => 'Calcular HKDF';
  @override
  String get hkdfOutLenInvalid => 'La longitud debe ser 1–8160 bytes';
  @override
  String get bitsUnit => 'bits';
  @override
  String get bytesUnit => 'bytes';
  @override
  String get passwordRequired => 'Introduce una contraseña';
  @override
  String get saltRequired => 'Introduce una sal';
  @override
  String get ikmRequired => 'IKM no puede estar vacío';
  @override
  String get badHex => 'Entrada HEX no válida';
  @override
  String get iterationsInvalid =>
      'Las iteraciones deben ser un entero entre 1 y 100000';
  @override
  String get derivedBitsInvalid =>
      'La longitud debe ser 16–2048 bits y múltiplo de 8';
  @override
  String get derivedBytesInvalid =>
      'La longitud derivada debe ser 16–256 bytes';
  @override
  String unsupportedAlgo(String algo) => 'Algoritmo hash no soportado: $algo';
  @override
  String get pbkdf2SaltHint => 'Sal (opcional)';
}
