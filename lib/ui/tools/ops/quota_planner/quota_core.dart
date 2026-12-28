// 文件系统配额估算：按用户数、单用户容量/文件数配额与平均文件大小估算容量与 inode 缺口并生成配额命令。
enum QuotaFs { ext4, xfs }

enum InodeMode { auto, manual }

enum QuotaVerdict { ok, capacity, inode, both }

class QuotaInput {
  const QuotaInput({
    required this.fs,
    required this.users,
    required this.quotaPerUserGB,
    required this.reservePct,
    required this.filesPerUser,
    required this.avgFileSizeKB,
    required this.inodeMode,
    required this.inodeLimit,
    required this.mountPoint,
    required this.device,
  });

  final QuotaFs fs;
  final double users;
  final double quotaPerUserGB;
  final double reservePct;
  final double filesPerUser;
  final double avgFileSizeKB;
  final InodeMode inodeMode;
  final double inodeLimit;
  final String mountPoint;
  final String device;

  QuotaInput copyWith({
    QuotaFs? fs,
    double? users,
    double? quotaPerUserGB,
    double? reservePct,
    double? filesPerUser,
    double? avgFileSizeKB,
    InodeMode? inodeMode,
    double? inodeLimit,
    String? mountPoint,
    String? device,
  }) => QuotaInput(
    fs: fs ?? this.fs,
    users: users ?? this.users,
    quotaPerUserGB: quotaPerUserGB ?? this.quotaPerUserGB,
    reservePct: reservePct ?? this.reservePct,
    filesPerUser: filesPerUser ?? this.filesPerUser,
    avgFileSizeKB: avgFileSizeKB ?? this.avgFileSizeKB,
    inodeMode: inodeMode ?? this.inodeMode,
    inodeLimit: inodeLimit ?? this.inodeLimit,
    mountPoint: mountPoint ?? this.mountPoint,
    device: device ?? this.device,
  );
}

class QuotaPlan {
  const QuotaPlan({
    required this.quotaTotalGB,
    required this.neededPhysicalGB,
    required this.requiredFiles,
    required this.avgUsageGB,
    required this.inodeAvailable,
    required this.inodeMargin,
    required this.capacityFiles,
    required this.capacityEnough,
    required this.inodeEnough,
    required this.verdict,
  });

  final double quotaTotalGB;
  final double neededPhysicalGB;
  final double requiredFiles;
  final double avgUsageGB;
  final double inodeAvailable;
  final double inodeMargin;
  final double capacityFiles;
  final bool capacityEnough;
  final bool inodeEnough;
  final QuotaVerdict verdict;
}

const QuotaInput kDefaultQuotaInput = QuotaInput(
  fs: QuotaFs.ext4,
  users: 50,
  quotaPerUserGB: 20,
  reservePct: 10,
  filesPerUser: 20000,
  avgFileSizeKB: 512,
  inodeMode: InodeMode.auto,
  inodeLimit: 1000000,
  mountPoint: '/data',
  device: '/dev/sdb1',
);

/// ext4 默认每 16KB 数据 1 个 inode。
const double kExt4BytesPerInode = 16384;
const double _mb = 1024 * 1024;

/// 自动估算 inode 数：按所需物理容量 / 16KB（每 GB 约 65536 个 inode）。
double estimateQuotaInodes(double physicalGB) =>
    (physicalGB * 1024 * 1024 * 1024 / kExt4BytesPerInode).floorToDouble();

QuotaPlan computeQuotaPlan(QuotaInput input) {
  final quotaTotalGB = input.users * input.quotaPerUserGB;
  final neededPhysicalGB = quotaTotalGB * (1 + input.reservePct / 100);
  final requiredFiles = input.users * input.filesPerUser;
  final avgUsageGB = (requiredFiles * input.avgFileSizeKB) / _mb;
  final inodeAvailable = input.inodeMode == InodeMode.auto
      ? estimateQuotaInodes(neededPhysicalGB)
      : input.inodeLimit;
  final inodeMargin = inodeAvailable - requiredFiles;
  final capacityFiles = input.avgFileSizeKB > 0
      ? (quotaTotalGB * _mb / input.avgFileSizeKB).floorToDouble()
      : 0.0;
  final capacityEnough = avgUsageGB <= quotaTotalGB;
  final inodeEnough = requiredFiles <= inodeAvailable;
  var verdict = QuotaVerdict.ok;
  if (!capacityEnough && !inodeEnough) {
    verdict = QuotaVerdict.both;
  } else if (!capacityEnough) {
    verdict = QuotaVerdict.capacity;
  } else if (!inodeEnough) {
    verdict = QuotaVerdict.inode;
  }
  return QuotaPlan(
    quotaTotalGB: quotaTotalGB,
    neededPhysicalGB: neededPhysicalGB,
    requiredFiles: requiredFiles,
    avgUsageGB: avgUsageGB,
    inodeAvailable: inodeAvailable,
    inodeMargin: inodeMargin,
    capacityFiles: capacityFiles,
    capacityEnough: capacityEnough,
    inodeEnough: inodeEnough,
    verdict: verdict,
  );
}

