import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText>
kServerConcurrencyCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '服务器并发与带宽估算',
    '按日均 PV、峰值系数、响应时间与响应大小估算 QPS、并发连接与带宽，给出服务器台数及 Nginx/Tomcat 配置建议',
  ),
  AppLanguage.zhHant: ToolText(
    '伺服器並發與頻寬估算',
    '按日均 PV、峰值係數、回應時間與回應大小估算 QPS、並發連線與頻寬，給出伺服器台數及 Nginx/Tomcat 設定建議',
  ),
  AppLanguage.en: ToolText(
    'Server Concurrency & Bandwidth Calculator',
    'Estimate QPS, concurrent connections and bandwidth from daily PV, peak factor, response time and size, with server count and Nginx/Tomcat suggestions',
  ),
  AppLanguage.ja: ToolText(
    'サーバー並列接続と帯域の見積もり',
    '日次 PV・ピーク係数・応答時間・応答サイズから QPS、同時接続数、帯域を見積もり、サーバー台数と Nginx / Tomcat 設定を提案',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de concurrencia y ancho de banda del servidor',
    'Estima QPS, conexiones concurrentes y ancho de banda a partir de PV diarios, factor pico, tiempo de respuesta y tamaño, con número de servidores y sugerencias de Nginx/Tomcat',
  ),
};
