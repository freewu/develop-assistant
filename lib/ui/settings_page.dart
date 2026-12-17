import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_version.dart';
import '../l10n/app_i18n.dart';
import '../l10n/app_language.dart';
import '../services/command_store.dart';
import '../services/tray_service.dart';
import '../state/app_appearance.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'widgets/app_select.dart';
import 'widgets/settings_card.dart';

/// 仓库地址，设置页「关于」里展示与复制。
const String kRepositoryUrl = 'https://github.com/freewu/develop-assistant';

/// 「设置」页：主题模式（跟随系统 / 浅色 / 深色）与界面语言。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(),
                const SizedBox(height: 14),
                SettingsCard(
                  icon: Icons.palette_outlined,
                  title: t.settingsAppearance,
                  child: Row(
                    children: [
                      for (final mode in AppThemeMode.values) ...[
                        if (mode != AppThemeMode.values.first)
                          const SizedBox(width: 8),
                        Expanded(
                          child: _ModeTile(
                            mode: mode,
                            selected: controller.themeMode == mode,
                            onTap: () => controller.setThemeMode(mode),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SettingsCard(
                  icon: Icons.translate_rounded,
                  title: t.settingsLanguage,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppSelect<AppLanguage>(
                        key: const Key('settings-language'),
                        value: controller.language,
                        items: AppLanguage.values,
                        labelOf: (language) =>
                            '${language.nativeLabel} · ${language.englishLabel}',
                        onChanged: controller.setLanguage,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.settingsLanguageHint,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (TrayService.isSupported) ...[
                  SettingsCard(
                    icon: Icons.desktop_windows_outlined,
                    title: t.settingsWindow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SwitchRow(
                          switchKey: const Key('settings-minimize-to-tray'),
                          label: t.settingsTrayMinimize,
                          value: controller.minimizeToTray,
                          onChanged: controller.setMinimizeToTray,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.settingsTrayHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const CommandDataSetting(),
                const SizedBox(height: 12),
                SettingsCard(
                  icon: Icons.info_outline_rounded,
                  title: t.settingsAbout,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t.aboutDescription,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(label: t.aboutVersion, value: kAppVersion),
                      const SizedBox(height: 6),
                      _InfoRow(label: t.aboutRepo, value: kRepositoryUrl),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              const ClipboardData(text: kRepositoryUrl),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t.aboutLinkCopied)),
                            );
                          },
                          icon: const Icon(Icons.link_rounded, size: 16),
                          label: Text(t.aboutRepoAction),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            textStyle: TextStyle(
                              fontSize: 12,
                              fontFamily: appTextFontFamily(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t.settingsFootnote,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.settings_rounded, size: 19, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          t.settingsTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            t.settingsSubtitle,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

/// 「命令数据」卡片：展示内置速查库的规模与生成信息，不做任何修改。
///
/// 数据库是构建期生成的只读资产（`assets/db/commands.db`），所以这里只读元信息。
class CommandDataSetting extends StatefulWidget {
  const CommandDataSetting({super.key});

  @override
  State<CommandDataSetting> createState() => _CommandDataSettingState();
}

class _CommandDataSettingState extends State<CommandDataSetting>
    with AppAppearanceAware {
  late final Future<CommandStore> _store = CommandStore.instance();

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      icon: Icons.storage_rounded,
      title: ct.settingsCard,
      child: FutureBuilder<CommandStore>(
        future: _store,
        builder: (context, snapshot) {
          final store = snapshot.data;
          final meta = store?.meta;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ct.settingsCardHint,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: ct.title,
                value: meta == null
                    ? '-'
                    : ct.overview(meta.totalSheets, meta.totalCommands),
              ),
              const SizedBox(height: 6),
              _InfoRow(label: ct.updated, value: meta?.generatedAt ?? '-'),
            ],
          );
        },
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (mode) {
      AppThemeMode.system => (Icons.brightness_auto_rounded, t.themeSystem),
      AppThemeMode.light => (Icons.light_mode_rounded, t.themeLight),
      AppThemeMode.dark => (Icons.dark_mode_rounded, t.themeDark),
    };
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: Key('settings-theme-${mode.code}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.55)
                  : AppColors.outline,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 一个「标签 + 开关」的行，用在设置卡片里。
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.switchKey,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
          ),
        ),
        Switch(
          key: switchKey,
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.onPrimary,
          activeTrackColor: AppColors.primary,
          inactiveThumbColor: AppColors.textSecondary,
          inactiveTrackColor: AppColors.surfaceHigh,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}
