import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「BCrypt」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueBcryptCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'BCrypt',
    '生成随机盐 BCrypt 哈希，支持 \$2a/\$2b/\$2y 校验与成本因子 4~15',
  ),
  AppLanguage.zhHant: ToolText(
    'BCrypt',
    '產生隨機鹽 BCrypt 雜湊，支援 \$2a/\$2b/\$2y 校驗與成本因子 4~15',
  ),
  AppLanguage.en: ToolText(
    'BCrypt',
    'Generate salted BCrypt hashes, verify \$2a/\$2b/\$2y with cost factor 4–15',
  ),
  AppLanguage.ja: ToolText(
    'BCrypt',
    'ランダムソルトの BCrypt ハッシュを生成、\$2a/\$2b/\$2y 検証とコスト係数 4〜15 に対応',
  ),
  AppLanguage.es: ToolText(
    'BCrypt',
    'Genera hashes BCrypt con sal aleatoria y verifica \$2a/\$2b/\$2y con coste 4–15',
  ),
};
