import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'ssh_key_core.dart';
import 'ssh_key_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  'SSH 密钥生成器': <String>[
    'SSH 金鑰產生器',
    'SSH Key Generator',
    'SSH 鍵ジェネレーター',
    'Generador de claves SSH',
  ],
  '本地生成 Ed25519 / RSA / ECDSA 密钥对': <String>[
    '本機產生 Ed25519 / RSA / ECDSA 金鑰對',
    'Generate Ed25519 / RSA / ECDSA key pairs locally',
    'Ed25519 / RSA / ECDSA の鍵ペアをローカルで生成',
    'Genera pares de claves Ed25519 / RSA / ECDSA localmente',
  ],
  '在浏览器本地生成 Ed25519 / RSA / ECDSA 密钥对，输出 OpenSSH 公钥、私钥与 SHA256 指纹': <String>[
    '在本機產生 Ed25519 / RSA / ECDSA 金鑰對，輸出 OpenSSH 公鑰、私鑰與 SHA256 指紋',
    'Generate Ed25519 / RSA / ECDSA key pairs locally with OpenSSH public/private keys and a SHA256 fingerprint',
    'Ed25519 / RSA / ECDSA の鍵ペアをローカルで生成し、OpenSSH 公開鍵・秘密鍵と SHA256 指紋を出力します',
    'Genera pares de claves Ed25519 / RSA / ECDSA localmente y muestra clave pública, privada OpenSSH y huella SHA256',
  ],
  '密钥在本机生成，私钥不会上传或经过任何服务器。请仍然在生成后立即保存，关闭或刷新页面即无法找回。': <String>[
    '金鑰在本機產生，私鑰不會上傳或經過任何伺服器。請仍然在產生後立即儲存，關閉或重新整理頁面即無法找回。',
    'Keys are generated locally on this device; private keys never leave it. Save them right after generation — they cannot be recovered after closing the page.',
    '鍵はデバイス上で生成され、秘密鍵が外部へ送信されることはありません。生成後すぐに保存してください。ページを閉じると復元できません。',
    'Las claves se generan localmente en este dispositivo; la clave privada nunca sale de él. Guárdalas al generarlas: no se pueden recuperar después de cerrar la página.',
  ],
  '密钥算法': <String>['金鑰演算法', 'Key algorithm', '鍵アルゴリズム', 'Algoritmo de clave'],
  '推荐，密钥短、握手快，OpenSSH 6.5+ 支持': <String>[
    '推薦，金鑰短、握手快，OpenSSH 6.5+ 支援',
    'Recommended: short key, fast handshake, OpenSSH 6.5+',
    '推奨：鍵が短くハンドシェイクが速い。OpenSSH 6.5 以降に対応',
    'Recomendado: clave corta, handshake rápido, compatible con OpenSSH 6.5+',
  ],
  '兼容性最好，老设备与旧系统也能用': <String>[
    '相容性最好，舊裝置與舊系統也能用',
    'Best compatibility with older devices and systems',
    '旧デバイスや古いシステムでも使える高い互換性',
    'Mejor compatibilidad con equipos y sistemas antiguos',
  ],
  '强度更高，密钥文件更大一些': <String>[
    '強度更高，金鑰檔案大一些',
    'Stronger, slightly larger key file',
    '強度が高く、鍵ファイルはやや大きくなります',
    'Mayor seguridad, archivo de clave algo más grande',
  ],
  '最高强度，生成与认证稍慢': <String>[
    '最高強度，產生與認證稍慢',
    'Maximum strength, slower generation and authentication',
    '最高強度だが、生成と認証はやや遅い',
    'Máxima seguridad, generación y autenticación algo más lentas',
  ],
  'NIST P-256 曲线，密钥短、兼容性好': <String>[
    'NIST P-256 曲線，金鑰短、相容性好',
    'NIST P-256 curve: short key, good compatibility',
    'NIST P-256 曲線：鍵が短く互換性が高い',
    'Curva NIST P-256: clave corta y buena compatibilidad',
  ],
  'NIST P-384 曲线，强度更高': <String>[
    'NIST P-384 曲線，強度更高',
    'NIST P-384 curve: higher strength',
    'NIST P-384 曲線：より高い強度',
    'Curva NIST P-384: mayor seguridad',
  ],
  '注释（写入公钥末尾，便于识别）': <String>[
    '註解（寫入公鑰末尾，便於識別）',
    'Comment (appended to the public key for identification)',
    'コメント（識別用に公開鍵の末尾へ追加）',
    'Comentario (añadido al final de la clave pública para identificarla)',
  ],
  '生成密钥对': <String>[
    '產生金鑰對',
    'Generate key pair',
    '鍵ペアを生成',
    'Generar par de claves',
  ],
  '生成中…': <String>['產生中…', 'Generating…', '生成中…', 'Generando…'],
  '生成结果': <String>['產生結果', 'Result', '生成結果', 'Resultado'],
  '密钥类型': <String>['金鑰類型', 'Key type', '鍵の種類', 'Tipo de clave'],
  '位数': <String>['位數', 'Bits', 'ビット数', 'Bits'],
  '指纹': <String>['指紋', 'Fingerprint', '指紋', 'Huella'],
  '复制指纹': <String>['複製指紋', 'Copy fingerprint', '指紋をコピー', 'Copiar huella'],
  '公钥': <String>['公鑰', 'Public key', '公開鍵', 'Clave pública'],
  '私钥': <String>['私鑰', 'Private key', '秘密鍵', 'Clave privada'],
  '复制公钥': <String>[
    '複製公鑰',
    'Copy public key',
    '公開鍵をコピー',
    'Copiar clave pública',
  ],
  '复制私钥': <String>[
    '複製私鑰',
    'Copy private key',
    '秘密鍵をコピー',
    'Copiar clave privada',
  ],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '私钥一旦泄露等同于服务器权限泄露，请保存到安全位置并设置 600 权限。': <String>[
    '私鑰一旦洩露等同於伺服器權限洩露，請儲存到安全位置並設定 600 權限。',
    'A leaked private key compromises the server. Store it somewhere safe and set permissions to 600.',
    '秘密鍵が漏洩するとサーバー権限の漏洩と同じです。安全な場所に保存し、権限を 600 に設定してください。',
    'Una clave privada filtrada compromete el servidor. Guárdala en un lugar seguro y aplica permisos 600.',
  ],
  '推荐文件名': <String>[
    '建議檔案名稱',
    'Suggested filename',
    '推奨ファイル名',
    'Nombre de archivo sugerido',
  ],
  '如何使用': <String>['如何使用', 'How to use', '使い方', 'Cómo usar'],
  '1. 把私钥保存为本地文件，例如 ~/.ssh/id_ed25519，并执行 chmod 600 ~/.ssh/id_ed25519。':
      <String>[
        '1. 把私鑰儲存為本機檔案，例如 ~/.ssh/id_ed25519，並執行 chmod 600 ~/.ssh/id_ed25519。',
        '1. Save the private key locally, e.g. ~/.ssh/id_ed25519, and run chmod 600 ~/.ssh/id_ed25519.',
        '1. 秘密鍵を ~/.ssh/id_ed25519 などのローカルファイルに保存し、chmod 600 ~/.ssh/id_ed25519 を実行します。',
        '1. Guarda la clave privada localmente, p. ej. ~/.ssh/id_ed25519, y ejecuta chmod 600 ~/.ssh/id_ed25519.',
      ],
  '2. 把公钥追加到服务器的 ~/.ssh/authorized_keys，目录权限 700、文件权限 600。': <String>[
    '2. 把公鑰附加到伺服器的 ~/.ssh/authorized_keys，目錄權限 700、檔案權限 600。',
    '2. Append the public key to ~/.ssh/authorized_keys on the server (directory 700, file 600).',
    '2. 公開鍵をサーバーの ~/.ssh/authorized_keys に追加します（ディレクトリ 700、ファイル 600）。',
    '2. Añade la clave pública a ~/.ssh/authorized_keys del servidor (directorio 700, archivo 600).',
  ],
  '3. 或者直接使用 ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host 完成下发。': <String>[
    '3. 或者直接使用 ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host 完成下發。',
    '3. Or upload it directly with ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host.',
    '3. または ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host で直接登録できます。',
    '3. O bien usa ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host.',
  ],
  '4. 连接测试：ssh -i ~/.ssh/id_ed25519 user@host，首次连接需确认主机指纹。': <String>[
    '4. 連線測試：ssh -i ~/.ssh/id_ed25519 user@host，首次連線需確認主機指紋。',
    '4. Test the connection: ssh -i ~/.ssh/id_ed25519 user@host, confirming the host fingerprint on first connect.',
    '4. 接続テスト：ssh -i ~/.ssh/id_ed25519 user@host。初回接続時はホスト指紋を確認します。',
    '4. Prueba la conexión: ssh -i ~/.ssh/id_ed25519 user@host, confirmando la huella del host la primera vez.',
  ],
  '5. 在 ~/.ssh/config 中配置 IdentityFile 后，可省略 -i 参数。': <String>[
    '5. 在 ~/.ssh/config 中設定 IdentityFile 後，可省略 -i 參數。',
    '5. Configure IdentityFile in ~/.ssh/config to omit the -i argument.',
    '5. ~/.ssh/config に IdentityFile を設定すると -i 引数を省略できます。',
    '5. Configura IdentityFile en ~/.ssh/config para omitir el argumento -i.',
  ],
  '说明与注意': <String>['說明與注意', 'Notes', '注意事項', 'Notas'],
  '生成的私钥为标准 OpenSSH 格式（openssh-key-v1），Ed25519、RSA 与 ECDSA 均可直接被 ssh 客户端读取。':
      <String>[
        '產生的私鑰為標準 OpenSSH 格式（openssh-key-v1），Ed25519、RSA 與 ECDSA 均可直接被 ssh 用戶端讀取。',
        'Private keys use standard OpenSSH format (openssh-key-v1); ssh reads Ed25519, RSA and ECDSA keys directly.',
        '秘密鍵は標準 OpenSSH 形式（openssh-key-v1）で、Ed25519・RSA・ECDSA を ssh クライアントから直接利用できます。',
        'Las claves privadas usan el formato estándar OpenSSH (openssh-key-v1); ssh lee directamente Ed25519, RSA y ECDSA.',
      ],
  '本工具不提供口令加密，需要带 passphrase 的私钥请生成后用 ssh-keygen -p -f 私钥文件 添加。': <String>[
    '本工具不提供口令加密，需要帶 passphrase 的私鑰請產生後用 ssh-keygen -p -f 私鑰檔案 加入。',
    'No passphrase encryption is applied; add one after generation with ssh-keygen -p -f <key file>.',
    'パスフレーズ暗号化には対応していません。生成後に ssh-keygen -p -f <秘密鍵ファイル> で追加してください。',
    'No se aplica cifrado con frase de paso; añádela tras generar con ssh-keygen -p -f <archivo>.',
  ],
  '指纹为公钥 blob 的 SHA-256，与 ssh-keygen -lf 的输出格式一致，可用于核对密钥是否一致。': <String>[
    '指紋為公鑰 blob 的 SHA-256，與 ssh-keygen -lf 的輸出格式一致，可用於核對金鑰是否一致。',
    'The fingerprint is the SHA-256 of the public key blob, matching ssh-keygen -lf output for verification.',
    '指紋は公開鍵 blob の SHA-256 で、ssh-keygen -lf の出力形式と一致し、鍵の照合に使えます。',
    'La huella es el SHA-256 del blob de la clave pública, igual que ssh-keygen -lf, útil para verificar claves.',
  ],
  '私钥一旦泄露等同于服务器权限泄露，建议一台设备一对密钥，并定期轮换。': <String>[
    '私鑰一旦洩露等同於伺服器權限洩露，建議一台裝置一對金鑰，並定期輪換。',
    'A leaked private key equals leaked server access; use one key per device and rotate regularly.',
    '秘密鍵の漏洩はサーバー権限の漏洩に等しいため、デバイスごとに1組の鍵を使い定期的に更新してください。',
    'Una clave privada filtrada equivale a acceso filtrado al servidor; usa una clave por equipo y rota periódicamente.',
  ],
  '密钥对已生成': <String>[
    '金鑰對已產生',
    'Key pair generated',
    '鍵ペアを生成しました',
    'Par de claves generado',
  ],
  '生成失败': <String>[
    '產生失敗',
    'Generation failed',
    '生成に失敗しました',
    'Error al generar',
  ],
  'Ed25519': <String>['Ed25519', 'Ed25519', 'Ed25519', 'Ed25519'],
  'RSA 2048': <String>['RSA 2048', 'RSA 2048', 'RSA 2048', 'RSA 2048'],
  'RSA 3072': <String>['RSA 3072', 'RSA 3072', 'RSA 3072', 'RSA 3072'],
  'RSA 4096': <String>['RSA 4096', 'RSA 4096', 'RSA 4096', 'RSA 4096'],
  'ECDSA P-256': <String>[
    'ECDSA P-256',
    'ECDSA P-256',
    'ECDSA P-256',
    'ECDSA P-256',
  ],
  'ECDSA P-384': <String>[
    'ECDSA P-384',
    'ECDSA P-384',
    'ECDSA P-384',
    'ECDSA P-384',
  ],
});

