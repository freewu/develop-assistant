import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../tool_info.dart';
import 'dns_record_check_lang.dart';
import 'dns_record_check_page.dart';

Widget _builder(BuildContext context) => const DnsRecordCheckPage();

ToolInfo get dnsRecordCheckTool => ToolInfo(
  id: 'dns_record_check',
  category: ToolCategory.network,
  lang: kDnsRecordCheckLang,
  icon: Icons.dns_rounded,
  color: AppColors.primary,
  builder: _builder,
);
