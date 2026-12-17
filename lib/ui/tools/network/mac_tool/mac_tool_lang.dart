import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kMacToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('MAC 地址处理', '批量转换四种写法，校验并识别组播/本地管理位。'),
  AppLanguage.zhHant: ToolText('MAC 位址處理', '批次轉換四種寫法，校驗並識別群播/本地管理位。'),
  AppLanguage.en: ToolText(
    'MAC Address Tool',
    'Batch-convert four MAC formats and flag multicast / locally administered bits.',
  ),
  AppLanguage.ja: ToolText(
    'MAC アドレス処理',
    '4 種類の表記を一括変換し、マルチキャスト/ローカル管理ビットを判定します。',
  ),
  AppLanguage.es: ToolText(
    'Herramienta de direcciones MAC',
    'Convierte en lote cuatro formatos MAC y detecta bits multicast / administrada localmente.',
  ),
};
