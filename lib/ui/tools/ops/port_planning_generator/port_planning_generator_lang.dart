import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kPortPlanningGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        '端口规划表生成',
        '按服务、协议、端口范围、节点与暴露范围整理端口规划，自动检测端口冲突与公网高危暴露，导出 Markdown / CSV',
      ),
      AppLanguage.zhHant: ToolText(
        '端口規劃表產生器',
        '按服務、協定、連接埠範圍、節點與暴露範圍整理連接埠規劃，自動偵測連接埠衝突與公網高危暴露，匯出 Markdown / CSV',
      ),
      AppLanguage.en: ToolText(
        'Port Planning Generator',
        'Organize port plans by service, protocol, port range, node and exposure; detect conflicts and public high-risk exposure; export Markdown / CSV',
      ),
      AppLanguage.ja: ToolText(
        'ポート計画表ジェネレーター',
        'サービス・プロトコル・ポート範囲・ノード・公開範囲でポート計画を整理し、ポート競合と公開時の高危リスクを自動検出。Markdown / CSV に出力',
      ),
      AppLanguage.es: ToolText(
        'Generador de plan de puertos',
        'Organiza el plan de puertos por servicio, protocolo, rango, nodo y exposición; detecta conflictos y exposición pública de alto riesgo; exporta Markdown / CSV',
      ),
    };
