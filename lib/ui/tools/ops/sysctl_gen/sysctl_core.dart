// Sysctl 参数生成器：内置常用内核参数与场景预设，生成 sysctl.d 配置与 sysctl -w 命令。
enum SysctlGroup { net, mem, fs, kernel, security }

class SysctlParam {
  const SysctlParam(this.key, this.group, this.desc, this.value);
  final String key;
  final SysctlGroup group;
  final String desc;
  final String value;
}

class SysctlPreset {
  const SysctlPreset(this.key, this.label, this.desc, this.params);
  final String key;
  final String label;
  final String desc;
  final Map<String, String> params;
}

const Map<SysctlGroup, String> kSysctlGroupLabels = <SysctlGroup, String>{
  SysctlGroup.net: '网络',
  SysctlGroup.mem: '内存',
  SysctlGroup.fs: '文件系统',
  SysctlGroup.kernel: '内核',
  SysctlGroup.security: '安全',
};

const List<SysctlGroup> kSysctlGroupOrder = <SysctlGroup>[
  SysctlGroup.net,
  SysctlGroup.mem,
  SysctlGroup.fs,
  SysctlGroup.kernel,
  SysctlGroup.security,
];

const List<SysctlParam> kSysctlParams = <SysctlParam>[
  SysctlParam(
    'net.core.somaxconn',
    SysctlGroup.net,
    '已完成三次握手的连接等待队列上限，高并发服务需调大',
    '4096',
  ),
  SysctlParam(
    'net.core.netdev_max_backlog',
    SysctlGroup.net,
    '网卡收包队列长度，万兆网卡与高 PPS 场景需调大',
    '16384',
  ),
  SysctlParam(
    'net.ipv4.tcp_max_syn_backlog',
    SysctlGroup.net,
    'SYN 半连接队列上限，抗 SYN Flood 与高并发建连',
    '8192',
  ),
  SysctlParam(
    'net.ipv4.ip_local_port_range',
    SysctlGroup.net,
    '客户端可用临时端口范围，作为反向代理或大量外连时扩大',
    '1024 65000',
  ),
  SysctlParam(
    'net.ipv4.tcp_tw_reuse',
    SysctlGroup.net,
    '允许复用 TIME_WAIT 连接，缓解主动关闭方端口耗尽',
    '1',
  ),
  SysctlParam(
    'net.ipv4.tcp_fin_timeout',
    SysctlGroup.net,
    'FIN_WAIT2 状态的超时秒数，默认 60',
    '30',
  ),
  SysctlParam(
    'net.ipv4.tcp_keepalive_time',
    SysctlGroup.net,
    '连接空闲多久后开始探活，默认 7200 秒',
    '600',
  ),
  SysctlParam(
    'net.ipv4.tcp_congestion_control',
    SysctlGroup.net,
    '拥塞控制算法，bbr 在高延迟丢包链路更稳（需模块支持）',
    'bbr',
  ),
  SysctlParam(
    'net.core.rmem_max',
    SysctlGroup.net,
    '单个 socket 接收缓冲区上限，大带宽长肥管道需要',
    '16777216',
  ),
  SysctlParam(
    'net.core.wmem_max',
    SysctlGroup.net,
    '单个 socket 发送缓冲区上限',
    '16777216',
  ),
  SysctlParam(
    'net.ipv4.tcp_rmem',
    SysctlGroup.net,
    'TCP 接收缓冲区 最小/默认/最大 三档取值',
    '4096 87380 16777216',
  ),
  SysctlParam(
    'net.ipv4.tcp_wmem',
    SysctlGroup.net,
    'TCP 发送缓冲区 最小/默认/最大 三档取值',
    '4096 65536 16777216',
  ),
  SysctlParam(
    'net.ipv4.ip_forward',
    SysctlGroup.net,
    '开启 IPv4 转发，做路由、NAT 网关、K8s 节点必须打开',
    '1',
  ),
  SysctlParam(
    'net.bridge.bridge-nf-call-iptables',
    SysctlGroup.net,
    '网桥流量交给 iptables 处理，K8s 与 Docker 网络必需（依赖 br_netfilter）',
    '1',
  ),
  SysctlParam(
    'vm.swappiness',
    SysctlGroup.mem,
    '交换分区使用倾向，数据库类服务建议 1，0 会禁用匿名页换出',
    '10',
  ),
  SysctlParam(
    'vm.overcommit_memory',
    SysctlGroup.mem,
    '内存分配策略，1 表示总是允许 overcommit（Redis 等场景常用）',
    '1',
  ),
  SysctlParam(
    'vm.max_map_count',
    SysctlGroup.mem,
    '单进程最大内存映射区域数，Elasticsearch、K8s 必需',
    '262144',
  ),
  SysctlParam('vm.dirty_ratio', SysctlGroup.mem, '脏页占内存上限比例，超过后写操作同步阻塞', '20'),
  SysctlParam(
    'vm.dirty_background_ratio',
    SysctlGroup.mem,
    '脏页占内存比例达到后触发后台回写',
    '10',
  ),
  SysctlParam('fs.file-max', SysctlGroup.fs, '系统全局文件句柄上限', '1048576'),
  SysctlParam(
    'fs.inotify.max_user_watches',
    SysctlGroup.fs,
    '单用户 inotify 监听数量上限，前端构建与日志采集常需调大',
    '524288',
  ),
  SysctlParam(
    'fs.inotify.max_user_instances',
    SysctlGroup.fs,
    '单用户 inotify 实例数上限',
    '1024',
  ),
  SysctlParam(
    'kernel.pid_max',
    SysctlGroup.kernel,
    '系统最大进程号，容器密集场景避免 PID 回绕',
    '4194304',
  ),
  SysctlParam(
    'kernel.panic',
    SysctlGroup.kernel,
    '内核 panic 后多少秒自动重启，0 表示不重启',
    '10',
  ),
  SysctlParam(
    'kernel.panic_on_oops',
    SysctlGroup.kernel,
    '发生 oops 时立即 panic，便于故障快速暴露',
    '1',
  ),
  SysctlParam(
    'net.ipv4.conf.all.rp_filter',
    SysctlGroup.security,
    '开启反向路径过滤，防止 IP 欺骗',
    '1',
  ),
  SysctlParam(
    'net.ipv4.conf.all.accept_redirects',
    SysctlGroup.security,
    '拒绝接收 ICMP 重定向，防止路由被篡改',
    '0',
  ),
  SysctlParam(
    'net.ipv4.conf.all.send_redirects',
    SysctlGroup.security,
    '禁止发送 ICMP 重定向',
    '0',
  ),
  SysctlParam(
    'net.ipv4.conf.default.accept_source_route',
    SysctlGroup.security,
    '拒绝源路由数据包',
    '0',
  ),
  SysctlParam(
    'net.ipv4.icmp_echo_ignore_broadcasts',
    SysctlGroup.security,
    '忽略广播 ICMP 请求，防 Smurf 放大',
    '1',
  ),
  SysctlParam(
    'net.ipv4.tcp_syncookies',
    SysctlGroup.security,
    '开启 SYN Cookie，缓解 SYN Flood',
    '1',
  ),
  SysctlParam(
    'kernel.dmesg_restrict',
    SysctlGroup.security,
    '仅 root 可读取内核日志',
    '1',
  ),
  SysctlParam(
    'kernel.kptr_restrict',
    SysctlGroup.security,
    '隐藏内核指针地址，降低内核漏洞利用面',
    '2',
  ),
];

