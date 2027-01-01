import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kNetplanStaticIpGeneratorLang =
    <AppLanguage, ToolText>{
      AppLanguage.zhHans: ToolText(
        'netplan 静态 IP 配置生成器',
        '表单化生成 Ubuntu / Debian Netplan YAML，支持多网卡、IPv4/IPv6、多地址、静态路由与 DNS',
      ),
      AppLanguage.zhHant: ToolText(
        'netplan 靜態 IP 設定產生器',
        '表單化產生 Ubuntu / Debian Netplan YAML，支援多網卡、IPv4/IPv6、多地址、靜態路由與 DNS',
      ),
      AppLanguage.en: ToolText(
        'netplan static IP config generator',
        'Generate Ubuntu / Debian Netplan YAML from a form, with multi-NIC, IPv4/IPv6, multiple addresses, static routes and DNS',
      ),
      AppLanguage.ja: ToolText(
        'netplan 静的 IP 設定ジェネレーター',
        'Ubuntu / Debian 向け Netplan YAML をフォームで生成。複数 NIC、IPv4/IPv6、複数アドレス、静的ルート、DNS に対応',
      ),
      AppLanguage.es: ToolText(
        'Generador de configuración IP estática de netplan',
        'Genera YAML de Netplan para Ubuntu / Debian desde un formulario, con varias NIC, IPv4/IPv6, múltiples direcciones, rutas estáticas y DNS',
      ),
    };
