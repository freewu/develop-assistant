import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'quota_core.dart';
import 'quota_lang.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '配额规划': <String>[
    '配額規劃',
    'Quota planning',
    '配額プランニング',
    'Planificación de cuotas',
  ],
  '文件系统': <String>['檔案系統', 'Filesystem', 'ファイルシステム', 'Sistema de archivos'],
  '用户数': <String>['使用者數', 'Users', 'ユーザー数', 'Usuarios'],
  '单用户容量配额（GB）': <String>[
    '單一使用者容量配額（GB）',
    'Per-user capacity quota (GB)',
    'ユーザーごとの容量配額（GB）',
    'Cuota de capacidad por usuario (GB)',
  ],
  '容量预留（%）': <String>[
    '容量預留（%）',
    'Capacity reserve (%)',
    '容量予約（%）',
    'Reserva de capacidad (%)',
  ],
  '单用户文件数': <String>[
    '單一使用者檔案數',
    'Files per user',
    'ユーザーごとのファイル数',
    'Archivos por usuario',
  ],
  '平均文件大小（KB）': <String>[
    '平均檔案大小（KB）',
    'Average file size (KB)',
    '平均ファイルサイズ（KB）',
    'Tamaño medio de archivo (KB)',
  ],
  'inode 上限': <String>[
    'inode 上限',
    'Inode limit',
    'inode 上限',
    'Límite de inodos',
  ],
  '自动估算': <String>['自動估算', 'Auto estimate', '自動推定', 'Estimación automática'],
  '手动填写': <String>['手動填寫', 'Manual input', '手動入力', 'Entrada manual'],
  '目标挂载点': <String>[
    '目標掛載點',
    'Target mount point',
    'マウントポイント',
    'Punto de montaje',
  ],
  '设备（生成 mkfs 命令用）': <String>[
    '裝置（產生 mkfs 指令用）',
    'Device (for mkfs command)',
    'デバイス（mkfs コマンド用）',
    'Dispositivo (para mkfs)',
  ],
  '自动估算按 ext4 默认的每 16KB 数据 1 个 inode 折算；xfs 的 inode 是动态分配的，这里的数字仅用于对比「需要多少」与「大致能有多少」。':
      <String>[
        '自動估算依 ext4 預設每 16KB 資料 1 個 inode 折算；xfs 的 inode 是動態分配的，這裡的數字僅用於對比「需要多少」與「大致能有多少」。',
        'Auto estimate assumes ext4 default of 1 inode per 16KB; XFS allocates inodes dynamically, so this number is only for comparing needed vs. roughly available.',
        '自動推定は ext4 既定の 16KB あたり 1 inode で換算します。XFS は inode を動的に割り当てるため、必要量と概算の比較用です。',
        'La estimación automática asume 1 inodo por 16KB de ext4; XFS asigna inodos dinámicamente, así que sirve solo para comparar.',
      ],
  '参数有误': <String>[
    '參數有誤',
    'Invalid parameters',
    'パラメータが不正です',
    'Parámetros no válidos',
  ],
  '估算结果': <String>['估算結果', 'Estimate results', '推定結果', 'Resultados'],
  '结论': <String>['結論', 'Verdict', '結論', 'Veredicto'],
  '容量与 inode 都够用': <String>[
    '容量與 inode 都夠用',
    'Both capacity and inodes are sufficient',
    '容量と inode は十分です',
    'Capacidad e inodos suficientes',
  ],
  '容量先到顶': <String>[
    '容量先觸頂',
    'Capacity runs out first',
    '容量が先に上限到達',
    'La capacidad se agota primero',
  ],
  'inode 先到顶': <String>[
    'inode 先觸頂',
    'Inodes run out first',
    'inode が先に上限到達',
    'Los inodos se agotan primero',
  ],
  '容量与 inode 都不足': <String>[
    '容量與 inode 都不足',
    'Both capacity and inodes are insufficient',
    '容量も inode も不足',
    'Capacidad e inodos insuficientes',
  ],
  '需要的物理容量（含预留 {pct}%）': <String>[
    '需要的實體容量（含預留 {pct}%）',
    'Physical capacity needed (incl. {pct}% reserve)',
    '必要な物理容量（予約 {pct}% 含む）',
    'Capacidad física necesaria (incl. {pct}% reserva)',
  ],
  '配额总量': <String>['配額總量', 'Total quota', '配額合計', 'Cuota total'],
  '用户': <String>['使用者', 'users', 'ユーザー', 'usuarios'],
  '预计文件总数': <String>[
    '預計檔案總數',
    'Estimated total files',
    '推定ファイル総数',
    'Archivos totales estimados',
  ],
  '按平均大小占用': <String>[
    '依平均大小佔用',
    'Usage at average size',
    '平均サイズでの使用量',
    'Uso a tamaño medio',
  ],
  '可用 inode（估算）': <String>[
    '可用 inode（估算）',
    'Available inodes (est.)',
    '利用可能 inode（推定）',
    'Inodos disponibles (est.)',
  ],
  'inode 余量': <String>[
    'inode 餘量',
    'Inode headroom',
    'inode 余裕',
    'Margen de inodos',
  ],
  '容量与 inode 谁先到顶': <String>[
    '容量與 inode 誰先觸頂',
    'Which limit is hit first',
    '容量と inode のどちらが先に上限へ',
    'Qué límite se alcanza primero',
  ],
  '配额设置命令': <String>[
    '配額設定指令',
    'Quota setup commands',
    '配額設定コマンド',
    'Comandos de cuota',
  ],
  '复制命令': <String>['複製指令', 'Copy commands', 'コマンドをコピー', 'Copiar comandos'],
  '计算说明': <String>['計算說明', 'Calculation notes', '計算メモ', 'Notas de cálculo'],
  'inode 暂时不是瓶颈，但仍建议定期用 df -i 观察。': <String>[
    'inode 暫時不是瓶頸，但仍建議定期用 df -i 觀察。',
    'Inodes are not the bottleneck yet, but still monitor regularly with df -i.',
    'inode はまだボトルネックではありませんが、定期的に df -i で確認してください。',
    'Los inodos aún no son el cuello de botella, pero revisa df -i con frecuencia.',
  ],
  '按平均 {kb}KB/文件计算，容量侧最多容纳 {cap} 个文件（可用 inode {avail}）。': <String>[
    '依平均 {kb}KB/檔案計算，容量側最多容納 {cap} 個檔案（可用 inode {avail}）。',
    'At avg {kb}KB/file, capacity fits up to {cap} files (available inodes {avail}).',
    '平均 {kb}KB/ファイルで、容量側は最大 {cap} ファイル（利用可能 inode {avail}）です。',
    'Con {kb}KB/archivo de media, la capacidad admite hasta {cap} archivos (inodos disponibles {avail}).',
  ],
  '按平均 {kb}KB/文件计算，预计占用 {usage}，超过配额总量 {total}。': <String>[
    '依平均 {kb}KB/檔案計算，預計佔用 {usage}，超過配額總量 {total}。',
    'At avg {kb}KB/file, usage is {usage}, exceeding total quota {total}.',
    '平均 {kb}KB/ファイルで使用量は {usage}、配額合計 {total} を超過します。',
    'Con {kb}KB/archivo, el uso es {usage}, superando la cuota total {total}.',
  ],
  'inode 余量为负（{margin}），可补充单用户文件数或调大 inode 上限。': <String>[
    'inode 餘量為負（{margin}），可補充單一使用者檔案數或調大 inode 上限。',
    'Inode headroom is negative ({margin}); raise files per user or the inode limit.',
    'inode 余裕が負（{margin}）です。ユーザーごとのファイル数か inode 上限を増やしてください。',
    'El margen de inodos es negativo ({margin}); ajusta archivos por usuario o el límite de inodos.',
  ],
  '容量与 inode 均不足：预计占用 {usage}，需要 inode {need}，可用仅 {avail}。': <String>[
    '容量與 inode 均不足：預計佔用 {usage}，需要 inode {need}，可用僅 {avail}。',
    'Both insufficient: usage {usage}, need {need} inodes but only {avail} available.',
    '容量も inode も不足：使用量 {usage}、必要 inode {need}、利用可能は {avail} のみ。',
    'Ambos insuficientes: uso {usage}, se necesitan {need} inodos y solo hay {avail}.',
  ],
  '磁盘配额管的是「块」和「inode」两条线：块配额限制容量，inode 配额限制文件数量，两者必须一起设。': <String>[
    '磁碟配額管的是「區塊」和「inode」兩條線：區塊配額限制容量，inode 配額限制檔案數量，兩者必須一起設。',
    'Disk quotas cover two limits: blocks (capacity) and inodes (file count); set both together.',
    'ディスク配額はブロック（容量）と inode（ファイル数）の 2 軸です。必ず両方を設定します。',
    'Las cuotas cubren bloques (capacidad) e inodos (cantidad); configúralos juntos.',
  ],
  'ext4 的 inode 数量在 mkfs 时确定，默认每 16KB 数据一个 inode；小文件密集型业务（邮件、缓存、容器镜像层）应在建盘时用 -i 或 -N 调整。':
      <String>[
        'ext4 的 inode 數量在 mkfs 時確定，預設每 16KB 資料一個 inode；小檔案密集型業務（郵件、快取、容器映像層）應在建盤時用 -i 或 -N 調整。',
        'ext4 inode count is fixed at mkfs time, default one inode per 16KB; small-file workloads (mail, cache, container layers) should tune with -i or -N when creating the filesystem.',
        'ext4 の inode 数は mkfs 時に決まり、既定は 16KB あたり 1 個です。小ファイルが多い用途（メール、キャッシュ、コンテナレイヤー）は -i や -N で調整します。',
        'En ext4 la cantidad de inodos se fija en mkfs, 1 por 16KB; cargas de archivos pequeños (correo, caché, capas de contenedor) deben ajustar con -i o -N.',
      ],
  'xfs 的 inode 动态分配，配额通过 xfs_quota 管理，可用 project quota 按项目目录而非用户限制。': <String>[
    'xfs 的 inode 動態分配，配額透過 xfs_quota 管理，可用 project quota 依專案目錄而非使用者限制。',
    'XFS allocates inodes dynamically and manages quotas via xfs_quota; project quotas can limit by directory instead of user.',
    'XFS は inode を動的に割り当て、xfs_quota で配額を管理します。project quota でユーザーではなくディレクトリ単位に制限できます。',
    'XFS asigna inodos dinámicamente y gestiona cuotas con xfs_quota; project quota limita por directorio en lugar de usuario.',
  ],
  '预留比例用于快照（LVM/ZFS）、日志与临时文件；如果文件系统同时承载系统日志，预留至少 10%。': <String>[
    '預留比例用於快照（LVM/ZFS）、日誌與暫存檔；如果檔案系統同時承載系統日誌，預留至少 10%。',
    'Reserve covers snapshots (LVM/ZFS), logs and temp files; reserve at least 10% if the filesystem also hosts system logs.',
    '予約はスナップショット（LVM/ZFS）、ログ、一時ファイル用です。システムログも置く場合は 10% 以上を確保してください。',
    'La reserva cubre snapshots (LVM/ZFS), logs y archivos temporales; reserva al menos 10% si el sistema de archivos también guarda logs.',
  ],
  '配额只在挂载时启用 usrquota/grpquota 才生效，写入 /etc/fstab 后才可长期生效，remount 只是临时方案。':
      <String>[
        '配額只在掛載時啟用 usrquota/grpquota 才生效，寫入 /etc/fstab 後才可長期生效，remount 只是暫時方案。',
        'Quotas only work when mounted with usrquota/grpquota; persist them in /etc/fstab, since remount is temporary.',
        '配額は usrquota/grpquota 付きでマウントした場合のみ有効です。恒久化には /etc/fstab に書き、remount は一時的です。',
        'Las cuotas solo funcionan montadas con usrquota/grpquota; persístelas en /etc/fstab, ya que remount es temporal.',
      ],
  '排查「空间够但写不进去」时，同时看 df -h 与 df -i，再检查 repquota 里是否有单个用户触顶。': <String>[
    '排查「空間夠但寫不進去」時，同時看 df -h 與 df -i，再檢查 repquota 裡是否有單一使用者觸頂。',
    'When space seems available but writes fail, check both df -h and df -i, then inspect repquota for a user at the limit.',
    '容量はあるのに書き込めない場合は df -h と df -i を両方確認し、repquota で上限に達したユーザーを調べます。',
    'Si hay espacio pero fallan las escrituras, revisa df -h y df -i, y luego repquota para ver un usuario en el límite.',
  ],
  '用户数必须是大于 0 的整数': <String>[
    '使用者數必須是大於 0 的整數',
    'User count must be an integer greater than 0',
    'ユーザー数は 0 より大きい整数である必要があります',
    'El número de usuarios debe ser un entero mayor que 0',
  ],
  '单用户容量配额必须大于 0': <String>[
    '單一使用者容量配額必須大於 0',
    'Per-user capacity quota must be greater than 0',
    'ユーザーごとの容量配額は 0 より大きい必要があります',
    'La cuota de capacidad por usuario debe ser mayor que 0',
  ],
  '容量预留比例应在 0-90 之间': <String>[
    '容量預留比例應在 0-90 之間',
    'Capacity reserve should be between 0 and 90',
    '容量予約率は 0〜90 の範囲である必要があります',
    'La reserva de capacidad debe estar entre 0 y 90',
  ],
  '单用户文件数必须是大于 0 的整数': <String>[
    '單一使用者檔案數必須是大於 0 的整數',
    'Files per user must be an integer greater than 0',
    'ユーザーごとのファイル数は 0 より大きい整数である必要があります',
    'Los archivos por usuario deben ser un entero mayor que 0',
  ],
  '平均文件大小必须大于 0': <String>[
    '平均檔案大小必須大於 0',
    'Average file size must be greater than 0',
    '平均ファイルサイズは 0 より大きい必要があります',
    'El tamaño medio de archivo debe ser mayor que 0',
  ],
  '手动 inode 上限必须是大于 0 的整数': <String>[
    '手動 inode 上限必須是大於 0 的整數',
    'Manual inode limit must be an integer greater than 0',
    '手動 inode 上限は 0 より大きい整数である必要があります',
    'El límite manual de inodos debe ser un entero mayor que 0',
  ],
  '挂载点必须以 / 开头': <String>[
    '掛載點必須以 / 開頭',
    'Mount point must start with /',
    'マウントポイントは / で始まる必要があります',
    'El punto de montaje debe empezar por /',
  ],
  '设备路径必须以 / 开头': <String>[
    '裝置路徑必須以 / 開頭',
    'Device path must start with /',
    'デバイスパスは / で始まる必要があります',
    'La ruta del dispositivo debe empezar por /',
  ],
});