const List<SysctlPreset> kSysctlPresets = <SysctlPreset>[
  SysctlPreset('basic', '基础通用', '所有服务器都建议复核的一组参数', <String, String>{
    'fs.file-max': '1048576',
    'net.core.somaxconn': '4096',
    'net.ipv4.tcp_tw_reuse': '1',
    'vm.swappiness': '10',
    'vm.dirty_ratio': '20',
    'vm.dirty_background_ratio': '10',
    'kernel.pid_max': '4194304',
    'kernel.panic': '10',
  }),
  SysctlPreset('web', '高并发 Web', 'Nginx / 网关，抗大量短连接', <String, String>{
    'net.core.somaxconn': '8192',
    'net.core.netdev_max_backlog': '16384',
    'net.ipv4.tcp_max_syn_backlog': '8192',
    'net.ipv4.ip_local_port_range': '1024 65000',
    'net.ipv4.tcp_tw_reuse': '1',
    'net.ipv4.tcp_fin_timeout': '30',
    'net.ipv4.tcp_keepalive_time': '600',
    'net.core.rmem_max': '16777216',
    'net.core.wmem_max': '16777216',
    'net.ipv4.tcp_rmem': '4096 87380 16777216',
    'net.ipv4.tcp_wmem': '4096 65536 16777216',
    'fs.file-max': '1048576',
  }),
  SysctlPreset('db', '数据库服务器', 'MySQL / PostgreSQL / Redis', <String, String>{
    'vm.swappiness': '1',
    'vm.overcommit_memory': '1',
    'vm.max_map_count': '262144',
    'vm.dirty_ratio': '20',
    'vm.dirty_background_ratio': '10',
    'net.core.somaxconn': '8192',
    'net.ipv4.tcp_tw_reuse': '1',
    'fs.file-max': '1048576',
  }),
  SysctlPreset('k8s', 'K8s 节点', '需要转发与 br_netfilter', <String, String>{
    'net.ipv4.ip_forward': '1',
    'net.bridge.bridge-nf-call-iptables': '1',
    'vm.max_map_count': '262144',
    'net.core.somaxconn': '4096',
    'vm.swappiness': '10',
    'net.core.netdev_max_backlog': '16384',
  }),
  SysctlPreset('security', '安全加固', '关闭重定向、开启反向路径过滤', <String, String>{
    'net.ipv4.conf.all.rp_filter': '1',
    'net.ipv4.conf.all.accept_redirects': '0',
    'net.ipv4.conf.all.send_redirects': '0',
    'net.ipv4.conf.default.accept_source_route': '0',
    'net.ipv4.icmp_echo_ignore_broadcasts': '1',
    'net.ipv4.tcp_syncookies': '1',
    'kernel.dmesg_restrict': '1',
  }),
];

