import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「摩斯电码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kMorseLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('摩斯电码', '字母数字标点，单词用 / 分隔'),
  AppLanguage.zhHant: ToolText('摩斯電碼', '字母數字標點，單詞用 / 分隔'),
  AppLanguage.en: ToolText(
    'Morse code',
    'Letters, digits, punctuation; words split by /',
  ),
  AppLanguage.ja: ToolText('モールス信号', '英数字と記号、単語は / で区切る'),
  AppLanguage.es: ToolText(
    'Código Morse',
    'Letras, dígitos y signos; palabras con /',
  ),
};
