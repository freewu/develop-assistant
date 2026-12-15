import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// BCrypt 值计算工具的界面文案。
abstract class BcryptStrings {
  const BcryptStrings();

  static BcryptStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  String get info;
  String get generateSection;
  String get passwordLabel;
  String get passwordHint;
  String get costLabel;
  String get generateButton;
  String get generating;
  String get resultLabel;
  String get resultHint;
  String get copied;
  String get clear;
  String get copy;
  String get verifySection;
  String get verifyPasswordLabel;
  String get verifyPasswordHint;
  String get hashLabel;
  String get hashHint;
  String get verifyButton;
  String get verifying;
  String get invalidHash;
  String get matchMessage;
  String get mismatchMessage;
  String generateFailed(String message);
  String verifyFailed(String message);
  String costMismatch(int target, int current);
}

/// 当前语言的 BCrypt 通用文案。
BcryptStrings get bcryptT => BcryptStrings.of(appLanguage);

class _ZhHans extends BcryptStrings {
  const _ZhHans();
  @override
  String get info =>
      'BCrypt 内置随机盐, 相同口令每次生成结果不同; 使用前请确认与目标系统相同的 \$2a/\$2b/\$2y 前缀与成本因子';
  @override
  String get generateSection => '生成哈希';
  @override
  String get passwordLabel => '口令';
  @override
  String get passwordHint => '输入需要计算 BCrypt 哈希的口令 (超过 72 字节的内容会被截断)';
  @override
  String get costLabel => '成本因子';
  @override
  String get generateButton => '生成 BCrypt';
  @override
  String get generating => '生成中…';
  @override
  String get resultLabel => 'BCrypt';
  @override
  String get resultHint => '生成结果, 点击可复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清除';
  @override
  String get copy => '复制';
  @override
  String get verifySection => '校验';
  @override
  String get verifyPasswordLabel => '口令';
  @override
  String get verifyPasswordHint => '候选口令';
  @override
  String get hashLabel => 'BCrypt 哈希';
  @override
  String get hashHint => '\$2a\$10\$...';
  @override
  String get verifyButton => '校验';
  @override
  String get verifying => '校验中…';
  @override
  String get invalidHash => 'BCrypt 哈希格式不正确';
  @override
  String get matchMessage => '校验通过: 口令与哈希匹配';
  @override
  String get mismatchMessage => '校验失败: 口令与哈希不匹配';
  @override
  String generateFailed(String message) => '生成失败: $message';
  @override
  String verifyFailed(String message) => '校验失败: $message';
  @override
  String costMismatch(int target, int current) =>
      '提示: 目标哈希成本因子为 $target, 与上方生成区当前成本 $current 不同';
}

class _ZhHant extends BcryptStrings {
  const _ZhHant();
  @override
  String get info =>
      'BCrypt 內建隨機鹽, 相同口令每次生成結果不同; 使用前請確認與目標系統相同的 \$2a/\$2b/\$2y 前綴與成本因子';
  @override
  String get generateSection => '產生雜湊';
  @override
  String get passwordLabel => '口令';
  @override
  String get passwordHint => '輸入需要計算 BCrypt 雜湊的口令 (超過 72 位元組的內容會被截斷)';
  @override
  String get costLabel => '成本因子';
  @override
  String get generateButton => '產生 BCrypt';
  @override
  String get generating => '產生中…';
  @override
  String get resultLabel => 'BCrypt';
  @override
  String get resultHint => '產生結果, 點擊可複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清除';
  @override
  String get copy => '複製';
  @override
  String get verifySection => '校驗';
  @override
  String get verifyPasswordLabel => '口令';
  @override
  String get verifyPasswordHint => '候選口令';
  @override
  String get hashLabel => 'BCrypt 雜湊';
  @override
  String get hashHint => '\$2a\$10\$...';
  @override
  String get verifyButton => '校驗';
  @override
  String get verifying => '校驗中…';
  @override
  String get invalidHash => 'BCrypt 雜湊格式不正確';
  @override
  String get matchMessage => '校驗通過: 口令與雜湊匹配';
  @override
  String get mismatchMessage => '校驗失敗: 口令與雜湊不匹配';
  @override
  String generateFailed(String message) => '產生失敗: $message';
  @override
  String verifyFailed(String message) => '校驗失敗: $message';
  @override
  String costMismatch(int target, int current) =>
      '提示: 目標雜湊成本因子為 $target, 與上方生成區目前成本 $current 不同';
}