const Map<SshKeyAlgo, String> _kAlgoDesc = <SshKeyAlgo, String>{
  SshKeyAlgo.ed25519: '推荐，密钥短、握手快，OpenSSH 6.5+ 支持',
  SshKeyAlgo.rsa2048: '兼容性最好，老设备与旧系统也能用',
  SshKeyAlgo.rsa3072: '强度更高，密钥文件更大一些',
  SshKeyAlgo.rsa4096: '最高强度，生成与认证稍慢',
  SshKeyAlgo.ecdsaP256: 'NIST P-256 曲线，密钥短、兼容性好',
  SshKeyAlgo.ecdsaP384: 'NIST P-384 曲线，强度更高',
};

const Map<SshKeyAlgo, String> _kAlgoLabel = <SshKeyAlgo, String>{
  SshKeyAlgo.ed25519: 'Ed25519',
  SshKeyAlgo.rsa2048: 'RSA 2048',
  SshKeyAlgo.rsa3072: 'RSA 3072',
  SshKeyAlgo.rsa4096: 'RSA 4096',
  SshKeyAlgo.ecdsaP256: 'ECDSA P-256',
  SshKeyAlgo.ecdsaP384: 'ECDSA P-384',
};

class SshKeyGenPage extends StatefulWidget {
  const SshKeyGenPage({super.key});