final Map<String, SysctlParam> kSysctlParamMap = <String, SysctlParam>{
  for (final p in kSysctlParams) p.key: p,
};

/// 追加预设建议值（不取消已有选择）。
Map<String, String> applySysctlPreset(
  Map<String, String> selected,
  SysctlPreset preset,
) => <String, String>{...selected, ...preset.params};

/// 校验参数值，返回错误文案或 null。
String? validateSysctlValue(String key, String value) {
  final v = value.trim();
  if (v.isEmpty) return '$key 的值不能为空';
  if (value.contains('\n') || value.contains('\r')) return '$key 的值不能包含换行';
  if (key == 'net.ipv4.ip_local_port_range') {
    final parts = v.split(RegExp(r'\s+'));
    if (parts.length != 2 ||
        !parts.every((x) => RegExp(r'^\d+$').hasMatch(x))) {
      return '端口范围格式应为 "start end"';
    }
    final a = int.parse(parts[0]);
    final b = int.parse(parts[1]);
    if (a < 1 || b > 65535 || a >= b) {
      return '端口范围需满足 1 <= start < end <= 65535';
    }
  }
  return null;
}

String buildSysctlConfig(Map<String, String> selected) {
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList();
  final lines = <String>[
    '# /etc/sysctl.d/99-tuning.conf',
    '# 生效: sysctl --system',
  ];
  if (keys.isEmpty) {
    lines.add('# 尚未选择任何参数');
    return lines.join('\n');
  }
  for (final group in kSysctlGroupOrder) {
    final groupKeys =
        keys.where((k) => kSysctlParamMap[k]!.group == group).toList()..sort();
    if (groupKeys.isEmpty) continue;
    lines.add('');
    lines.add('# ${kSysctlGroupLabels[group]}');
    for (final k in groupKeys) {
      lines.add('$k = ${selected[k]!.trim()}');
    }
  }
  return lines.join('\n');
}

String _jsonQuote(String s) {
  final escaped = s
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\t', r'\t');
  return '"$escaped"';
}

String buildSysctlCommand(Map<String, String> selected) {
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList()
    ..sort();
  if (keys.isEmpty) return 'sysctl -w';
  final args = keys
      .map((k) => '$k=${_jsonQuote(selected[k]!.trim())}')
      .join(' ');
  return 'sysctl -w $args';
}

List<String> validateSysctlSelection(Map<String, String> selected) {
  final errors = <String>[];
  final keys = selected.keys.where(kSysctlParamMap.containsKey).toList()
    ..sort();
  for (final k in keys) {
    final err = validateSysctlValue(k, selected[k]!);
    if (err != null) errors.add(err);
  }
  return errors;
}