class _En extends BcryptStrings {
  const _En();
  @override
  String get info =>
      'BCrypt embeds a random salt, so the same password yields a different hash each time. Before use, confirm the \$2a/\$2b/\$2y prefix and cost factor match the target system';
  @override
  String get generateSection => 'Generate hash';
  @override
  String get passwordLabel => 'Password';
  @override
  String get passwordHint =>
      'Enter the password to hash with BCrypt (content over 72 bytes is truncated)';
  @override
  String get costLabel => 'Cost factor';
  @override
  String get generateButton => 'Generate BCrypt';
  @override
  String get generating => 'Generating…';
  @override
  String get resultLabel => 'BCrypt';
  @override
  String get resultHint => 'Result — click to copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String get copy => 'Copy';
  @override
  String get verifySection => 'Verify';
  @override
  String get verifyPasswordLabel => 'Password';
  @override
  String get verifyPasswordHint => 'Candidate password';
  @override
  String get hashLabel => 'BCrypt hash';
  @override
  String get hashHint => '\$2a\$10\$...';
  @override
  String get verifyButton => 'Verify';
  @override
  String get verifying => 'Verifying…';
  @override
  String get invalidHash => 'Not a valid BCrypt hash';
  @override
  String get matchMessage => 'Match: the password matches the hash';
  @override
  String get mismatchMessage =>
      'No match: the password does not match the hash';
  @override
  String generateFailed(String message) => 'Generation failed: $message';
  @override
  String verifyFailed(String message) => 'Verification failed: $message';
  @override
  String costMismatch(int target, int current) =>
      'Note: the target hash uses cost factor $target, which differs from the current cost $current in the generator above';
}

class _Ja extends BcryptStrings {
  const _Ja();
  @override
  String get info =>
      'BCrypt はランダムなソルトを内蔵するため、同じパスワードでも毎回異なるハッシュになります。利用前に、対象システムと同じ \$2a/\$2b/\$2y プレフィックスとコスト係数を確認してください';
  @override
  String get generateSection => 'ハッシュを生成';
  @override
  String get passwordLabel => 'パスワード';
  @override
  String get passwordHint => 'BCrypt ハッシュを計算するパスワードを入力 (72 バイトを超える内容は切り捨て)';
  @override
  String get costLabel => 'コスト係数';
  @override
  String get generateButton => 'BCrypt を生成';
  @override
  String get generating => '生成中…';
  @override
  String get resultLabel => 'BCrypt';
  @override
  String get resultHint => '生成結果。クリックでコピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String get copy => 'コピー';
  @override
  String get verifySection => '検証';
  @override
  String get verifyPasswordLabel => 'パスワード';
  @override
  String get verifyPasswordHint => '候補パスワード';
  @override
  String get hashLabel => 'BCrypt ハッシュ';
  @override
  String get hashHint => '\$2a\$10\$...';
  @override
  String get verifyButton => '検証';
  @override
  String get verifying => '検証中…';
  @override
  String get invalidHash => 'BCrypt ハッシュの形式が正しくありません';
  @override
  String get matchMessage => '検証成功: パスワードとハッシュが一致します';
  @override
  String get mismatchMessage => '検証失敗: パスワードとハッシュが一致しません';
  @override
  String generateFailed(String message) => '生成失敗: $message';
  @override
  String verifyFailed(String message) => '検証失敗: $message';
  @override
  String costMismatch(int target, int current) =>
      'ヒント: 対象ハッシュのコスト係数は $target で、上の生成エリアの現在のコスト $current と異なります';
}

class _Es extends BcryptStrings {
  const _Es();
  @override
  String get info =>
      'BCrypt incluye una sal aleatoria, por lo que la misma contraseña produce un hash distinto cada vez. Antes de usarlo, confirme que el prefijo \$2a/\$2b/\$2y y el factor de coste coinciden con el sistema de destino';
  @override
  String get generateSection => 'Generar hash';
  @override
  String get passwordLabel => 'Contraseña';
  @override
  String get passwordHint =>
      'Introduzca la contraseña para calcular el hash BCrypt (el contenido de más de 72 bytes se trunca)';
  @override
  String get costLabel => 'Factor de coste';
  @override
  String get generateButton => 'Generar BCrypt';
  @override
  String get generating => 'Generando…';
  @override
  String get resultLabel => 'BCrypt';
  @override
  String get resultHint => 'Resultado: haga clic para copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String get copy => 'Copiar';
  @override
  String get verifySection => 'Verificar';
  @override
  String get verifyPasswordLabel => 'Contraseña';
  @override
  String get verifyPasswordHint => 'Contraseña candidata';
  @override
  String get hashLabel => 'Hash BCrypt';
  @override
  String get hashHint => '\$2a\$10\$...';
  @override
  String get verifyButton => 'Verificar';
  @override
  String get verifying => 'Verificando…';
  @override
  String get invalidHash => 'El formato del hash BCrypt no es válido';
  @override
  String get matchMessage => 'Coincide: la contraseña coincide con el hash';
  @override
  String get mismatchMessage =>
      'No coincide: la contraseña no coincide con el hash';
  @override
  String generateFailed(String message) => 'Error al generar: $message';
  @override
  String verifyFailed(String message) => 'Error al verificar: $message';
  @override
  String costMismatch(int target, int current) =>
      'Nota: el hash de destino usa el factor de coste $target, distinto del coste actual $current en el generador superior';
}
