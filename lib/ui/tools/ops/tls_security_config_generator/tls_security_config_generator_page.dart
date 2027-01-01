import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'tls_security_config_generator_core.dart';
import 'tls_security_config_generator_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '域名 / 主机名不能为空': <String>[
    '網域 / 主機名稱不能為空',
    'Domain / hostname cannot be empty',
    'ドメイン / ホスト名は空にできません',
    'El dominio / nombre de host no puede estar vacío',
  ],
  '域名格式无效（仅支持合规域名与 *.example.com 通配符，多个用逗号或空格分隔）': <String>[
    '網域格式無效（僅支援合規網域與 *.example.com 萬用字元，多個用逗號或空格分隔）',
    'Invalid domain (use valid domains or *.example.com wildcards, comma or space separated)',
    'ドメイン形式が無効です（正しいドメインまたは *.example.com ワイルドカードのみ、複数はカンマか空白で区切る）',
    'Dominio no válido (usa dominios válidos o comodines *.example.com, separados por coma o espacio)',
  ],
  'HTTPS 监听端口必须为 1-65535 的整数': <String>[
    'HTTPS 監聽連接埠必須為 1-65535 的整數',
    'HTTPS port must be an integer between 1 and 65535',
    'HTTPS 待ち受けポートは 1〜65535 の整数である必要があります',
    'El puerto HTTPS debe ser un entero entre 1 y 65535',
  ],
  '证书链文件路径必须以 / 开头的绝对路径（不能包含空白字符）': <String>[
    '憑證鏈檔案路徑必須以 / 開頭的絕對路徑（不能包含空白字元）',
    'Certificate chain path must be absolute starting with / (no whitespace)',
    '証明書チェーンのパスは / で始まる絶対パスである必要があります（空白文字不可）',
    'La ruta del archivo de cadena debe ser absoluta y empezar por / (sin espacios)',
  ],
  '私钥文件路径必须以 / 开头的绝对路径（不能包含空白字符）': <String>[
    '私鑰檔案路徑必須以 / 開頭的絕對路徑（不能包含空白字元）',
    'Private key path must be absolute starting with / (no whitespace)',
    '秘密鍵のパスは / で始まる絶対パスである必要があります（空白文字不可）',
    'La ruta de la clave privada debe ser absoluta y empezar por / (sin espacios)',
  ],
  '证书链与私钥文件路径不能相同': <String>[
    '憑證鏈與私鑰檔案路徑不能相同',
    'Certificate chain and private key paths must differ',
    '証明書チェーンと秘密鍵のパスは同じにできません',
    'Las rutas de la cadena y de la clave privada no pueden ser iguales',
  ],
  'OCSP 信任链路径必须以 / 开头的绝对路径': <String>[
    'OCSP 信任鏈路徑必須以 / 開頭的絕對路徑',
    'OCSP trust chain path must be absolute starting with /',
    'OCSP 信頼チェーンのパスは / で始まる絶対パスである必要があります',
    'La ruta de la cadena de confianza OCSP debe ser absoluta y empezar por /',
  ],
  'mTLS 客户端 CA 证书路径必须以 / 开头的绝对路径': <String>[
    'mTLS 用戶端 CA 憑證路徑必須以 / 開頭的絕對路徑',
    'mTLS client CA path must be absolute starting with /',
    'mTLS クライアント CA 証明書のパスは / で始まる絶対パスである必要があります',
    'La ruta del certificado CA de cliente mTLS debe ser absoluta y empezar por /',
  ],
  'OCSP DNS resolver 不能为空': <String>[
    'OCSP DNS resolver 不能為空',
    'OCSP DNS resolver cannot be empty',
    'OCSP DNS resolver は空にできません',
    'El resolver DNS de OCSP no puede estar vacío',
  ],
  'OCSP DNS resolver 格式无效（需为空格分隔的 IP 地址）': <String>[
    'OCSP DNS resolver 格式無效（需為空格分隔的 IP 位址）',
    'Invalid OCSP DNS resolver (space-separated IP addresses required)',
    'OCSP DNS resolver の形式が無効です（空白区切りの IP アドレスが必要）',
    'Resolver DNS de OCSP no válido (se requieren direcciones IP separadas por espacios)',
  ],
  'HSTS max-age 必须为正整数（秒）': <String>[
    'HSTS max-age 必須為正整數（秒）',
    'HSTS max-age must be a positive integer (seconds)',
    'HSTS max-age は正の整数（秒）である必要があります',
    'HSTS max-age debe ser un entero positivo (segundos)',
  ],
  '启用 preload 需要 max-age 不少于 31536000 秒并勾选 includeSubDomains': <String>[
    '啟用 preload 需要 max-age 不少於 31536000 秒並勾選 includeSubDomains',
    'preload requires max-age of at least 31536000 seconds and includeSubDomains',
    'preload を有効にするには max-age が 31536000 秒以上で includeSubDomains をチェックする必要があります',
    'preload requiere max-age de al menos 31536000 segundos y marcar includeSubDomains',
  ],
  '仅启用 TLS 1.3：部分旧客户端与中间设备不支持，请确认访问端兼容': <String>[
    '僅啟用 TLS 1.3：部分舊用戶端與中間裝置不支援，請確認存取端相容',
    'TLS 1.3 only: some legacy clients and middleboxes do not support it; confirm client compatibility',
    'TLS 1.3 のみ：一部の古いクライアントや中間機器は非対応です。接続元の互換性を確認してください',
    'Solo TLS 1.3: algunos clientes antiguos e intermediarios no lo soportan; confirma la compatibilidad',
  ],
  '兼容旧客户端档案包含 CBC 套件：存在弱套件风险，仅在确有旧客户端需求时使用': <String>[
    '相容舊用戶端設定檔包含 CBC 套件：存在弱套件風險，僅在確有舊用戶端需求時使用',
    'Legacy profile includes CBC suites: weak-suite risk, use only when old clients really require it',
    '旧クライアント互換プロファイルは CBC スイートを含みます：弱いスイートのリスクがあるため、本当に必要な場合のみ使用してください',
    'El perfil de compatibilidad incluye cifrados CBC: riesgo de cifrado débil, úsalo solo si clientes antiguos lo exigen',
  ],
  '仅启用 TLS 1.2：未提供 TLS 1.3 的安全与性能优势，建议逐步启用 TLS 1.3': <String>[
    '僅啟用 TLS 1.2：未提供 TLS 1.3 的安全與效能優勢，建議逐步啟用 TLS 1.3',
    'TLS 1.2 only: misses TLS 1.3 security and performance benefits; plan to enable TLS 1.3',
    'TLS 1.2 のみ：TLS 1.3 の安全性と性能の利点が得られません。段階的に TLS 1.3 を有効化してください',
    'Solo TLS 1.2: sin las ventajas de seguridad y rendimiento de TLS 1.3; planea habilitar TLS 1.3',
  ],
  '未启用 HSTS：客户端首次仍可能通过 HTTP 明文访问，建议启用 HSTS': <String>[
    '未啟用 HSTS：用戶端首次仍可能透過 HTTP 明文存取，建議啟用 HSTS',
    'HSTS disabled: the first visit may still use plain HTTP; enable HSTS',
    'HSTS 無効：初回アクセスは HTTP の平文になる可能性があります。HSTS の有効化を推奨します',
    'HSTS desactivado: la primera visita puede ir por HTTP en claro; se recomienda activarlo',
  ],
  'HSTS max-age 少于 180 天（15552000 秒），保护窗口较短，建议不少于 1 年': <String>[
    'HSTS max-age 少於 180 天（15552000 秒），保護視窗較短，建議不少於 1 年',
    'HSTS max-age under 180 days (15552000s): short protection window, 1 year or more recommended',
    'HSTS max-age が 180 日（15552000 秒）未満です。保護期間が短いため 1 年以上を推奨します',
    'HSTS max-age inferior a 180 días (15552000 s): ventana de protección corta, se recomienda 1 año o más',
  ],
  '已启用 HSTS preload：提交到浏览器预加载列表后难以快速撤回，请确认所有子域长期支持 HTTPS': <String>[
    '已啟用 HSTS preload：提交到瀏覽器預載清單後難以快速撤回，請確認所有子網域長期支援 HTTPS',
    'HSTS preload enabled: hard to revoke once submitted; confirm all subdomains support HTTPS long-term',
    'HSTS preload 有効：ブラウザのプリロードリストに登録されると撤回が困難です。すべてのサブドメインが長期に HTTPS 対応することを確認してください',
    'HSTS preload activado: difícil de revocar tras enviarlo; confirma que todos los subdominios soportan HTTPS a largo plazo',
  ],
  '已启用 includeSubDomains：所有子域都必须支持 HTTPS，否则将无法访问': <String>[
    '已啟用 includeSubDomains：所有子網域都必須支援 HTTPS，否則將無法存取',
    'includeSubDomains enabled: all subdomains must support HTTPS or they will be unreachable',
    'includeSubDomains 有効：すべてのサブドメインが HTTPS 対応でないとアクセスできなくなります',
    'includeSubDomains activado: todos los subdominios deben soportar HTTPS o no serán accesibles',
  ],
  '已启用双向 TLS（mTLS）：所有客户端必须提供由指定 CA 签发的证书，请确认客户端证书分发与续期': <String>[
    '已啟用雙向 TLS（mTLS）：所有用戶端必須提供由指定 CA 簽發的憑證，請確認用戶端憑證分發與續期',
    'mTLS enabled: every client must present a certificate from the specified CA; confirm distribution and renewal',
    '相互 TLS（mTLS）有効：すべてのクライアントが指定 CA 発行の証明書を提示する必要があります。配布と更新を確認してください',
    'mTLS activado: todos los clientes deben presentar un certificado de la CA indicada; confirma la distribución y renovación',
  ],
  '未启用 OCSP Stapling：客户端需自行查询证书吊销状态，握手延迟与隐私略有影响': <String>[
    '未啟用 OCSP Stapling：用戶端需自行查詢憑證撤銷狀態，握手延遲與隱私略有影響',
    'OCSP Stapling disabled: clients query revocation themselves; slight handshake latency and privacy impact',
    'OCSP Stapling 無効：クライアントが失効状態を自ら確認するため、ハンドシェイク遅延とプライバシーに若干影響します',
    'OCSP Stapling desactivado: los clientes consultan la revocación por sí mismos; ligero impacto en latencia y privacidad',
  ],
  '未启用 80 端口跳转 HTTPS：HTTP 访问不会被自动重定向，建议启用': <String>[
    '未啟用 80 連接埠跳轉 HTTPS：HTTP 存取不會被自動重新導向，建議啟用',
    'Port 80 redirect disabled: HTTP visits are not redirected automatically; enabling is recommended',
    '80 番ポートの HTTPS リダイレクト無効：HTTP アクセスが自動転送されません。有効化を推奨します',
    'Redirección del puerto 80 desactivada: las visitas HTTP no se redirigen automáticamente; se recomienda activarla',
  ],
  '生成 Nginx / Apache 的现代 TLS 配置，覆盖协议、强加密套件、HSTS、OCSP Stapling、HTTP/2 与双向 TLS':
      <String>[
        '產生 Nginx / Apache 的現代 TLS 設定，涵蓋協定、強加密套件、HSTS、OCSP Stapling、HTTP/2 與雙向 TLS',
        'Generate modern TLS configs for Nginx / Apache: protocols, strong ciphers, HSTS, OCSP Stapling, HTTP/2 and mTLS',
        'Nginx / Apache 向けのモダンな TLS 設定を生成。プロトコル、強力な暗号スイート、HSTS、OCSP Stapling、HTTP/2、mTLS に対応',
        'Genera configuraciones TLS modernas para Nginx / Apache: protocolos, cifrados fuertes, HSTS, OCSP Stapling, HTTP/2 y mTLS',
      ],
  '场景预设': <String>['情境預設', 'Presets', 'プリセット', 'Preajustes'],
  '公网 HTTPS 站点（推荐）': <String>[
    '公網 HTTPS 站點（建議）',
    'Public HTTPS site (recommended)',
    '公開 HTTPS サイト（推奨）',
    'Sitio HTTPS público (recomendado)',
  ],
  'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · 80 跳转 HTTPS': <String>[
    'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · 80 跳轉 HTTPS',
    'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · 80 -> HTTPS',
    'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · 80 番を HTTPS へリダイレクト',
    'TLS 1.2+1.3 · HSTS · OCSP · HTTP/2 · redirección 80 a HTTPS',
  ],
  "Let's Encrypt 站点": <String>[
    "Let's Encrypt 站點",
    "Let's Encrypt site",
    'Let\'s Encrypt サイト',
    'Sitio Let\'s Encrypt',
  ],
  '使用 /etc/letsencrypt 证书路径 · 多域名': <String>[
    '使用 /etc/letsencrypt 憑證路徑 · 多網域',
    'Use /etc/letsencrypt certificate paths · multiple domains',
    '/etc/letsencrypt の証明書パスを使用 · 複数ドメイン',
    'Usa rutas de certificados /etc/letsencrypt · varios dominios',
  ],
  '内部服务 mTLS': <String>[
    '內部服務 mTLS',
    'Internal service mTLS',
    '内部サービス mTLS',
    'mTLS para servicios internos',
  ],
  '客户端证书双向校验 · 内网域名 · 关闭 OCSP/HSTS': <String>[
    '用戶端憑證雙向校驗 · 內網網域 · 關閉 OCSP/HSTS',
    'Client certificate verification · internal domain · OCSP/HSTS off',
    'クライアント証明書の相互検証 · 社内ドメイン · OCSP/HSTS 無効',
    'Verificación de certificado de cliente · dominio interno · OCSP/HSTS desactivados',
  ],
  '严格安全（仅 TLS 1.3）': <String>[
    '嚴格安全（僅 TLS 1.3）',
    'Strict security (TLS 1.3 only)',
    '厳格なセキュリティ（TLS 1.3 のみ）',
    'Seguridad estricta (solo TLS 1.3)',
  ],
  'TLS 1.3 only · HSTS 2 年 + includeSubDomains': <String>[
    'TLS 1.3 only · HSTS 2 年 + includeSubDomains',
    'TLS 1.3 only · HSTS 2 years + includeSubDomains',
    'TLS 1.3 のみ · HSTS 2 年 + includeSubDomains',
    'Solo TLS 1.3 · HSTS 2 años + includeSubDomains',
  ],
  '旧客户端兼容': <String>[
    '舊用戶端相容',
    'Legacy client compatibility',
    '旧クライアント互換',
    'Compatibilidad con clientes antiguos',
  ],
  '兼容部分 CBC 套件 · HSTS 180 天': <String>[
    '相容部分 CBC 套件 · HSTS 180 天',
    'Allows some CBC suites · HSTS 180 days',
    '一部の CBC スイートに対応 · HSTS 180 日',
    'Permite algunos cifrados CBC · HSTS 180 días',
  ],
  '域名、监听与证书': <String>[
    '網域、監聽與憑證',
    'Domains, listener & certificates',
    'ドメイン、待ち受け、証明書',
    'Dominios, puerto y certificados',
  ],
  '域名 / 主机名（逗号或空格分隔，支持 *.example.com）': <String>[
    '網域 / 主機名稱（逗號或空格分隔，支援 *.example.com）',
    'Domain / hostname (comma or space separated, *.example.com supported)',
    'ドメイン / ホスト名（カンマまたは空白区切り、*.example.com 対応）',
    'Dominio / nombre de host (separados por coma o espacio, se admite *.example.com)',
  ],
  'HTTPS 监听端口': <String>[
    'HTTPS 監聽連接埠',
    'HTTPS listen port',
    'HTTPS 待ち受けポート',
    'Puerto de escucha HTTPS',
  ],
  'TLS 安全档案': <String>[
    'TLS 安全設定檔',
    'TLS security profile',
    'TLS セキュリティプロファイル',
    'Perfil de seguridad TLS',
  ],
  '现代（推荐）：TLS 1.2 + TLS 1.3': <String>[
    '現代（建議）：TLS 1.2 + TLS 1.3',
    'Modern (recommended): TLS 1.2 + TLS 1.3',
    'モダン（推奨）：TLS 1.2 + TLS 1.3',
    'Moderno (recomendado): TLS 1.2 + TLS 1.3',
  ],
  '严格：仅 TLS 1.3': <String>[
    '嚴格：僅 TLS 1.3',
    'Strict: TLS 1.3 only',
    '厳格：TLS 1.3 のみ',
    'Estricto: solo TLS 1.3',
  ],
  '兼容旧客户端：TLS 1.2 + TLS 1.3': <String>[
    '相容舊用戶端：TLS 1.2 + TLS 1.3',
    'Legacy clients: TLS 1.2 + TLS 1.3',
    '旧クライアント互換：TLS 1.2 + TLS 1.3',
    'Clientes antiguos: TLS 1.2 + TLS 1.3',
  ],
  '仅 TLS 1.2（极旧系统兼容）': <String>[
    '僅 TLS 1.2（極舊系統相容）',
    'TLS 1.2 only (very old systems)',
    'TLS 1.2 のみ（非常に古いシステム向け）',
    'Solo TLS 1.2 (sistemas muy antiguos)',
  ],
  '证书链文件（fullchain.crt/pem）': <String>[
    '憑證鏈檔案（fullchain.crt/pem）',
    'Certificate chain file (fullchain.crt/pem)',
    '証明書チェーンファイル（fullchain.crt/pem）',
    'Archivo de cadena de certificados (fullchain.crt/pem)',
  ],
  '私钥文件（privkey.pem）': <String>[
    '私鑰檔案（privkey.pem）',
    'Private key file (privkey.pem)',
    '秘密鍵ファイル（privkey.pem）',
    'Archivo de clave privada (privkey.pem)',
  ],
  '证书链 / OCSP 信任链路径': <String>[
    '憑證鏈 / OCSP 信任鏈路徑',
    'Certificate chain / OCSP trust chain path',
    '証明書チェーン / OCSP 信頼チェーンのパス',
    'Ruta de cadena de certificados / cadena de confianza OCSP',
  ],
  '80 端口跳转 HTTPS': <String>[
    '80 連接埠跳轉 HTTPS',
    'Redirect port 80 to HTTPS',
    '80 番ポートを HTTPS へリダイレクト',
    'Redirigir el puerto 80 a HTTPS',
  ],
  '启用 HTTP/2': <String>[
    '啟用 HTTP/2',
    'Enable HTTP/2',
    'HTTP/2 を有効化',
    'Activar HTTP/2',
  ],
  '启用 TLS 1.2 强 AEAD 套件与 TLS 1.3，兼顾安全性与主流客户端兼容。证书文件与私钥需使用绝对路径，并确保 Nginx / Apache 进程有读取权限（私钥通常 600，属主 root 或对应服务用户）；监听端口非 443 时跳转地址会自动带上端口。':
      <String>[
        '啟用 TLS 1.2 強 AEAD 套件與 TLS 1.3，兼顧安全性與主流用戶端相容。憑證檔案與私鑰需使用絕對路徑，並確保 Nginx / Apache 程序有讀取權限（私鑰通常 600，擁有者 root 或對應服務使用者）；監聽連接埠非 443 時跳轉位址會自動帶上連接埠。',
        'Use TLS 1.2 strong AEAD suites with TLS 1.3 for security and broad client support. Certificate and key paths must be absolute and readable by Nginx / Apache (private key usually mode 600, owned by root or the service user); the redirect URL includes the port when it is not 443.',
        'TLS 1.2 の強力な AEAD スイートと TLS 1.3 を有効にし、セキュリティと主要クライアント互換を両立します。証明書と秘密鍵は絶対パスで指定し、Nginx / Apache プロセスに読み取り権限が必要です（秘密鍵は通常 600、所有者は root またはサービスユーザー）。待ち受けポートが 443 以外の場合、リダイレクト先にポートが付きます。',
        'Usa cifrados AEAD fuertes de TLS 1.2 junto a TLS 1.3 para seguridad y compatibilidad amplia. Las rutas de certificado y clave deben ser absolutas y legibles por Nginx / Apache (clave privada normalmente 600, propietario root o el usuario del servicio); la URL de redirección incluye el puerto cuando no es 443.',
      ],
  'HSTS、OCSP 与双向 TLS': <String>[
    'HSTS、OCSP 與雙向 TLS',
    'HSTS, OCSP & mutual TLS',
    'HSTS、OCSP、相互 TLS',
    'HSTS, OCSP y TLS mutuo',
  ],
  '启用 HSTS（Strict-Transport-Security）': <String>[
    '啟用 HSTS（Strict-Transport-Security）',
    'Enable HSTS (Strict-Transport-Security)',
    'HSTS（Strict-Transport-Security）を有効化',
    'Activar HSTS (Strict-Transport-Security)',
  ],
  'max-age（秒）': <String>[
    'max-age（秒）',
    'max-age (seconds)',
    'max-age（秒）',
    'max-age (segundos)',
  ],
  'includeSubDomains': <String>[
    'includeSubDomains',
    'includeSubDomains',
    'includeSubDomains',
    'includeSubDomains',
  ],
  'preload（谨慎启用）': <String>[
    'preload（謹慎啟用）',
    'preload (use with caution)',
    'preload（慎重に有効化）',
    'preload (usar con precaución)',
  ],
  '常用值：180 天 15552000、1 年 31536000、2 年 63072000 秒。启用 includeSubDomains 前确认所有子域都已支持 HTTPS；preload 提交后难以快速撤回。':
      <String>[
        '常用值：180 天 15552000、1 年 31536000、2 年 63072000 秒。啟用 includeSubDomains 前確認所有子網域都已支援 HTTPS；preload 提交後難以快速撤回。',
        'Common values: 180 days 15552000, 1 year 31536000, 2 years 63072000 seconds. Ensure all subdomains support HTTPS before enabling includeSubDomains; preload is hard to revoke.',
        'よく使う値：180 日 15552000、1 年 31536000、2 年 63072000 秒。includeSubDomains を有効にする前にすべてのサブドメインが HTTPS 対応か確認してください。preload は提出後の撤回が困難です。',
        'Valores comunes: 180 días 15552000, 1 año 31536000, 2 años 63072000 segundos. Confirma que todos los subdominios soportan HTTPS antes de activar includeSubDomains; preload es difícil de revocar.',
      ],
  '启用 OCSP Stapling': <String>[
    '啟用 OCSP Stapling',
    'Enable OCSP Stapling',
    'OCSP Stapling を有効化',
    'Activar OCSP Stapling',
  ],
  'DNS resolver（空格分隔，用于校验 OCSP 响应）': <String>[
    'DNS resolver（空格分隔，用於校驗 OCSP 回應）',
    'DNS resolver (space separated, used to verify OCSP responses)',
    'DNS resolver（空白区切り、OCSP 応答の検証に使用）',
    'DNS resolver (separados por espacio, para verificar respuestas OCSP)',
  ],
  'Nginx 通过 ssl_stapling 与 ssl_trusted_certificate 配置；纯内网无法访问 CA OCSP 时可关闭。':
      <String>[
        'Nginx 透過 ssl_stapling 與 ssl_trusted_certificate 設定；純內網無法存取 CA OCSP 時可關閉。',
        'Nginx uses ssl_stapling and ssl_trusted_certificate; disable if an internal network cannot reach the CA OCSP.',
        'Nginx は ssl_stapling と ssl_trusted_certificate で設定します。社内ネットワークのみで CA の OCSP に到達できない場合は無効にできます。',
        'Nginx usa ssl_stapling y ssl_trusted_certificate; desactívalo si una red interna no puede alcanzar el OCSP de la CA.',
      ],
  '启用双向 TLS（mTLS，校验客户端证书）': <String>[
    '啟用雙向 TLS（mTLS，校驗用戶端憑證）',
    'Enable mutual TLS (mTLS, verify client certificates)',
    '相互 TLS（mTLS、クライアント証明書を検証）を有効化',
    'Activar TLS mutuo (mTLS, verificar certificados de cliente)',
  ],
  '客户端 CA 证书路径': <String>[
    '用戶端 CA 憑證路徑',
    'Client CA certificate path',
    'クライアント CA 証明書のパス',
    'Ruta del certificado CA de cliente',
  ],
  '校验与提示': <String>[
    '校驗與提示',
    'Validation & notes',
    '検証とヒント',
    'Validación y avisos',
  ],
  '配置检查通过：域名、端口、证书路径、OCSP resolver 与 HSTS 参数均正常。应用前请先确认证书链完整、私钥权限正确，并使用配置测试命令校验语法。':
      <String>[
        '設定檢查通過：網域、連接埠、憑證路徑、OCSP resolver 與 HSTS 參數均正常。套用前請先確認憑證鏈完整、私鑰權限正確，並使用設定測試命令校驗語法。',
        'Validation passed: domain, port, certificate paths, OCSP resolver and HSTS settings are valid. Before applying, confirm the chain is complete, key permissions are correct, and run the config test command.',
        '検証通過：ドメイン、ポート、証明書パス、OCSP resolver、HSTS の設定はすべて正常です。適用前に証明書チェーンの完全性と秘密鍵の権限を確認し、設定テストコマンドで構文を検証してください。',
        'Validación correcta: dominio, puerto, rutas de certificados, OCSP resolver y HSTS son válidos. Antes de aplicar, confirma que la cadena está completa, los permisos de la clave son correctos y ejecuta el comando de prueba de configuración.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータに誤りがあります',
    'Parámetros no válidos',
  ],
  '生成结果': <String>['產生結果', 'Generated result', '生成結果', 'Resultado generado'],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  'Nginx 配置': <String>[
    'Nginx 設定',
    'Nginx config',
    'Nginx 設定',
    'Configuración de Nginx',
  ],
  'Apache 配置': <String>[
    'Apache 設定',
    'Apache config',
    'Apache 設定',
    'Configuración de Apache',
  ],
  '生成与验证': <String>[
    '產生與驗證',
    'Generate & verify',
    '生成と検証',
    'Generar y verificar',
  ],
  '将对应配置片段合并到现有站点配置中，保留原有 location / 反代规则；修改后先执行语法检查再热加载，避免配置错误导致服务中断。':
      <String>[
        '將對應設定片段合併到現有站點設定中，保留原有 location / 反代規則；修改後先執行語法檢查再熱載入，避免設定錯誤導致服務中斷。',
        'Merge the snippet into your existing site config and keep existing location / proxy rules; run a syntax check before reloading to avoid downtime.',
        '該当する設定断片を既存のサイト設定に取り込み、既存の location / リバースプロキシ規則は保持してください。変更後は構文チェックを実行してからリロードし、設定ミスによるサービス停止を防ぎます。',
        'Fusiona el fragmento en la configuración existente del sitio conservando las reglas de location / proxy; ejecuta la comprobación de sintaxis antes de recargar para evitar caídas.',
      ],
  '安全风险提示': <String>[
    '安全風險提示',
    'Security risk notes',
    'セキュリティリスクの注意',
    'Avisos de riesgo de seguridad',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '未发现明显风险。应用前仍请使用配置测试命令校验语法，并定期检查证书到期时间。': <String>[
    '未發現明顯風險。套用前仍請使用設定測試命令校驗語法，並定期檢查憑證到期時間。',
    'No obvious risks found. Still run the config test command before applying and monitor certificate expiry.',
    '明らかなリスクは検出されませんでした。適用前に設定テストコマンドで構文を検証し、証明書の有効期限を定期的に確認してください。',
    'No se encontraron riesgos evidentes. Aun así, ejecuta el comando de prueba de configuración antes de aplicar y vigila la caducidad del certificado.',
  ],
  '配置说明': <String>[
    '設定說明',
    'Configuration notes',
    '設定の説明',
    'Notas de configuración',
  ],
  '推荐同时启用 TLS 1.2 与 TLS 1.3，仅使用 AEAD 套件（AES-GCM / ChaCha20-Poly1305）与 ECDHE 前向保密；只有在明确旧客户端兼容需求时才使用「兼容旧客户端」或「仅 TLS 1.2」档案。':
      <String>[
        '建議同時啟用 TLS 1.2 與 TLS 1.3，僅使用 AEAD 套件（AES-GCM / ChaCha20-Poly1305）與 ECDHE 前向保密；只有在明確舊用戶端相容需求時才使用「相容舊用戶端」或「僅 TLS 1.2」設定檔。',
        'Enable TLS 1.2 and TLS 1.3 with AEAD suites only (AES-GCM / ChaCha20-Poly1305) and ECDHE forward secrecy; use legacy or TLS 1.2-only profiles only when required.',
        'TLS 1.2 と TLS 1.3 を併用し、AEAD スイート（AES-GCM / ChaCha20-Poly1305）と ECDHE 前方機密性のみを使用することを推奨します。「旧クライアント互換」または「TLS 1.2 のみ」は、旧クライアントの互換要件が明確な場合にのみ使用してください。',
        'Se recomienda habilitar TLS 1.2 y TLS 1.3 con solo cifrados AEAD (AES-GCM / ChaCha20-Poly1305) y secreto directo ECDHE; usa los perfiles de compatibilidad o solo TLS 1.2 únicamente si hay un requisito claro.',
      ],
  'TLS 1.3 的加密套件由 OpenSSL 管理，Nginx 需 1.19.4+ 才支持 ssl_conf_command Ciphersuites；旧版本保持默认强套件即可，无需手动配置 ssl_ciphers。':
      <String>[
        'TLS 1.3 的加密套件由 OpenSSL 管理，Nginx 需 1.19.4+ 才支援 ssl_conf_command Ciphersuites；舊版本保持預設強套件即可，無需手動設定 ssl_ciphers。',
        'TLS 1.3 suites are managed by OpenSSL; Nginx 1.19.4+ supports ssl_conf_command Ciphersuites. Older versions keep the default strong suites; no manual ssl_ciphers needed.',
        'TLS 1.3 の暗号スイートは OpenSSL が管理します。Nginx は 1.19.4+ で ssl_conf_command Ciphersuites に対応します。旧バージョンは既定の強力なスイートのままでよく、ssl_ciphers の手動設定は不要です。',
        'Los cifrados TLS 1.3 los gestiona OpenSSL; Nginx 1.19.4+ admite ssl_conf_command Ciphersuites. Las versiones antiguas conservan los cifrados fuertes por defecto; no hace falta configurar ssl_ciphers.',
      ],
  'DHE 套件需要 dhparam.pem，首次部署执行 openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048；生成耗时较长属正常现象。':
      <String>[
        'DHE 套件需要 dhparam.pem，首次部署執行 openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048；產生耗時較長屬正常現象。',
        'DHE suites require dhparam.pem; run openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048 once. It takes a while, which is normal.',
        'DHE スイートには dhparam.pem が必要です。初回導入時に openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048 を実行してください。生成に時間がかかるのは正常です。',
        'Los cifrados DHE requieren dhparam.pem; ejecuta una vez openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048. Tarda un rato, lo cual es normal.',
      ],
  'Nginx HTTP/2 在新版本使用 http2 on;（1.25.1+），旧版本需写成 listen 443 ssl http2;，请按实际 Nginx 版本调整。':
      <String>[
        'Nginx HTTP/2 在較新版本使用 http2 on;（1.25.1+），舊版本需寫成 listen 443 ssl http2;，請依實際 Nginx 版本調整。',
        'Newer Nginx uses http2 on; (1.25.1+); older versions need listen 443 ssl http2;. Adjust to your Nginx version.',
        '新しい Nginx では http2 on;（1.25.1+）、旧バージョンでは listen 443 ssl http2; と記述します。実際の Nginx バージョンに合わせてください。',
        'Las versiones nuevas de Nginx usan http2 on; (1.25.1+); las antiguas necesitan listen 443 ssl http2;. Ajústalo a tu versión de Nginx.',
      ],
  'HSTS 需要客户端先通过 HTTPS 访问过一次才会生效；includeSubDomains 会影响所有子域，preload 提交到浏览器列表后难以快速撤回，请谨慎评估。':
      <String>[
        'HSTS 需要用戶端先透過 HTTPS 存取過一次才會生效；includeSubDomains 會影響所有子網域，preload 提交到瀏覽器清單後難以快速撤回，請謹慎評估。',
        'HSTS takes effect after a client visits over HTTPS once; includeSubDomains affects all subdomains and preload is hard to revoke once submitted.',
        'HSTS はクライアントが一度 HTTPS でアクセスした後に有効になります。includeSubDomains はすべてのサブドメインに影響し、preload はブラウザのリストに登録されると撤回が困難なため慎重に検討してください。',
        'HSTS surte efecto tras una primera visita por HTTPS; includeSubDomains afecta a todos los subdominios y preload es difícil de revocar una vez enviado.',
      ],
  "OCSP Stapling 需要服务器能解析并访问 CA 的 OCSP 地址，证书链需完整；使用 Let's Encrypt 时 ssl_trusted_certificate 通常指向 chain.pem。":
      <String>[
        'OCSP Stapling 需要伺服器能解析並存取 CA 的 OCSP 位址，憑證鏈需完整；使用 Let\'s Encrypt 時 ssl_trusted_certificate 通常指向 chain.pem。',
        "OCSP Stapling requires the server to resolve and reach the CA OCSP URL with a complete chain; for Let's Encrypt, ssl_trusted_certificate usually points to chain.pem.",
        'OCSP Stapling には CA の OCSP アドレスを解決して接続できることと、完全な証明書チェーンが必要です。Let\'s Encrypt では ssl_trusted_certificate は通常 chain.pem を指定します。',
        'OCSP Stapling requiere que el servidor resuelva y alcance la URL OCSP de la CA con una cadena completa; con Let\'s Encrypt, ssl_trusted_certificate suele apuntar a chain.pem.',
      ],
  '启用 mTLS 后所有客户端必须提供由指定 CA 签发的证书；如前置有负载均衡 / WAF 终止 TLS，mTLS 应在终止层而非后端重复配置，并注意传递真实客户端证书信息。':
      <String>[
        '啟用 mTLS 後所有用戶端必須提供由指定 CA 簽發的憑證；如前置有負載平衡 / WAF 終止 TLS，mTLS 應在終止層而非後端重複設定，並注意傳遞真實用戶端憑證資訊。',
        'With mTLS every client must present a certificate from the specified CA; if a load balancer / WAF terminates TLS, configure mTLS there instead of the backend and forward real client certificate info.',
        'mTLS を有効にすると、すべてのクライアントが指定 CA 発行の証明書を提示する必要があります。ロードバランサ / WAF が TLS を終端する場合は、バックエンドで重複設定せず終端層で mTLS を設定し、実際のクライアント証明書情報を伝播させてください。',
        'Con mTLS todos los clientes deben presentar un certificado de la CA indicada; si un balanceador / WAF termina TLS, configura mTLS allí en lugar del backend y reenvía la información real del certificado de cliente.',
      ],
  '配置完成后用 openssl s_client、testssl.sh、sslscan 或 nmap --script ssl-enum-ciphers 验证协议、套件、证书链与 HSTS，并建立证书到期监控告警。':
      <String>[
        '設定完成後用 openssl s_client、testssl.sh、sslscan 或 nmap --script ssl-enum-ciphers 驗證協定、套件、憑證鏈與 HSTS，並建立憑證到期監控告警。',
        'After setup, verify protocols, suites, chain and HSTS with openssl s_client, testssl.sh, sslscan or nmap --script ssl-enum-ciphers, and add certificate expiry alerts.',
        '設定後は openssl s_client、testssl.sh、sslscan、nmap --script ssl-enum-ciphers でプロトコル、スイート、証明書チェーン、HSTS を検証し、証明書の有効期限監視アラートを設定してください。',
        'Tras configurar, verifica protocolos, cifrados, cadena y HSTS con openssl s_client, testssl.sh, sslscan o nmap --script ssl-enum-ciphers, y añade alertas de caducidad del certificado.',
      ],
});

