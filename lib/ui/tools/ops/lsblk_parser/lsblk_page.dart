import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'lsblk_core.dart';
import 'lsblk_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '粘贴 lsblk 输出': <String>[
    '貼上 lsblk 輸出',
    'Paste lsblk output',
    'lsblk の出力を貼り付け',
    'Pegar salida de lsblk',
  ],
  '填入示例': <String>['填入範例', 'Load sample', 'サンプルを読み込む', 'Cargar ejemplo'],
  '清空输入': <String>['清除輸入', 'Clear input', '入力をクリア', 'Limpiar entrada'],
  '在此粘贴 lsblk 或 lsblk -f 的输出（含表头）': <String>[
    '在此貼上 lsblk 或 lsblk -f 的輸出（含表頭）',
    'Paste lsblk or lsblk -f output here (with header)',
    'lsblk または lsblk -f の出力（ヘッダー含む）をここに貼り付け',
    'Pega aquí la salida de lsblk o lsblk -f (con cabecera)',
  ],
  '支持 lsblk、lsblk -f、lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT 的输出（含树形连线）；建议在服务器上执行 lsblk -f 后整段粘贴，能看到文件系统与 UUID 列。':
      <String>[
        '支援 lsblk、lsblk -f、lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT 的輸出（含樹狀連線）；建議在伺服器上執行 lsblk -f 後整段貼上，可看到檔案系統與 UUID 欄位。',
        'Supports lsblk, lsblk -f and lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT output (with tree glyphs). Paste the full output of lsblk -f from the server to see filesystem and UUID columns.',
        'lsblk、lsblk -f、lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT の出力（ツリー記号含む）に対応。サーバーで lsblk -f を実行し全体を貼り付けるとファイルシステムと UUID 列を確認できます。',
        'Admite lsblk, lsblk -f y lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT (con símbolos de árbol). Pega la salida completa de lsblk -f para ver sistema de archivos y UUID.',
      ],
  '解析失败': <String>['解析失敗', 'Parse failed', '解析失敗', 'Error de análisis'],
  '解析统计': <String>['解析統計', 'Statistics', '解析統計', 'Estadísticas'],
  '设备总数': <String>['裝置總數', 'Devices', 'デバイス数', 'Dispositivos'],
  '磁盘': <String>['磁碟', 'Disks', 'ディスク', 'Discos'],
  '分区': <String>['分割區', 'Partitions', 'パーティション', 'Particiones'],
  '逻辑卷': <String>['邏輯卷', 'LVM volumes', '論理ボリューム', 'Volúmenes LVM'],
  '已挂载': <String>['已掛載', 'Mounted', 'マウント済み', 'Montados'],
  '未挂载': <String>['未掛載', 'Unmounted', '未マウント', 'Sin montar'],
  '设备结构': <String>[
    '裝置結構',
    'Device tree',
    'デバイス構成',
    'Estructura de dispositivos',
  ],
  '问题': <String>['問題', 'Issues', '問題', 'Problemas'],
  '无文件系统': <String>[
    '無檔案系統',
    'No filesystem',
    'ファイルシステムなし',
    'Sin sistema de archivos',
  ],
  '空磁盘': <String>['空磁碟', 'Empty disk', '空のディスク', 'Disco vacío'],
  'LUKS 未打开': <String>['LUKS 未開啟', 'LUKS closed', 'LUKS 未オープン', 'LUKS cerrado'],
  'LVM 扩容顺序': <String>[
    'LVM 擴容順序',
    'LVM grow order',
    'LVM 拡張手順',
    'Orden de expansión LVM',
  ],
  '发现的问题': <String>[
    '發現的問題',
    'Issues found',
    '検出された問題',
    'Problemas encontrados',
  ],
  '复制问题列表': <String>[
    '複製問題清單',
    'Copy issue list',
    '問題リストをコピー',
    'Copiar lista de problemas',
  ],
  '未发现明显问题': <String>[
    '未發現明顯問題',
    'No obvious issues found',
    '明らかな問題はありません',
    'No se encontraron problemas evidentes',
  ],
  '树形设备表': <String>[
    '樹狀裝置表',
    'Device tree table',
    'ツリー形式デバイス表',
    'Tabla de dispositivos',
  ],
  '复制设备表': <String>[
    '複製裝置表',
    'Copy device table',
    'デバイス表をコピー',
    'Copiar tabla de dispositivos',
  ],
  '针对性命令': <String>[
    '針對性指令',
    'Device commands',
    'デバイス別コマンド',
    'Comandos del dispositivo',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '格式化、删除分区、修复文件系统都会影响数据，执行前务必确认设备名；生产环境先做快照或备份。': <String>[
    '格式化、刪除分割區、修復檔案系統都會影響資料，執行前務必確認裝置名稱；生產環境先做快照或備份。',
    'Formatting, deleting partitions or repairing filesystems affects data; confirm the device name and snapshot or back up production first.',
    'フォーマット、パーティション削除、ファイルシステム修復はデータに影響します。デバイス名を確認し、本番では先にスナップショットまたはバックアップを取ってください。',
    'Formatear, borrar particiones o reparar sistemas de archivos afecta los datos; confirma el nombre del dispositivo y haz copia o instantánea primero.',
  ],
  '点击上方任意设备行，查看针对该设备的排查与处理命令。': <String>[
    '點選上方任意裝置列，查看針對該裝置的排查與處理指令。',
    'Click any device row above to see troubleshooting and fix commands for that device.',
    '上のデバイス行をクリックすると、そのデバイスの調査・対処コマンドを表示します。',
    'Haz clic en cualquier fila de dispositivo para ver comandos de diagnóstico y corrección.',
  ],
  '解析说明': <String>['解析說明', 'Parsing notes', '解析の説明', 'Notas de análisis'],
  '按表头列位置切分字段，因此 lsblk 的树形连线、缩进都不会影响解析；自定义 -o 列也能识别，前提是表头里包含 NAME、SIZE、TYPE 等列名。':
      <String>[
        '依表頭欄位位置切分欄位，因此 lsblk 的樹狀連線、縮排都不會影響解析；自訂 -o 欄位也能識別，前提是表頭包含 NAME、SIZE、TYPE 等欄名。',
        'Fields are split by header column positions, so tree glyphs and indentation do not affect parsing; custom -o columns work as long as the header contains NAME, SIZE, TYPE, etc.',
        'ヘッダーの列位置でフィールドを分割するため、ツリー記号やインデントは解析に影響しません。ヘッダーに NAME、SIZE、TYPE などがあれば -o のカスタム列も認識します。',
        'Los campos se cortan por posición de columna de la cabecera, así que los símbolos de árbol no afectan; las columnas -o funcionan si la cabecera contiene NAME, SIZE, TYPE, etc.',
      ],
  'TYPE 列含义：disk 物理磁盘、part 分区、lvm 逻辑卷、crypt LUKS 加密、raid* 软 RAID、loop 镜像文件挂载。':
      <String>[
        'TYPE 欄含義：disk 實體磁碟、part 分割區、lvm 邏輯卷、crypt LUKS 加密、raid* 軟體 RAID、loop 映像檔掛載。',
        'TYPE meanings: disk physical disk, part partition, lvm logical volume, crypt LUKS, raid* software RAID, loop image mount.',
        'TYPE の意味: disk 物理ディスク、part パーティション、lvm 論理ボリューム、crypt LUKS、raid* ソフト RAID、loop イメージマウント。',
        'Significado de TYPE: disk disco físico, part partición, lvm volumen lógico, crypt LUKS, raid* RAID software, loop montaje de imagen.',
      ],
  '老版本 util-linux 只输出 MOUNTPOINT（单数），新版本是 MOUNTPOINTS（可多行），两种都支持。': <String>[
    '舊版 util-linux 只輸出 MOUNTPOINT（單數），新版是 MOUNTPOINTS（可多行），兩者都支援。',
    'Older util-linux prints MOUNTPOINT (singular), newer versions print MOUNTPOINTS (multi-line); both are supported.',
    '古い util-linux は MOUNTPOINT（単数）、新しい版は MOUNTPOINTS（複数行可）を出力します。両方に対応。',
    'util-linux antiguo imprime MOUNTPOINT (singular) y los nuevos MOUNTPOINTS (varias líneas); ambos compatibles.',
  ],
  '分区没有 FSTYPE 说明还没格式化；有 FSTYPE 但没挂载点说明格式化过但没有挂载（或未写入 fstab）。': <String>[
    '分割區沒有 FSTYPE 表示尚未格式化；有 FSTYPE 但沒有掛載點表示格式化過但未掛載（或未寫入 fstab）。',
    'A partition without FSTYPE is unformatted; one with FSTYPE but no mount point is formatted but not mounted (or missing from fstab).',
    'FSTYPE のないパーティションは未フォーマット、FSTYPE があるのにマウントポイントがないものはフォーマット済みだが未マウント（または fstab 未記載）です。',
    'Una partición sin FSTYPE está sin formatear; con FSTYPE pero sin punto de montaje está formateada pero no montada (o falta en fstab).',
  ],
  '排查「磁盘满了」时配合 df -h、df -i 一起看，lsblk 只反映块设备结构，不反映使用率。': <String>[
    '排查「磁碟滿了」時搭配 df -h、df -i 一起看，lsblk 只反映區塊裝置結構，不反映使用率。',
    'When debugging a full disk, also check df -h and df -i; lsblk only shows block device structure, not usage.',
    '「ディスクが満杯」の調査では df -h と df -i も併用してください。lsblk はブロックデバイス構成のみで使用率は表示しません。',
    'Al depurar disco lleno, comprueba también df -h y df -i; lsblk solo muestra la estructura de bloques, no el uso.',
  ],
  '未找到 lsblk 表头行（需包含 NAME 以及 TYPE/FSTYPE/SIZE 等列名）': <String>[
    '未找到 lsblk 表頭列（需包含 NAME 以及 TYPE/FSTYPE/SIZE 等欄名）',
    'No lsblk header row found (must contain NAME plus TYPE/FSTYPE/SIZE columns)',
    'lsblk のヘッダー行が見つかりません（NAME と TYPE/FSTYPE/SIZE などの列名が必要）',
    'No se encontró cabecera de lsblk (debe incluir NAME y columnas TYPE/FSTYPE/SIZE)',
  ],
  '未解析到设备行，请确认粘贴了完整的 lsblk 输出': <String>[
    '未解析到裝置列，請確認貼上了完整的 lsblk 輸出',
    'No device rows parsed; make sure the full lsblk output is pasted',
    'デバイス行を解析できません。lsblk の出力を全体貼り付けたか確認してください',
    'No se analizaron filas de dispositivo; asegúrate de pegar la salida completa de lsblk',
  ],
});

