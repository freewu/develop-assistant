import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText>
kTlsSecurityConfigGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'TLS 安全配置生成器',
    '生成 Nginx / Apache 的现代 TLS 配置，覆盖协议、强加密套件、HSTS、OCSP Stapling、HTTP/2 与双向 TLS',
  ),
  AppLanguage.zhHant: ToolText(
    'TLS 安全設定產生器',
    '產生 Nginx / Apache 的現代 TLS 設定，涵蓋協定、強加密套件、HSTS、OCSP Stapling、HTTP/2 與雙向 TLS',
  ),
  AppLanguage.en: ToolText(
    'TLS security config generator',
    'Generate modern TLS configs for Nginx / Apache: protocols, strong ciphers, HSTS, OCSP Stapling, HTTP/2 and mTLS',
  ),
  AppLanguage.ja: ToolText(
    'TLS セキュリティ設定ジェネレーター',
    'Nginx / Apache 向けのモダンな TLS 設定を生成。プロトコル、強力な暗号スイート、HSTS、OCSP Stapling、HTTP/2、mTLS に対応',
  ),
  AppLanguage.es: ToolText(
    'Generador de configuración TLS',
    'Genera configuraciones TLS modernas para Nginx / Apache: protocolos, cifrados fuertes, HSTS, OCSP Stapling, HTTP/2 y mTLS',
  ),
};
