import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'systemd_core.dart';
import 'systemd_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '常用模板': <String>['常用範本', 'Templates', 'よく使うテンプレート', 'Plantillas'],
  '基础信息': <String>['基本資訊', 'Basics', '基本情報', 'Información básica'],
  '服务名': <String>['服務名稱', 'Service name', 'サービス名', 'Nombre del servicio'],
  '环境与策略': <String>[
    '環境與策略',
    'Environment & policy',
    '環境とポリシー',
    'Entorno y política',
  ],
  'Environment（每行一条 KEY=VALUE）': <String>[
    'Environment（每行一條 KEY=VALUE）',
    'Environment (one KEY=VALUE per line)',
    'Environment（1 行 1 つの KEY=VALUE）',
    'Environment (una línea KEY=VALUE)',
  ],
  '环境变量': <String>[
    '環境變數',
    'Environment variables',
    '環境変数',
    'Variables de entorno',
  ],
  'unit 文件': <String>['unit 檔案', 'Unit file', 'unit ファイル', 'Archivo unit'],
  '安装命令': <String>[
    '安裝指令',
    'Install commands',
    'インストールコマンド',
    'Comandos de instalación',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '校验错误': <String>[
    '驗證錯誤',
    'Validation errors',
    '検証エラー',
    'Errores de validación',
  ],
  '使用说明': <String>['使用說明', 'Usage notes', '使用上の注意', 'Notas de uso'],
  'Node / Java 应用': <String>[
    'Node / Java 應用',
    'Node / Java app',
    'Node / Java アプリ',
    'App Node / Java',
  ],
  'Python 脚本服务': <String>[
    'Python 腳本服務',
    'Python script service',
    'Python スクリプトサービス',
    'Servicio de script Python',
  ],
  '一次性任务': <String>['一次性任務', 'One-shot task', 'ワンショットタスク', 'Tarea puntual'],
  '前台常驻进程，自动重启': <String>[
    '前景常駐程序，自動重啟',
    'Foreground daemon with auto restart',
    '常駐フォアグラウンドプロセス、自動再起動',
    'Proceso en primer plano con reinicio automático',
  ],
  'venv 里的入口脚本': <String>[
    'venv 裡的入口腳本',
    'Entry script inside a venv',
    'venv 内のエントリスクリプト',
    'Script de entrada en un venv',
  ],
  '挂载、初始化、备份脚本': <String>[
    '掛載、初始化、備份腳本',
    'Mount, init or backup scripts',
    'マウント・初期化・バックアップ用スクリプト',
    'Scripts de montaje, inicialización o copia',
  ],
  '服务名不能为空': <String>[
    '服務名稱不能為空',
    'Service name is required',
    'サービス名は必須です',
    'El nombre del servicio es obligatorio',
  ],
  'Description 不能为空': <String>[
    'Description 不能為空',
    'Description is required',
    'Description は必須です',
    'Description es obligatorio',
  ],
  'ExecStart 不能为空': <String>[
    'ExecStart 不能為空',
    'ExecStart is required',
    'ExecStart は必須です',
    'ExecStart es obligatorio',
  ],
  'ExecStart 必须使用绝对路径': <String>[
    'ExecStart 必須使用絕對路徑',
    'ExecStart must be an absolute path',
    'ExecStart は絶対パスである必要があります',
    'ExecStart debe ser una ruta absoluta',
  ],
  'Type=oneshot 不建议配置 Restart (会与服务语义冲突)': <String>[
    'Type=oneshot 不建議設定 Restart（會與服務語意衝突）',
    'Type=oneshot should not set Restart (conflicts with its semantics)',
    'Type=oneshot に Restart は推奨されません（サービス意味論と競合）',
    'Type=oneshot no debería configurar Restart (entra en conflicto con su semántica)',
  ],
  'Type=forking 要求程序自己能 fork 到后台 (老程序 daemonize)': <String>[
    'Type=forking 要求程式自己能 fork 到背景（舊程式 daemonize）',
    'Type=forking requires the program to daemonize itself',
    'Type=forking はプログラム自身のデーモン化が必要です',
    'Type=forking requiere que el programa se daemonice por sí mismo',
  ],
  'LimitNOFILE 必须是数字或 软限:硬限': <String>[
    'LimitNOFILE 必須是數字或 軟限:硬限',
    'LimitNOFILE must be a number or soft:hard',
    'LimitNOFILE は数値または soft:hard である必要があります',
    'LimitNOFILE debe ser un número o soft:hard',
  ],
  'RestartSec 必须是秒数或带 s / min 的时长': <String>[
    'RestartSec 必須是秒數或帶 s / min 的時長',
    'RestartSec must be seconds or a duration with s / min',
    'RestartSec は秒数または s / min 付きの時間である必要があります',
    'RestartSec debe ser segundos o una duración con s / min',
  ],
  'unit 文件放在 /etc/systemd/system/（自行编写）或 /usr/lib/systemd/system/（软件包提供），改完必须 systemctl daemon-reload。':
      <String>[
        'unit 檔案放在 /etc/systemd/system/（自行撰寫）或 /usr/lib/systemd/system/（套件提供），修改後必須執行 systemctl daemon-reload。',
        'Place unit files in /etc/systemd/system/ (your own) or /usr/lib/systemd/system/ (packaged); always run systemctl daemon-reload afterwards.',
        'unit ファイルは /etc/systemd/system/（自作）または /usr/lib/systemd/system/（パッケージ）に置き、変更後は必ず systemctl daemon-reload を実行します。',
        'Coloca los unit files en /etc/systemd/system/ (propios) o /usr/lib/systemd/system/ (paquetes); ejecuta siempre systemctl daemon-reload después.',
      ],
  'ExecStart 必须是绝对路径，且不经过 shell：管道、重定向、&& 请写进脚本或用 bash -c "..." 包一层。': <String>[
    'ExecStart 必須是絕對路徑，且不經過 shell：管線、重導向、&& 請寫進腳本或用 bash -c "..." 包一層。',
    'ExecStart must be an absolute path and does not go through a shell: put pipes, redirection or && into a script or wrap with bash -c "..."',
    'ExecStart は絶対パスでシェルを経由しません。パイプ・リダイレクト・&& はスクリプト化するか bash -c "..." で包みます。',
    'ExecStart debe ser una ruta absoluta y no pasa por shell: usa pipes, redirecciones o && en un script o con bash -c "..."',
  ],
  '程序本身要能前台运行：如果是自己 daemonize 的老程序，用 Type=forking 并配置 PIDFile，不要再用 nohup/screen 包一层。':
      <String>[
        '程式本身要能前景執行：若是自行 daemonize 的舊程式，請用 Type=forking 並設定 PIDFile，不要再用 nohup/screen 包一層。',
        'The process must run in the foreground: for legacy self-daemonizing apps use Type=forking with PIDFile instead of wrapping in nohup/screen.',
        'プログラムはフォアグラウンド実行が前提です。自己デーモン化する旧アプリは Type=forking と PIDFile を使い、nohup/screen で包まないでください。',
        'El proceso debe ejecutarse en primer plano: para apps antiguas que se daemonizan solas usa Type=forking con PIDFile, no nohup/screen.',
      ],
  'EnvironmentFile 前加 - 表示文件不存在时不报错，适合可选配置；变量值含空格时用引号。': <String>[
    'EnvironmentFile 前加 - 表示檔案不存在時不報錯，適合可選設定；變數值含空格時請加引號。',
    'Prefix EnvironmentFile with - to ignore a missing file (handy for optional config); quote values containing spaces.',
    'EnvironmentFile の前に - を付けるとファイルがなくてもエラーになりません（任意設定向け）。空白を含む値は引用符で囲みます。',
    'Prefija EnvironmentFile con - para ignorar un archivo ausente (útil en configuración opcional); entrecomilla valores con espacios.',
  ],
  'oneshot 配 RemainAfterExit=yes 才会显示为 active；配 Restart=always 会与服务语义冲突。':
      <String>[
        'oneshot 搭配 RemainAfterExit=yes 才會顯示為 active；搭配 Restart=always 會與服務語意衝突。',
        'oneshot needs RemainAfterExit=yes to report active; Restart=always conflicts with its semantics.',
        'oneshot は RemainAfterExit=yes でないと active になりません。Restart=always は意味論と競合します。',
        'oneshot necesita RemainAfterExit=yes para figurar como active; Restart=always entra en conflicto con su semántica.',
      ],
  '服务起不来先看 systemctl status 与 journalctl -u 服务名 -n 50，多数问题来自路径、权限（User 无权读配置）或端口占用。':
      <String>[
        '服務起不來先看 systemctl status 與 journalctl -u 服務名 -n 50，多數問題來自路徑、權限（User 無權讀設定）或連接埠佔用。',
        'When a service fails, check systemctl status and journalctl -u <service> -n 50; most issues come from paths, permissions or occupied ports.',
        '起動しない場合は systemctl status と journalctl -u <service> -n 50 を確認します。多くはパス、権限、ポート占有が原因です。',
        'Si un servicio falla, revisa systemctl status y journalctl -u <servicio> -n 50; la mayoría de problemas son rutas, permisos o puertos ocupados.',
      ],
});

