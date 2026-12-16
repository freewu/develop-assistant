import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「JSON 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kJsonFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('JSON 格式化', '美化与压缩，校验语法并支持 2 / 4 空格缩进'),
  AppLanguage.zhHant: ToolText('JSON 格式化', '美化與壓縮，校驗語法並支援 2 / 4 空格縮排'),
  AppLanguage.en: ToolText(
    'JSON formatter',
    'Beautify or compact, validate syntax with 2 / 4 space indentation',
  ),
  AppLanguage.ja: ToolText('JSON フォーマット', '整形・圧縮、構文チェックと 2 / 4 スペースのインデント'),
  AppLanguage.es: ToolText(
    'Formato JSON',
    'Embellece o compacta y valida la sintaxis con 2 / 4 espacios',
  ),
};
