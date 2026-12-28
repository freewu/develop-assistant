import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 生成器类运维工具的轻量文案表：以中文原文为 key，映射
/// `[繁中, English, 日本語, Español]`，缺省时回落中文。
class OpsL10n {
  const OpsL10n(this._map);

  final Map<String, List<String>> _map;

  String t(String zh) {
    final row = _map[zh];
    if (row == null) return zh;
    final i = switch (appLanguage) {
      AppLanguage.zhHans => -1,
      AppLanguage.zhHant => 0,
      AppLanguage.en => 1,
      AppLanguage.ja => 2,
      AppLanguage.es => 3,
    };
    if (i < 0) return zh;
    final s = row[i];
    return s.isEmpty ? zh : s;
  }

  String tt(String zh, Map<String, String> vars) {
    var s = t(zh);
    for (final e in vars.entries) {
      s = s.replaceAll('{${e.key}}', e.value);
    }
    return s;
  }
}
