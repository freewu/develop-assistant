import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「希尔密码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kHillLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('希尔密码', '2×2 / 3×3 字母矩阵模 26 线性变换'),
  AppLanguage.zhHant: ToolText('希爾密碼', '2×2 / 3×3 字母矩陣模 26 線性變換'),
  AppLanguage.en: ToolText('Hill cipher', '2x2 / 3x3 letter matrix mod 26'),
  AppLanguage.ja: ToolText('ヒル暗号', '2×2 / 3×3 の文字行列（mod 26）による線形変換'),
  AppLanguage.es: ToolText('Cifrado de Hill', 'Matriz de letras 2x2 / 3x3 mód 26'),
};