class TlsSecurityConfigGeneratorPage extends StatefulWidget {
  const TlsSecurityConfigGeneratorPage({super.key});

  @override
  State<TlsSecurityConfigGeneratorPage> createState() =>
      _TlsSecurityConfigGeneratorPageState();
}

class _TlsSecurityConfigGeneratorPageState
    extends State<TlsSecurityConfigGeneratorPage> {
  TlsInput _inp = kDefaultTlsInput;
  String _tab = 'nginx';

  final _domainsCtrl = TextEditingController(text: kDefaultTlsInput.domains);
  final _portCtrl = TextEditingController(text: kDefaultTlsInput.port);
  final _certCtrl = TextEditingController(text: kDefaultTlsInput.certPath);
  final _keyCtrl = TextEditingController(text: kDefaultTlsInput.keyPath);
  final _chainCtrl = TextEditingController(text: kDefaultTlsInput.chainPath);
  final _maxAgeCtrl = TextEditingController(text: kDefaultTlsInput.hstsMaxAge);
  final _resolverCtrl = TextEditingController(text: kDefaultTlsInput.resolver);
  final _mtlsCaCtrl = TextEditingController(text: kDefaultTlsInput.mtlsCa);

  @override
  void dispose() {
    _domainsCtrl.dispose();
    _portCtrl.dispose();
    _certCtrl.dispose();
    _keyCtrl.dispose();
    _chainCtrl.dispose();
    _maxAgeCtrl.dispose();
    _resolverCtrl.dispose();
    _mtlsCaCtrl.dispose();
    super.dispose();
  }

  void _patch({
    String? domains,
    String? port,
    TlsProfile? profile,
    String? certPath,
    String? keyPath,
    String? chainPath,
    bool? redirect80,
    bool? http2,
    bool? hstsEnabled,
    String? hstsMaxAge,
    bool? hstsSubdomains,
    bool? hstsPreload,
    bool? ocsp,
    String? resolver,
    bool? mtls,
    String? mtlsCa,
  }) {
    setState(() {
      _inp = _inp.copyWith(
        domains: domains,
        port: port,
        profile: profile,
        certPath: certPath,
        keyPath: keyPath,
        chainPath: chainPath,
        redirect80: redirect80,
        http2: http2,
        hstsEnabled: hstsEnabled,
        hstsMaxAge: hstsMaxAge,
        hstsSubdomains: hstsSubdomains,
        hstsPreload: hstsPreload,
        ocsp: ocsp,
        resolver: resolver,
        mtls: mtls,
        mtlsCa: mtlsCa,
      );
    });
  }

  void _applyPreset(TlsPreset p) {
    final next = p.patch;
    _domainsCtrl.text = next.domains;
    _portCtrl.text = next.port;
    _certCtrl.text = next.certPath;
    _keyCtrl.text = next.keyPath;
    _chainCtrl.text = next.chainPath;
    _maxAgeCtrl.text = next.hstsMaxAge;
    _resolverCtrl.text = next.resolver;
    _mtlsCaCtrl.text = next.mtlsCa;
    setState(() => _inp = next);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kTlsSecurityConfigGeneratorLang);
    final errors = validateTls(_inp);
    final nginx = buildNginxConfig(_inp);
    final apache = buildApacheConfig(_inp);
    final verify = buildVerifyCommands(_inp);
    final risks = checkTlsRisks(_inp);
    final level = overallTlsRisk(risks);
    final active = _tab == 'nginx'
        ? nginx
        : _tab == 'apache'
        ? apache
        : verify;
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '生成 Nginx / Apache 的现代 TLS 配置，覆盖协议、强加密套件、HSTS、OCSP Stapling、HTTP/2 与双向 TLS',
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('场景预设')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kTlsPresets)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          OpsSmallButton(
                            key: Key('tls-preset-${p.key}'),
                            label: l.t(p.label),
                            onTap: () => _applyPreset(p),
                          ),
                          const SizedBox(height: 2),
                          SizedBox(
                            width: 200,
                            child: Text(
                              l.t(p.desc),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10.5,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('域名、监听与证书')),
                LabeledField(
                  label: l.t('域名 / 主机名（逗号或空格分隔，支持 *.example.com）'),
                  child: ToolField(
                    fieldKey: const Key('tls-domains'),
                    controller: _domainsCtrl,
                    onChanged: (v) => _patch(domains: v),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: 110,
                      child: LabeledField(
                        label: l.t('HTTPS 监听端口'),
                        child: ToolField(
                          fieldKey: const Key('tls-port'),
                          controller: _portCtrl,
                          onChanged: (v) => _patch(port: v),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: LabeledField(
                        label: l.t('TLS 安全档案'),
                        child: ToolDropdown<TlsProfile>(
                          key: const Key('tls-profile'),
                          value: _inp.profile,
                          width: 260,
                          options: <(String, TlsProfile)>[
                            for (final p in kTlsProfileOptions)
                              (l.t(kTlsProfileLabel[p]!), p),
                          ],
                          onChanged: (v) => _patch(profile: v),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('证书链文件（fullchain.crt/pem）'),
                  child: ToolField(
                    fieldKey: const Key('tls-cert-path'),
                    controller: _certCtrl,
                    onChanged: (v) => _patch(certPath: v),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('私钥文件（privkey.pem）'),
                  child: ToolField(
                    fieldKey: const Key('tls-key-path'),
                    controller: _keyCtrl,
                    onChanged: (v) => _patch(keyPath: v),
                  ),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('证书链 / OCSP 信任链路径'),
                  child: ToolField(
                    fieldKey: const Key('tls-chain-path'),
                    controller: _chainCtrl,
                    onChanged: (v) => _patch(chainPath: v),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    OpsCheckTile(
                      key: const Key('tls-redirect80'),
                      label: l.t('80 端口跳转 HTTPS'),
                      checked: _inp.redirect80,
                      onChanged: (v) => _patch(redirect80: v),
                    ),
                    OpsCheckTile(
                      key: const Key('tls-http2'),
                      label: l.t('启用 HTTP/2'),
                      checked: _inp.http2,
                      onChanged: (v) => _patch(http2: v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    '启用 TLS 1.2 强 AEAD 套件与 TLS 1.3，兼顾安全性与主流客户端兼容。证书文件与私钥需使用绝对路径，并确保 Nginx / Apache 进程有读取权限（私钥通常 600，属主 root 或对应服务用户）；监听端口非 443 时跳转地址会自动带上端口。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('HSTS、OCSP 与双向 TLS')),
                OpsCheckTile(
                  key: const Key('tls-hsts-enabled'),
                  label: l.t('启用 HSTS（Strict-Transport-Security）'),
                  checked: _inp.hstsEnabled,
                  onChanged: (v) => _patch(hstsEnabled: v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    SizedBox(
                      width: 160,
                      child: LabeledField(
                        label: l.t('max-age（秒）'),
                        child: ToolField(
                          fieldKey: const Key('tls-hsts-max-age'),
                          controller: _maxAgeCtrl,
                          onChanged: (v) => _patch(hstsMaxAge: v),
                        ),
                      ),
                    ),
                    OpsCheckTile(
                      key: const Key('tls-hsts-subdomains'),
                      label: l.t('includeSubDomains'),
                      checked: _inp.hstsSubdomains,
                      onChanged: (v) => _patch(hstsSubdomains: v),
                    ),
                    OpsCheckTile(
                      key: const Key('tls-hsts-preload'),
                      label: l.t('preload（谨慎启用）'),
                      checked: _inp.hstsPreload,
                      onChanged: (v) => _patch(hstsPreload: v),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '常用值：180 天 15552000、1 年 31536000、2 年 63072000 秒。启用 includeSubDomains 前确认所有子域都已支持 HTTPS；preload 提交后难以快速撤回。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                OpsCheckTile(
                  key: const Key('tls-ocsp'),
                  label: l.t('启用 OCSP Stapling'),
                  checked: _inp.ocsp,
                  onChanged: (v) => _patch(ocsp: v),
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('DNS resolver（空格分隔，用于校验 OCSP 响应）'),
                  child: ToolField(
                    fieldKey: const Key('tls-resolver'),
                    controller: _resolverCtrl,
                    onChanged: (v) => _patch(resolver: v),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    'Nginx 通过 ssl_stapling 与 ssl_trusted_certificate 配置；纯内网无法访问 CA OCSP 时可关闭。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                OpsCheckTile(
                  key: const Key('tls-mtls'),
                  label: l.t('启用双向 TLS（mTLS，校验客户端证书）'),
                  checked: _inp.mtls,
                  onChanged: (v) => _patch(mtls: v),
                ),
                if (_inp.mtls) ...<Widget>[
                  const SizedBox(height: 10),
                  LabeledField(
                    label: l.t('客户端 CA 证书路径'),
                    child: ToolField(
                      fieldKey: const Key('tls-mtls-ca'),
                      controller: _mtlsCaCtrl,
                      onChanged: (v) => _patch(mtlsCa: v),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (errors.isNotEmpty)
            ToolCard(
              child: OpsNotice(
                message: '${l.t('参数有误')}\n${errors.map(l.t).join('\n')}',
                isError: true,
                lineKey: const Key('tls-errors'),
              ),
            )
          else ...<Widget>[
            ToolCard(
              child: OpsNotice(
                message:
                    '${l.t('校验与提示')}\n'
                    '${l.t('配置检查通过：域名、端口、证书路径、OCSP resolver 与 HSTS 参数均正常。应用前请先确认证书链完整、私钥权限正确，并使用配置测试命令校验语法。')}',
                lineKey: const Key('tls-ok'),
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('生成结果')),
                  opsChoiceBar<String>(
                    value: _tab,
                    options: <(String, String)>[
                      ('nginx', l.t('Nginx 配置')),
                      ('apache', l.t('Apache 配置')),
                      ('verify', l.t('生成与验证')),
                    ],
                    onChanged: (v) => setState(() => _tab = v),
                    keyPrefix: 'tls-tab',
                  ),
                  const SizedBox(height: 10),
                  OpsCodeBlock(
                    text: active,
                    copyLabel: l.t('复制'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('tls-output'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t(
                      '将对应配置片段合并到现有站点配置中，保留原有 location / 反代规则；修改后先执行语法检查再热加载，避免配置错误导致服务中断。',
                    ),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('安全风险提示')),
                  Row(
                    children: <Widget>[
                      Text(
                        '${l.t('风险等级')}：',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      _riskTag(level, l.t(kTlsRiskLabel[level]!)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (risks.isEmpty)
                    Text(
                      l.t('未发现明显风险。应用前仍请使用配置测试命令校验语法，并定期检查证书到期时间。'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  else
                    for (var i = 0; i < risks.length; i++)
                      Padding(
                        key: Key('tls-risk-$i'),
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _riskTag(
                              risks[i].level,
                              l.t(kTlsRiskLabel[risks[i].level]!),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                risks[i].vars == null
                                    ? l.t(risks[i].text)
                                    : l.tt(risks[i].text, risks[i].vars!),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('配置说明')),
                for (final tip in _tlsTips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '• ',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l.t(tip),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const List<String> _tlsTips = <String>[
  '推荐同时启用 TLS 1.2 与 TLS 1.3，仅使用 AEAD 套件（AES-GCM / ChaCha20-Poly1305）与 ECDHE 前向保密；只有在明确旧客户端兼容需求时才使用「兼容旧客户端」或「仅 TLS 1.2」档案。',
  'TLS 1.3 的加密套件由 OpenSSL 管理，Nginx 需 1.19.4+ 才支持 ssl_conf_command Ciphersuites；旧版本保持默认强套件即可，无需手动配置 ssl_ciphers。',
  'DHE 套件需要 dhparam.pem，首次部署执行 openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048；生成耗时较长属正常现象。',
  'Nginx HTTP/2 在新版本使用 http2 on;（1.25.1+），旧版本需写成 listen 443 ssl http2;，请按实际 Nginx 版本调整。',
  'HSTS 需要客户端先通过 HTTPS 访问过一次才会生效；includeSubDomains 会影响所有子域，preload 提交到浏览器列表后难以快速撤回，请谨慎评估。',
  "OCSP Stapling 需要服务器能解析并访问 CA 的 OCSP 地址，证书链需完整；使用 Let's Encrypt 时 ssl_trusted_certificate 通常指向 chain.pem。",
  '启用 mTLS 后所有客户端必须提供由指定 CA 签发的证书；如前置有负载均衡 / WAF 终止 TLS，mTLS 应在终止层而非后端重复配置，并注意传递真实客户端证书信息。',
  '配置完成后用 openssl s_client、testssl.sh、sslscan 或 nmap --script ssl-enum-ciphers 验证协议、套件、证书链与 HSTS，并建立证书到期监控告警。',
];

Widget _riskTag(RiskLevel level, String label) {
  final color = switch (level) {
    RiskLevel.high => AppColors.error,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.low => AppColors.primary,
  };
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.45)),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}
