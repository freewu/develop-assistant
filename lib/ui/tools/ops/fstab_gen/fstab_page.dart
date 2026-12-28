import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'fstab_core.dart';
import 'fstab_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '加载模板（会替换当前列表）': <String>[
    '載入範本（會替換目前清單）',
    'Load template (replaces current list)',
    'テンプレートを読み込む（現在の一覧を置き換え）',
    'Cargar plantilla (reemplaza la lista)',
  ],
  '系统盘（ext4）': <String>[
    '系統碟（ext4）',
    'System disk (ext4)',
    'システムディスク（ext4）',
    'Disco del sistema (ext4)',
  ],
  '数据盘（ext4）': <String>[
    '資料碟（ext4）',
    'Data disk (ext4)',
    'データディスク（ext4）',
    'Disco de datos (ext4)',
  ],
  'NFS 挂载': <String>['NFS 掛載', 'NFS mount', 'NFS マウント', 'Montaje NFS'],
  'tmpfs': <String>['tmpfs', 'tmpfs', 'tmpfs', 'tmpfs'],
  'bind 挂载': <String>['bind 掛載', 'Bind mount', 'bind マウント', 'Montaje bind'],
  '清空列表': <String>['清除清單', 'Clear list', '一覧をクリア', 'Limpiar lista'],
  '条目': <String>['項目', 'Entries', 'エントリ', 'Entradas'],
  '共 {n} 条': <String>['共 {n} 條', '{n} entries', '{n} 件', '{n} entradas'],
  '添加条目': <String>['新增項目', 'Add entry', 'エントリを追加', 'Añadir entrada'],
  '设备（UUID= / LABEL= / 设备路径）': <String>[
    '裝置（UUID= / LABEL= / 裝置路徑）',
    'Device (UUID= / LABEL= / device path)',
    'デバイス（UUID= / LABEL= / デバイスパス）',
    'Dispositivo (UUID= / LABEL= / ruta)',
  ],
  '挂载点': <String>['掛載點', 'Mount point', 'マウントポイント', 'Punto de montaje'],
  '选项': <String>['選項', 'Options', 'オプション', 'Opciones'],
  '发现 {n} 个错误': <String>[
    '發現 {n} 個錯誤',
    '{n} errors',
    '{n} 件のエラー',
    '{n} errores',
  ],
  '发现 {n} 条建议': <String>[
    '發現 {n} 條建議',
    '{n} suggestions',
    '{n} 件の提案',
    '{n} sugerencias',
  ],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '生效与验证命令': <String>[
    '生效與驗證指令',
    'Apply and verify commands',
    '適用と検証コマンド',
    'Comandos de aplicación y verificación',
  ],
  '先逐条 mount / swapon 确认只影响当前会话，确认无误再写入 /etc/fstab 并执行 mount -a 与 findmnt --verify。':
      <String>[
        '先逐條 mount / swapon 確認只影響目前工作階段，確認無誤再寫入 /etc/fstab 並執行 mount -a 與 findmnt --verify。',
        'Test each mount / swapon for the current session first, then write /etc/fstab and run mount -a with findmnt --verify.',
        'まず各 mount / swapon を現在のセッションだけで確認し、問題なければ /etc/fstab に書き込んで mount -a と findmnt --verify を実行します。',
        'Prueba cada mount / swapon en la sesión actual; si todo va bien, escribe /etc/fstab y ejecuta mount -a y findmnt --verify.',
      ],
  '粘贴现有 fstab 校验': <String>[
    '貼上現有 fstab 校驗',
    'Validate pasted fstab',
    '既存の fstab を貼り付けて検証',
    'Validar fstab pegado',
  ],
  '解析并校验': <String>[
    '解析並校驗',
    'Parse & validate',
    '解析して検証',
    'Analizar y validar',
  ],
  '编辑 /etc/fstab 条目并实时校验，也可粘贴现有 fstab 内容进行语法与组合检查': <String>[
    '編輯 /etc/fstab 項目並即時校驗，也可貼上現有 fstab 內容進行語法與組合檢查',
    'Edit /etc/fstab entries with live validation, or paste an existing fstab to check syntax and combinations',
    '/etc/fstab エントリを編集してリアルタイム検証。既存の fstab を貼り付けて構文と組み合わせを確認できます',
    'Edita entradas de /etc/fstab con validación en vivo, o pega un fstab existente para comprobar sintaxis y combinaciones',
  ],
});

class FstabGenPage extends StatefulWidget {
  const FstabGenPage({super.key});

  @override
  State<FstabGenPage> createState() => _FstabGenPageState();
}

class _FstabRow {
  _FstabRow(FstabEntry entry)
    : entry = entry,
      spec = TextEditingController(text: entry.spec),
      mount = TextEditingController(text: entry.mountPoint),
      options = TextEditingController(text: entry.options);
  FstabEntry entry;
  final TextEditingController spec;
  final TextEditingController mount;
  final TextEditingController options;
  void dispose() {
    spec.dispose();
    mount.dispose();
    options.dispose();
  }
}

class _FstabGenPageState extends State<FstabGenPage> {
  final _pasteCtrl = TextEditingController();
  late List<_FstabRow> _rows;

  @override
  void initState() {
    super.initState();
    _rows = fstabPresetEntries('system').map(_FstabRow.new).toList();
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _pasteCtrl.dispose();
    super.dispose();
  }

