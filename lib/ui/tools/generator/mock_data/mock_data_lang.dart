import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「数据生成」卡片的多语言文案。
const Map<AppLanguage, ToolText> kMockDataLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '数据生成',
    '按 Mock.js 语法模板批量生成 JSON / CSV / SQL 数据',
  ),
  AppLanguage.zhHant: ToolText(
    '資料產生',
    '按 Mock.js 語法模板批次產生 JSON / CSV / SQL 資料',
  ),
  AppLanguage.en: ToolText(
    'Mock data generator',
    'Generate JSON / CSV / SQL data in bulk from Mock.js-style templates',
  ),
  AppLanguage.ja: ToolText(
    'データ生成',
    'Mock.js 記法のテンプレートから JSON / CSV / SQL データを一括生成',
  ),
  AppLanguage.es: ToolText(
    'Generador de datos',
    'Genera datos JSON / CSV / SQL en lote a partir de plantillas estilo Mock.js',
  ),
};