String _trim(double v) => v
    .toString()
    .replaceFirst(RegExp(r'\.0+$'), '')
    .replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');

class QuotaPlannerPage extends StatefulWidget {
  const QuotaPlannerPage({super.key});

  @override
  State<QuotaPlannerPage> createState() => _QuotaPlannerPageState();
}

class _QuotaPlannerPageState extends State<QuotaPlannerPage> {
  QuotaInput _input = kDefaultQuotaInput;
  final Map<String, TextEditingController> _ctrls =
      <String, TextEditingController>{
        'users': TextEditingController(text: '50'),
        'quota': TextEditingController(text: '20'),
        'reserve': TextEditingController(text: '10'),
        'files': TextEditingController(text: '20000'),
        'avg': TextEditingController(text: '512'),
        'inode': TextEditingController(text: '1000000'),
        'mount': TextEditingController(text: '/data'),
        'device': TextEditingController(text: '/dev/sdb1'),
      };

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _parse(String key) =>
      double.tryParse(_ctrls[key]!.text.trim()) ?? double.nan;

  void _update(VoidCallback fn) {
    setState(() {
      fn();
      _input = _input.copyWith(
        users: _parse('users'),
        quotaPerUserGB: _parse('quota'),
        reservePct: _parse('reserve'),
        filesPerUser: _parse('files'),
        avgFileSizeKB: _parse('avg'),
        inodeLimit: _parse('inode'),
        mountPoint: _ctrls['mount']!.text,
        device: _ctrls['device']!.text,
      );
    });
  }

