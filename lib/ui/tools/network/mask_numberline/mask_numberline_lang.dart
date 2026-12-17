import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kMaskNumberlineLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码数轴可视化', '数轴上演示掩码连续 1 位如何切分子网。'),
  AppLanguage.zhHant: ToolText('遮罩數軸視覺化', '數軸上展示遮罩連續 1 位如何切分子網。'),
  AppLanguage.en: ToolText(
    'Mask Number Line',
    'Show how consecutive mask bits split a network on a number line.',
  ),
  AppLanguage.ja: ToolText(
    'マスク数直線可視化',
    'マスクの連続する 1 ビットが subnet をどう分割するかを数直線で表示。',
  ),
  AppLanguage.es: ToolText(
    'Recta numérica de máscara',
    'Muestra en una recta numérica cómo los bits de máscara dividen la red.',
  ),
};