class SystemdGenPage extends StatefulWidget {
  const SystemdGenPage({super.key});

  @override
  State<SystemdGenPage> createState() => _SystemdGenPageState();
}

class _SystemdGenPageState extends State<SystemdGenPage> {
  static const List<String> _textKeys = <String>[
    'name',
    'description',
    'user',
    'group',
    'workdir',
    'execStart',
    'execStop',
    'execReload',
    'envFile',
    'after',
    'restartSec',
    'timeoutStopSec',
    'limitNofile',
    'env',
  ];

  SystemdConfig _cfg = kDefaultSystemdConfig;
  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final k in _textKeys) {
      _ctrls[k] = TextEditingController(text: _valueOf(_cfg, k));
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _valueOf(SystemdConfig c, String k) => switch (k) {
    'name' => c.name,
    'description' => c.description,
    'user' => c.user,
    'group' => c.group,
    'workdir' => c.workdir,
    'execStart' => c.execStart,
    'execStop' => c.execStop,
    'execReload' => c.execReload,
    'envFile' => c.envFile,
    'after' => c.after,
    'restartSec' => c.restartSec,
    'timeoutStopSec' => c.timeoutStopSec,
    'limitNofile' => c.limitNofile,
    'env' => c.env,
    _ => '',
  };

  SystemdConfig _withValue(SystemdConfig c, String k, String v) => switch (k) {
    'name' => c.copyWith(name: v),
    'description' => c.copyWith(description: v),
    'user' => c.copyWith(user: v),
    'group' => c.copyWith(group: v),
    'workdir' => c.copyWith(workdir: v),
    'execStart' => c.copyWith(execStart: v),
    'execStop' => c.copyWith(execStop: v),
    'execReload' => c.copyWith(execReload: v),
    'envFile' => c.copyWith(envFile: v),
    'after' => c.copyWith(after: v),
    'restartSec' => c.copyWith(restartSec: v),
    'timeoutStopSec' => c.copyWith(timeoutStopSec: v),
    'limitNofile' => c.copyWith(limitNofile: v),
    'env' => c.copyWith(env: v),
    _ => c,
  };

  void _setCfg(SystemdConfig next) {
    setState(() {
      _cfg = next;
      for (final k in _textKeys) {
        final v = _valueOf(next, k);
        if (_ctrls[k]!.text != v) _ctrls[k]!.text = v;
      }
    });
  }

  Widget _field(String key, String label, {int flex = 1, int maxLines = 1}) =>
      Expanded(
        flex: flex,
        child: LabeledField(
          label: label,
          child: ToolField(
            fieldKey: Key('systemd-$key'),
            controller: _ctrls[key]!,
            maxLines: maxLines,
            onChanged: (v) => setState(() => _cfg = _withValue(_cfg, key, v)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kSystemdGenLang);
    final errors = validateSystemd(_cfg);
    final unitText = buildSystemdUnitFile(_cfg);
    final cmdText = buildSystemdInstallCommands(_cfg);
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
                OtherSectionTitle(l.t('常用模板')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final tpl in kSystemdTemplates)
                      OpsSmallButton(
                        key: Key('systemd-template-${tpl.key}'),
                        label: l.t(tpl.label),
                        onTap: () => _setCfg(tpl.build()),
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
                OtherSectionTitle(l.t('基础信息')),
                Row(
                  children: <Widget>[
                    _field('name', l.t('服务名')),
                    const SizedBox(width: 10),
                    _field('description', 'Description', flex: 2),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: LabeledField(
                        label: 'Type',
                        child: ToolDropdown<SystemdType>(
                          value: _cfg.type,
                          options: const <(String, SystemdType)>[
                            ('simple', SystemdType.simple),
                            ('forking', SystemdType.forking),
                            ('oneshot', SystemdType.oneshot),
                            ('notify', SystemdType.notify),
                            ('idle', SystemdType.idle),
                          ],
                          onChanged: (v) => _setCfg(_cfg.copyWith(type: v)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _field('user', 'User'),
                    const SizedBox(width: 10),
                    _field('group', 'Group'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    _field('workdir', 'WorkingDirectory', flex: 2),
                    const SizedBox(width: 10),
                    _field('execStart', 'ExecStart', flex: 3),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    _field('execStop', 'ExecStop'),
                    const SizedBox(width: 10),
                    _field('execReload', 'ExecReload'),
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
                OtherSectionTitle(l.t('环境与策略')),
                Row(
                  children: <Widget>[
                    _field('envFile', 'EnvironmentFile', flex: 3),
                    const SizedBox(width: 10),
                    _field('after', 'After', flex: 2),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: LabeledField(
                        label: 'Restart',
                        child: ToolDropdown<RestartPolicy>(
                          value: _cfg.restart,
                          options: <(String, RestartPolicy)>[
                            for (final r in RestartPolicy.values) (r.value, r),
                          ],
                          onChanged: (v) => _setCfg(_cfg.copyWith(restart: v)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _field('restartSec', 'RestartSec'),
                    const SizedBox(width: 10),
                    _field('timeoutStopSec', 'TimeoutStopSec'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    _field('limitNofile', 'LimitNOFILE'),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LabeledField(
                        label: 'WantedBy',
                        child: ToolDropdown<String>(
                          value: _cfg.wantedBy,
                          options: const <(String, String)>[
                            ('multi-user.target', 'multi-user.target'),
                            ('graphical.target', 'graphical.target'),
                            ('basic.target', 'basic.target'),
                          ],
                          onChanged: (v) => _setCfg(_cfg.copyWith(wantedBy: v)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LabeledField(
                  label: l.t('Environment（每行一条 KEY=VALUE）'),
                  child: ToolField(
                    fieldKey: const Key('systemd-env'),
                    controller: _ctrls['env']!,
                    maxLines: 3,
                    onChanged: (v) =>
                        setState(() => _cfg = _cfg.copyWith(env: v)),
                  ),
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message:
                  '${l.t('校验错误')}\n'
                  '${errors.map((e) => l.t(e)).join('\n')}',
              isError: true,
              lineKey: const Key('systemd-errors'),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(
                  '${l.t('unit 文件')} · ${systemdUnitName(_cfg.name)}',
                ),
                OpsCodeBlock(
                  text: unitText,
                  copyLabel: l.t('复制'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('systemd-unit'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('安装命令')),
                OpsCodeBlock(
                  text: cmdText,
                  copyLabel: l.t('复制'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('systemd-install'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('使用说明')),
                for (final line in const <String>[
                  'unit 文件放在 /etc/systemd/system/（自行编写）或 /usr/lib/systemd/system/（软件包提供），改完必须 systemctl daemon-reload。',
                  'ExecStart 必须是绝对路径，且不经过 shell：管道、重定向、&& 请写进脚本或用 bash -c "..." 包一层。',
                  '程序本身要能前台运行：如果是自己 daemonize 的老程序，用 Type=forking 并配置 PIDFile，不要再用 nohup/screen 包一层。',
                  'EnvironmentFile 前加 - 表示文件不存在时不报错，适合可选配置；变量值含空格时用引号。',
                  'oneshot 配 RemainAfterExit=yes 才会显示为 active；配 Restart=always 会与服务语义冲突。',
                  '服务起不来先看 systemctl status 与 journalctl -u 服务名 -n 50，多数问题来自路径、权限（User 无权读配置）或端口占用。',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '· ${l.t(line)}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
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