  void _setEntries(List<FstabEntry> entries) {
    for (final r in _rows) {
      r.dispose();
    }
    setState(() => _rows = entries.map(_FstabRow.new).toList());
  }

  void _add() => _setEntries(<FstabEntry>[
    ..._rows.map((r) => r.entry),
    kDefaultFstabEntry.copy(),
  ]);

  void _remove(int i) {
    final removed = _rows.removeAt(i);
    removed.dispose();
    setState(() {});
  }

  void _parsePaste() {
    final parsed = parseFstab(_pasteCtrl.text);
    if (parsed.isNotEmpty) _setEntries(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kFstabGenLang);
    final entries = _rows.map((r) => r.entry).toList();
    final issues = validateFstab(entries);
    final errors = issues
        .where((i) => i.level == FstabIssueLevel.error)
        .toList();
    final warnings = issues
        .where((i) => i.level == FstabIssueLevel.warning)
        .toList();
    final fstabText = buildFstab(entries);
    final applyText = buildApplyCommands(entries);
    return ToolScaffold(
      title: t.name,
      subtitle: t.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t('编辑 /etc/fstab 条目并实时校验，也可粘贴现有 fstab 内容进行语法与组合检查'),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('加载模板（会替换当前列表）')),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in kFstabPresets)
                      OpsSmallButton(
                        key: Key('fstab-preset-${p.key}'),
                        label: l.t(p.label),
                        onTap: () => _setEntries(fstabPresetEntries(p.key)),
                      ),
                    OpsSmallButton(
                      key: const Key('fstab-clear'),
                      label: l.t('清空列表'),
                      onTap: () => _setEntries(<FstabEntry>[]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OtherSectionTitle(
                        '${l.t('条目')} · ${l.tt('共 {n} 条', <String, String>{'n': '${_rows.length}'})}',
                      ),
                    ),
                    OpsSmallButton(
                      key: const Key('fstab-add'),
                      label: l.t('添加条目'),
                      icon: Icons.add_rounded,
                      onTap: _add,
                    ),
                  ],
                ),
                for (var i = 0; i < _rows.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                flex: 3,
                                child: ToolField(
                                  fieldKey: Key('fstab-spec-$i'),
                                  controller: _rows[i].spec,
                                  hint: l.t('设备（UUID= / LABEL= / 设备路径）'),
                                  onChanged: (v) =>
                                      setState(() => _rows[i].entry.spec = v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: ToolField(
                                  fieldKey: Key('fstab-mount-$i'),
                                  controller: _rows[i].mount,
                                  hint: l.t('挂载点'),
                                  onChanged: (v) => setState(
                                    () => _rows[i].entry.mountPoint = v,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                key: Key('fstab-delete-$i'),
                                tooltip: l.t('清空列表'),
                                onPressed: () => _remove(i),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                ),
                                color: AppColors.textSecondary,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              Expanded(
                                flex: 3,
                                child: ToolField(
                                  fieldKey: Key('fstab-options-$i'),
                                  controller: _rows[i].options,
                                  hint: l.t('选项'),
                                  onChanged: (v) => setState(
                                    () => _rows[i].entry.options = v,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 96,
                                child: ToolDropdown<FstabFsType>(
                                  value: _rows[i].entry.fsType,
                                  width: 96,
                                  options: <(String, FstabFsType)>[
                                    for (final f in kFstabFsTypes) (f.name, f),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _rows[i].entry.fsType = v),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 64,
                                child: ToolDropdown<int>(
                                  value: _rows[i].entry.dump,
                                  width: 64,
                                  options: const <(String, int)>[
                                    ('0', 0),
                                    ('1', 1),
                                    ('2', 2),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _rows[i].entry.dump = v),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 64,
                                child: ToolDropdown<int>(
                                  value: _rows[i].entry.pass,
                                  width: 64,
                                  options: const <(String, int)>[
                                    ('0', 0),
                                    ('1', 1),
                                    ('2', 2),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _rows[i].entry.pass = v),
                                ),
                              ),
                            ],
                          ),
                        ],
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
                OtherSectionTitle(l.t('粘贴现有 fstab 校验')),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OpsTextArea(
                        controller: _pasteCtrl,
                        hint: 'UUID=xxxx / ext4 defaults 0 1',
                        onChanged: (_) {},
                        fieldKey: const Key('fstab-paste'),
                        maxLines: 4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OpsSmallButton(
                      key: const Key('fstab-parse'),
                      label: l.t('解析并校验'),
                      onTap: _parsePaste,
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
                  '${l.tt('发现 {n} 个错误', <String, String>{'n': '${errors.length}'})}\n'
                  '${errors.map((e) => e.message).join('\n')}',
              isError: true,
              lineKey: const Key('fstab-errors'),
            ),
          ],
          if (warnings.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message:
                  '${l.tt('发现 {n} 条建议', <String, String>{'n': '${warnings.length}'})}\n'
                  '${warnings.map((e) => e.message).join('\n')}',
              lineKey: const Key('fstab-warnings'),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle('/etc/fstab'),
                OpsCodeBlock(
                  text: fstabText,
                  copyLabel: l.t('复制'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('fstab-output'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('生效与验证命令')),
                OpsCodeBlock(
                  text: applyText,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('fstab-commands'),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t(
                    '先逐条 mount / swapon 确认只影响当前会话，确认无误再写入 /etc/fstab 并执行 mount -a 与 findmnt --verify。',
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
