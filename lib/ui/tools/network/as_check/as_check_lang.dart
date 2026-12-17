import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kAsCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('AS 号校验', '校验 16/32 位 AS 号范围，区分公有/私有，生成 BGP 配置。'),
  AppLanguage.zhHant: ToolText('AS 號校驗', '校驗 16/32 位 AS 號範圍，區分公有/私有，產生 BGP 設定。'),
  AppLanguage.en: ToolText(
    'AS Number Checker',
    'Validate 16/32-bit AS numbers, distinguish public/private ranges, and generate BGP config.',
  ),
  AppLanguage.ja: ToolText(
    'AS 番号チェッカー',
    '16/32 ビット AS 番号の範囲を検証し、パブリック/プライベートを判別し、BGP 設定を生成します。',
  ),
  AppLanguage.es: ToolText(
    'Verificador de números AS',
    'Valida números AS de 16/32 bits, distingue rangos públicos/privados y genera configuración BGP.',
  ),
};
