import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';

/// 「脚手架」页的文案：三个 tab（外脚手架 / 里脚手架 / 满堂脚手架）。
///
/// 带参数的话术写成 `{0}` 模板，用 `fill()` 填充：
/// 面积算式 3 个参数、满堂架算式 3 个参数、用量算式 3 个参数。
class ScaffoldStrings {
  const ScaffoldStrings({
    required this.tabExterior,
    required this.tabInterior,
    required this.tabFullHall,
    required this.exteriorSection,
    required this.interiorSection,
    required this.fullHallSection,
    required this.outerLength,
    required this.eaveHeight,
    required this.innerLength,
    required this.wallHeight,
    required this.netArea,
    required this.storeyHeight,
    required this.pipePerArea,
    required this.pipeUnit,
    required this.clampPerArea,
    required this.clampUnit,
    required this.pieceUnit,
    required this.areaResult,
    required this.netResult,
    required this.pipeResult,
    required this.clampResult,
    required this.areaFormula,
    required this.fullHallFormula,
    required this.netFormula,
    required this.pipeFormula,
    required this.clampFormula,
    required this.exteriorHint,
    required this.interiorHint,
    required this.fullHallHint,
    required this.note,
  });

  final String tabExterior;
  final String tabInterior;
  final String tabFullHall;

  final String exteriorSection;
  final String interiorSection;
  final String fullHallSection;

  /// 外脚手架的两个输入：外墙外边线长度、檐高。
  final String outerLength;
  final String eaveHeight;

  /// 里脚手架的两个输入：内墙净长、墙高。
  final String innerLength;
  final String wallHeight;

  /// 满堂脚手架的两个输入：室内净面积、层高。
  final String netArea;
  final String storeyHeight;

  /// 三个 tab 共用的单方用量：钢管（kg/㎡）、扣件（个/㎡）。
  final String pipePerArea;
  final String pipeUnit;
  final String clampPerArea;
  final String clampUnit;

  /// 扣件数量结果的单位（个）。
  final String pieceUnit;

  final String areaResult;
  final String netResult;
  final String pipeResult;
  final String clampResult;

  /// 「S = {0} × {1} = {2} m²」：外脚手架 / 里脚手架 / 密目网共用。
  final String areaFormula;

  /// 「S = {0} × (1 + {1}) = {2} m²」。
  final String fullHallFormula;

  /// 密目安全网的算式（长度 × 封闭高度）。
  final String netFormula;

  /// 「G = {0} m² × {1} kg/㎡ = {2} kg」。
  final String pipeFormula;

  /// 「N = {0} m² × {1} 个/㎡ = {2} 个」。
  final String clampFormula;

  final String exteriorHint;
  final String interiorHint;
  final String fullHallHint;
  final String note;
}

