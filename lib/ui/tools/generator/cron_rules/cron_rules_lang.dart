import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Cron 表达式」卡片的多语言文案。
const Map<AppLanguage, ToolText> kCronRulesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Cron 表达式', '可视化构建 Cron，解析表达式并计算最近触发时间'),
  AppLanguage.zhHant: ToolText('Cron 表達式', '視覺化建構 Cron，解析表達式並計算最近觸發時間'),
  AppLanguage.en: ToolText(
    'Cron expression',
    'Build cron expressions visually, parse them and compute next run times',
  ),
  AppLanguage.ja: ToolText('Cron 式', 'Cron 式を視覚的に作成し、解析と次回実行時刻の計算ができます'),
  AppLanguage.es: ToolText(
    'Expresión Cron',
    'Construye expresiones Cron visualmente, analízalas y calcula las próximas ejecuciones',
  ),
};
