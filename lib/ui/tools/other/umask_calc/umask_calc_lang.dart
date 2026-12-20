import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kUmaskCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Umask 与权限计算',
    'umask 与默认权限换算、八进制与 rwx 符号互转，并生成 chmod 命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Umask 與權限計算',
    'umask 與預設權限換算、八進位與 rwx 符號互轉，並產生 chmod 指令',
  ),
  AppLanguage.en: ToolText(
    'Umask & Permission Calculator',
    'Convert umask to default permissions, swap octal/rwx and build chmod commands',
  ),
  AppLanguage.ja: ToolText(
    'Umask 権限計算',
    'umask と既定権限の換算、8 進数と rwx 表記の相互変換、chmod コマンド生成',
  ),
  AppLanguage.es: ToolText(
    'Calculadora Umask y permisos',
    'Convierte umask a permisos por defecto, alterna octal/rwx y genera comandos chmod',
  ),
};
