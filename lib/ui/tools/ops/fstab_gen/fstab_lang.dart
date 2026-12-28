import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kFstabGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Fstab 生成与校验',
    '编辑 /etc/fstab 条目并实时校验，也可粘贴现有 fstab 内容进行语法与组合检查',
  ),
  AppLanguage.zhHant: ToolText(
    'Fstab 產生與校驗',
    '編輯 /etc/fstab 項目並即時校驗，也可貼上現有 fstab 內容進行語法與組合檢查',
  ),
  AppLanguage.en: ToolText(
    'Fstab Generator & Validator',
    'Edit /etc/fstab entries with live validation, or paste an existing fstab to check syntax and combinations',
  ),
  AppLanguage.ja: ToolText(
    'Fstab 生成と検証',
    '/etc/fstab エントリを編集してリアルタイム検証。既存の fstab を貼り付けて構文と組み合わせをチェック',
  ),
  AppLanguage.es: ToolText(
    'Generador y validador de Fstab',
    'Edita entradas de /etc/fstab con validación en vivo o pega un fstab existente para comprobar sintaxis y combinaciones',
  ),
};
