import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSwapUlimitPlannerLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        'Swap / ulimit 规划器',
        '按内存与业务场景规划 Swap 大小、swappiness，按并发连接推算 nofile/nproc 并生成 sysctl、limits.conf 与 systemd 配置',
      ),
      AppLanguage.zhHant: ToolText(
        'Swap / ulimit 規劃器',
        '按記憶體與業務情境規劃 Swap 大小、swappiness，依並發連線推算 nofile/nproc 並產生 sysctl、limits.conf 與 systemd 設定',
      ),
      AppLanguage.en: ToolText(
        'Swap / ulimit planner',
        'Plan Swap size and swappiness from RAM and workload, estimate nofile/nproc from concurrency and generate sysctl, limits.conf and systemd configs',
      ),
      AppLanguage.ja: ToolText(
        'Swap / ulimit プランナー',
        'メモリと用途から Swap サイズと swappiness を計画し、同時接続数から nofile/nproc を見積もって sysctl・limits.conf・systemd 設定を生成',
      ),
      AppLanguage.es: ToolText(
        'Planificador de Swap / ulimit',
        'Planifica el tamaño de Swap y swappiness según RAM y carga, estima nofile/nproc por concurrencia y genera configuración de sysctl, limits.conf y systemd',
      ),
    };
