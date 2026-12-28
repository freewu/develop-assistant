import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kLsblkParserLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'lsblk 解析器',
    '粘贴 lsblk 输出，还原磁盘与分区结构，标出未挂载、未格式化的设备并给出处理命令',
  ),
  AppLanguage.zhHant: ToolText(
    'lsblk 解析器',
    '貼上 lsblk 輸出，還原磁碟與分割區結構，標出未掛載、未格式化的裝置並提供處理指令',
  ),
  AppLanguage.en: ToolText(
    'LSBLK Parser',
    'Paste lsblk output to reconstruct disk and partition structure, flag unmounted or unformatted devices, and suggest fix commands',
  ),
  AppLanguage.ja: ToolText(
    'lsblk パーサー',
    'lsblk の出力を貼り付けてディスクとパーティション構成を復元し、未マウント・未フォーマットを検出して対処コマンドを提示',
  ),
  AppLanguage.es: ToolText(
    'Analizador de lsblk',
    'Pega la salida de lsblk para reconstruir discos y particiones, marcar dispositivos sin montar o formatear y sugerir comandos',
  ),
};