bool _isFinite(double v) => !v.isNaN && !v.isInfinite;
bool _isInt(double v) => _isFinite(v) && v == v.roundToDouble();

List<String> validateQuotaInput(QuotaInput input) {
  final errors = <String>[];
  if (!_isInt(input.users) || input.users <= 0) errors.add('用户数必须是大于 0 的整数');
  if (!_isFinite(input.quotaPerUserGB) || input.quotaPerUserGB <= 0) {
    errors.add('单用户容量配额必须大于 0');
  }
  if (!_isFinite(input.reservePct) ||
      input.reservePct < 0 ||
      input.reservePct > 90) {
    errors.add('容量预留比例应在 0-90 之间');
  }
  if (!_isInt(input.filesPerUser) || input.filesPerUser <= 0) {
    errors.add('单用户文件数必须是大于 0 的整数');
  }
  if (!_isFinite(input.avgFileSizeKB) || input.avgFileSizeKB <= 0) {
    errors.add('平均文件大小必须大于 0');
  }
  if (input.inodeMode == InodeMode.manual &&
      (!_isInt(input.inodeLimit) || input.inodeLimit <= 0)) {
    errors.add('手动 inode 上限必须是大于 0 的整数');
  }
  final mp = input.mountPoint.trim();
  if (!mp.startsWith('/') || RegExp(r'\s').hasMatch(mp)) {
    errors.add('挂载点必须以 / 开头');
  }
  if (!input.device.trim().startsWith('/')) errors.add('设备路径必须以 / 开头');
  return errors;
}

String _trimNum(double v, [int digits = 2]) {
  final s = v.toStringAsFixed(digits);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

String formatQuotaGB(double gb) {
  if (gb >= 1024) return '${_trimNum(gb / 1024)} TB';
  return '${_trimNum(gb, 1)} GB';
}

String formatQuotaFileCount(double n) {
  if (n >= 1e8) return '${_trimNum(n / 1e8)} 亿';
  if (n >= 1e4) return '${_trimNum(n / 1e4)} 万';
  return '${n.round()}';
}

/// 建议的 ext4 -i 参数（每 inode 字节数），按平均文件大小的 1/8 估算并向下取 4KB 倍数。
int suggestedBytesPerInode(double avgFileSizeKB) {
  final raw = avgFileSizeKB * 1024 / 8;
  final rounded = (raw / 4096).floor() * 4096;
  return rounded.clamp(16384, 1048576).toInt();
}

String buildQuotaCommands(QuotaInput input, [QuotaPlan? plan]) {
  final p = plan ?? computeQuotaPlan(input);
  final mp = input.mountPoint.trim().isEmpty
      ? '/data'
      : input.mountPoint.trim();
  final dev = input.device.trim().isEmpty ? '/dev/sdb1' : input.device.trim();
  final softG = '${_trimNum(input.quotaPerUserGB)}G';
  final hardG = '${_trimNum(input.quotaPerUserGB * 1.1)}G';
  final softI = '${input.filesPerUser.round()}';
  final hardI = '${(input.filesPerUser * 1.1).round()}';

  if (input.fs == QuotaFs.xfs) {
    return <String>[
      '# 1. XFS 的 inode 动态分配，无需按 -i 预留',
      'mkfs.xfs -f $dev',
      '# 2. 挂载时启用用户与组配额（也可写进 /etc/fstab）',
      'mount -o remount,usrquota,grpquota $mp',
      '# 3. 首次启用需要初始化配额',
      "xfs_quota -x -c 'enable' $mp",
      '# 4. 给单个用户设置配额：容量软/硬限 + inode 软/硬限',
      "xfs_quota -x -c 'limit -u bsoft=$softG bhard=$hardG isoft=$softI ihard=$hardI <用户>' $mp",
      '# 5. 查看与核对',
      "xfs_quota -x -c 'report -uh' $mp",
      'df -h $mp && df -i $mp',
    ].join('\n');
  }

  final bytesPerInode = suggestedBytesPerInode(input.avgFileSizeKB);
  return <String>[
    '# 1. 容量规划参考（inode 密度按平均 ${_trimNum(input.avgFileSizeKB)}KB 文件给建议值，预计需要 inode ${p.inodeAvailable.toInt()} 个）',
    'mkfs.ext4 -i $bytesPerInode -I 256 $dev',
    '# 2. 挂载时启用用户与组配额（也可写进 /etc/fstab）',
    'mount -o remount,usrquota,grpquota $mp',
    'quotacheck -cum $mp && quotaon -vug $mp',
    '# 3. 给单个用户设置配额：块软限/硬限 + inode 软限/硬限',
    'setquota -u <用户> $softG $hardG $softI $hardI $mp',
    '# 4. 查看与核对',
    'repquota -a | grep $mp',
    'df -h $mp && df -i $mp',
  ].join('\n');
}
