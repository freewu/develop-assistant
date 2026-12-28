import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDmesgFilterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'dmesg 关键字过滤',
    '粘贴内核日志，按 OOM、IO 错误、链路抖动、调用栈等关键字高亮筛选，并生成过滤命令',
  ),
  AppLanguage.zhHant: ToolText(
    'dmesg 關鍵字過濾',
    '貼上核心日誌，依 OOM、IO 錯誤、鏈路抖動、呼叫堆疊等關鍵字高亮篩選，並產生過濾指令',
  ),
  AppLanguage.en: ToolText(
    'dmesg Keyword Filter',
    'Paste kernel logs, filter and highlight by OOM, IO errors, link flaps, call traces and more, with ready-to-run grep commands',
  ),
  AppLanguage.ja: ToolText(
    'dmesg キーワードフィルター',
    'カーネルログを貼り付け、OOM・I/O エラー・リンク断・コールトレースなどで強調フィルタし、grep コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Filtro de palabras clave dmesg',
    'Pega registros del núcleo, filtra y resalta por OOM, errores de E/S, enlaces y trazas, con comandos grep listos',
  ),
};
