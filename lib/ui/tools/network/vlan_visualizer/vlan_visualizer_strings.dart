import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class VlanVisualizerStrings {
  const VlanVisualizerStrings(this.language);

  final AppLanguage language;

  static VlanVisualizerStrings get current =>
      VlanVisualizerStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '每行一个端口配置："端口 access <VLAN>" 或 "端口 trunk <VLAN,列表>"，自动汇总各 VLAN 的广播域、接入端口与 Trunk 端口，并标出重复端口与无法解析的行。',
    '每行一個連接埠設定："連接埠 access <VLAN>" 或 "連接埠 trunk <VLAN,列表>"，自動彙總各 VLAN 的廣播域、接取連接埠與 Trunk 連接埠，並標出重複連接埠與無法解析的行。',
    'One port per line: "port access <vlan>" or "port trunk <vlan,list>". Summarizes each VLAN broadcast domain with access and trunk ports, flagging duplicate ports and unparsed lines.',
    '1 行に 1 ポート設定："ポート access <VLAN>" または "ポート trunk <VLAN,リスト>"。VLAN ごとのブロードキャストドメイン、アクセスポート、Trunk ポートを集計し、重複ポートと解析できない行を指摘します。',
    'Un puerto por línea: "puerto access <vlan>" o "puerto trunk <vlan,lista>". Resume cada dominio de difusión VLAN con puertos access y trunk, marcando duplicados y líneas no analizables.',
  );
  String get inputLabel => _t('端口配置', '連接埠設定', 'Port configuration', 'ポート設定', 'Configuración de puertos');
  String get summary => _t('广播域概览', '廣播域概覽', 'Broadcast domains', 'ブロードキャストドメイン', 'Dominios de difusión');
  String get ports => _t('端口编排', '連接埠編排', 'Port assignments', 'ポート割り当て', 'Asignación de puertos');
  String get port => _t('端口', '連接埠', 'Port', 'ポート', 'Puerto');
  String get mode => _t('模式', '模式', 'Mode', 'モード', 'Modo');
  String get access => 'Access';
  String get trunk => 'Trunk';
  String get vlans => _t('VLAN', 'VLAN', 'VLANs', 'VLAN', 'VLANs');
  String get vlan => 'VLAN';
  String get accessPorts => _t('接入端口', '接取連接埠', 'Access ports', 'アクセスポート', 'Puertos access');
  String get trunkPorts => _t('Trunk 端口', 'Trunk 連接埠', 'Trunk ports', 'Trunk ポート', 'Puertos trunk');
  String get none => _t('无', '無', 'None', 'なし', 'Ninguno');
  String summaryText(int domains, int trunks, int trunkVlans) => _t(
    '$domains 个广播域，$trunks 个 Trunk 端口，Trunk 放行 VLAN：$trunkVlans 个',
    '$domains 個廣播域，$trunks 個 Trunk 連接埠，Trunk 放行 VLAN：$trunkVlans 個',
    '$domains broadcast domains, $trunks trunk ports, $trunkVlans VLANs allowed on trunks',
    '$domains ブロードキャストドメイン、$trunks Trunk ポート、Trunk 許可 VLAN $trunkVlans 件',
    '$domains dominios de difusión, $trunks puertos trunk, $trunkVlans VLANs permitidas en trunks',
  );
  String get invalidLines => _t('无法解析的行', '無法解析的行', 'Unparsed lines', '解析できない行', 'Líneas no analizables');
  String get duplicateErrors => _t('重复端口（已忽略后续行）', '重複連接埠（已忽略後續行）', 'Duplicate ports (later lines ignored)', '重複ポート（以降の行は無視）', 'Puertos duplicados (líneas posteriores ignoradas)');
  String get empty => _t('暂无端口', '暫無連接埠', 'No ports', 'ポートなし', 'Sin puertos');
}

VlanVisualizerStrings get vlanVisS => VlanVisualizerStrings.current;
