import 'package:flutter/material.dart';

import '../../../core/number_format.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result_card.dart';
import 'scaffold.dart';
import 'scaffold_lang.dart';
import 'scaffold_strings.dart';

/// 脚手架页：外脚手架 / 里脚手架 / 满堂脚手架三个 tab。
///
/// 先按清单规则算脚手架面积（㎡），再按「面积 × 单方用量」算钢管（kg）与
/// 扣件（个，向上取整）。输入走 [ToolDraft]（id `scaffold`），数值留空就不计算。
class ScaffoldPage extends StatefulWidget {
  const ScaffoldPage({super.key});

  @override
  State<ScaffoldPage> createState() => _ScaffoldPageState();
}

class _ScaffoldPageState extends State<ScaffoldPage>
    with SingleTickerProviderStateMixin, AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('scaffold');

  /// 上次停留的 tab 优先，其次用设置页里选的默认 tab。
  late final TabController _tabs = TabController(
    length: kScaffoldTabCount,
    initialIndex:
        (_draft.integer('tab') ?? currentSettings?.toolTabFor('scaffold') ?? 0)
            .clamp(0, kScaffoldTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  // 外脚手架：外墙外边线长度 / 檐高 + 单方用量
  late final TextEditingController _outerLength = _draft.controller(
    'outerLength',
    '120',
  );
  late final TextEditingController _eaveHeight = _draft.controller(
    'eaveHeight',
    '18',
  );
  late final TextEditingController _outerPipe = _draft.controller(
    'outerPipe',
    '12',
  );
  late final TextEditingController _outerClamp = _draft.controller(
    'outerClamp',
    '1.6',
  );

  // 里脚手架：内墙净长 / 墙高 + 单方用量
  late final TextEditingController _innerLength = _draft.controller(
    'innerLength',
    '80',
  );
  late final TextEditingController _innerHeight = _draft.controller(
    'innerHeight',
    '3',
  );
  late final TextEditingController _innerPipe = _draft.controller(
    'innerPipe',
    '6',
  );
  late final TextEditingController _innerClamp = _draft.controller(
    'innerClamp',
    '1.2',
  );

  // 满堂脚手架：室内净面积 / 层高 + 单方用量
  late final TextEditingController _netArea = _draft.controller(
    'netArea',
    '200',
  );
  late final TextEditingController _storeyHeight = _draft.controller(
    'storeyHeight',
    '6',
  );
  late final TextEditingController _hallPipe = _draft.controller(
    'hallPipe',
    '10',
  );
  late final TextEditingController _hallClamp = _draft.controller(
    'hallClamp',
    '1.4',
  );

  ScaffoldStrings get _s => scaffoldStrings;

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    for (final controller in [
      _outerLength,
      _eaveHeight,
      _outerPipe,
      _outerClamp,
      _innerLength,
      _innerHeight,
      _innerPipe,
      _innerClamp,
      _netArea,
      _storeyHeight,
      _hallPipe,
      _hallClamp,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  /// 读一个输入框；空着、不是数字或负数时返回 null。
  double? _input(TextEditingController controller) {
    final value = double.tryParse(controller.text);
    if (value == null || !value.isFinite || value < 0) return null;
    return value;
  }

  // 三个 tab 各自的面积
  double? get _outerArea {
    final length = _input(_outerLength);
    final height = _input(_eaveHeight);
    if (length == null || height == null) return null;
    return exteriorScaffoldArea(length: length, height: height);
  }

  double? get _innerArea {
    final length = _input(_innerLength);
    final height = _input(_innerHeight);
    if (length == null || height == null) return null;
    return interiorScaffoldArea(length: length, height: height);
  }

  double? get _hallArea {
    final area = _input(_netArea);
    final height = _input(_storeyHeight);
    if (area == null || height == null) return null;
    return fullHallArea(netArea: area, storeyHeight: height);
  }

  /// 密目安全网：按同一个封闭面的长度 × 高度。
  double? get _netAreaValue {
    final length = _input(_outerLength);
    final height = _input(_eaveHeight);
    if (length == null || height == null) return null;
    return safetyNetArea(length: length, height: height);
  }

  /// 钢管用量：面积与单方用量都填了才算。
  double? _pipe(double? area, TextEditingController perArea) {
    final value = _input(perArea);
    if (area == null || value == null) return null;
    return scaffoldPipeWeight(area: area, perArea: value);
  }

  /// 扣件数量：面积与单方用量都填了才算。
  int? _clamp(double? area, TextEditingController perArea) {
    final value = _input(perArea);
    if (area == null || value == null) return null;
    return scaffoldClampCount(area: area, perArea: value);
  }

  @override
  Widget build(BuildContext context) {
    final labels = <String>[_s.tabExterior, _s.tabInterior, _s.tabFullHall];
    return Scaffold(
      appBar: AppBar(
        title: Text(toolText(kScaffoldLang).name),
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: TabBar(
              key: const Key('scaffold-tabs'),
              controller: _tabs,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorWeight: 2,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabs: [
                for (final (index, label) in labels.indexed)
                  Tab(
                    height: 38,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: index == _tabs.index
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: index == _tabs.index
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_outerTab(), _innerTab(), _hallTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(List<Widget> children) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );

  Widget _outerTab() {
    final area = _outerArea;
    final nets = _netAreaValue;
    final pipe = _pipe(area, _outerPipe);
    final clamp = _clamp(area, _outerClamp);
    return _page([
      ToolSection(
        key: const Key('scaffold-exterior'),
        title: _s.exteriorSection,
        icon: Icons.tune_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row([
              _field(_s.outerLength, 'm', _outerLength),
              _field(_s.eaveHeight, 'm', _eaveHeight),
            ]),
            _rateFields(_outerPipe, _outerClamp),
            const SizedBox(height: 8),
            _hint(_s.exteriorHint),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ToolResultCard(
        key: const Key('scaffold-exterior-area'),
        title: _s.areaResult,
        value: area,
        unit: 'm²',
        formula: area == null
            ? null
            : fill(_s.areaFormula, [
                _fmt(_input(_outerLength)),
                _fmt(_input(_eaveHeight)),
                _fmt(area),
              ]),
      ),
      const SizedBox(height: 12),
      ToolResultCard(
        key: const Key('scaffold-exterior-net'),
        title: _s.netResult,
        value: nets,
        unit: 'm²',
        formula: nets == null
            ? null
            : fill(_s.netFormula, [
                _fmt(_input(_outerLength)),
                _fmt(_input(_eaveHeight)),
                _fmt(nets),
              ]),
        icon: Icons.grid_on_rounded,
      ),
      const SizedBox(height: 12),
      ..._materialCards(
        suffix: 'exterior',
        area: area,
        pipe: pipe,
        pipePerArea: _outerPipe,
        clamp: clamp,
        clampPerArea: _outerClamp,
      ),
      _note(),
    ]);
  }

  Widget _innerTab() {
    final area = _innerArea;
    final pipe = _pipe(area, _innerPipe);
    final clamp = _clamp(area, _innerClamp);
    return _page([
      ToolSection(
        key: const Key('scaffold-interior'),
        title: _s.interiorSection,
        icon: Icons.tune_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row([
              _field(_s.innerLength, 'm', _innerLength),
              _field(_s.wallHeight, 'm', _innerHeight),
            ]),
            _rateFields(_innerPipe, _innerClamp),
            const SizedBox(height: 8),
            _hint(_s.interiorHint),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ToolResultCard(
        key: const Key('scaffold-interior-area'),
        title: _s.areaResult,
        value: area,
        unit: 'm²',
        formula: area == null
            ? null
            : fill(_s.areaFormula, [
                _fmt(_input(_innerLength)),
                _fmt(_input(_innerHeight)),
                _fmt(area),
              ]),
      ),
      const SizedBox(height: 12),
      ..._materialCards(
        suffix: 'interior',
        area: area,
        pipe: pipe,
        pipePerArea: _innerPipe,
        clamp: clamp,
        clampPerArea: _innerClamp,
      ),
      _note(),
    ]);
  }

  Widget _hallTab() {
    final area = _hallArea;
    final pipe = _pipe(area, _hallPipe);
    final clamp = _clamp(area, _hallClamp);
    final height = _input(_storeyHeight);
    return _page([
      ToolSection(
        key: const Key('scaffold-fullhall'),
        title: _s.fullHallSection,
        icon: Icons.tune_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row([
              _field(_s.netArea, 'm²', _netArea),
              _field(_s.storeyHeight, 'm', _storeyHeight),
            ]),
            _rateFields(_hallPipe, _hallClamp),
            const SizedBox(height: 8),
            _hint(_s.fullHallHint),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ToolResultCard(
        key: const Key('scaffold-fullhall-area'),
        title: _s.areaResult,
        value: area,
        unit: 'm²',
        formula: area == null
            ? null
            : fill(_s.fullHallFormula, [
                _fmt(_input(_netArea)),
                '${fullHallExtraLayers(height ?? 0)}',
                _fmt(area),
              ]),
      ),
      const SizedBox(height: 12),
      ..._materialCards(
        suffix: 'fullhall',
        area: area,
        pipe: pipe,
        pipePerArea: _hallPipe,
        clamp: clamp,
        clampPerArea: _hallClamp,
      ),
      _note(),
    ]);
  }

  /// 钢管用量 + 扣件数量两张结果卡。
  List<Widget> _materialCards({
    required String suffix,
    required double? area,
    required double? pipe,
    required TextEditingController pipePerArea,
    required int? clamp,
    required TextEditingController clampPerArea,
  }) => [
    ToolResultCard(
      key: Key('scaffold-$suffix-pipe'),
      title: _s.pipeResult,
      value: pipe,
      unit: 'kg',
      formula: pipe == null
          ? null
          : fill(_s.pipeFormula, [
              _fmt(area),
              _fmt(_input(pipePerArea)),
              _fmt(pipe),
            ]),
      icon: Icons.line_weight_rounded,
    ),
    const SizedBox(height: 12),
    ToolResultCard(
      key: Key('scaffold-$suffix-clamp'),
      title: _s.clampResult,
      value: clamp?.toDouble(),
      unit: _s.pieceUnit,
      formula: clamp == null
          ? null
          : fill(_s.clampFormula, [
              _fmt(area),
              _fmt(_input(clampPerArea)),
              '$clamp',
            ]),
      icon: Icons.inventory_2_outlined,
    ),
  ];

  /// 三个 tab 共用的「钢管 / 扣件」单方用量一行。
  Widget _rateFields(TextEditingController pipe, TextEditingController clamp) =>
      _row([
        _field(_s.pipePerArea, _s.pipeUnit, pipe),
        _field(_s.clampPerArea, _s.clampUnit, clamp),
      ]);

  Widget _field(
    String label,
    String suffix,
    TextEditingController controller,
  ) => ToolNumberField(
    label: label,
    suffix: suffix,
    controller: controller,
    onChanged: (_) => setState(() {}),
  );

  Widget _row(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ],
    ),
  );

  Widget _hint(String text) => Text(
    text,
    style: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 10.5,
      height: 1.5,
    ),
  );

  Widget _note() => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 13,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 6),
        Expanded(child: _hint(_s.note)),
      ],
    ),
  );

  /// 数值转成算式里的文字：去掉多余的 0，整数不带小数点。
  String _fmt(double? value) {
    if (value == null) return '—';
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toStringAsFixed(0);
    }
    return formatNumber(value, significantDigits: 10);
  }
}
