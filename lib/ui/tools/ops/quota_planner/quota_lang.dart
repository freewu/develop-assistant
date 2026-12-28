import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kQuotaPlannerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '文件系统配额估算',
    '按用户数、单用户配额与平均文件大小，估算容量与 inode 两条线的缺口，并给出配额设置命令',
  ),
  AppLanguage.zhHant: ToolText(
    '檔案系統配額估算',
    '依使用者數、單一使用者配額與平均檔案大小，估算容量與 inode 兩條線的缺口，並提供配額設定指令',
  ),
  AppLanguage.en: ToolText(
    'Filesystem Quota Planner',
    'Estimate capacity and inode gaps from user count, per-user quota and average file size, with quota setup commands',
  ),
  AppLanguage.ja: ToolText(
    'ファイルシステム配額プランナー',
    'ユーザー数、ユーザーごとの配額、平均ファイルサイズから容量と inode の不足を推定し、配額設定コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Planificador de cuotas de sistema de archivos',
    'Estima brechas de capacidad e inodos desde usuarios, cuota por usuario y tamaño medio, con comandos de cuota',
  ),
};
