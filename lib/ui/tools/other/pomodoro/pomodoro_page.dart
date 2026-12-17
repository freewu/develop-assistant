import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../other_common.dart';
import 'pomodoro_controller.dart';
import 'pomodoro_core.dart';
import 'pomodoro_lang.dart';
import 'pomodoro_strings.dart';

/// 会话内记住的「默认设置」（点保存为默认设置后，新打开的页面沿用）。
PomodoroOptions _savedDefaults = kPomodoroDefaults;

/// 番茄时钟页：三阶段计时、全屏大屏、提示音与页面提醒、配色设置。
class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key, this.nowMs});

  /// 测试可注入时钟；默认取系统时间。
  final PomodoroNow? nowMs;

  /// 测试用：重置会话内保存的默认设置。
  static void resetSavedDefaults() {
    _savedDefaults = kPomodoroDefaults;
  }

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  late final PomodoroController _controller;
  late final TextEditingController _workCtrl;
  late final TextEditingController _shortCtrl;
  late final TextEditingController _longCtrl;
  late final TextEditingController _roundsCtrl;
  late final TextEditingController _repeatCtrl;

  @override
  void initState() {
    super.initState();
    final initial = _savedDefaults;
    _controller = PomodoroController(
      initialOptions: initial,
      nowMs: widget.nowMs,
      onPhaseFinished: _onPhaseFinished,
    );
    _workCtrl = TextEditingController(text: '${initial.workMinutes}');
    _shortCtrl = TextEditingController(text: '${initial.shortMinutes}');
    _longCtrl = TextEditingController(text: '${initial.longMinutes}');
    _roundsCtrl = TextEditingController(text: '${initial.roundsBeforeLong}');
    _repeatCtrl = TextEditingController(text: '${initial.repeatCount}');
  }

  @override
  void dispose() {
    _controller.dispose();
    _workCtrl.dispose();
    _shortCtrl.dispose();
    _longCtrl.dispose();
    _roundsCtrl.dispose();
    _repeatCtrl.dispose();
    super.dispose();
  }

  void _onPhaseFinished(PomodoroFinishEvent event) {
    if (!mounted) return;
    final options = _controller.options;
    if (options.soundEnabled) {
      unawaited(_playAlert(options.repeatCount));
    }
    if (!options.notify) return;
    final s = pomodoroS;
    final detail = switch (event.endedPhase) {
      PomodoroPhase.focus =>
        event.transition.enteredLongBreak
            ? s.finishedFocusLong(event.transition.completedRounds)
            : s.finishedFocusShort,
      _ => s.finishedBreak,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${s.phaseFinishedTitle} · $detail'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _playAlert(int repeat) async {
    final times = clampInt(repeat, kRepeatMin, kRepeatMax, kRepeatDefault);
    for (var i = 0; i < times; i++) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } on Object {
        // 平台不支持提示音时忽略，计时与页面提醒不受影响。
      }
      if (i + 1 < times) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
    }
  }

  void _commitInt({
    required TextEditingController controller,
    required String raw,
    required int min,
    required int max,
    required int fallback,
    required String field,
  }) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) return;
    final value = clampInt(parsed, min, max, fallback);
    if (value != parsed) {
      final text = '$value';
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    _controller.updateOptions(<String, Object?>{field: value});
  }

  void _saveDefaults() {
    setState(() {
      _savedDefaults = _controller.options;
    });
    final s = pomodoroS;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.savedDefaults),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openFullscreen() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => _PomodoroFullscreenPage(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = pomodoroS;
    final text = toolText(kPomodoroLang);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final options = _controller.options;
        final canSave = !isSameOptions(options, _savedDefaults);
        return ToolScaffold(
          title: text.name,
          subtitle: text.tagline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OtherBanner(message: s.banner),
              const SizedBox(height: 12),
              _buildStage(s, options),
              const SizedBox(height: 14),
              _buildSettings(s, options, canSave),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStage(PomodoroStrings s, PomodoroOptions options) {
    final phase = _controller.phase;
    final bg = _hexToColor(options.background, const Color(0xFF000000));
    final fg = _contrastOn(bg);
    final digit = phase == PomodoroPhase.focus
        ? _hexToColor(options.workColor, const Color(0xFFFFFFFF))
        : _hexToColor(options.breakColor, const Color(0xFF34D399));
    return Container(
      key: const Key('pomodoro-stage'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.12)),
      ),
      child: _Playfield(
        controller: _controller,
        s: s,
        keyPrefix: 'pomodoro',
        fg: fg,
        digit: digit,
        full: false,
        topKey: const Key('pomodoro-fullscreen'),
        topIcon: Icons.fullscreen_rounded,
        topLabel: s.fullscreen,
        onTopAction: _openFullscreen,
      ),
    );
  }

  Widget _buildSettings(
    PomodoroStrings s,
    PomodoroOptions options,
    bool canSave,
  ) {
    final saveButton = OutlinedButton.icon(
      key: const Key('pomodoro-save-defaults'),
      onPressed: canSave ? _saveDefaults : null,
      icon: const Icon(Icons.save_rounded, size: 15),
      label: Text(s.saveDefaults),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.textSecondary,
        side: BorderSide(
          color: canSave
              ? AppColors.primary.withValues(alpha: 0.5)
              : AppColors.outline,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: appTextFontFamily(context)),
      ),
    );
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final title = Text(
                s.settingsTitle,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              );
              if (constraints.maxWidth < 540) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 6), saveButton],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: title),
                    saveButton,
                  ],
                ),
              );
            },
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _numberField(
                keyName: 'pomodoro-work-minutes',
                label: s.workMinutesLabel,
                controller: _workCtrl,
                onChanged: (raw) => _commitInt(
                  controller: _workCtrl,
                  raw: raw,
                  min: kMinutesMin,
                  max: kMinutesMax,
                  fallback: kWorkMinDefault,
                  field: 'workMinutes',
                ),
              ),
              _numberField(
                keyName: 'pomodoro-short-minutes',
                label: s.shortMinutesLabel,
                controller: _shortCtrl,
                onChanged: (raw) => _commitInt(
                  controller: _shortCtrl,
                  raw: raw,
                  min: kMinutesMin,
                  max: kMinutesMax,
                  fallback: kShortMinDefault,
                  field: 'shortMinutes',
                ),
              ),
              _numberField(
                keyName: 'pomodoro-long-minutes',
                label: s.longMinutesLabel,
                controller: _longCtrl,
                onChanged: (raw) => _commitInt(
                  controller: _longCtrl,
                  raw: raw,
                  min: kMinutesMin,
                  max: kMinutesMax,
                  fallback: kLongMinDefault,
                  field: 'longMinutes',
                ),
              ),
              _numberField(
                keyName: 'pomodoro-rounds',
                label: s.roundsLabel,
                controller: _roundsCtrl,
                onChanged: (raw) => _commitInt(
                  controller: _roundsCtrl,
                  raw: raw,
                  min: kRoundsMin,
                  max: kRoundsMax,
                  fallback: kRoundsDefault,
                  field: 'roundsBeforeLong',
                ),
              ),
              _numberField(
                keyName: 'pomodoro-repeat',
                label: s.repeatLabel,
                controller: _repeatCtrl,
                onChanged: (raw) => _commitInt(
                  controller: _repeatCtrl,
                  raw: raw,
                  min: kRepeatMin,
                  max: kRepeatMax,
                  fallback: kRepeatDefault,
                  field: 'repeatCount',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              _switchGroup(
                s.autoNext,
                options.autoNext,
                const Key('pomodoro-autonext'),
                (value) => _controller.updateOptions(<String, Object?>{
                  'autoNext': value,
                }),
              ),
              _switchGroup(
                s.soundEnabled,
                options.soundEnabled,
                const Key('pomodoro-sound'),
                (value) => _controller.updateOptions(<String, Object?>{
                  'soundEnabled': value,
                }),
              ),
              _switchGroup(
                s.notifyLabel,
                options.notify,
                const Key('pomodoro-notify'),
                (value) => _controller.updateOptions(<String, Object?>{
                  'notify': value,
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OtherSectionTitle(s.appearanceTitle),
          _ColorSetting(
            key: const ValueKey<String>('pomodoro-background-setting'),
            keyPrefix: 'pomodoro-background',
            label: s.backgroundLabel,
            value: options.background,
            s: s,
            onChanged: (hex) =>
                _controller.updateOptions(<String, Object?>{'background': hex}),
          ),
          const SizedBox(height: 8),
          _ColorSetting(
            key: const ValueKey<String>('pomodoro-work-color-setting'),
            keyPrefix: 'pomodoro-work-color',
            label: s.workColorLabel,
            value: options.workColor,
            s: s,
            onChanged: (hex) =>
                _controller.updateOptions(<String, Object?>{'workColor': hex}),
          ),
          const SizedBox(height: 8),
          _ColorSetting(
            key: const ValueKey<String>('pomodoro-break-color-setting'),
            keyPrefix: 'pomodoro-break-color',
            label: s.breakColorLabel,
            value: options.breakColor,
            s: s,
            onChanged: (hex) =>
                _controller.updateOptions(<String, Object?>{'breakColor': hex}),
          ),
        ],
      ),
    );
  }

  Widget _numberField({
    required String keyName,
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    return SizedBox(
      width: 132,
      child: LabeledField(
        label: label,
        child: ToolField(
          controller: controller,
          fieldKey: Key(keyName),
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _switchGroup(
    String label,
    bool value,
    Key key,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(
          key: key,
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            label,
            softWrap: true,
            style: TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// 计时大屏内容：普通页与全屏页共用，按 [keyPrefix] 区分测试 Key。
class _Playfield extends StatelessWidget {
  const _Playfield({
    required this.controller,
    required this.s,
    required this.keyPrefix,
    required this.fg,
    required this.digit,
    required this.full,
    required this.topKey,
    required this.topIcon,
    required this.topLabel,
    required this.onTopAction,
  });

  final PomodoroController controller;
  final PomodoroStrings s;
  final String keyPrefix;
  final Color fg;
  final Color digit;
  final bool full;
  final Key topKey;
  final IconData topIcon;
  final String topLabel;
  final VoidCallback onTopAction;

  @override
  Widget build(BuildContext context) {
    final options = controller.options;
    final phase = controller.phase;
    final minutes = phaseMinutes(phase, options);
    final roundNumber = currentRoundNumber(
      controller.doneRounds,
      options.roundsBeforeLong,
    );
    final roundsTotal = clampRounds(options.roundsBeforeLong);
    final mediaWidth = MediaQuery.sizeOf(context).width;
    final clockSize = full ? (mediaWidth < 560 ? 84.0 : 140.0) : 64.0;
    final clockHeight = full ? (mediaWidth < 560 ? 96.0 : 158.0) : 72.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  controller.running ? s.running : s.paused,
                  key: Key('$keyPrefix-status'),
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            TextButton.icon(
              key: topKey,
              onPressed: onTopAction,
              icon: Icon(topIcon, size: 16),
              label: Text(topLabel),
              style: TextButton.styleFrom(
                foregroundColor: fg,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                textStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: appTextFontFamily(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${s.phaseWithMinutes(phase, minutes)} · ${s.round(roundNumber)}',
          key: Key('$keyPrefix-phase-label'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: fg.withValues(alpha: 0.78),
            fontSize: full ? 15 : 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: clockHeight,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatClock(controller.leftSec),
                key: Key('$keyPrefix-clock'),
                style: TextStyle(
                  color: digit,
                  fontSize: clockSize,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  height: 1.05,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < roundsTotal; i++)
              Container(
                key: Key('$keyPrefix-dot-$i'),
                width: full ? 10 : 8,
                height: full ? 10 : 8,
                margin: EdgeInsets.symmetric(horizontal: full ? 4 : 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < controller.doneRounds
                      ? digit
                      : fg.withValues(alpha: 0.22),
                ),
              ),
          ],
        ),
        SizedBox(height: full ? 28 : 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              key: Key('$keyPrefix-toggle'),
              onPressed: controller.toggle,
              icon: Icon(
                controller.running
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: full ? 20 : 18,
              ),
              label: Text(controller.running ? s.pause : s.start),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: full ? 24 : 16,
                  vertical: full ? 14 : 11,
                ),
                textStyle: TextStyle(
                  fontSize: full ? 15 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            OutlinedButton.icon(
              key: Key('$keyPrefix-reset'),
              onPressed: controller.reset,
              icon: Icon(Icons.restart_alt_rounded, size: full ? 19 : 17),
              label: Text(s.reset),
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: BorderSide(color: fg.withValues(alpha: 0.32)),
                padding: EdgeInsets.symmetric(
                  horizontal: full ? 18 : 13,
                  vertical: full ? 13 : 10,
                ),
                textStyle: TextStyle(
                  fontSize: full ? 14 : 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            OutlinedButton.icon(
              key: Key('$keyPrefix-skip'),
              onPressed: controller.skip,
              icon: Icon(Icons.skip_next_rounded, size: full ? 19 : 17),
              label: Text(s.skipPhase),
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: BorderSide(color: fg.withValues(alpha: 0.32)),
                padding: EdgeInsets.symmetric(
                  horizontal: full ? 18 : 13,
                  vertical: full ? 13 : 10,
                ),
                textStyle: TextStyle(
                  fontSize: full ? 14 : 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: full ? 22 : 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (final p in kPomodoroPhases)
              ChoiceChip(
                key: Key('$keyPrefix-phase-${p.name}'),
                label: Text(s.phaseName(p)),
                selected: controller.phase == p,
                onSelected: (_) => controller.switchPhase(p),
                labelStyle: TextStyle(
                  fontSize: full ? 13 : 12,
                  color: controller.phase == p
                      ? fg
                      : fg.withValues(alpha: 0.72),
                  fontWeight: controller.phase == p
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
                selectedColor: fg.withValues(alpha: 0.2),
                backgroundColor: fg.withValues(alpha: 0.06),
                side: BorderSide(
                  color: controller.phase == p
                      ? fg.withValues(alpha: 0.55)
                      : fg.withValues(alpha: 0.2),
                ),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
          ],
        ),
        if (full) ...[
          const SizedBox(height: 20),
          Text(
            s.fullscreenHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: fg.withValues(alpha: 0.58), fontSize: 12),
          ),
        ],
      ],
    );
  }
}

/// 全屏大屏：覆盖整个应用，空格 / 回车切换开始暂停，Esc 退出。
class _PomodoroFullscreenPage extends StatelessWidget {
  const _PomodoroFullscreenPage({required this.controller});

  final PomodoroController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = pomodoroS;
        final options = controller.options;
        final bg = _hexToColor(options.background, const Color(0xFF000000));
        final fg = _contrastOn(bg);
        final digit = controller.phase == PomodoroPhase.focus
            ? _hexToColor(options.workColor, const Color(0xFFFFFFFF))
            : _hexToColor(options.breakColor, const Color(0xFF34D399));
        return Scaffold(
          key: const Key('pomodoro-fullscreen-view'),
          backgroundColor: bg,
          body: SafeArea(
            child: Focus(
              autofocus: true,
              onKeyEvent: (node, event) {
                if (event is! KeyDownEvent) return KeyEventResult.ignored;
                final key = event.logicalKey;
                if (key == LogicalKeyboardKey.escape) {
                  Navigator.of(context).maybePop();
                  return KeyEventResult.handled;
                }
                if (key == LogicalKeyboardKey.space ||
                    key == LogicalKeyboardKey.enter) {
                  controller.toggle();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: _Playfield(
                      controller: controller,
                      s: s,
                      keyPrefix: 'pomodoro-fullscreen',
                      fg: fg,
                      digit: digit,
                      full: true,
                      topKey: const Key('pomodoro-exit-fullscreen'),
                      topIcon: Icons.fullscreen_exit_rounded,
                      topLabel: s.exitFullscreen,
                      onTopAction: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 单个颜色设置：色板 + 自定义 #RRGGBB 输入框。
class _ColorSetting extends StatefulWidget {
  const _ColorSetting({
    super.key,
    required this.keyPrefix,
    required this.label,
    required this.value,
    required this.s,
    required this.onChanged,
  });

  final String keyPrefix;
  final String label;
  final String value;
  final PomodoroStrings s;
  final ValueChanged<String> onChanged;

  @override
  State<_ColorSetting> createState() => _ColorSettingState();
}

class _ColorSettingState extends State<_ColorSetting> {
  late final TextEditingController _ctrl;
  late final FocusNode _focusNode;
  bool _focused = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _ColorSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focused) {
      _setText(widget.value);
      _error = null;
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    _focused = _focusNode.hasFocus;
    if (!_focused) {
      // 失焦时把未提交的非法 / 旧文本恢复为当前生效颜色。
      _setText(widget.value);
      if (_error != null) {
        setState(() => _error = null);
      }
    }
  }

  void _setText(String text) {
    _ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _pick(String hex) {
    _setText(hex);
    if (_error != null) {
      setState(() => _error = null);
    }
    widget.onChanged(hex);
  }

  void _onChanged(String raw) {
    final text = raw.trim();
    if (!isHexColor(text)) {
      setState(() => _error = widget.s.invalidColor);
      return;
    }
    if (_error != null) {
      setState(() => _error = null);
    }
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final selectedLower = widget.value.toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < kColorPresets.length; i++)
              _swatch(
                key: Key('${widget.keyPrefix}-preset-$i'),
                hex: kColorPresets[i],
                selected: kColorPresets[i].toLowerCase() == selectedLower,
                onTap: () => _pick(kColorPresets[i]),
              ),
            SizedBox(
              width: 118,
              child: ToolField(
                controller: _ctrl,
                fieldKey: Key('${widget.keyPrefix}-input'),
                hint: widget.s.colorHint,
                onChanged: _onChanged,
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ErrorLine(
              message: _error!,
              lineKey: Key('${widget.keyPrefix}-error'),
            ),
          ),
      ],
    );
  }

  Widget _swatch({
    required Key key,
    required String hex,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = _hexToColor(hex, const Color(0xFF000000));
    final check = _contrastOn(color);
    return Tooltip(
      message: hex,
      child: GestureDetector(
        key: key,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 26,
          height: 26,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: AppColors.outline),
            ),
            child: selected
                ? Icon(Icons.check_rounded, size: 14, color: check)
                : null,
          ),
        ),
      ),
    );
  }
}

Color _hexToColor(String hex, Color fallback) {
  if (!isHexColor(hex)) return fallback;
  final value = int.tryParse(hex.trim().substring(1), radix: 16);
  if (value == null) return fallback;
  return Color(0xFF000000 | value);
}

Color _contrastOn(Color color) => color.computeLuminance() > 0.5
    ? const Color(0xFF111827)
    : const Color(0xFFFFFFFF);