/// 各语言的「脚手架」文案。
const Map<AppLanguage, ScaffoldStrings>
kScaffoldStrings = <AppLanguage, ScaffoldStrings>{
  AppLanguage.zhHans: ScaffoldStrings(
    tabExterior: '外脚手架',
    tabInterior: '里脚手架',
    tabFullHall: '满堂脚手架',
    exteriorSection: '外脚手架工程量',
    interiorSection: '里脚手架工程量',
    fullHallSection: '满堂脚手架工程量',
    outerLength: '外墙外边线长度 L',
    eaveHeight: '檐高 H',
    innerLength: '内墙净长 L',
    wallHeight: '墙高 H',
    netArea: '室内净面积',
    storeyHeight: '层高 H',
    pipePerArea: '钢管单方用量',
    pipeUnit: 'kg/㎡',
    clampPerArea: '扣件单方用量',
    clampUnit: '个/㎡',
    pieceUnit: '个',
    areaResult: '脚手架面积',
    netResult: '密目安全网',
    pipeResult: '钢管用量',
    clampResult: '扣件数量',
    areaFormula: 'S = {0} × {1} = {2} m²',
    fullHallFormula: 'S = {0} × (1 + {1}) = {2} m²',
    netFormula: 'S = {0} × {1} = {2} m²',
    pipeFormula: 'G = {0} m² × {1} kg/㎡ = {2} kg',
    clampFormula: 'N = {0} m² × {1} 个/㎡ = {2} 个',
    exteriorHint: 'S = 外墙外边线长度 × 檐高，不扣除门窗洞口；檐高按设计室外地坪至檐口计算。',
    interiorHint: 'S = 内墙净长 × 墙高，按墙面垂直投影面积计算，门窗洞口不扣除。',
    fullHallHint:
        'S = 室内净面积 ×（1 + 增加层数）；层高 ≤ 5.2 m 只计基本层，超过后每 1.2 m 计一个增加层，不足 0.6 m 不计。',
    note:
        '按 GB/T 50854-2024 的脚手架工程量规则计算。钢管与扣件的单方用量随架型、步距和施工方案变化，'
        '双排落地式外脚手架的常见参考值是钢管 10 ~ 15 kg/㎡、扣件 1.3 ~ 1.8 个/㎡（未含损耗）。',
  ),
  AppLanguage.zhHant: ScaffoldStrings(
    tabExterior: '外鷹架',
    tabInterior: '裡鷹架',
    tabFullHall: '滿堂鷹架',
    exteriorSection: '外鷹架工程量',
    interiorSection: '裡鷹架工程量',
    fullHallSection: '滿堂鷹架工程量',
    outerLength: '外牆外邊線長度 L',
    eaveHeight: '簷高 H',
    innerLength: '內牆淨長 L',
    wallHeight: '牆高 H',
    netArea: '室內淨面積',
    storeyHeight: '層高 H',
    pipePerArea: '鋼管單方用量',
    pipeUnit: 'kg/㎡',
    clampPerArea: '扣件單方用量',
    clampUnit: '個/㎡',
    pieceUnit: '個',
    areaResult: '鷹架面積',
    netResult: '密目安全網',
    pipeResult: '鋼管用量',
    clampResult: '扣件數量',
    areaFormula: 'S = {0} × {1} = {2} m²',
    fullHallFormula: 'S = {0} × (1 + {1}) = {2} m²',
    netFormula: 'S = {0} × {1} = {2} m²',
    pipeFormula: 'G = {0} m² × {1} kg/㎡ = {2} kg',
    clampFormula: 'N = {0} m² × {1} 個/㎡ = {2} 個',
    exteriorHint: 'S = 外牆外邊線長度 × 簷高，不扣除門窗洞口；簷高按設計室外地坪至簷口計算。',
    interiorHint: 'S = 內牆淨長 × 牆高，按牆面垂直投影面積計算，門窗洞口不扣除。',
    fullHallHint:
        'S = 室內淨面積 ×（1 + 增加層數）；層高 ≤ 5.2 m 只計基本層，超過後每 1.2 m 計一個增加層，不足 0.6 m 不計。',
    note:
        '按 GB/T 50854-2024 的鷹架工程量規則計算。鋼管與扣件的單方用量隨架型、步距和施工方案變化，'
        '雙排落地式外鷹架的常見參考值是鋼管 10 ~ 15 kg/㎡、扣件 1.3 ~ 1.8 個/㎡（未含損耗）。',
  ),
  AppLanguage.en: ScaffoldStrings(
    tabExterior: 'Exterior',
    tabInterior: 'Interior',
    tabFullHall: 'Full-hall',
    exteriorSection: 'Exterior scaffolding',
    interiorSection: 'Interior scaffolding',
    fullHallSection: 'Full-hall scaffolding',
    outerLength: 'Outer wall perimeter L',
    eaveHeight: 'Eave height H',
    innerLength: 'Net inner wall length L',
    wallHeight: 'Wall height H',
    netArea: 'Net room area',
    storeyHeight: 'Storey height H',
    pipePerArea: 'Steel tube per m²',
    pipeUnit: 'kg/m²',
    clampPerArea: 'Couplers per m²',
    clampUnit: 'pcs/m²',
    pieceUnit: 'pcs',
    areaResult: 'Scaffold area',
    netResult: 'Safety netting',
    pipeResult: 'Steel tubes',
    clampResult: 'Couplers',
    areaFormula: 'S = {0} × {1} = {2} m²',
    fullHallFormula: 'S = {0} × (1 + {1}) = {2} m²',
    netFormula: 'S = {0} × {1} = {2} m²',
    pipeFormula: 'G = {0} m² × {1} kg/m² = {2} kg',
    clampFormula: 'N = {0} m² × {1} pcs/m² = {2} pcs',
    exteriorHint: 'S = outer wall perimeter × eave height, no deduction for openings. The eave height is measured from the designed outdoor ground level to the eave.',
    interiorHint: 'S = net inner wall length × wall height, measured as the vertical projection of the wall face; openings are not deducted.',
    fullHallHint: 'S = net room area × (1 + extra layers). Up to 5.2 m only the base layer counts; above that every 1.2 m adds a layer, and a remainder under 0.6 m is ignored.',
    note: 'Areas follow the GB/T 50854-2024 scaffolding rules. Steel tube and coupler rates depend on the system, lift and method statement; typical values for double-row ground-supported scaffolding are 10–15 kg/m² of tube and 1.3–1.8 couplers/m², excluding waste.',
  ),
  AppLanguage.ja: ScaffoldStrings(
    tabExterior: '外足場',
    tabInterior: '内足場',
    tabFullHall: '本設足場',
    exteriorSection: '外足場の数量',
    interiorSection: '内足場の数量',
    fullHallSection: '本設足場の数量',
    outerLength: '外壁外周長さ L',
    eaveHeight: '軒高 H',
    innerLength: '間仕切壁の正味長さ L',
    wallHeight: '壁高さ H',
    netArea: '室内正味面積',
    storeyHeight: '階高 H',
    pipePerArea: '鋼管の単位使用量',
    pipeUnit: 'kg/㎡',
    clampPerArea: 'クランプの単位使用量',
    clampUnit: '個/㎡',
    pieceUnit: '個',
    areaResult: '足場面積',
    netResult: 'メッシュシート',
    pipeResult: '鋼管使用量',
    clampResult: 'クランプ数量',
    areaFormula: 'S = {0} × {1} = {2} m²',
    fullHallFormula: 'S = {0} × (1 + {1}) = {2} m²',
    netFormula: 'S = {0} × {1} = {2} m²',
    pipeFormula: 'G = {0} m² × {1} kg/㎡ = {2} kg',
    clampFormula: 'N = {0} m² × {1} 個/㎡ = {2} 個',
    exteriorHint: 'S = 外壁外周長さ × 軒高。開口部は控除しません。軒高は設計地盤面から軒先までで測ります。',
    interiorHint: 'S = 間仕切壁の正味長さ × 壁高さ。壁面の垂直投影面積で、開口部は控除しません。',
    fullHallHint: 'S = 室内正味面積 ×（1 + 増加層数）。階高 5.2 m 以下は基本層のみ、超えると 1.2 m ごとに 1 層を加算し、0.6 m 未満の端数は切り捨てます。',
    note:
        'GB/T 50854-2024 の足場数量規則によります。鋼管とクランプの単位使用量は架構・段差・施工計画で変わり、'
        '枠組・単管による地上設置足場の目安は鋼管 10 ~ 15 kg/㎡、クランプ 1.3 ~ 1.8 個/㎡（ロス別）です。',
  ),
  AppLanguage.es: ScaffoldStrings(
    tabExterior: 'Exterior',
    tabInterior: 'Interior',
    tabFullHall: 'Andamio completo',
    exteriorSection: 'Andamio exterior',
    interiorSection: 'Andamio interior',
    fullHallSection: 'Andamio de sala completa',
    outerLength: 'Perímetro exterior L',
    eaveHeight: 'Altura de alero H',
    innerLength: 'Longitud neta del muro interior L',
    wallHeight: 'Altura del muro H',
    netArea: 'Superficie neta de la sala',
    storeyHeight: 'Altura de planta H',
    pipePerArea: 'Tubo por m²',
    pipeUnit: 'kg/m²',
    clampPerArea: 'Abrazaderas por m²',
    clampUnit: 'ud./m²',
    pieceUnit: 'ud.',
    areaResult: 'Superficie de andamio',
    netResult: 'Malla de seguridad',
    pipeResult: 'Tubos de acero',
    clampResult: 'Abrazaderas',
    areaFormula: 'S = {0} × {1} = {2} m²',
    fullHallFormula: 'S = {0} × (1 + {1}) = {2} m²',
    netFormula: 'S = {0} × {1} = {2} m²',
    pipeFormula: 'G = {0} m² × {1} kg/m² = {2} kg',
    clampFormula: 'N = {0} m² × {1} ud./m² = {2} ud.',
    exteriorHint: 'S = perímetro exterior × altura de alero, sin descontar huecos. La altura se mide desde el terreno exterior proyectado hasta el alero.',
    interiorHint: 'S = longitud neta del muro interior × altura, medida como proyección vertical del paramento; los huecos no se descuentan.',
    fullHallHint: 'S = superficie neta × (1 + capas extra). Hasta 5.2 m solo cuenta la capa base; por encima, cada 1.2 m añade una capa y el resto menor de 0.6 m no se computa.',
    note: 'Las superficies siguen las reglas GB/T 50854-2024. El consumo de tubo y abrazaderas depende del sistema, del paso y del plan de obra; para andamio de doble fila apoyo en terreno los valores habituales son 10–15 kg/m² de tubo y 1.3–1.8 abrazaderas/m², sin mermas.',
  ),
};

/// 当前语言下的「脚手架」文案。
ScaffoldStrings get scaffoldStrings => toolText(kScaffoldStrings);
