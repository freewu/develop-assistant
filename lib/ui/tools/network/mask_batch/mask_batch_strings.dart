import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class MaskBatchStrings {
  const MaskBatchStrings(this.language);

  final AppLanguage language;

  static MaskBatchStrings get current => MaskBatchStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '多行输入掩码（前缀、点分子网掩码或通配符掩码），批量输出前缀、子网掩码、反掩码与二进制。',
    '多行輸入遮罩（前綴、點分子網路遮罩或萬用字元遮罩），批次輸出前綴、子網路遮罩、反遮罩與二進位。',
    'Enter masks line by line (prefix, dotted subnet mask or wildcard). Outputs prefix, subnet mask, wildcard and binary in batch.',
    'プレフィックス・ドット表記サブネットマスク・ワイルドカードを複数行入力し、プレフィックス・マスク・ワイルドカード・バイナリを一括出力します。',
    'Introduce máscaras (prefijo, máscara o comodín). Genera por lotes prefijo, máscara, comodín y binario.',
  );
  String get inputLabel =>
      _t('输入掩码（每行一个，可为前缀 / 点分掩码 / 通配符）', '輸入遮罩（每行一個，可為前綴 / 點分遮罩 / 萬用字元）', 'Enter masks (one per line: prefix, dotted mask or wildcard)', 'マスクを入力（1 行 1 件：プレフィックス / ドット表記 / ワイルドカード）', 'Introduce máscaras (una por línea: prefijo, máscara o comodín)');
  String get rawInput => _t('原始输入', '原始輸入', 'Input', '元の入力', 'Entrada');
  String get status => _t('状态', '狀態', 'Status', '状態', 'Estado');
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get mask => _t('子网掩码', '子網路遮罩', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get wildcard => _t('反掩码', '反遮罩', 'Wildcard', 'ワイルドカード', 'Comodín');
  String get binary => _t('二进制', '二進位', 'Binary', 'バイナリ', 'Binario');
  String summary(int total, int valid, int invalid) => _t(
    '共 $total 行：有效 $valid，无效 $invalid',
    '共 $total 行：有效 $valid，無效 $invalid',
    '$total lines: $valid valid, $invalid invalid',
    '合計 $total 行：有効 $valid、無効 $invalid',
    '$total líneas: $valid válidas, $invalid no válidas',
  );
}

MaskBatchStrings get maskBatchS => MaskBatchStrings.current;