  Widget _numField(String key, String label, String fieldKey) => SizedBox(
    width: 150,
    child: LabeledField(
      label: label,
      child: ToolField(
        fieldKey: Key(fieldKey),
        controller: _ctrls[key]!,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => _update(() {}),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final t = toolText(kQuotaPlannerLang);
    final errors = validateQuotaInput(_input);
    final plan = computeQuotaPlan(_input);
    final commands = buildQuotaCommands(_input, plan);
    final verdictText = switch (plan.verdict) {
      QuotaVerdict.ok => l.t('容量与 inode 都够用'),
      QuotaVerdict.capacity => l.t('容量先到顶'),
      QuotaVerdict.inode => l.t('inode 先到顶'),
      QuotaVerdict.both => l.t('容量与 inode 都不足'),
    };
    final avg = _trim(_input.avgFileSizeKB);
    final detail = switch (plan.verdict) {
      QuotaVerdict.ok => l.t('inode 暂时不是瓶颈，但仍建议定期用 df -i 观察。'),
      QuotaVerdict.capacity => l.tt(
        '按平均 {kb}KB/文件计算，预计占用 {usage}，超过配额总量 {total}。',
        <String, String>{
          'kb': avg,
          'usage': formatQuotaGB(plan.avgUsageGB),
          'total': formatQuotaGB(plan.quotaTotalGB),
        },
      ),
      QuotaVerdict.inode => l.tt(
        'inode 余量为负（{margin}），可补充单用户文件数或调大 inode 上限。',
        <String, String>{'margin': formatQuotaFileCount(plan.inodeMargin)},
      ),
      QuotaVerdict.both => l.tt(
        '容量与 inode 均不足：预计占用 {usage}，需要 inode {need}，可用仅 {avail}。',
        <String, String>{
          'usage': formatQuotaGB(plan.avgUsageGB),
          'need': formatQuotaFileCount(plan.requiredFiles),
          'avail': formatQuotaFileCount(plan.inodeAvailable),
        },
      ),
    };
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
                OtherSectionTitle(l.t('配额规划')),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: <Widget>[
                    SizedBox(
                      width: 110,
                      child: LabeledField(
                        label: l.t('文件系统'),
                        child: ToolDropdown<QuotaFs>(
                          value: _input.fs,
                          width: 110,
                          options: const <(String, QuotaFs)>[
                            ('ext4', QuotaFs.ext4),
                            ('xfs', QuotaFs.xfs),
                          ],
                          onChanged: (v) =>
                              _update(() => _input = _input.copyWith(fs: v)),
                        ),
                      ),
                    ),
                    _numField('users', l.t('用户数'), 'quota-users'),
                    _numField('quota', l.t('单用户容量配额（GB）'), 'quota-per-user'),
                    _numField('reserve', l.t('容量预留（%）'), 'quota-reserve'),
                    _numField('files', l.t('单用户文件数'), 'quota-files'),
                    _numField('avg', l.t('平均文件大小（KB）'), 'quota-avg'),
                    SizedBox(
                      width: 190,
                      child: LabeledField(
                        label: l.t('inode 上限'),
                        child: ToolChoiceBar<InodeMode>(
                          value: _input.inodeMode,
                          keyPrefix: 'quota-inode-mode',
                          options: <(InodeMode, String)>[
                            (InodeMode.auto, l.t('自动估算')),
                            (InodeMode.manual, l.t('手动填写')),
                          ],
                          onChanged: (v) => _update(
                            () => _input = _input.copyWith(inodeMode: v),
                          ),
                        ),
                      ),
                    ),
                    _numField('inode', 'inode', 'quota-inode-limit'),
                    SizedBox(
                      width: 190,
                      child: LabeledField(
                        label: l.t('目标挂载点'),
                        child: ToolField(
                          fieldKey: const Key('quota-mount'),
                          controller: _ctrls['mount']!,
                          onChanged: (_) => _update(() {}),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: LabeledField(
                        label: l.t('设备（生成 mkfs 命令用）'),
                        child: ToolField(
                          fieldKey: const Key('quota-device'),
                          controller: _ctrls['device']!,
                          onChanged: (_) => _update(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l.t(
                    '自动估算按 ext4 默认的每 16KB 数据 1 个 inode 折算；xfs 的 inode 是动态分配的，这里的数字仅用于对比「需要多少」与「大致能有多少」。',
                  ),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          if (errors.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            OpsNotice(
              message: '${l.t('参数有误')}\n${errors.map(l.t).join('\n')}',
              isError: true,
              lineKey: const Key('quota-errors'),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(
                  '${l.t('估算结果')} · ${_input.inodeMode == InodeMode.auto ? l.t('自动估算') : l.t('手动填写')}',
                ),
                OpsNotice(
                  message: '${l.t('结论')}：$verdictText',
                  isError: plan.verdict != QuotaVerdict.ok,
                  lineKey: const Key('quota-verdict'),
                ),
                const SizedBox(height: 10),
                OpsValueRow(
                  label: l.tt('需要的物理容量（含预留 {pct}%）', <String, String>{
                    'pct': _trim(_input.reservePct),
                  }),
                  value: formatQuotaGB(plan.neededPhysicalGB),
                  valueKey: const Key('quota-result-physical'),
                ),
                OpsValueRow(
                  label: l.t('配额总量'),
                  value:
                      '${formatQuotaGB(plan.quotaTotalGB)} · ${_trim(_input.users)} ${l.t('用户')} × ${_trim(_input.quotaPerUserGB)} GB',
                  valueKey: const Key('quota-result-total'),
                ),
                OpsValueRow(
                  label: l.t('预计文件总数'),
                  value: formatQuotaFileCount(plan.requiredFiles),
                  valueKey: const Key('quota-result-files'),
                ),
                OpsValueRow(
                  label: l.t('按平均大小占用'),
                  value: formatQuotaGB(plan.avgUsageGB),
                  valueKey: const Key('quota-result-usage'),
                ),
                OpsValueRow(
                  label: l.t('可用 inode（估算）'),
                  value: formatQuotaFileCount(plan.inodeAvailable),
                  valueKey: const Key('quota-result-inodes'),
                ),
                OpsValueRow(
                  label: l.t('inode 余量'),
                  value: formatQuotaFileCount(plan.inodeMargin),
                  valueKey: const Key('quota-result-margin'),
                ),
                const SizedBox(height: 8),
                Text(
                  l.t('容量与 inode 谁先到顶'),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.tt(
                    '按平均 {kb}KB/文件计算，容量侧最多容纳 {cap} 个文件（可用 inode {avail}）。',
                    <String, String>{
                      'kb': avg,
                      'cap': formatQuotaFileCount(plan.capacityFiles),
                      'avail': formatQuotaFileCount(plan.inodeAvailable),
                    },
                  ),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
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
                OtherSectionTitle('${l.t('配额设置命令')}（${_input.fs.name}）'),
                OpsCodeBlock(
                  text: commands,
                  copyLabel: l.t('复制命令'),
                  copiedLabel: l.t('已复制'),
                  textKey: const Key('quota-commands'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OtherSectionTitle(l.t('计算说明')),
                for (final line in const <String>[
                  '磁盘配额管的是「块」和「inode」两条线：块配额限制容量，inode 配额限制文件数量，两者必须一起设。',
                  'ext4 的 inode 数量在 mkfs 时确定，默认每 16KB 数据一个 inode；小文件密集型业务（邮件、缓存、容器镜像层）应在建盘时用 -i 或 -N 调整。',
                  'xfs 的 inode 动态分配，配额通过 xfs_quota 管理，可用 project quota 按项目目录而非用户限制。',
                  '预留比例用于快照（LVM/ZFS）、日志与临时文件；如果文件系统同时承载系统日志，预留至少 10%。',
                  '配额只在挂载时启用 usrquota/grpquota 才生效，写入 /etc/fstab 后才可长期生效，remount 只是临时方案。',
                  '排查「空间够但写不进去」时，同时看 df -h 与 df -i，再检查 repquota 里是否有单个用户触顶。',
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
