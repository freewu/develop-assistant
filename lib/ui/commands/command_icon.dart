import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// lucide 图标名 → Material 图标。
///
/// 数据源（tool.geek.cab）每部速查都用 lucide 图标，这里挑语义最接近的
/// Material 图标；没收录的回落成终端图标，保证卡片永远有图。
IconData commandIcon(String name) => switch (name) {
  'workflow' => Icons.account_tree_rounded,
  'webhook' => Icons.webhook_rounded,
  'waves' => Icons.waves_rounded,
  'warehouse' => Icons.warehouse_rounded,
  'trending-up' => Icons.trending_up_rounded,
  'tower-control' => Icons.cell_tower_rounded,
  'thermometer' => Icons.thermostat_rounded,
  'table-properties' => Icons.table_rows_rounded,
  'table' => Icons.table_chart_rounded,
  'star' => Icons.star_rounded,
  'square-terminal' => Icons.terminal_rounded,
  'square-split-horizontal' => Icons.vertical_split_rounded,
  'square-pen' => Icons.edit_note_rounded,
  'square-code' => Icons.code_rounded,
  'square-activity' => Icons.monitor_heart_rounded,
  'split' => Icons.call_split_rounded,
  'signal' => Icons.signal_cellular_alt_rounded,
  'smartphone' => Icons.smartphone_rounded,
  'ship' || 'sailboat' => Icons.sailing_rounded,
  'share2' => Icons.share_rounded,
  'server' || 'server-cog' => Icons.dns_rounded,
  'send' => Icons.send_rounded,
  'search-code' => Icons.manage_search_rounded,
  'scroll-text' => Icons.description_rounded,
  'rss' => Icons.rss_feed_rounded,
  'router' => Icons.router_rounded,
  'replace-all' => Icons.swap_horiz_rounded,
  'refresh-cw' => Icons.sync_rounded,
  'radar' => Icons.radar_rounded,
  'plug' => Icons.power_rounded,
  'panels-top-left' => Icons.dashboard_rounded,
  'package-open' || 'box' || 'container' => Icons.inventory_2_rounded,
  'orbit' || 'gitlab' => Icons.hub_rounded,
  'monitor-cog' => Icons.desktop_windows_rounded,
  'monitor' => Icons.monitor_rounded,
  'microchip' => Icons.memory_rounded,
  'messages-square' => Icons.forum_rounded,
  'message-square' => Icons.chat_bubble_outline_rounded,
  'list-tree' => Icons.account_tree_rounded,
  'list-filter' => Icons.filter_list_rounded,
  'leaf' => Icons.eco_rounded,
  'layers' || 'layers3' => Icons.layers_rounded,
  'key-square' || 'key-round' => Icons.key_rounded,
  'inbox' => Icons.inbox_rounded,
  'hexagon' => Icons.hexagon_rounded,
  'hard-drive-download' => Icons.download_rounded,
  'git-merge' => Icons.merge_rounded,
  'git-compare' => Icons.compare_arrows_rounded,
  'gavel' => Icons.gavel_rounded,
  'folders' => Icons.folder_copy_rounded,
  'folder-tree' => Icons.folder_open_rounded,
  'folder-sync' => Icons.folder_shared_rounded,
  'folder-search' => Icons.folder_rounded,
  'fingerprint' => Icons.fingerprint_rounded,
  'filter' => Icons.filter_alt_rounded,
  'file-type2' => Icons.text_snippet_rounded,
  'file-search' => Icons.find_in_page_rounded,
  'file-lock2' => Icons.lock_rounded,
  'file-json2' || 'brackets' => Icons.data_object_rounded,
  'fan' => Icons.air_rounded,
  'disc' => Icons.album_rounded,
  'database-zap' => Icons.bolt_rounded,
  'database-backup' => Icons.backup_rounded,
  'database' || 'cylinder' => Icons.storage_rounded,
  'cuboid' => Icons.view_in_ar_rounded,
  'crosshair' => Icons.my_location_rounded,
  'cpu' || 'circuit-board' => Icons.developer_board_rounded,
  'columns3' => Icons.view_column_rounded,
  'cloud' => Icons.cloud_rounded,
  'circle-gauge' => Icons.speed_rounded,
  'circle-dot' => Icons.adjust_rounded,
  'chart-spline' => Icons.show_chart_rounded,
  'chart-line' => Icons.timeline_rounded,
  'chart-no-axes-column' ||
  'chart-column' ||
  'chart-column-big' => Icons.bar_chart_rounded,
  'boxes' => Icons.widgets_rounded,
  'bot' => Icons.smart_toy_rounded,
  'badge-check' => Icons.verified_rounded,
  'app-window' => Icons.web_asset_rounded,
  'anchor' => Icons.anchor_rounded,
  _ => Icons.terminal_rounded,
};

/// 领域配色：按数据源里的领域顺序循环取用强调色。
///
/// 与工具卡片一样在 build 时取色（[AppColors] 会跟着主题切换），
/// 因此这里用函数而不是顶层常量。
Color commandCategoryColor(String categoryKey) {
  const order = <String>[
    'system',
    'text',
    'netdiag',
    'benchmark',
    'container',
    'gateway',
    'database',
    'mq',
    'storage',
    'observability',
    'cicd',
    'security',
    'virt',
  ];
  final index = order.indexOf(categoryKey);
  final accents = AppColors.accents;
  return accents[(index < 0 ? order.length : index) % accents.length];
}
