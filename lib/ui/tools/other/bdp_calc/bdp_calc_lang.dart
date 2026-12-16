import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kBdpCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('带宽时延积 (BDP)', '按带宽与 RTT 计算 BDP、在途包数与建议 TCP 窗口'),
  AppLanguage.zhHant: ToolText(
    '頻寬延遲積 (BDP)',
    '依頻寬與 RTT 計算 BDP、在途封包數與建議 TCP 視窗',
  ),
  AppLanguage.en: ToolText(
    'BDP Calculator',
    'Compute BDP, in-flight packets and recommended TCP window',
  ),
  AppLanguage.ja: ToolText(
    '帯域遅延積 (BDP)',
    '帯域幅と RTT から BDP・未確認パケット数・推奨 TCP ウィンドウを計算',
  ),
  AppLanguage.es: ToolText(
    'Producto ancho de banda-retardo (BDP)',
    'Calcula BDP, paquetes en vuelo y ventana TCP recomendada',
  ),
};
