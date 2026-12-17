import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kRouteDrawLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由路径绘图器', '按路由表画出转发路径，演示最长前缀匹配。'),
  AppLanguage.zhHant: ToolText('路由路徑繪圖器', '按路由表畫出轉發路徑，演示最長前綴匹配。'),
  AppLanguage.en: ToolText(
    'Route Path Visualizer',
    'Trace forwarding path from a routing table and highlight longest-prefix matches.',
  ),
  AppLanguage.ja: ToolText(
    'ルートパス可視化',
    'ルーティングテーブルから転送パスを描画し、最長プレフィックス一致を強調します。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador de rutas',
    'Dibuja la ruta de reenvío desde una tabla de rutas y resalta la coincidencia de prefijo más larga.',
  ),
};
