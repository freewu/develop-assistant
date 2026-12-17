import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('公网/私网 IP 判断', '判断 IPv4 是公网、私网还是 CGNAT 等特殊段。'),
  AppLanguage.zhHant: ToolText('公網/私網 IP 判斷', '判斷 IPv4 是公網、私網還是 CGNAT 等特殊網段。'),
  AppLanguage.en: ToolText(
    'Public / Private IP Checker',
    'Classify IPv4 addresses as public, private, CGNAT, or other special ranges.',
  ),
  AppLanguage.ja: ToolText(
    'グローバル/プライベート IP 判定',
    'IPv4 がグローバル、プライベート、CGNAT などどの特殊レンジに属するか判定。',
  ),
  AppLanguage.es: ToolText(
    'Comprobador de IP pública/privada',
    'Clasifica direcciones IPv4 como públicas, privadas, CGNAT u otros rangos especiales.',
  ),
};
