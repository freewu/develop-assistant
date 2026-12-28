import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'sshd_core.dart';
import 'sshd_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '禁止密码登录 root（保留密钥登录）': <String>[
    '禁止密碼登入 root（保留金鑰登入）',
    'Disallow password login for root (keep key login)',
    'root のパスワードログインを禁止（鍵ログインは許可）',
    'Prohibir inicio de sesión con contraseña para root (mantener clave)',
  ],
  '完全禁止 root 登录': <String>[
    '完全禁止 root 登入',
    'Disallow root login entirely',
    'root ログインを完全に禁止',
    'Prohibir todo inicio de sesión de root',
  ],
  '允许密码登录 root': <String>[
    '允許密碼登入 root',
    'Allow password login for root',
    'root のパスワードログインを許可',
    'Permitir inicio con contraseña para root',
  ],
  '仅允许强制命令密钥': <String>[
    '僅允許強制命令金鑰',
    'Allow forced-command keys only',
    '強制コマンドの鍵のみ許可',
    'Permitir solo claves con comando forzado',
  ],
  '安全预设': <String>[
    '安全預設',
    'Security presets',
    '安全プリセット',
    'Ajustes de seguridad',
  ],
  '安全加固（推荐）': <String>[
    '安全加固（推薦）',
    'Hardened (recommended)',
    '強化（推奨）',
    'Reforzado (recomendado)',
  ],
  '禁 root 密码登录、仅密钥认证、关闭转发': <String>[
    '禁 root 密碼登入、僅金鑰認證、關閉轉發',
    'No root password login, key-only auth, forwarding off',
    'root のパスワードログイン禁止、鍵認証のみ、転送オフ',
    'Sin contraseña para root, solo clave, reenvío desactivado',
  ],
  '仅密钥登录': <String>[
    '僅金鑰登入',
    'Key-only login',
    '鍵ログインのみ',
    'Solo inicio con clave',
  ],
  '禁止所有密码认证，保留 sftp 与端口转发限制': <String>[
    '禁止所有密碼認證，保留 sftp 與埠轉發限制',
    'Disable all password auth while keeping sftp and forwarding limits',
    'すべてのパスワード認証を禁止し、sftp と転送制限は維持',
    'Desactivar contraseñas manteniendo sftp y límites de reenvío',
  ],
  '内网宽松': <String>[
    '內網寬鬆',
    'Relaxed intranet',
    '社内ネットワーク向け（緩め）',
    'Intranet flexible',
  ],
  '允许密码登录与端口转发，适合受信内网': <String>[
    '允許密碼登入與埠轉發，適合受信內網',
    'Allow password login and forwarding for trusted intranets',
    'パスワードログインと転送を許可（信頼済み社内向け）',
    'Permitir contraseña y reenvío para intranet de confianza',
  ],
  '参数配置': <String>[
    '參數設定',
    'Parameters',
    'パラメータ設定',
    'Configuración de parámetros',
  ],
  '网络与认证': <String>[
    '網路與認證',
    'Network & authentication',
    'ネットワークと認証',
    'Red y autenticación',
  ],
  '会话保活': <String>[
    '工作階段保活',
    'Session keepalive',
    'セッションキープアライブ',
    'Mantenimiento de sesión',
  ],
  '访问控制': <String>['存取控制', 'Access control', 'アクセス制御', 'Control de acceso'],
  '转发与其他': <String>[
    '轉發與其他',
    'Forwarding & others',
    '転送とその他',
    'Reenvío y otros',
  ],
  '公钥认证': <String>[
    '公鑰認證',
    'Pubkey authentication',
    '公開鍵認証',
    'Autenticación por clave pública',
  ],
  '密码认证': <String>[
    '密碼認證',
    'Password authentication',
    'パスワード認証',
    'Autenticación por contraseña',
  ],
  '键盘交互认证': <String>[
    '鍵盤互動認證',
    'Keyboard-interactive authentication',
    'キーボードインタラクティブ認証',
    'Autenticación interactiva de teclado',
  ],
  '允许空密码': <String>[
    '允許空密碼',
    'Permit empty passwords',
    '空パスワードを許可',
    'Permitir contraseñas vacías',
  ],
  '多个用户或组用空格分隔；AllowUsers/AllowGroups 为空表示不限制。': <String>[
    '多個使用者或群組以空格分隔；AllowUsers/AllowGroups 為空表示不限制。',
    'Separate multiple users or groups with spaces; empty AllowUsers/AllowGroups means unrestricted.',
    '複数のユーザーやグループは空白区切り。AllowUsers/AllowGroups が空なら制限なし。',
    'Separa usuarios o grupos con espacios; AllowUsers/AllowGroups vacío significa sin restricción.',
  ],
  '配置存在错误': <String>[
    '設定存在錯誤',
    'Configuration errors',
    '設定にエラーがあります',
    'Errores de configuración',
  ],
  '安全建议': <String>[
    '安全建議',
    'Security suggestions',
    'セキュリティの提案',
    'Sugerencias de seguridad',
  ],
  '生成的配置片段': <String>[
    '產生的設定片段',
    'Generated snippet',
    '生成された設定',
    'Fragmento generado',
  ],
  '复制配置': <String>['複製設定', 'Copy config', '設定をコピー', 'Copiar configuración'],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '校验与重载命令': <String>[
    '校驗與重載指令',
    'Verify & reload commands',
    '検証と再読み込みコマンド',
    'Comandos de verificación y recarga',
  ],
  '建议把片段放到 /etc/ssh/sshd_config.d/99-custom.conf 并在主配置顶部 Include 该目录；重载前先用 sshd -t 校验。':
      <String>[
        '建議把片段放到 /etc/ssh/sshd_config.d/99-custom.conf 並在主設定頂部 Include 該目錄；重載前先用 sshd -t 校驗。',
        'Place the snippet at /etc/ssh/sshd_config.d/99-custom.conf and Include that directory at the top of the main config; validate with sshd -t before reload.',
        'スニペットを /etc/ssh/sshd_config.d/99-custom.conf に置き、メイン設定の先頭でそのディレクトリを Include してください。再読み込み前に sshd -t で検証します。',
        'Coloca el fragmento en /etc/ssh/sshd_config.d/99-custom.conf e incluye ese directorio al inicio de la configuración principal; valida con sshd -t antes de recargar.',
      ],
  '端口必须是 1-65535 的整数': <String>[
    '埠必須是 1-65535 的整數',
    'Port must be an integer between 1 and 65535',
    'ポートは 1〜65535 の整数である必要があります',
    'El puerto debe ser un entero entre 1 y 65535',
  ],
  'ListenAddress 格式不正确': <String>[
    'ListenAddress 格式不正確',
    'Invalid ListenAddress format',
    'ListenAddress の形式が正しくありません',
    'Formato de ListenAddress no válido',
  ],
  'MaxAuthTries 建议为 1-10': <String>[
    'MaxAuthTries 建議為 1-10',
    'MaxAuthTries should be 1-10',
    'MaxAuthTries は 1〜10 を推奨します',
    'MaxAuthTries debe estar entre 1 y 10',
  ],
  'MaxAuthTries 大于 6 会放宽暴力破解尝试空间': <String>[
    'MaxAuthTries 大於 6 會放寬暴力破解嘗試空間',
    'MaxAuthTries above 6 widens brute-force attempts',
    'MaxAuthTries が 6 を超えると総当たり攻撃の余地が広がります',
    'MaxAuthTries mayor que 6 amplía los intentos de fuerza bruta',
  ],
  'MaxSessions 必须大于等于 1': <String>[
    'MaxSessions 必須大於等於 1',
    'MaxSessions must be at least 1',
    'MaxSessions は 1 以上である必要があります',
    'MaxSessions debe ser al menos 1',
  ],
  'ClientAliveInterval 不能为负数': <String>[
    'ClientAliveInterval 不能為負數',
    'ClientAliveInterval cannot be negative',
    'ClientAliveInterval は負数にできません',
    'ClientAliveInterval no puede ser negativo',
  ],
  'ClientAliveCountMax 不能为负数': <String>[
    'ClientAliveCountMax 不能為負數',
    'ClientAliveCountMax cannot be negative',
    'ClientAliveCountMax は負数にできません',
    'ClientAliveCountMax no puede ser negativo',
  ],
  'LoginGraceTime 格式不正确（如 30s / 2m）': <String>[
    'LoginGraceTime 格式不正確（如 30s / 2m）',
    'Invalid LoginGraceTime format (e.g. 30s / 2m)',
    'LoginGraceTime の形式が正しくありません（例: 30s / 2m）',
    'Formato de LoginGraceTime no válido (p. ej. 30s / 2m)',
  ],
  'Banner 必须是绝对路径': <String>[
    'Banner 必須是絕對路徑',
    'Banner must be an absolute path',
    'Banner は絶対パスである必要があります',
    'Banner debe ser una ruta absoluta',
  ],
  '用户/组列表条目用空格分隔，不要用逗号': <String>[
    '使用者/群組清單項目以空格分隔，不要用逗號',
    'Separate user/group list entries with spaces, not commas',
    'ユーザー/グループのリストはカンマではなく空白で区切ってください',
    'Separa usuarios/grupos con espacios, no con comas',
  ],
  '禁止 PermitEmptyPasswords yes': <String>[
    '禁止 PermitEmptyPasswords yes',
    'PermitEmptyPasswords yes is not allowed',
    'PermitEmptyPasswords yes は禁止です',
    'No se permite PermitEmptyPasswords yes',
  ],
  '公钥、密码、键盘交互认证全部关闭，将无法登录': <String>[
    '公鑰、密碼、鍵盤互動認證全部關閉，將無法登入',
    'All authentication methods are disabled; nobody can log in',
    '公開鍵・パスワード・キーボード認証がすべて無効でログインできません',
    'Todos los métodos de autenticación están desactivados; nadie podrá iniciar sesión',
  ],
  '允许 root 密码登录风险很高，建议改为 prohibit-password 或 no': <String>[
    '允許 root 密碼登入風險很高，建議改為 prohibit-password 或 no',
    'Root password login is risky; use prohibit-password or no',
    'root のパスワードログインは危険です。prohibit-password か no を推奨します',
    'El inicio de root con contraseña es riesgoso; usa prohibit-password o no',
  ],
  '开启密码登录会面临暴力破解风险，建议仅使用密钥': <String>[
    '開啟密碼登入會面臨暴力破解風險，建議僅使用金鑰',
    'Password login is exposed to brute force; prefer key-only auth',
    'パスワードログインは総当たり攻撃の危険があります。鍵認証のみを推奨します',
    'La contraseña está expuesta a fuerza bruta; prefiere solo clave',
  ],
  'X11 转发会扩大攻击面，如非必要建议关闭': <String>[
    'X11 轉發會擴大攻擊面，如非必要建議關閉',
    'X11 forwarding widens the attack surface; disable unless needed',
    'X11 転送は攻撃面を広げます。不要なら無効にしてください',
    'El reenvío X11 amplía la superficie de ataque; desactívalo si no es necesario',
  ],
  '允许任意 TCP 转发可被用作隧道，建议限制为 local 或 no': <String>[
    '允許任意 TCP 轉發可被用作隧道，建議限制為 local 或 no',
    'Unrestricted TCP forwarding can be abused as a tunnel; limit to local or no',
    '任意の TCP 転送はトンネルに悪用される可能性があります。local か no に制限してください',
    'El reenvío TCP sin restricciones puede usarse como túnel; limita a local o no',
  ],
  'Agent 转发会暴露本机密钥，建议关闭': <String>[
    'Agent 轉發會暴露本機金鑰，建議關閉',
    'Agent forwarding exposes local keys; keep it off',
    'Agent 転送はローカルの鍵を晒します。無効を推奨します',
    'El reenvío de agent expone claves locales; mantenlo desactivado',
  ],
  'UseDNS yes 会拖慢登录速度': <String>[
    'UseDNS yes 會拖慢登入速度',
    'UseDNS yes slows down logins',
    'UseDNS yes はログインを遅くします',
    'UseDNS yes ralentiza el inicio de sesión',
  ],
  'GSSAPI 认证一般不需要，建议关闭': <String>[
    'GSSAPI 認證一般不需要，建議關閉',
    'GSSAPI authentication is usually unnecessary; disable it',
    'GSSAPI 認証は通常不要です。無効を推奨します',
    'La autenticación GSSAPI suele ser innecesaria; desactívala',
  ],
  '密码认证通常需要 UsePAM yes': <String>[
    '密碼認證通常需要 UsePAM yes',
    'Password authentication usually needs UsePAM yes',
    'パスワード認証には通常 UsePAM yes が必要です',
    'La autenticación por contraseña suele requerir UsePAM yes',
  ],
});

