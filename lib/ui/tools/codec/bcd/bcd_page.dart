import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../codec_workbench.dart';
import '../bcd_codec.dart';
import 'bcd_lang.dart';

/// BCD 码页：十进制数字与六种二进制码型互转。
class BcdPage extends StatelessWidget {
  const BcdPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = toolText(kBcdLang);
    return CodecToolPage(
      title: text.name,
      subtitle: text.tagline,
      child: CodecWorkbench<BcdType>(
        forward: (input, type) => encodeBcd(input, type ?? BcdType.b8421),
        backward: (input, type) => decodeBcd(input, type ?? BcdType.b8421),
        optionValues: BcdType.values,
        optionText: (type) => type.label,
        initialOption: BcdType.b8421,
      ),
    );
  }
}
