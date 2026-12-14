import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「栅栏密码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRailFenceLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('栅栏密码', '按锯齿写入 N 栏，再顺序读出'),
  AppLanguage.zhHant: ToolText('柵欄密碼', '按鋸齒寫入 N 欄，再順序讀出'),
  AppLanguage.en: ToolText('Rail fence cipher', 'Write in zigzag over N rails, read row by row'),
  AppLanguage.ja: ToolText('レールフェンス暗号', 'ジグザグに N 本のレールへ書き、順に読み出す'),
  AppLanguage.es: ToolText('Cifrado de valla', 'Escribe en zigzag sobre N rieles y lee por filas'),
};