class LsblkParserPage extends StatefulWidget {
  const LsblkParserPage({super.key});

  @override
  State<LsblkParserPage> createState() => _LsblkParserPageState();
}

class _LsblkParserPageState extends State<LsblkParserPage> {
  final _textCtrl = TextEditingController();
  String? _selectedName;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Color _issueColor(LsblkIssueCode code) => switch (code) {
    LsblkIssueCode.noFs => AppColors.orange,
    LsblkIssueCode.unmounted => AppColors.warning,
    LsblkIssueCode.emptyDisk => AppColors.primary,
    LsblkIssueCode.luksClosed => AppColors.violet,
    LsblkIssueCode.lvmGrow => AppColors.tertiary,
  };

  String _issueLabel(LsblkIssueCode code) {
    final l = _l;
    return switch (code) {
      LsblkIssueCode.noFs => l.t('无文件系统'),
      LsblkIssueCode.unmounted => l.t('未挂载'),
      LsblkIssueCode.emptyDisk => l.t('空磁盘'),
      LsblkIssueCode.luksClosed => l.t('LUKS 未打开'),
      LsblkIssueCode.lvmGrow => l.t('LVM 扩容顺序'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kLsblkParserLang);
    final text = _textCtrl.text;
    final result = parseLsblk(text);
    final selected = _selectedName == null
        ? null
        : result.nodes.where((n) => n.name == _selectedName).firstOrNull;
    final issuesByDevice = <String, List<LsblkIssueCode>>{};
    for (final i in result.issues) {
      issuesByDevice
          .putIfAbsent(i.device, () => <LsblkIssueCode>[])
          .add(i.code);
    }
    final tableText = formatLsblkDeviceTable(result.nodes);
    final commands = selected == null ? '' : getLsblkDeviceCommands(selected);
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
                Row(
                  children: <Widget>[
                    Expanded(child: OtherSectionTitle(l.t('粘贴 lsblk 输出'))),
                    OpsSmallButton(
                      key: const Key('lsblk-sample'),
                      label: l.t('填入示例'),
                      onTap: () => setState(() {
                        _textCtrl.text = kLsblkSample;
                        _selectedName = null;
                      }),
                    ),
                    const SizedBox(width: 6),
                    OpsSmallButton(
                      key: const Key('lsblk-clear'),
                      label: l.t('清空输入'),
                      onTap: () => setState(() {
                        _textCtrl.clear();
                        _selectedName = null;
                      }),
                    ),
                  ],
                ),
                OpsTextArea(
                  controller: _textCtrl,
                  hint: l.t('在此粘贴 lsblk 或 lsblk -f 的输出（含表头）'),
                  fieldKey: const Key('lsblk-input'),
                  maxLines: 8,
                  onChanged: (_) => setState(() => _selectedName = null),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t(
                    '支持 lsblk、lsblk -f、lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT 的输出（含树形连线）；建议在服务器上执行 lsblk -f 后整段粘贴，能看到文件系统与 UUID 列。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (text.trim().isNotEmpty && result.errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('解析失败')}: ${result.errors.map(l.t).join('；')}',
              isError: true,
              lineKey: const Key('lsblk-errors'),
            ),
          ],
          if (result.nodes.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(l.t('解析统计')),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      _stat(
                        '${l.t('设备总数')} ${result.stats.total}',
                        const Key('lsblk-total'),
                      ),
                      _stat(
                        '${l.t('磁盘')} ${result.stats.disks}',
                        const Key('lsblk-disks'),
                      ),
                      _stat(
                        '${l.t('分区')} ${result.stats.parts}',
                        const Key('lsblk-parts'),
                      ),
                      _stat(
                        '${l.t('逻辑卷')} ${result.stats.lvms}',
                        const Key('lsblk-lvms'),
                      ),
                      _stat(
                        '${l.t('已挂载')} ${result.stats.mounted}',
                        const Key('lsblk-mounted'),
                      ),
                      _stat(
                        '${l.t('未挂载')} ${result.stats.unmounted}',
                        const Key('lsblk-unmounted'),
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
                  OtherSectionTitle(l.t('设备结构')),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Container(
                          color: AppColors.surfaceHigh,
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: <Widget>[
                              _cell('NAME', 210, header: true),
                              _cell('SIZE', 72, header: true),
                              _cell('TYPE', 84, header: true),
                              _cell('FSTYPE', 110, header: true),
                              _cell('MOUNTPOINTS', 180, header: true),
                              _cell(l.t('问题'), 150, header: true),
                            ],
                          ),
                        ),
                        for (final n in result.nodes)
                          InkWell(
                            key: Key('lsblk-node-${n.name}'),
                            onTap: () => setState(() => _selectedName = n.name),
                            child: Container(
                              color: n.name == _selectedName
                                  ? AppColors.primaryContainer
                                  : Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              child: Row(
                                children: <Widget>[
                                  SizedBox(
                                    width: 210,
                                    child: Row(
                                      children: <Widget>[
                                        SizedBox(width: n.depth * 16),
                                        Text(
                                          '${n.depth > 0 ? '└─ ' : ''}${n.name}',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _cell(n.size.isEmpty ? '-' : n.size, 72),
                                  _cell(n.type.isEmpty ? '-' : n.type, 84),
                                  _cell(n.fstype.isEmpty ? '-' : n.fstype, 110),
                                  _cell(
                                    n.mountpoints.isEmpty
                                        ? '-'
                                        : n.mountpoints.join(', '),
                                    180,
                                    mono: true,
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: Wrap(
                                      spacing: 3,
                                      runSpacing: 3,
                                      children: <Widget>[
                                        for (final c
                                            in issuesByDevice[n.name] ??
                                                <LsblkIssueCode>[])
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _issueColor(c)
                                                  .withValues(alpha: 0.16),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              _issueLabel(c),
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: _issueColor(c),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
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
                  Row(
                    children: <Widget>[
                      Expanded(child: OtherSectionTitle(l.t('发现的问题'))),
                      OpsSmallButton(
                        key: const Key('lsblk-copy-issues'),
                        label: l.t('复制问题列表'),
                        onTap: result.issues.isEmpty
                            ? null
                            : () {
                                final txt = result.issues
                                    .map((i) => '${i.device}: ${i.message}')
                                    .join('\n');
                                copyOtherText(context, txt, l.t('已复制'));
                              },
                      ),
                    ],
                  ),
                  if (result.issues.isEmpty)
                    Text(
                      l.t('未发现明显问题'),
                      key: const Key('lsblk-no-issues'),
                      style: TextStyle(color: AppColors.primary, fontSize: 12),
                    )
                  else
                    for (final i in result.issues)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: _issueColor(i.code)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                i.device,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: _issueColor(i.code),
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                i.message,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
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
                  Row(
                    children: <Widget>[
                      Expanded(child: OtherSectionTitle(l.t('树形设备表'))),
                      OpsSmallButton(
                        key: const Key('lsblk-copy-table'),
                        label: l.t('复制设备表'),
                        onTap: () =>
                            copyOtherText(context, tableText, l.t('已复制')),
                      ),
                    ],
                  ),
                  OpsCodeBlock(
                    text: tableText,
                    copyLabel: l.t('复制设备表'),
                    copiedLabel: l.t('已复制'),
                    textKey: const Key('lsblk-table'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  OtherSectionTitle(
                    selected == null
                        ? l.t('针对性命令')
                        : '${l.t('针对性命令')}：${selected.name}',
                  ),
                  if (selected == null)
                    Text(
                      l.t('点击上方任意设备行，查看针对该设备的排查与处理命令。'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    )
                  else ...<Widget>[
                    OpsCodeBlock(
                      text: commands,
                      copyLabel: l.t('复制命令'),
                      copiedLabel: l.t('已复制'),
                      textKey: const Key('lsblk-commands'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.t('格式化、删除分区、修复文件系统都会影响数据，执行前务必确认设备名；生产环境先做快照或备份。'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('解析说明')),
                for (final line in const <String>[
                  '按表头列位置切分字段，因此 lsblk 的树形连线、缩进都不会影响解析；自定义 -o 列也能识别，前提是表头里包含 NAME、SIZE、TYPE 等列名。',
                  'TYPE 列含义：disk 物理磁盘、part 分区、lvm 逻辑卷、crypt LUKS 加密、raid* 软 RAID、loop 镜像文件挂载。',
                  '老版本 util-linux 只输出 MOUNTPOINT（单数），新版本是 MOUNTPOINTS（可多行），两种都支持。',
                  '分区没有 FSTYPE 说明还没格式化；有 FSTYPE 但没挂载点说明格式化过但没有挂载（或未写入 fstab）。',
                  '排查「磁盘满了」时配合 df -h、df -i 一起看，lsblk 只反映块设备结构，不反映使用率。',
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

  Widget _cell(
    String text,
    double width, {
    bool mono = false,
    bool header = false,
  }) => SizedBox(
    width: width,
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: mono || header ? 'monospace' : null,
        fontSize: header ? 10.5 : 11.5,
        fontWeight: header ? FontWeight.w600 : FontWeight.normal,
        color: header ? AppColors.textSecondary : AppColors.textPrimary,
      ),
    ),
  );

  Widget _stat(String text, Key key) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.outline),
    ),
    child: Text(
      text,
      key: key,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
    ),
  );
}
