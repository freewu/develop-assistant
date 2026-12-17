import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kMaskBinaryLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码二进制可视化', '把 CIDR 展开成 32 位色块，点任意位改前缀。'),
  AppLanguage.zhHant: ToolText('遮罩二進位視覺化', '把 CIDR 展開成 32 位色塊，點任意位改前綴。'),
  AppLanguage.en: ToolText(
    'Mask Binary Visualizer',
    'Expand a CIDR into 32 bit blocks; click any bit to change the prefix.',
  ),
  AppLanguage.ja: ToolText(
    'マスクバイナリ可視化',
    'CIDR を 32 ビットのブロックに展開し、任意のビットをクリックしてプレフィックスを変更。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador binario de máscara',
    'Expande un CIDR en 32 bloques de bits; haz clic en un bit para cambiar el prefijo.',
  ),
};
