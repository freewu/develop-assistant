import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kVlanCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN ID 校验', '检查 VLAN ID 有效性、保留范围与重复。'),
  AppLanguage.zhHant: ToolText('VLAN ID 校驗', '檢查 VLAN ID 有效性、保留範圍與重複。'),
  AppLanguage.en: ToolText(
    'VLAN ID Checker',
    'Validate VLAN IDs, reserved ranges and duplicates.',
  ),
  AppLanguage.ja: ToolText(
    'VLAN ID チェッカー',
    'VLAN ID の有効性、予約範囲、重複をチェックします。',
  ),
  AppLanguage.es: ToolText(
    'Validador de VLAN ID',
    'Comprueba validez de VLAN ID, rangos reservados y duplicados.',
  ),
};
