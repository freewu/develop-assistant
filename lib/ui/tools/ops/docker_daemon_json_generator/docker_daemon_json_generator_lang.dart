import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDockerDaemonJsonGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        'Docker daemon.json 生成器',
        '可视化生成 /etc/docker/daemon.json，覆盖数据目录、日志轮转、网络地址池、镜像源与安全选项，附校验与排障命令',
      ),
      AppLanguage.zhHant: ToolText(
        'Docker daemon.json 產生器',
        '視覺化產生 /etc/docker/daemon.json，涵蓋資料目錄、日誌輪轉、網路位址池、映像來源與安全選項，附校驗與排障指令',
      ),
      AppLanguage.en: ToolText(
        'Docker daemon.json Generator',
        'Visually generate /etc/docker/daemon.json covering data-root, log rotation, address pools, registry mirrors and security options, with validation and troubleshooting commands',
      ),
      AppLanguage.ja: ToolText(
        'Docker daemon.json ジェネレーター',
        '/etc/docker/daemon.json を視覚的に生成。データルート、ログローテーション、アドレスプール、レジストリミラー、セキュリティオプションを網羅し、検証とトラブルシューティングコマンド付き',
      ),
      AppLanguage.es: ToolText(
        'Generador de Docker daemon.json',
        'Genera visualmente /etc/docker/daemon.json con data-root, rotación de logs, pools de direcciones, mirrors de registro y opciones de seguridad, con validación y comandos de diagnóstico',
      ),
    };