class SshdGenPage extends StatefulWidget {
  const SshdGenPage({super.key});

  @override
  State<SshdGenPage> createState() => _SshdGenPageState();
}

class _SshdGenPageState extends State<SshdGenPage> {
  static const List<String> _textKeys = <String>[
    'listenAddress',
    'loginGraceTime',
    'authorizedKeysFile',
    'allowUsers',
    'allowGroups',
    'denyUsers',
    'banner',
    'port',
    'maxAuthTries',
    'maxSessions',
    'clientAliveInterval',
    'clientAliveCountMax',
  ];

  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{};
  SshdConfig _cfg = kDefaultSshdConfig;

  @override
  void initState() {
    super.initState();
    for (final k in _textKeys) {
      _ctrls[k] = TextEditingController();
    }
    _syncText(_cfg);
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _asText(SshdConfig c, String key) {
    String n(double v) => v.isFinite && v == v.truncateToDouble()
        ? v.toInt().toString()
        : v.toString();
    return switch (key) {
      'listenAddress' => c.listenAddress,
      'loginGraceTime' => c.loginGraceTime,
      'authorizedKeysFile' => c.authorizedKeysFile,
      'allowUsers' => c.allowUsers,
      'allowGroups' => c.allowGroups,
      'denyUsers' => c.denyUsers,
      'banner' => c.banner,
      'port' => n(c.port),
      'maxAuthTries' => n(c.maxAuthTries),
      'maxSessions' => n(c.maxSessions),
      'clientAliveInterval' => n(c.clientAliveInterval),
      'clientAliveCountMax' => n(c.clientAliveCountMax),
      _ => '',
    };
  }

  void _syncText(SshdConfig c) {
    for (final k in _textKeys) {
      _ctrls[k]!.text = _asText(c, k);
    }
  }

  void _patch(SshdConfig next) {
    setState(() => _cfg = next);
  }

  void _setField(String key, String v) {
    double numOf() => double.tryParse(v.trim()) ?? double.nan;
    final next = switch (key) {
      'listenAddress' => _cfg.copyWith(listenAddress: v),
      'loginGraceTime' => _cfg.copyWith(loginGraceTime: v),
      'authorizedKeysFile' => _cfg.copyWith(authorizedKeysFile: v),
      'allowUsers' => _cfg.copyWith(allowUsers: v),
      'allowGroups' => _cfg.copyWith(allowGroups: v),
      'denyUsers' => _cfg.copyWith(denyUsers: v),
      'banner' => _cfg.copyWith(banner: v),
      'port' => _cfg.copyWith(port: numOf()),
      'maxAuthTries' => _cfg.copyWith(maxAuthTries: numOf()),
      'maxSessions' => _cfg.copyWith(maxSessions: numOf()),
      'clientAliveInterval' => _cfg.copyWith(clientAliveInterval: numOf()),
      'clientAliveCountMax' => _cfg.copyWith(clientAliveCountMax: numOf()),
      _ => _cfg,
    };
    _patch(next);
  }

  void _applyPreset(SshdPreset p) {
    final next = p.patch.apply(_cfg);
    _syncText(next);
    _patch(next);
  }

  Widget _field(String label, String key, {Key? fieldKey, String? hint}) =>
      LabeledField(
        label: label,
        child: ToolField(
          fieldKey: fieldKey ?? Key('sshd-$key'),
          controller: _ctrls[key]!,
          hint: hint,
          onChanged: (v) => _setField(key, v),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSshdGenLang);
    final configText = buildSshdConfig(_cfg);
    final commands = buildSshdTestCommands(_cfg);
    final issues = validateSshd(_cfg);
    final errors = issues.where((i) => i.isError).toList();
    final warnings = issues.where((i) => !i.isError).toList();
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(message: t.tagline),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('安全预设')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kSshdPresets)
                      OutlinedButton(
                        key: Key('sshd-preset-${p.key}'),
                        onPressed: () => _applyPreset(p),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          alignment: Alignment.centerLeft,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              toolText(kSshdGenLang).name.isEmpty
                                  ? ''
                                  : l.t(p.label),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              l.t(p.desc),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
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
                OtherSectionTitle(l.t('参数配置')),
                Text(
                  l.t('网络与认证'),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: <Widget>[
                    SizedBox(width: 120, child: _field('Port', 'port')),
                    SizedBox(
                      width: 200,
                      child: _field(
                        'ListenAddress',
                        'listenAddress',
                        hint: '0.0.0.0',
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: LabeledField(
                        label: 'PermitRootLogin',
                        child: ToolDropdown<SshdPermitRootLogin>(
                          value: _cfg.permitRootLogin,
                          width: 300,
                          options: <(String, SshdPermitRootLogin)>[
                            for (final o in kSshdPermitRootOptions)
                              ('${o.value.value} — ${l.t(o.desc)}', o.value),
                          ],
                          onChanged: (v) =>
                              _patch(_cfg.copyWith(permitRootLogin: v)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    OpsCheckTile(
                      key: const Key('sshd-pubkey'),
                      label: l.t('公钥认证'),
                      checked: _cfg.pubkeyAuthentication,
                      onChanged: (v) =>
                          _patch(_cfg.copyWith(pubkeyAuthentication: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-password'),
                      label: l.t('密码认证'),
                      checked: _cfg.passwordAuthentication,
                      onChanged: (v) =>
                          _patch(_cfg.copyWith(passwordAuthentication: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-kbd'),
                      label: l.t('键盘交互认证'),
                      checked: _cfg.kbdInteractiveAuthentication,
                      onChanged: (v) => _patch(
                        _cfg.copyWith(kbdInteractiveAuthentication: v),
                      ),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-empty'),
                      label: l.t('允许空密码'),
                      checked: _cfg.permitEmptyPasswords,
                      onChanged: (v) =>
                          _patch(_cfg.copyWith(permitEmptyPasswords: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-pam'),
                      label: 'UsePAM',
                      checked: _cfg.usePAM,
                      onChanged: (v) => _patch(_cfg.copyWith(usePAM: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: <Widget>[
                    SizedBox(
                      width: 120,
                      child: _field('MaxAuthTries', 'maxAuthTries'),
                    ),
                    SizedBox(
                      width: 120,
                      child: _field('LoginGraceTime', 'loginGraceTime'),
                    ),
                    SizedBox(
                      width: 140,
                      child: LabeledField(
                        label: 'LogLevel',
                        child: ToolDropdown<SshdLogLevel>(
                          value: _cfg.logLevel,
                          width: 140,
                          options: <(String, SshdLogLevel)>[
                            for (final v in kSshdLogLevels) (v.value, v),
                          ],
                          onChanged: (v) => _patch(_cfg.copyWith(logLevel: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: _field('AuthorizedKeysFile', 'authorizedKeysFile'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l.t('会话保活'),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: <Widget>[
                    SizedBox(
                      width: 150,
                      child: _field(
                        'ClientAliveInterval',
                        'clientAliveInterval',
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: _field(
                        'ClientAliveCountMax',
                        'clientAliveCountMax',
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: _field('MaxSessions', 'maxSessions'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l.t('访问控制'),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: <Widget>[
                    SizedBox(
                      width: 220,
                      child: _field(
                        'AllowUsers',
                        'allowUsers',
                        hint: 'user1 user2@10.0.0.*',
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: _field(
                        'AllowGroups',
                        'allowGroups',
                        hint: 'ssh-users',
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: _field('DenyUsers', 'denyUsers', hint: 'baduser'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l.t('多个用户或组用空格分隔；AllowUsers/AllowGroups 为空表示不限制。'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l.t('转发与其他'),
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    OpsCheckTile(
                      key: const Key('sshd-x11'),
                      label: 'X11Forwarding',
                      checked: _cfg.x11Forwarding,
                      onChanged: (v) => _patch(_cfg.copyWith(x11Forwarding: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-agent'),
                      label: 'AllowAgentForwarding',
                      checked: _cfg.allowAgentForwarding,
                      onChanged: (v) =>
                          _patch(_cfg.copyWith(allowAgentForwarding: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-dns'),
                      label: 'UseDNS',
                      checked: _cfg.useDNS,
                      onChanged: (v) => _patch(_cfg.copyWith(useDNS: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-gssapi'),
                      label: 'GSSAPIAuthentication',
                      checked: _cfg.gssapiAuthentication,
                      onChanged: (v) =>
                          _patch(_cfg.copyWith(gssapiAuthentication: v)),
                    ),
                    OpsCheckTile(
                      key: const Key('sshd-motd'),
                      label: 'PrintMotd',
                      checked: _cfg.printMotd,
                      onChanged: (v) => _patch(_cfg.copyWith(printMotd: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: <Widget>[
                    SizedBox(
                      width: 150,
                      child: LabeledField(
                        label: 'AllowTcpForwarding',
                        child: ToolDropdown<SshdForwardMode>(
                          value: _cfg.allowTcpForwarding,
                          width: 150,
                          options: <(String, SshdForwardMode)>[
                            for (final v in kSshdForwardModes) (v.value, v),
                          ],
                          onChanged: (v) =>
                              _patch(_cfg.copyWith(allowTcpForwarding: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: LabeledField(
                        label: 'Subsystem sftp',
                        child: ToolDropdown<SshdSftpSubsystem>(
                          value: _cfg.subsystemSftp,
                          width: 300,
                          options: <(String, SshdSftpSubsystem)>[
                            for (final v in kSshdSftpSubsystems) (v.value, v),
                          ],
                          onChanged: (v) =>
                              _patch(_cfg.copyWith(subsystemSftp: v)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: _field(
                        'Banner',
                        'banner',
                        hint: '/etc/ssh/banner.txt',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message:
                  '${l.t('配置存在错误')}\n${errors.map((e) => '· ${l.t(e.message)}').join('\n')}',
              isError: true,
              lineKey: const Key('sshd-errors'),
            ),
          ],
          if (warnings.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message:
                  '${l.t('安全建议')}\n${warnings.map((e) => '· ${l.t(e.message)}').join('\n')}',
              lineKey: const Key('sshd-warnings'),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('生成的配置片段')),
                OpsCodeBlock(
                  text: configText,
                  copyLabel: l.t('复制配置'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('sshd-config'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('校验与重载命令')),
                OpsCodeBlock(
                  text: commands,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('sshd-commands'),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '建议把片段放到 /etc/ssh/sshd_config.d/99-custom.conf 并在主配置顶部 Include 该目录；重载前先用 sshd -t 校验。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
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
