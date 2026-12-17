import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDnsRecordCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('DNS 记录校验器', '校验 zone 记录格式，发现 CNAME 冲突与重复记录。'),
  AppLanguage.zhHant: ToolText('DNS 記錄校驗器', '校驗 zone 記錄格式，發現 CNAME 衝突與重複記錄。'),
  AppLanguage.en: ToolText(
    'DNS Record Checker',
    'Validate zone records and detect CNAME conflicts and duplicates.',
  ),
  AppLanguage.ja: ToolText(
    'DNS レコード検証ツール',
    'ゾーンレコードの形式を検証し、CNAME の競合や重複を検出します。',
  ),
  AppLanguage.es: ToolText(
    'Validador de registros DNS',
    'Valida registros de zona y detecta conflictos CNAME y duplicados.',
  ),
};
