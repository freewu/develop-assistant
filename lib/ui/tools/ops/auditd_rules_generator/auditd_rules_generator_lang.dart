import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kAuditdRulesGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        'auditd 审计规则生成器',
        '可视化生成 Linux auditd 规则文件，覆盖文件监控、系统调用、特权命令与全局控制，附部署验证与查询命令',
      ),
      AppLanguage.zhHant: ToolText(
        'auditd 審計規則產生器',
        '視覺化產生 Linux auditd 規則檔案，涵蓋檔案監控、系統呼叫、特權命令與全域控制，附部署驗證與查詢命令',
      ),
      AppLanguage.en: ToolText(
        'auditd rules generator',
        'Visually generate a Linux auditd rules file covering file watches, syscalls, privileged commands and global controls, with deploy, verify and query commands',
      ),
      AppLanguage.ja: ToolText(
        'auditd 監査ルールジェネレーター',
        'Linux の auditd ルールファイルを視覚的に生成。ファイル監視、システムコール、特権コマンド、グローバル制御に対応し、デプロイ検証と検索コマンドも出力',
      ),
      AppLanguage.es: ToolText(
        'Generador de reglas auditd',
        'Genera visualmente el archivo de reglas de auditd para Linux con vigilancia de archivos, llamadas al sistema, comandos privilegiados y controles globales, además de comandos de despliegue, verificación y consulta',
      ),
    };
