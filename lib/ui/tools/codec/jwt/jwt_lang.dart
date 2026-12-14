import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「JWT 解析」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kJwtLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('JWT 解析', '拆开 header / payload，不校验签名'),
  AppLanguage.zhHant: ToolText('JWT 解析', '拆開 header / payload，不驗簽名'),
  AppLanguage.en: ToolText(
    'JWT decoder',
    'Inspect header and payload, no verification',
  ),
  AppLanguage.ja: ToolText('JWT デコード', 'header / payload を表示（署名は検証しない）'),
  AppLanguage.es: ToolText('JWT', 'Ver header y payload sin validar la firma'),
};
