import 'codec/base58/defined.dart';
import 'codec/base64/defined.dart';
import 'codec/basic_auth/defined.dart';
import 'codec/base_x/defined.dart';
import 'codec/bcd/defined.dart';
import 'codec/gzip/defined.dart';
import 'codec/jwt/defined.dart';
import 'codec/morse/defined.dart';
import 'codec/punycode/defined.dart';
import 'codec/unicode/defined.dart';
import 'codec/url/defined.dart';
import 'codec/uuencode/defined.dart';
import 'codec/xxencode/defined.dart';
import 'crypto/aes/defined.dart';
import 'crypto/blowfish/defined.dart';
import 'crypto/chacha20/defined.dart';
import 'crypto/des/defined.dart';
import 'crypto/rc2/defined.dart';
import 'crypto/rabbit/defined.dart';
import 'crypto/rc4/defined.dart';
import 'crypto/rsa/defined.dart';
import 'crypto/sm2/defined.dart';
import 'crypto/sm9/defined.dart';
import 'crypto/zuc/defined.dart';
import 'crypto/rc5/defined.dart';
import 'crypto/rc6/defined.dart';
import 'crypto/sm4/defined.dart';
import 'crypto/tea/defined.dart';
import 'crypto/xxtea/defined.dart';
import 'crypto/xtea/defined.dart';
import 'crypto/triple_des/defined.dart';
import 'crypto/caesar/defined.dart';
import 'crypto/cisco_type7/defined.dart';
import 'crypto/hill/defined.dart';
import 'crypto/rail_fence/defined.dart';
import 'crypto/vigenere/defined.dart';
import 'formatter/json_formatter/defined.dart';
import 'formatter/json5_formatter/defined.dart';
import 'formatter/js_formatter/defined.dart';
import 'formatter/sql_formatter/defined.dart';
import 'formatter/xml_formatter/defined.dart';
import 'formatter/html_formatter/defined.dart';
import 'formatter/svg_formatter/defined.dart';
import 'generator/cron_rules/defined.dart';
import 'generator/gitignore_generator/defined.dart';
import 'generator/htpasswd_generator/defined.dart';
import 'generator/fail2ban_gen/defined.dart';
import 'generator/firewall_gen/defined.dart';
import 'generator/iptables_rules/defined.dart';
import 'generator/nginx_config/defined.dart';
import 'generator/mock_data/defined.dart';
import 'generator/sudoers_gen/defined.dart';
import 'generator/password_generator/defined.dart';
import 'generator/robots_txt_generator/defined.dart';
import 'generator/tc_rules/defined.dart';
import 'network/acl_tool/defined.dart';
import 'network/as_check/defined.dart';
import 'network/bdp_calc/defined.dart';
import 'network/cidr_calc/defined.dart';
import 'network/cidr_overlap/defined.dart';
import 'network/cidr_visualizer/defined.dart';
import 'network/dhcp_pool/defined.dart';
import 'network/dns_record_check/defined.dart';
import 'network/ip_check/defined.dart';
import 'network/ip_protocol/defined.dart';
import 'network/ip_sort/defined.dart';
import 'network/ip_subnet_calc/defined.dart';
import 'network/ipam/defined.dart';
import 'network/ipv6_subnet/defined.dart';
import 'network/mac_tool/defined.dart';
import 'network/mask_batch/defined.dart';
import 'network/mask_binary/defined.dart';
import 'network/mask_numberline/defined.dart';
import 'network/mtu_fragment/defined.dart';
import 'network/packet_header/defined.dart';
import 'network/port_duplex/defined.dart';
import 'network/route_draw/defined.dart';
import 'network/route_priority/defined.dart';
import 'network/route_sum/defined.dart';
import 'network/subnet_bits/defined.dart';
import 'network/subnet_cheat_sheet/defined.dart';
import 'network/subnet_tool/defined.dart';
import 'network/vlan_check/defined.dart';
import 'network/vlan_planner/defined.dart';
import 'network/vlan_visualizer/defined.dart';
import 'network/vlsm_calc/defined.dart';
import 'network/wildcard_mask/defined.dart';
import 'ops/config_generator/defined.dart';
import 'ops/dmesg_filter/defined.dart';
import 'ops/fstab_gen/defined.dart';
import 'ops/lsblk_parser/defined.dart';
import 'ops/quota_planner/defined.dart';
import 'ops/ssh_key_gen/defined.dart';
import 'ops/auditd_rules_generator/defined.dart';
import 'ops/bond_bridge_vlan_generator/defined.dart';
import 'ops/docker_daemon_json_generator/defined.dart';
import 'ops/netplan_static_ip_generator/defined.dart';
import 'ops/port_planning_generator/defined.dart';
import 'ops/prometheus_storage_calc/defined.dart';
import 'ops/server_concurrency_calc/defined.dart';
import 'ops/ss_netstat_parser/defined.dart';
import 'ops/sshd_gen/defined.dart';
import 'ops/swap_ulimit_planner/defined.dart';
import 'ops/sysctl_gen/defined.dart';
import 'ops/systemd_gen/defined.dart';
import 'ops/tls_security_config_generator/defined.dart';
import 'other/chmod/defined.dart';
import 'other/config_convert/defined.dart';
import 'other/color_convert/defined.dart';
import 'other/css_colors/defined.dart';
import 'other/disk_watermark/defined.dart';
import 'other/jsonl_convert/defined.dart';
import 'other/backup_window_calc/defined.dart';
import 'other/disk_iops_calc/defined.dart';
import 'other/k8s_resource_calc/defined.dart';
import 'other/log_capacity_calc/defined.dart';
import 'other/lvm_calc/defined.dart';
import 'other/number_convert/defined.dart';
import 'other/nvr_calc/defined.dart';
import 'other/pomodoro/defined.dart';
import 'other/raid_calc/defined.dart';
import 'other/regex_tester/defined.dart';
import 'other/timestamp_convert/defined.dart';
import 'other/umask_calc/defined.dart';
import 'other/websocket_debug/defined.dart';
import 'hash/hash_value/defined.dart';
import 'hash/hmac_hash/defined.dart';
import 'hash/keccak_hash/defined.dart';
import 'hash/sha3_hash/defined.dart';
import 'value/bcc_check/defined.dart';
import 'value/bcrypt_calc/defined.dart';
import 'value/cmac_calc/defined.dart';
import 'value/complement_calc/defined.dart';
import 'value/crc_check/defined.dart';
import 'value/hkdf_calc/defined.dart';
import 'value/kmac_calc/defined.dart';
import 'value/lrc_check/defined.dart';
import 'value/pbkdf2_calc/defined.dart';
import 'value/ppi_calc/defined.dart';
import 'value/scrypt_calc/defined.dart';
import 'tool_info.dart';

