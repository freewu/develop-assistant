import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class RouteDrawStrings {
  const RouteDrawStrings(this.language);

  final AppLanguage language;

  static RouteDrawStrings get current => RouteDrawStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '按行输入路由表（"CIDR 下一跳 [度量值] [接口]"），再填一个目的 IP，按最长前缀匹配（同前缀取最小度量值）选出最佳路由并画出转发路径。',
    '按行輸入路由表（"CIDR 下一跳 [度量值] [介面]"），再填一個目的 IP，按最長前綴匹配（同前綴取最小度量值）選出最佳路由並畫出轉發路徑。',
    'Enter routes ("CIDR next-hop [metric] [interface]" per line) and a destination IP to pick the best route by longest-prefix match (lowest metric on tie) and draw the forwarding path.',
    '1 行ずつルート（"CIDR ネクストホップ [メトリック] [インターフェース]"）を入力し、宛先 IP を指定すると最長プレフィックス一致（同プレフィックスは最小メトリック）で最適ルートを選び、転送パスを描画します。',
    'Introduce rutas ("CIDR siguiente salto [métrica] [interfaz]" por línea) y una IP destino para elegir la mejor ruta por coincidencia de prefijo más larga (menor métrica al empatar) y dibujar la trayectoria.',
  );
  String get tableLabel => _t('路由表', '路由表', 'Routing table', 'ルーティングテーブル', 'Tabla de rutas');
  String get destLabel => _t('目的 IP', '目的 IP', 'Destination IP', '宛先 IP', 'IP destino');
  String get path => _t('转发路径', '轉發路徑', 'Forwarding path', '転送パス', 'Trayectoria de reenvío');
  String get candidates => _t('候选路由（最长前缀匹配）', '候選路由（最長前綴匹配）', 'Candidates (longest-prefix match)', '候補ルート（最長プレフィックス一致）', 'Candidatas (prefijo más largo)');
  String get cidr => 'CIDR';
  String get nextHop => _t('下一跳', '下一跳', 'Next hop', 'ネクストホップ', 'Siguiente salto');
  String get metric => _t('度量值', '度量值', 'Metric', 'メトリック', 'Métrica');
  String get iface => _t('接口', '介面', 'Interface', 'インターフェース', 'Interfaz');
  String get status => _t('命中', '命中', 'Match', '一致', 'Coincide');
  String get best => _t('最佳', '最佳', 'Best', '最適', 'Mejor');
  String get miss => _t('未命中', '未命中', 'Miss', '不一致', 'No coincide');
  String get invalidDest => _t('目的 IP 无法解析', '目的 IP 無法解析', 'Cannot parse destination IP', '宛先 IP を解析できません', 'No se puede analizar la IP destino');
  String get invalidLines => _t('无法解析的行', '無法解析的行', 'Unparsed lines', '解析できない行', 'Líneas no analizables');
  String get duplicates => _t('重复 CIDR', '重複 CIDR', 'Duplicate CIDRs', '重複 CIDR', 'CIDR duplicados');
  String get noRoute => _t('没有匹配的路由，报文将被丢弃', '沒有匹配的路由，封包將被丟棄', 'No matching route; packet will be dropped', '一致するルートなし（パケット破棄）', 'Ninguna ruta coincide; el paquete se descarta');
  String get matchText => _t('命中', '命中', 'Matched', '一致', 'Coincide');
}

RouteDrawStrings get routeDrawS => RouteDrawStrings.current;
