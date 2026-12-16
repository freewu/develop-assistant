import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「密码生成器」卡片的多语言文案。
const Map<AppLanguage, ToolText> kPasswordGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText('密码生成器', '生成随机强密码，并实时评估强度与破解耗时'),
      AppLanguage.zhHant: ToolText('密碼產生器', '產生隨機強密碼，並即時評估強度與破解耗時'),
      AppLanguage.en: ToolText(
        'Password generator',
        'Generate strong random passwords and estimate strength and crack time',
      ),
      AppLanguage.ja: ToolText('パスワード生成', '強力なランダムパスワードを生成し、強度と解読時間を評価'),
      AppLanguage.es: ToolText(
        'Generador de contraseñas',
        'Genera contraseñas aleatorias fuertes y estima su fuerza y tiempo de descifrado',
      ),
    };