export 'tool_info.dart';

/// 全部内置工具，顺序即工具页展示顺序。
///
/// 每项元数据都在各自目录的 `defined.dart` 里声明，这里只负责汇总。
/// 工程计算类工具已整体移除，正在按 magic-tools 的分类逐步迁入开发者工具
/// （加解密、编解码……），迁入一个就在下面追加一行。
///
/// 用 getter 而不是 `final` 变量：卡片配色取自 [AppColors]，而顶层 `final`
/// 只在首次访问时求值，切到浅色主题后颜色就会停在旧配色上。
List<ToolInfo> get kTools => List<ToolInfo>.unmodifiable(<ToolInfo>[
  // 编解码
  base64Tool,
  base58Tool,
  baseXTool,
  urlTool,
  unicodeTool,
  morseTool,
  bcdTool,
  punycodeTool,
  xxencodeTool,
  uuencodeTool,
  basicAuthTool,
  gzipTool,
  jwtTool,
  // 加解密
  aesTool,
  desTool,
  tripleDesTool,
  rc2Tool,
  blowfishTool,
  rc4Tool,
  chacha20Tool,
  caesarTool,
  vigenereTool,
  railFenceTool,
  hillTool,
  ciscoType7Tool,
  teaTool,
  xteaTool,
  xxteaTool,
  rc5Tool,
  rc6Tool,
  sm4Tool,
  rabbitTool,
  rsaTool,
  sm2Tool,
  zucTool,
  sm9Tool,
  // 格式化
  jsonFormatterTool,
  json5FormatterTool,
  jsFormatterTool,
  sqlFormatterTool,
  xmlFormatterTool,
  htmlFormatterTool,
  svgFormatterTool,
  // 生成器
  mockDataTool,
  cronRulesTool,
  gitignoreGeneratorTool,
  htpasswdGeneratorTool,
  passwordGeneratorTool,
  robotsTxtGeneratorTool,
  iptablesRulesTool,
  tcRulesTool,
  nginxConfigTool,
  firewallGenTool,
  fail2banGenTool,
  sudoersGenTool,
  // 哈希
  hashValueTool,
  sha3HashTool,
  keccakHashTool,
  hmacHashTool,
  // 值计算
  complementCalcTool,
  bccCheckTool,
  lrcCheckTool,
  crcCheckTool,
  ppiCalcTool,
  pbkdf2CalcTool,
  scryptCalcTool,
  hkdfCalcTool,
  bcryptCalcTool,
  cmacCalcTool,
  kmacCalcTool,
  // 运维工具
  fstabGenTool,
  sysctlGenTool,
  systemdGenTool,
  quotaPlannerTool,
  dmesgFilterTool,
  lsblkParserTool,
  sshdGenTool,
  configGeneratorTool,
  sshKeyGenTool,
  ssNetstatParserTool,
  bondBridgeVlanGeneratorTool,
  netplanStaticIpGeneratorTool,
  prometheusStorageCalcTool,
  auditdRulesGeneratorTool,
  dockerDaemonJsonGeneratorTool,
  swapUlimitPlannerTool,
  serverConcurrencyCalcTool,
  portPlanningGeneratorTool,
  tlsSecurityConfigGeneratorTool,
  // 其他
  configConvertTool,
  jsonlConvertTool,
  chmodTool,
  nvrCalcTool,
  raidCalcTool,
  regexTesterTool,
  wsDebugTool,
  cssColorsTool,
  pomodoroTool,
  timestampConvertTool,
  colorConvertTool,
  numberConvertTool,
  diskWatermarkTool,
  lvmCalcTool,
  umaskCalcTool,
  k8sResourceCalcTool,
  logCapacityCalcTool,
  backupWindowCalcTool,
  diskIopsCalcTool,
  // 网络
  aclTool,
  asCheckTool,
  bdpCalcTool,
  cidrCalcTool,
  cidrOverlapTool,
  cidrVisualizerTool,
  dhcpPoolTool,
  dnsRecordCheckTool,
  ipCheckTool,
  ipProtocolTool,
  ipSortTool,
  ipSubnetCalcTool,
  ipamTool,
  ipv6SubnetTool,
  macTool,
  maskBatchTool,
  maskBinaryTool,
  maskNumberlineTool,
  mtuFragmentTool,
  packetHeaderTool,
  portDuplexTool,
  routeDrawTool,
  routePriorityTool,
  routeSumTool,
  subnetBitsTool,
  subnetCheatSheetTool,
  subnetTool,
  vlanCheckTool,
  vlanPlannerTool,
  vlanVisualizerTool,
  vlsmCalcTool,
  wildcardMaskTool,
]);

/// 当前界面语言下应该展示的工具。
List<ToolInfo> get visibleTools =>
    List<ToolInfo>.unmodifiable(kTools.where((tool) => tool.isAvailable));

/// 按 id 查找当前语言下可见的工具，找不到返回 null。
ToolInfo? toolById(String id) {
  for (final tool in visibleTools) {
    if (tool.id == id) return tool;
  }
  return null;
}
