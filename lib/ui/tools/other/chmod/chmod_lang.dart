import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kChmodLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Chmod 权限', '数字 / 符号权限互转，勾选生成 chmod 命令'),
  AppLanguage.zhHant: ToolText('Chmod 權限', '數字 / 符號權限互轉，勾選產生 chmod 命令'),
  AppLanguage.en: ToolText(
    'chmod Permissions',
    'Convert numeric/symbolic modes and build chmod commands',
  ),
  AppLanguage.ja: ToolText('chmod パーミッション', '数値・シンボル権限の相互変換と chmod コマンド生成'),
  AppLanguage.es: ToolText(
    'Permisos chmod',
    'Convierte modos numéricos/simbólicos y genera comandos chmod',
  ),
};
