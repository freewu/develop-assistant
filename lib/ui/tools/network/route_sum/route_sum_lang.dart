import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kRouteSumLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由汇总计算器', '输入多个网段，计算可汇总的最小 CIDR 路由。'),
  AppLanguage.zhHant: ToolText('路由彙總計算器', '輸入多個網段，計算可彙總的最小 CIDR 路由。'),
  AppLanguage.en: ToolText(
    'Route Summarizer',
    'Enter multiple networks to compute the minimal summarized CIDR routes.',
  ),
  AppLanguage.ja: ToolText(
    'ルート集約計算ツール',
    '複数のネットワークを入力し、集約可能な最小の CIDR ルートを計算します。',
  ),
  AppLanguage.es: ToolText(
    'Resumidor de rutas',
    'Introduce varias redes para calcular las rutas CIDR resumidas mínimas.',
  ),
};