  @override
  State<SshKeyGenPage> createState() => _SshKeyGenPageState();
}

class _SshKeyGenPageState extends State<SshKeyGenPage> {
  final _commentCtrl = TextEditingController();
  SshKeyAlgo _algo = SshKeyAlgo.ed25519;
  bool _loading = false;
  String? _error;
  GeneratedSshKey? _result;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final key = await generateSshKey(
        sshKeyOptionsForAlgo(_algo, _commentCtrl.text),
      );
      if (!mounted) return;
      setState(() {
        _result = key;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSshKeyGenLang);
    final result = _result;
    final fileName = result == null
        ? 'id_ed25519'
        : sshKeyFileName(
            result.kind,
            _algo == SshKeyAlgo.ecdsaP384
                ? SshEcdsaCurve.p384
                : SshEcdsaCurve.p256,
          );

    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '在浏览器本地生成 Ed25519 / RSA / ECDSA 密钥对，输出 OpenSSH 公钥、私钥与 SHA256 指纹',
            ),
          ),
          const SizedBox(height: 12),
          OpsNotice(
            message: l.t('密钥在本机生成，私钥不会上传或经过任何服务器。请仍然在生成后立即保存，关闭或刷新页面即无法找回。'),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('密钥算法')),
                ToolChoiceBar<SshKeyAlgo>(
                  value: _algo,
                  keyPrefix: 'ssh-algo',
                  options: <(SshKeyAlgo, String)>[
                    for (final algo in SshKeyAlgo.values)
                      (algo, l.t(_kAlgoLabel[algo]!)),
                  ],
                  onChanged: (v) => setState(() => _algo = v),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(_kAlgoDesc[_algo]!),
                  style: TextStyle(color: AppColors.primary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: l.t('注释（写入公钥末尾，便于识别）'),
                  child: ToolField(
                    fieldKey: const Key('ssh-comment'),
                    controller: _commentCtrl,
                    hint: 'user@host',
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const Key('ssh-generate'),
                    onPressed: _loading ? null : _generate,
                    icon: const Icon(Icons.vpn_key_rounded, size: 17),
                    label: Text(l.t(_loading ? '生成中…' : '生成密钥对')),
                  ),
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 12),
                  OpsNotice(
                    message: '${l.t('生成失败')}: $_error',
                    isError: true,
                    lineKey: const Key('ssh-error'),
                  ),
                ],
              ],
            ),
          ),
          if (result != null) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('生成结果')),
                  OpsValueRow(
                    label: l.t('密钥类型'),
                    value: result.keyType,
                    valueKey: const Key('ssh-key-type'),
                  ),
                  OpsValueRow(
                    label: l.t('位数'),
                    value: '${result.bits}',
                    valueKey: const Key('ssh-key-bits'),
                  ),
                  OpsValueRow(
                    label: l.t('指纹'),
                    value: result.fingerprint,
                    valueKey: const Key('ssh-fingerprint'),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OpsSmallButton(
                      key: const Key('ssh-copy-fingerprint'),
                      label: l.t('复制指纹'),
                      onTap: () => copyOtherText(
                        context,
                        result.fingerprint,
                        l.t('已复制'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OpsValueRow(
                    label: l.t('推荐文件名'),
                    value: fileName,
                    valueKey: const Key('ssh-file-name'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('公钥')),
                  OpsCodeBlock(
                    text: result.publicKey,
                    copyLabel: l.t('复制公钥'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('ssh-public-key'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('私钥')),
                  OpsCodeBlock(
                    text: result.privateKey,
                    copyLabel: l.t('复制私钥'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('ssh-private-key'),
                  ),
                  const SizedBox(height: 8),
                  OpsNotice(
                    message: l.t('私钥一旦泄露等同于服务器权限泄露，请保存到安全位置并设置 600 权限。'),
                    isError: true,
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
                OtherSectionTitle(l.t('如何使用')),
                ...<String>[
                  '1. 把私钥保存为本地文件，例如 ~/.ssh/id_ed25519，并执行 chmod 600 ~/.ssh/id_ed25519。',
                  '2. 把公钥追加到服务器的 ~/.ssh/authorized_keys，目录权限 700、文件权限 600。',
                  '3. 或者直接使用 ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host 完成下发。',
                  '4. 连接测试：ssh -i ~/.ssh/id_ed25519 user@host，首次连接需确认主机指纹。',
                  '5. 在 ~/.ssh/config 中配置 IdentityFile 后，可省略 -i 参数。',
                ].map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      l.t(s),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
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
                OtherSectionTitle(l.t('说明与注意')),
                ...<String>[
                  '生成的私钥为标准 OpenSSH 格式（openssh-key-v1），Ed25519、RSA 与 ECDSA 均可直接被 ssh 客户端读取。',
                  '本工具不提供口令加密，需要带 passphrase 的私钥请生成后用 ssh-keygen -p -f 私钥文件 添加。',
                  '指纹为公钥 blob 的 SHA-256，与 ssh-keygen -lf 的输出格式一致，可用于核对密钥是否一致。',
                  '私钥一旦泄露等同于服务器权限泄露，建议一台设备一对密钥，并定期轮换。',
                ].map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      l.t(s),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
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
