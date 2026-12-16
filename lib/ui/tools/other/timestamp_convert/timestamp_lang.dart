import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kTimestampLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('时间戳转换', '时间戳、日期时间互转，附月历边界与卫星导航时间'),
  AppLanguage.zhHant: ToolText('時間戳轉換', '時間戳與日期時間互轉，附月曆邊界與衛星導航時間'),
  AppLanguage.en: ToolText(
    'Timestamp Converter',
    'Convert timestamps and dates, with calendar bounds and GNSS time',
  ),
  AppLanguage.ja: ToolText('タイムスタンプ変換', 'タイムスタンプと日時の相互変換、月境界・衛星測位時刻付き'),
  AppLanguage.es: ToolText(
    'Conversor de marcas de tiempo',
    'Convierte marcas de tiempo y fechas, con límites de mes y hora GNSS',
  ),
};
