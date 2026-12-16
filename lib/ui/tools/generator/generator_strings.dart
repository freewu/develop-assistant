import '../../../l10n/app_i18n.dart';
import '../../../l10n/app_language.dart';
import 'cron_rules.dart';
import 'htpasswd_gen.dart';
import 'password_gen.dart';

/// 生成器类工具共用的界面文案（5 种语言）。
abstract class GeneratorStrings {
  const GeneratorStrings();

  static GeneratorStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHans(),
    AppLanguage.zhHant => const _ZhHant(),
    AppLanguage.en => const _En(),
    AppLanguage.ja => const _Ja(),
    AppLanguage.es => const _Es(),
  };

  // ---- 通用 ----
  String get copy;
  String get copied;
  String get clear;
  String get generate;
  String get output;
  String get result;
  String get input;
  String get options;
  String get error;
  String get inputEmpty;
  String get close;

  // ---- 密码生成 ----
  String get pwTitle;
  String get pwBanner;
  String get pwGenerateCard;
  String get pwStrengthCard;
  String get pwLength;
  String get pwCharset;
  String get pwUpper;
  String get pwLower;
  String get pwDigit;
  String get pwSymbol;
  String get pwExcludeAmbiguous;
  String get pwGenerate;
  String get pwPlaceholder;
  String get pwStrengthPlaceholder;
  String get pwStrength;
  String get pwEntropy;
  String get pwOffline;
  String get pwOnline;
  String get pwCurrentStrength;
  String pwCheckText(PwCheck check);
  String pwLevelLabel(StrengthKey key);
  String pwLevelDesc(StrengthKey key);
  String pwOfflineTime(String duration);
  String pwOnlineTime(String duration);
  DurationLabels get durationLabels;

  // ---- htpasswd ----
  String get htTitle;
  String get htBanner;
  String get htMethod;
  String get htUsername;
  String get htPassword;
  String get htRounds;
  String get htSalt;
  String get htSaltHint;
  String get htGenerate;
  String get htOutputHint;
  String get htCommandHint;
  String htMethodLabel(HtpasswdMethod method);
  String htError(HtpasswdErrorKind kind);

  // ---- .gitignore ----
  String get giTitle;
  String get giBanner;
  String get giPresets;
  String get giTemplates;
  String get giCustom;
  String get giCustomHint;
  String get giHeader;
  String get giGroupComments;
  String get giSortOrder;
  String get giDedupe;
  String get giGenerate;
  String get giEmpty;
  String giCategory(String key);
  String giPresetName(String id);
  String giWarning(String code);
  String giStats(int templates, int rules, int comments, int duplicates);

  // ---- Cron ----
  String get cronTitle;
  String get cronBanner;
  String get cronBuild;
  String get cronParse;
  String get cronFormat;
  String get cronPresets;
  String get cronFieldModeAny;
  String get cronFieldModeRange;
  String get cronFieldModeStep;
  String get cronFieldModeList;
  String get cronFrom;
  String get cronTo;
  String get cronStep;
  String get cronListHint;
  String get cronExpr;
  String get cronParseInput;
  String get cronParseHint;
  String get cronParseBtn;
  String get cronNextTimes;
  String get cronNoNext;
  String get cronParsedFields;
  String cronFieldLabel(CronFieldKey key);
  String cronFieldTip(CronFieldKey key);
  String cronModeLabel(CronMode mode);
  String cronFormatLabel(CronFormatValue format);
  String cronPresetLabel(int index);
  CronLocale get cronLocale;

  // ---- 数据生成 ----
  String get mockTitle;
  String get mockBanner;
  String get mockTemplate;
  String get mockTemplateHint;
  String get mockFormat;
  String get mockCount;
  String get mockTable;
  String get mockCreateTable;
  String get mockCsvHeader;
  String get mockGenerate;
  String get mockOutputHint;
  String get mockEmptyTemplate;
  String get mockParseError;
  String get mockRootError;
  String mockStats(int rows);
}

/// 当前语言的生成器通用文案。
GeneratorStrings get gs => GeneratorStrings.of(appLanguage);

class _ZhHans extends GeneratorStrings {
  const _ZhHans();

  @override
  String get copy => '复制';
  @override
  String get copied => '已复制';
  @override
  String get clear => '清空';
  @override
  String get generate => '生成';
  @override
  String get output => '输出';
  @override
  String get result => '结果';
  @override
  String get input => '输入';
  @override
  String get options => '选项';
  @override
  String get error => '错误';
  @override
  String get inputEmpty => '请输入内容';
  @override
  String get close => '关闭';

  @override
  String get pwTitle => '密码生成';
  @override
  String get pwBanner =>
      '所有生成与强度评估均在本地完成，密码不会离开设备；建议长度 ≥ 12 并混合大小写、数字与符号。强度仅为启发式估算，不能替代权威评估。';
  @override
  String get pwGenerateCard => '生成';
  @override
  String get pwStrengthCard => '强度检测（支持手工输入任意密码）';
  @override
  String get pwLength => '长度';
  @override
  String get pwCharset => '字符集';
  @override
  String get pwUpper => '大写 A-Z';
  @override
  String get pwLower => '小写 a-z';
  @override
  String get pwDigit => '数字 0-9';
  @override
  String get pwSymbol => '符号 !@#…';
  @override
  String get pwExcludeAmbiguous => '排除易混淆字符 (IOlo01)';
  @override
  String get pwGenerate => '生成密码';
  @override
  String get pwPlaceholder => '点击上方按钮生成随机密码';
  @override
  String get pwStrengthPlaceholder => '输入或生成一个密码后显示强度评估';
  @override
  String get pwStrength => '强度';
  @override
  String get pwEntropy => '参考熵';
  @override
  String get pwOffline => '离线攻击（每秒 1 万亿次）';
  @override
  String get pwOnline => '在线攻击（每秒 1000 次）';
  @override
  String get pwCurrentStrength => '当前强度';
  @override
  String pwCheckText(PwCheck c) {
    switch (c.kind) {
      case PwCheckKind.length:
        return '长度 ${c.value ?? 0}（推荐 ≥12）';
      case PwCheckKind.mixedCase:
        return c.ok ? '大小写混合' : '建议混合大小写';
      case PwCheckKind.digit:
        return c.ok ? '包含数字' : '建议包含数字';
      case PwCheckKind.symbol:
        if (c.ok) {
          return c.label.contains('中文') ? '包含中文/符号' : '包含符号';
        }
        return '建议包含符号或中文';
      case PwCheckKind.notInWeakList:
        return c.ok ? '未命中常见弱口令库' : '命中常见弱口令库';
      case PwCheckKind.noRepeatRun:
        return c.ok ? '无连续重复字符' : '存在连续 ${c.value ?? 0} 个相同字符';
      case PwCheckKind.noSequence:
        return c.ok ? '无连续序列' : '存在键盘/字母/数字连续序列';
    }
  }

  @override
  String pwLevelLabel(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '极弱',
    StrengthKey.weak => '弱',
    StrengthKey.medium => '一般',
    StrengthKey.strong => '强',
    StrengthKey.veryStrong => '极强',
  };
  @override
  String pwLevelDesc(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '极易被暴力/字典破解，请勿使用',
    StrengthKey.weak => '容易被破解，建议增加长度与字符类型',
    StrengthKey.medium => '对普通场景可用，敏感账户建议加强',
    StrengthKey.strong => '当前配置较难被暴力破解',
    StrengthKey.veryStrong => '按现有算力需极长时间，安全性很高',
  };
  @override
  String pwOfflineTime(String duration) => '按每秒 1 万亿次猜测约需 $duration';
  @override
  String pwOnlineTime(String duration) => '按每秒 1000 次猜测约需 $duration';
  @override
  DurationLabels get durationLabels => const DurationLabels.zh();

  @override
  String get htTitle => 'htpasswd 生成';
  @override
  String get htBanner =>
      '生成 Apache / Nginx Basic Auth 使用的 .htpasswd 行；支持 bcrypt（-B）、APR1（-m）、SHA1（-s）与明文（-p）。';
  @override
  String get htMethod => '加密方式';
  @override
  String get htUsername => '用户名';
  @override
  String get htPassword => '密码';
  @override
  String get htRounds => 'bcrypt 成本（4-15）';
  @override
  String get htSalt => 'APR1 盐（可选）';
  @override
  String get htSaltHint => '留空随机生成';
  @override
  String get htGenerate => '生成 htpasswd';
  @override
  String get htOutputHint => '点击「生成 htpasswd」后在这里显示结果';
  @override
  String get htCommandHint => '对应命令：htpasswd -B/-m/-s/-p；可追加到 .htpasswd 文件';
  @override
  String htMethodLabel(HtpasswdMethod method) => switch (method) {
    HtpasswdMethod.bcrypt => 'bcrypt (-B)',
    HtpasswdMethod.apr1 => 'APR1 / MD5 (-m)',
    HtpasswdMethod.sha1 => 'SHA1 (-s)',
    HtpasswdMethod.plain => '明文 (-p)',
  };
  @override
  String htError(HtpasswdErrorKind kind) => switch (kind) {
    HtpasswdErrorKind.emptyUsername => '用户名不能为空',
    HtpasswdErrorKind.emptyPassword => '密码不能为空',
    HtpasswdErrorKind.usernameColon => '用户名不能包含冒号 (:)',
    HtpasswdErrorKind.usernameNewline => '用户名不能包含换行符',
    HtpasswdErrorKind.passwordColon => '密码不能包含冒号 (:)',
    HtpasswdErrorKind.passwordNewline => '密码不能包含换行符',
    HtpasswdErrorKind.invalidApr1Salt => 'APR1 盐只能包含 1-8 个 [./0-9A-Za-z] 字符',
    HtpasswdErrorKind.unsupportedMethod => '不支持的加密方式',
  };

  @override
  String get giTitle => '.gitignore 生成';
  @override
  String get giBanner => '选择技术栈模板或追加自定义规则，一键生成 .gitignore；跨模板自动去重并附带常见警告。';
  @override
  String get giPresets => '常用组合';
  @override
  String get giTemplates => '技术栈模板';
  @override
  String get giCustom => '自定义追加规则';
  @override
  String get giCustomHint => '每行一条规则，例如：*.log 或 /dist/';
  @override
  String get giHeader => '顶部说明注释';
  @override
  String get giGroupComments => '每个模板前加分组注释';
  @override
  String get giSortOrder => '按模板库顺序输出';
  @override
  String get giDedupe => '跨模板去重';
  @override
  String get giGenerate => '生成 .gitignore';
  @override
  String get giEmpty => '请至少选择一个模板或填写自定义规则';
  @override
  String giCategory(String key) => switch (key) {
    'lang' => '语言',
    'framework' => '框架与工具',
    'editor' => '编辑器 / IDE',
    'os' => '操作系统',
    _ => '其它',
  };
  @override
  String giPresetName(String id) => switch (id) {
    'frontend' => '前端 (Node + Vite)',
    'python' => 'Python 后端',
    'java' => 'Java / Maven',
    'kotlin' => 'Android / Kotlin',
    'go' => 'Go 服务',
    'rust' => 'Rust 项目',
    'cpp' => 'C / C++ (CMake)',
    'php' => 'PHP / Laravel',
    'mobile' => '移动端 (Flutter / 原生)',
    'ml' => '机器学习 / 数据科学',
    _ => '通用基础 (系统 + 编辑器 + 密钥)',
  };
  @override
  String giWarning(String code) => switch (code) {
    'gi-dedupe' => '已跨模板去重，去掉重复规则',
    'gi-env-tip' => '未选择「环境变量 / 密钥」模板，请确认不会提交 .env 等敏感文件',
    'gi-negation-first' => '自定义规则中例外 (!) 出现在忽略规则之前，可能不会生效',
    'gi-anchored' => '自定义规则以 / 开头，将只匹配仓库根目录',
    _ => code,
  };
  @override
  String giStats(int templates, int rules, int comments, int duplicates) =>
      '$templates 个分组 · $rules 条规则 · $comments 行注释 · 去重 $duplicates 行';

  @override
  String get cronTitle => 'Cron 表达式';
  @override
  String get cronBanner =>
      '可视化构建 Cron 表达式并解析最近触发时间；支持标准 7 段（秒 分 时 日 月 周 年）与 Linux 5 段。';
  @override
  String get cronBuild => '构建表达式';
  @override
  String get cronParse => '解析 / 最近触发';
  @override
  String get cronFormat => '格式';
  @override
  String get cronPresets => '快捷预设';
  @override
  String get cronFieldModeAny => '任意';
  @override
  String get cronFieldModeRange => '范围';
  @override
  String get cronFieldModeStep => '步长';
  @override
  String get cronFieldModeList => '指定值';
  @override
  String get cronFrom => '起始';
  @override
  String get cronTo => '结束';
  @override
  String get cronStep => '步长';
  @override
  String get cronListHint => '多个值用逗号分隔，如 1,3,5';
  @override
  String get cronExpr => '表达式';
  @override
  String get cronParseInput => '解析已有表达式';
  @override
  String get cronParseHint => '粘贴 Cron 表达式，例如 0 0 * * *';
  @override
  String get cronParseBtn => '解析';
  @override
  String get cronNextTimes => '最近触发时间';
  @override
  String get cronNoNext => '2099 年前没有更多触发时间';
  @override
  String get cronParsedFields => '字段解读';
  @override
  String cronFieldLabel(CronFieldKey key) => switch (key) {
    CronFieldKey.second => '秒',
    CronFieldKey.minute => '分',
    CronFieldKey.hour => '时',
    CronFieldKey.day => '日',
    CronFieldKey.month => '月',
    CronFieldKey.week => '周',
    CronFieldKey.year => '年',
  };
  @override
  String cronFieldTip(CronFieldKey key) => kCronFieldMeta[key]!.tip;
  @override
  String cronModeLabel(CronMode mode) => switch (mode) {
    CronMode.any => cronFieldModeAny,
    CronMode.range => cronFieldModeRange,
    CronMode.step => cronFieldModeStep,
    CronMode.list => cronFieldModeList,
  };
  @override
  String cronFormatLabel(CronFormatValue format) => switch (format) {
    CronFormatValue.standard => '标准 (秒 分 时 日 月 周 年)',
    CronFormatValue.linux => 'Linux (分 时 日 月 周)',
  };
  @override
  String cronPresetLabel(int index) => switch (index) {
    0 => '每 1 秒',
    1 => '每 30 秒',
    2 => '每 1 分钟',
    3 => '每 5 分钟',
    4 => '每小时整点',
    5 => '每天 00:00',
    6 => '每周一 09:00',
    7 => '每月 1 日 00:00',
    _ => '每年 1 月 1 日 00:00',
  };
  @override
  CronLocale get cronLocale => CronLocale.zhCN;

  @override
  String get mockTitle => '数据生成';
  @override
  String get mockBanner =>
      '按 Mock.js 语法模板批量生成 JSON / JSONL / CSV / SQL 数据；支持 @cname、@integer、@date、|+1 自增等常用规则。';
  @override
  String get mockTemplate => '模板（JSON5）';
  @override
  String get mockTemplateHint => "例如：{ 'id|+1': 1, 'name': '@cname' }";
  @override
  String get mockFormat => '输出格式';
  @override
  String get mockCount => '生成条数';
  @override
  String get mockTable => '表名（SQL）';
  @override
  String get mockCreateTable => '包含 CREATE TABLE';
  @override
  String get mockCsvHeader => '包含 CSV 表头';
  @override
  String get mockGenerate => '生成数据';
  @override
  String get mockOutputHint => '点击「生成数据」后在这里显示结果';
  @override
  String get mockEmptyTemplate => '模板不能为空';
  @override
  String get mockParseError => '模板解析失败，请检查 JSON5 语法';
  @override
  String get mockRootError => '模板根节点必须是一个对象（{ ... }）';
  @override
  String mockStats(int rows) => '已生成 $rows 条记录';
}

class _ZhHant extends GeneratorStrings {
  const _ZhHant();

  @override
  String get copy => '複製';
  @override
  String get copied => '已複製';
  @override
  String get clear => '清空';
  @override
  String get generate => '產生';
  @override
  String get output => '輸出';
  @override
  String get result => '結果';
  @override
  String get input => '輸入';
  @override
  String get options => '選項';
  @override
  String get error => '錯誤';
  @override
  String get inputEmpty => '請輸入內容';
  @override
  String get close => '關閉';

  @override
  String get pwTitle => '密碼產生';
  @override
  String get pwBanner =>
      '所有產生與強度評估均在本機完成，密碼不會離開裝置；建議長度 ≥ 12 並混合大小寫、數字與符號。強度僅為啟發式估算，不能取代權威評估。';
  @override
  String get pwGenerateCard => '產生';
  @override
  String get pwStrengthCard => '強度檢測（支援手動輸入任意密碼）';
  @override
  String get pwLength => '長度';
  @override
  String get pwCharset => '字元集';
  @override
  String get pwUpper => '大寫 A-Z';
  @override
  String get pwLower => '小寫 a-z';
  @override
  String get pwDigit => '數字 0-9';
  @override
  String get pwSymbol => '符號 !@#…';
  @override
  String get pwExcludeAmbiguous => '排除易混淆字元 (IOlo01)';
  @override
  String get pwGenerate => '產生密碼';
  @override
  String get pwPlaceholder => '點擊上方按鈕產生隨機密碼';
  @override
  String get pwStrengthPlaceholder => '輸入或產生一個密碼後顯示強度評估';
  @override
  String get pwStrength => '強度';
  @override
  String get pwEntropy => '參考熵';
  @override
  String get pwOffline => '離線攻擊（每秒 1 兆次）';
  @override
  String get pwOnline => '線上攻擊（每秒 1000 次）';
  @override
  String get pwCurrentStrength => '目前強度';
  @override
  String pwCheckText(PwCheck c) {
    switch (c.kind) {
      case PwCheckKind.length:
        return '長度 ${c.value ?? 0}（建議 ≥12）';
      case PwCheckKind.mixedCase:
        return c.ok ? '大小寫混合' : '建議混合大小寫';
      case PwCheckKind.digit:
        return c.ok ? '包含數字' : '建議包含數字';
      case PwCheckKind.symbol:
        if (c.ok) {
          return c.label.contains('中文') ? '包含中文/符號' : '包含符號';
        }
        return '建議包含符號或中文';
      case PwCheckKind.notInWeakList:
        return c.ok ? '未命中常見弱密碼庫' : '命中常見弱密碼庫';
      case PwCheckKind.noRepeatRun:
        return c.ok ? '無連續重複字元' : '存在連續 ${c.value ?? 0} 個相同字元';
      case PwCheckKind.noSequence:
        return c.ok ? '無連續序列' : '存在鍵盤/字母/數字連續序列';
    }
  }

  @override
  String pwLevelLabel(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '極弱',
    StrengthKey.weak => '弱',
    StrengthKey.medium => '一般',
    StrengthKey.strong => '強',
    StrengthKey.veryStrong => '極強',
  };
  @override
  String pwLevelDesc(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '極易被暴力/字典破解，請勿使用',
    StrengthKey.weak => '容易被破解，建議增加長度與字元類型',
    StrengthKey.medium => '對一般場景可用，敏感帳戶建議加強',
    StrengthKey.strong => '目前設定較難被暴力破解',
    StrengthKey.veryStrong => '按現有算力需極長時間，安全性很高',
  };
  @override
  String pwOfflineTime(String duration) => '按每秒 1 兆次猜測約需 $duration';
  @override
  String pwOnlineTime(String duration) => '按每秒 1000 次猜測約需 $duration';
  @override
  DurationLabels get durationLabels => const DurationLabels.zhHant();

  @override
  String get htTitle => 'htpasswd 產生';
  @override
  String get htBanner =>
      '產生 Apache / Nginx Basic Auth 使用的 .htpasswd 行；支援 bcrypt（-B）、APR1（-m）、SHA1（-s）與明文（-p）。';
  @override
  String get htMethod => '加密方式';
  @override
  String get htUsername => '使用者名稱';
  @override
  String get htPassword => '密碼';
  @override
  String get htRounds => 'bcrypt 成本（4-15）';
  @override
  String get htSalt => 'APR1 鹽（可選）';
  @override
  String get htSaltHint => '留空隨機產生';
  @override
  String get htGenerate => '產生 htpasswd';
  @override
  String get htOutputHint => '點擊「產生 htpasswd」後在這裡顯示結果';
  @override
  String get htCommandHint => '對應命令：htpasswd -B/-m/-s/-p；可追加到 .htpasswd 檔案';
  @override
  String htMethodLabel(HtpasswdMethod method) => switch (method) {
    HtpasswdMethod.bcrypt => 'bcrypt (-B)',
    HtpasswdMethod.apr1 => 'APR1 / MD5 (-m)',
    HtpasswdMethod.sha1 => 'SHA1 (-s)',
    HtpasswdMethod.plain => '明文 (-p)',
  };
  @override
  String htError(HtpasswdErrorKind kind) => switch (kind) {
    HtpasswdErrorKind.emptyUsername => '使用者名稱不能為空',
    HtpasswdErrorKind.emptyPassword => '密碼不能為空',
    HtpasswdErrorKind.usernameColon => '使用者名稱不能包含冒號 (:)',
    HtpasswdErrorKind.usernameNewline => '使用者名稱不能包含換行符',
    HtpasswdErrorKind.passwordColon => '密碼不能包含冒號 (:)',
    HtpasswdErrorKind.passwordNewline => '密碼不能包含換行符',
    HtpasswdErrorKind.invalidApr1Salt => 'APR1 鹽只能包含 1-8 個 [./0-9A-Za-z] 字元',
    HtpasswdErrorKind.unsupportedMethod => '不支援的加密方式',
  };

  @override
  String get giTitle => '.gitignore 產生';
  @override
  String get giBanner => '選擇技術棧模板或追加自訂規則，一鍵產生 .gitignore；跨模板自動去重並附帶常見警告。';
  @override
  String get giPresets => '常用組合';
  @override
  String get giTemplates => '技術棧模板';
  @override
  String get giCustom => '自訂追加規則';
  @override
  String get giCustomHint => '每行一條規則，例如：*.log 或 /dist/';
  @override
  String get giHeader => '頂部說明註解';
  @override
  String get giGroupComments => '每個模板前加分組註解';
  @override
  String get giSortOrder => '按模板庫順序輸出';
  @override
  String get giDedupe => '跨模板去重';
  @override
  String get giGenerate => '產生 .gitignore';
  @override
  String get giEmpty => '請至少選擇一個模板或填寫自訂規則';
  @override
  String giCategory(String key) => switch (key) {
    'lang' => '語言',
    'framework' => '框架與工具',
    'editor' => '編輯器 / IDE',
    'os' => '作業系統',
    _ => '其它',
  };
  @override
  String giPresetName(String id) => switch (id) {
    'frontend' => '前端 (Node + Vite)',
    'python' => 'Python 後端',
    'java' => 'Java / Maven',
    'kotlin' => 'Android / Kotlin',
    'go' => 'Go 服務',
    'rust' => 'Rust 專案',
    'cpp' => 'C / C++ (CMake)',
    'php' => 'PHP / Laravel',
    'mobile' => '行動端 (Flutter / 原生)',
    'ml' => '機器學習 / 資料科學',
    _ => '通用基礎 (系統 + 編輯器 + 密鑰)',
  };
  @override
  String giWarning(String code) => switch (code) {
    'gi-dedupe' => '已跨模板去重，去掉重複規則',
    'gi-env-tip' => '未選擇「環境變數 / 密鑰」模板，請確認不會提交 .env 等敏感檔案',
    'gi-negation-first' => '自訂規則中例外 (!) 出現在忽略規則之前，可能不會生效',
    'gi-anchored' => '自訂規則以 / 開頭，將只匹配倉庫根目錄',
    _ => code,
  };
  @override
  String giStats(int templates, int rules, int comments, int duplicates) =>
      '$templates 個分組 · $rules 條規則 · $comments 行註解 · 去重 $duplicates 行';

  @override
  String get cronTitle => 'Cron 表達式';
  @override
  String get cronBanner =>
      '視覺化建構 Cron 表達式並解析最近觸發時間；支援標準 7 段（秒 分 時 日 月 週 年）與 Linux 5 段。';
  @override
  String get cronBuild => '建構表達式';
  @override
  String get cronParse => '解析 / 最近觸發';
  @override
  String get cronFormat => '格式';
  @override
  String get cronPresets => '快捷預設';
  @override
  String get cronFieldModeAny => '任意';
  @override
  String get cronFieldModeRange => '範圍';
  @override
  String get cronFieldModeStep => '步長';
  @override
  String get cronFieldModeList => '指定值';
  @override
  String get cronFrom => '起始';
  @override
  String get cronTo => '結束';
  @override
  String get cronStep => '步長';
  @override
  String get cronListHint => '多個值用逗號分隔，如 1,3,5';
  @override
  String get cronExpr => '表達式';
  @override
  String get cronParseInput => '解析已有表達式';
  @override
  String get cronParseHint => '貼上 Cron 表達式，例如 0 0 * * *';
  @override
  String get cronParseBtn => '解析';
  @override
  String get cronNextTimes => '最近觸發時間';
  @override
  String get cronNoNext => '2099 年前沒有更多觸發時間';
  @override
  String get cronParsedFields => '欄位解讀';
  @override
  String cronFieldLabel(CronFieldKey key) => switch (key) {
    CronFieldKey.second => '秒',
    CronFieldKey.minute => '分',
    CronFieldKey.hour => '時',
    CronFieldKey.day => '日',
    CronFieldKey.month => '月',
    CronFieldKey.week => '週',
    CronFieldKey.year => '年',
  };
  @override
  String cronFieldTip(CronFieldKey key) => kCronFieldMeta[key]!.tip;
  @override
  String cronModeLabel(CronMode mode) => switch (mode) {
    CronMode.any => cronFieldModeAny,
    CronMode.range => cronFieldModeRange,
    CronMode.step => cronFieldModeStep,
    CronMode.list => cronFieldModeList,
  };
  @override
  String cronFormatLabel(CronFormatValue format) => switch (format) {
    CronFormatValue.standard => '標準 (秒 分 時 日 月 週 年)',
    CronFormatValue.linux => 'Linux (分 時 日 月 週)',
  };
  @override
  String cronPresetLabel(int index) => switch (index) {
    0 => '每 1 秒',
    1 => '每 30 秒',
    2 => '每 1 分鐘',
    3 => '每 5 分鐘',
    4 => '每小時整點',
    5 => '每天 00:00',
    6 => '每週一 09:00',
    7 => '每月 1 日 00:00',
    _ => '每年 1 月 1 日 00:00',
  };
  @override
  CronLocale get cronLocale => CronLocale.zhTW;

  @override
  String get mockTitle => '資料產生';
  @override
  String get mockBanner =>
      '按 Mock.js 語法模板批次產生 JSON / JSONL / CSV / SQL 資料；支援 @cname、@integer、@date、|+1 自增等常用規則。';
  @override
  String get mockTemplate => '模板（JSON5）';
  @override
  String get mockTemplateHint => "例如：{ 'id|+1': 1, 'name': '@cname' }";
  @override
  String get mockFormat => '輸出格式';
  @override
  String get mockCount => '產生筆數';
  @override
  String get mockTable => '表名（SQL）';
  @override
  String get mockCreateTable => '包含 CREATE TABLE';
  @override
  String get mockCsvHeader => '包含 CSV 表頭';
  @override
  String get mockGenerate => '產生資料';
  @override
  String get mockOutputHint => '點擊「產生資料」後在這裡顯示結果';
  @override
  String get mockEmptyTemplate => '模板不能為空';
  @override
  String get mockParseError => '模板解析失敗，請檢查 JSON5 語法';
  @override
  String get mockRootError => '模板根節點必須是一個物件（{ ... }）';
  @override
  String mockStats(int rows) => '已產生 $rows 筆記錄';
}

class _En extends GeneratorStrings {
  const _En();

  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied';
  @override
  String get clear => 'Clear';
  @override
  String get generate => 'Generate';
  @override
  String get output => 'Output';
  @override
  String get result => 'Result';
  @override
  String get input => 'Input';
  @override
  String get options => 'Options';
  @override
  String get error => 'Error';
  @override
  String get inputEmpty => 'Please enter some input';
  @override
  String get close => 'Close';

  @override
  String get pwTitle => 'Password generator';
  @override
  String get pwBanner =>
      'Generation and strength checks run entirely on this device — the password never leaves it. Use a length ≥ 12 mixing upper/lower case, digits and symbols. Strength is only a heuristic estimate, not a substitute for authoritative evaluation.';
  @override
  String get pwGenerateCard => 'Generate';
  @override
  String get pwStrengthCard => 'Strength check (type or paste any password)';
  @override
  String get pwLength => 'Length';
  @override
  String get pwCharset => 'Character set';
  @override
  String get pwUpper => 'Uppercase A-Z';
  @override
  String get pwLower => 'Lowercase a-z';
  @override
  String get pwDigit => 'Digits 0-9';
  @override
  String get pwSymbol => 'Symbols !@#…';
  @override
  String get pwExcludeAmbiguous => 'Exclude ambiguous characters (IOlo01)';
  @override
  String get pwGenerate => 'Generate password';
  @override
  String get pwPlaceholder =>
      'Click the button above to generate a random password';
  @override
  String get pwStrengthPlaceholder =>
      'Type or generate a password to see its strength';
  @override
  String get pwStrength => 'Strength';
  @override
  String get pwEntropy => 'Estimated entropy';
  @override
  String get pwOffline => 'Offline attack (1 trillion guesses/sec)';
  @override
  String get pwOnline => 'Online attack (1,000 guesses/sec)';
  @override
  String get pwCurrentStrength => 'Current strength';
  @override
  String pwCheckText(PwCheck c) {
    switch (c.kind) {
      case PwCheckKind.length:
        return 'Length ${c.value ?? 0} (≥12 recommended)';
      case PwCheckKind.mixedCase:
        return c.ok ? 'Mixed case' : 'Use mixed case';
      case PwCheckKind.digit:
        return c.ok ? 'Contains digits' : 'Add digits';
      case PwCheckKind.symbol:
        if (c.ok) {
          return c.label.contains('中文')
              ? 'Contains CJK / symbols'
              : 'Contains symbols';
        }
        return 'Add symbols or CJK characters';
      case PwCheckKind.notInWeakList:
        return c.ok
            ? 'Not on the common-password list'
            : 'Hit the common-password list';
      case PwCheckKind.noRepeatRun:
        return c.ok
            ? 'No repeated-run characters'
            : 'Has ${c.value ?? 0} identical characters in a row';
      case PwCheckKind.noSequence:
        return c.ok
            ? 'No consecutive sequences'
            : 'Has a keyboard/alphabet/digit sequence';
    }
  }

  @override
  String pwLevelLabel(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => 'Very weak',
    StrengthKey.weak => 'Weak',
    StrengthKey.medium => 'Fair',
    StrengthKey.strong => 'Strong',
    StrengthKey.veryStrong => 'Very strong',
  };
  @override
  String pwLevelDesc(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak =>
      'Trivially broken by brute force / dictionary attacks — do not use',
    StrengthKey.weak =>
      'Easy to crack — increase the length and add more character types',
    StrengthKey.medium =>
      'Fine for everyday use; strengthen it for sensitive accounts',
    StrengthKey.strong => 'Hard to brute force with the current settings',
    StrengthKey.veryStrong =>
      "Would take an extremely long time with today's hardware — very secure",
  };
  @override
  String pwOfflineTime(String duration) =>
      'At 1 trillion guesses/sec it would take about $duration';
  @override
  String pwOnlineTime(String duration) =>
      'At 1,000 guesses/sec it would take about $duration';
  @override
  DurationLabels get durationLabels => const DurationLabels(
    year: 'years',
    month: 'months',
    day: 'days',
    hour: 'hours',
    minute: 'minutes',
    second: 'seconds',
    lessThanSecond: 'less than a second',
    overBillionYears: 'over 10 billion years',
  );

  @override
  String get htTitle => 'htpasswd generator';
  @override
  String get htBanner =>
      'Generate .htpasswd lines for Apache / Nginx Basic Auth. Supports bcrypt (-B), APR1 (-m), SHA1 (-s) and plain text (-p).';
  @override
  String get htMethod => 'Encryption method';
  @override
  String get htUsername => 'Username';
  @override
  String get htPassword => 'Password';
  @override
  String get htRounds => 'bcrypt cost (4-15)';
  @override
  String get htSalt => 'APR1 salt (optional)';
  @override
  String get htSaltHint => 'Leave empty for a random salt';
  @override
  String get htGenerate => 'Generate htpasswd';
  @override
  String get htOutputHint => 'The result appears here after you click Generate';
  @override
  String get htCommandHint =>
      'Equivalent command: htpasswd -B/-m/-s/-p; append the line to your .htpasswd file';
  @override
  String htMethodLabel(HtpasswdMethod method) => switch (method) {
    HtpasswdMethod.bcrypt => 'bcrypt (-B)',
    HtpasswdMethod.apr1 => 'APR1 / MD5 (-m)',
    HtpasswdMethod.sha1 => 'SHA1 (-s)',
    HtpasswdMethod.plain => 'Plain text (-p)',
  };
  @override
  String htError(HtpasswdErrorKind kind) => switch (kind) {
    HtpasswdErrorKind.emptyUsername => 'Username cannot be empty',
    HtpasswdErrorKind.emptyPassword => 'Password cannot be empty',
    HtpasswdErrorKind.usernameColon => 'Username cannot contain a colon (:)',
    HtpasswdErrorKind.usernameNewline => 'Username cannot contain line breaks',
    HtpasswdErrorKind.passwordColon => 'Password cannot contain a colon (:)',
    HtpasswdErrorKind.passwordNewline => 'Password cannot contain line breaks',
    HtpasswdErrorKind.invalidApr1Salt =>
      'APR1 salt must be 1-8 characters from [./0-9A-Za-z]',
    HtpasswdErrorKind.unsupportedMethod => 'Unsupported encryption method',
  };

  @override
  String get giTitle => '.gitignore generator';
  @override
  String get giBanner =>
      'Pick stack templates or add custom rules to generate a .gitignore in one click, with cross-template deduplication and common warnings.';
  @override
  String get giPresets => 'Common presets';
  @override
  String get giTemplates => 'Stack templates';
  @override
  String get giCustom => 'Custom rules';
  @override
  String get giCustomHint => 'One rule per line, e.g. *.log or /dist/';
  @override
  String get giHeader => 'Header comment';
  @override
  String get giGroupComments => 'Group comment before each template';
  @override
  String get giSortOrder => 'Output in template library order';
  @override
  String get giDedupe => 'Deduplicate across templates';
  @override
  String get giGenerate => 'Generate .gitignore';
  @override
  String get giEmpty => 'Select at least one template or enter custom rules';
  @override
  String giCategory(String key) => switch (key) {
    'lang' => 'Languages',
    'framework' => 'Frameworks & tools',
    'editor' => 'Editors / IDEs',
    'os' => 'Operating systems',
    _ => 'Other',
  };
  @override
  String giPresetName(String id) => switch (id) {
    'frontend' => 'Frontend (Node + Vite)',
    'python' => 'Python backend',
    'java' => 'Java / Maven',
    'kotlin' => 'Android / Kotlin',
    'go' => 'Go service',
    'rust' => 'Rust project',
    'cpp' => 'C / C++ (CMake)',
    'php' => 'PHP / Laravel',
    'mobile' => 'Mobile (Flutter / native)',
    'ml' => 'Machine learning / data science',
    _ => 'Common basics (OS + editors + secrets)',
  };
  @override
  String giWarning(String code) => switch (code) {
    'gi-dedupe' => 'Duplicate rules were removed across templates',
    'gi-env-tip' => 'The env / secrets template is not selected — make sure .env and similar files are not committed',
    'gi-negation-first' =>
      'A negation (!) rule appears before ignore rules and may not take effect',
    'gi-anchored' =>
      'A custom rule starts with / and will only match the repository root',
    _ => code,
  };
  @override
  String giStats(int templates, int rules, int comments, int duplicates) =>
      '$templates groups · $rules rules · $comments comments · $duplicates duplicates removed';

  @override
  String get cronTitle => 'Cron expression';
  @override
  String get cronBanner =>
      'Build cron expressions visually and see the next run times. Supports the standard 7-field form (sec min hour day month weekday year) and Linux 5-field form.';
  @override
  String get cronBuild => 'Build expression';
  @override
  String get cronParse => 'Parse / next runs';
  @override
  String get cronFormat => 'Format';
  @override
  String get cronPresets => 'Quick presets';
  @override
  String get cronFieldModeAny => 'Any';
  @override
  String get cronFieldModeRange => 'Range';
  @override
  String get cronFieldModeStep => 'Step';
  @override
  String get cronFieldModeList => 'Values';
  @override
  String get cronFrom => 'From';
  @override
  String get cronTo => 'To';
  @override
  String get cronStep => 'Step';
  @override
  String get cronListHint => 'Comma-separated values, e.g. 1,3,5';
  @override
  String get cronExpr => 'Expression';
  @override
  String get cronParseInput => 'Parse an existing expression';
  @override
  String get cronParseHint => 'Paste a cron expression, e.g. 0 0 * * *';
  @override
  String get cronParseBtn => 'Parse';
  @override
  String get cronNextTimes => 'Next run times';
  @override
  String get cronNoNext => 'No more runs before 2099';
  @override
  String get cronParsedFields => 'Field breakdown';
  @override
  String cronFieldLabel(CronFieldKey key) => switch (key) {
    CronFieldKey.second => 'sec',
    CronFieldKey.minute => 'min',
    CronFieldKey.hour => 'hour',
    CronFieldKey.day => 'day',
    CronFieldKey.month => 'month',
    CronFieldKey.week => 'weekday',
    CronFieldKey.year => 'year',
  };
  @override
  String cronFieldTip(CronFieldKey key) => kCronFieldMeta[key]!.tip;
  @override
  String cronModeLabel(CronMode mode) => switch (mode) {
    CronMode.any => cronFieldModeAny,
    CronMode.range => cronFieldModeRange,
    CronMode.step => cronFieldModeStep,
    CronMode.list => cronFieldModeList,
  };
  @override
  String cronFormatLabel(CronFormatValue format) => switch (format) {
    CronFormatValue.standard =>
      'Standard (sec min hour day month weekday year)',
    CronFormatValue.linux => 'Linux (min hour day month weekday)',
  };
  @override
  String cronPresetLabel(int index) => switch (index) {
    0 => 'Every second',
    1 => 'Every 30 seconds',
    2 => 'Every minute',
    3 => 'Every 5 minutes',
    4 => 'Every hour on the hour',
    5 => 'Daily at 00:00',
    6 => 'Mondays at 09:00',
    7 => '1st of month at 00:00',
    _ => 'Jan 1 at 00:00',
  };
  @override
  CronLocale get cronLocale => CronLocale.en;

  @override
  String get mockTitle => 'Mock data generator';
  @override
  String get mockBanner =>
      'Generate JSON / JSONL / CSV / SQL data from Mock.js-style templates. Supports @cname, @integer, @date, |+1 increments and more.';
  @override
  String get mockTemplate => 'Template (JSON5)';
  @override
  String get mockTemplateHint => "e.g. { 'id|+1': 1, 'name': '@cname' }";
  @override
  String get mockFormat => 'Output format';
  @override
  String get mockCount => 'Row count';
  @override
  String get mockTable => 'Table name (SQL)';
  @override
  String get mockCreateTable => 'Include CREATE TABLE';
  @override
  String get mockCsvHeader => 'Include CSV header';
  @override
  String get mockGenerate => 'Generate data';
  @override
  String get mockOutputHint =>
      'The result appears here after you click Generate';
  @override
  String get mockEmptyTemplate => 'Template cannot be empty';
  @override
  String get mockParseError => 'Template parse failed — check the JSON5 syntax';
  @override
  String get mockRootError => 'The template root must be an object ({ ... })';
  @override
  String mockStats(int rows) => 'Generated $rows rows';
}

class _Ja extends GeneratorStrings {
  const _Ja();

  @override
  String get copy => 'コピー';
  @override
  String get copied => 'コピーしました';
  @override
  String get clear => 'クリア';
  @override
  String get generate => '生成';
  @override
  String get output => '出力';
  @override
  String get result => '結果';
  @override
  String get input => '入力';
  @override
  String get options => 'オプション';
  @override
  String get error => 'エラー';
  @override
  String get inputEmpty => '入力してください';
  @override
  String get close => '閉じる';

  @override
  String get pwTitle => 'パスワード生成';
  @override
  String get pwBanner =>
      '生成と強度評価はすべて端末内で完結し、パスワードが外部へ送られることはありません。長さ 12 以上で大文字・小文字・数字・記号を混ぜることをおすすめします。強度はあくまでヒューリスティックな目安です。';
  @override
  String get pwGenerateCard => '生成';
  @override
  String get pwStrengthCard => '強度チェック（任意のパスワードを入力可）';
  @override
  String get pwLength => '長さ';
  @override
  String get pwCharset => '文字セット';
  @override
  String get pwUpper => '大文字 A-Z';
  @override
  String get pwLower => '小文字 a-z';
  @override
  String get pwDigit => '数字 0-9';
  @override
  String get pwSymbol => '記号 !@#…';
  @override
  String get pwExcludeAmbiguous => '紛らわしい文字を除外 (IOlo01)';
  @override
  String get pwGenerate => 'パスワードを生成';
  @override
  String get pwPlaceholder => '上のボタンを押してランダムパスワードを生成';
  @override
  String get pwStrengthPlaceholder => 'パスワードを入力または生成すると強度を表示します';
  @override
  String get pwStrength => '強度';
  @override
  String get pwEntropy => '推定エントロピー';
  @override
  String get pwOffline => 'オフライン攻撃（毎秒 1 兆回）';
  @override
  String get pwOnline => 'オンライン攻撃（毎秒 1000 回）';
  @override
  String get pwCurrentStrength => '現在の強度';
  @override
  String pwCheckText(PwCheck c) {
    switch (c.kind) {
      case PwCheckKind.length:
        return '長さ ${c.value ?? 0}（12 以上推奨）';
      case PwCheckKind.mixedCase:
        return c.ok ? '大文字と小文字が混在' : '大文字と小文字を混在させてください';
      case PwCheckKind.digit:
        return c.ok ? '数字を含む' : '数字を追加してください';
      case PwCheckKind.symbol:
        if (c.ok) {
          return c.label.contains('中文') ? '中国語/記号を含む' : '記号を含む';
        }
        return '記号または中国語を追加してください';
      case PwCheckKind.notInWeakList:
        return c.ok ? 'よくある弱いパスワードに該当しない' : 'よくある弱いパスワードに該当';
      case PwCheckKind.noRepeatRun:
        return c.ok ? '同じ文字の連続なし' : '同じ文字が ${c.value ?? 0} 個連続';
      case PwCheckKind.noSequence:
        return c.ok ? '連続シーケンスなし' : 'キーボード/英数字の連続シーケンスあり';
    }
  }

  @override
  String pwLevelLabel(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '非常に弱い',
    StrengthKey.weak => '弱い',
    StrengthKey.medium => '普通',
    StrengthKey.strong => '強い',
    StrengthKey.veryStrong => '非常に強い',
  };
  @override
  String pwLevelDesc(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => '総当たり/辞書攻撃で即破られやすいため使用しないでください',
    StrengthKey.weak => '破られやすいため長さと文字種を増やしてください',
    StrengthKey.medium => '通常用途は可能ですが、重要なアカウントでは強化してください',
    StrengthKey.strong => '現在の設定では総当たり攻撃が困難です',
    StrengthKey.veryStrong => '現在の計算能力では極めて長時間かかり、安全性が高いです',
  };
  @override
  String pwOfflineTime(String duration) => '毎秒 1 兆回の推測で約 $duration';
  @override
  String pwOnlineTime(String duration) => '毎秒 1000 回の推測で約 $duration';
  @override
  DurationLabels get durationLabels => const DurationLabels(
    year: '年',
    month: 'か月',
    day: '日',
    hour: '時間',
    minute: '分',
    second: '秒',
    lessThanSecond: '1 秒未満',
    overBillionYears: '100 億年以上',
  );

  @override
  String get htTitle => 'htpasswd 生成';
  @override
  String get htBanner =>
      'Apache / Nginx Basic 認証用の .htpasswd 行を生成します。bcrypt（-B）、APR1（-m）、SHA1（-s）、平文（-p）に対応。';
  @override
  String get htMethod => '暗号化方式';
  @override
  String get htUsername => 'ユーザー名';
  @override
  String get htPassword => 'パスワード';
  @override
  String get htRounds => 'bcrypt コスト（4-15）';
  @override
  String get htSalt => 'APR1 ソルト（任意）';
  @override
  String get htSaltHint => '空欄でランダム生成';
  @override
  String get htGenerate => 'htpasswd を生成';
  @override
  String get htOutputHint => '「htpasswd を生成」を押すとここに結果を表示します';
  @override
  String get htCommandHint =>
      '対応コマンド：htpasswd -B/-m/-s/-p。.htpasswd ファイルに追記できます';
  @override
  String htMethodLabel(HtpasswdMethod method) => switch (method) {
    HtpasswdMethod.bcrypt => 'bcrypt (-B)',
    HtpasswdMethod.apr1 => 'APR1 / MD5 (-m)',
    HtpasswdMethod.sha1 => 'SHA1 (-s)',
    HtpasswdMethod.plain => '平文 (-p)',
  };
  @override
  String htError(HtpasswdErrorKind kind) => switch (kind) {
    HtpasswdErrorKind.emptyUsername => 'ユーザー名は空にできません',
    HtpasswdErrorKind.emptyPassword => 'パスワードは空にできません',
    HtpasswdErrorKind.usernameColon => 'ユーザー名にコロン (:) は使えません',
    HtpasswdErrorKind.usernameNewline => 'ユーザー名に改行は使えません',
    HtpasswdErrorKind.passwordColon => 'パスワードにコロン (:) は使えません',
    HtpasswdErrorKind.passwordNewline => 'パスワードに改行は使えません',
    HtpasswdErrorKind.invalidApr1Salt =>
      'APR1 ソルトは [./0-9A-Za-z] の 1-8 文字に限ります',
    HtpasswdErrorKind.unsupportedMethod => '未対応の暗号化方式です',
  };

  @override
  String get giTitle => '.gitignore 生成';
  @override
  String get giBanner =>
      '技術スタックのテンプレートを選ぶか独自ルールを追加して .gitignore を一括生成。テンプレート間の重複除去と一般的な警告付き。';
  @override
  String get giPresets => 'よく使う組み合わせ';
  @override
  String get giTemplates => '技術スタックテンプレート';
  @override
  String get giCustom => 'カスタムルール';
  @override
  String get giCustomHint => '1 行に 1 ルール（例：*.log や /dist/）';
  @override
  String get giHeader => '先頭の説明コメント';
  @override
  String get giGroupComments => '各テンプレート前にグループコメント';
  @override
  String get giSortOrder => 'テンプレートライブラリ順で出力';
  @override
  String get giDedupe => 'テンプレート間で重複除去';
  @override
  String get giGenerate => '.gitignore を生成';
  @override
  String get giEmpty => 'テンプレートを選択するかカスタムルールを入力してください';
  @override
  String giCategory(String key) => switch (key) {
    'lang' => '言語',
    'framework' => 'フレームワーク / ツール',
    'editor' => 'エディタ / IDE',
    'os' => 'OS',
    _ => 'その他',
  };
  @override
  String giPresetName(String id) => switch (id) {
    'frontend' => 'フロントエンド (Node + Vite)',
    'python' => 'Python バックエンド',
    'java' => 'Java / Maven',
    'kotlin' => 'Android / Kotlin',
    'go' => 'Go サービス',
    'rust' => 'Rust プロジェクト',
    'cpp' => 'C / C++ (CMake)',
    'php' => 'PHP / Laravel',
    'mobile' => 'モバイル (Flutter / ネイティブ)',
    'ml' => '機械学習 / データサイエンス',
    _ => '共通基本 (OS + エディタ + 秘密情報)',
  };
  @override
  String giWarning(String code) => switch (code) {
    'gi-dedupe' => 'テンプレート間の重複ルールを除去しました',
    'gi-env-tip' => '環境変数 / 秘密情報テンプレートが未選択です。.env などをコミットしないか確認してください',
    'gi-negation-first' => '否定 (!) ルールが無視ルールより前にあるため、効かない場合があります',
    'gi-anchored' => '/ で始まるカスタムルールはリポジトリ直下のみに一致します',
    _ => code,
  };
  @override
  String giStats(int templates, int rules, int comments, int duplicates) =>
      '$templates グループ · $rules ルール · $comments コメント · 重複除去 $duplicates 行';

  @override
  String get cronTitle => 'Cron 式';
  @override
  String get cronBanner =>
      'Cron 式を視覚的に作成し、直近の実行時刻を解析します。標準 7 フィールド（秒 分 時 日 月 曜日 年）と Linux 5 フィールドに対応。';
  @override
  String get cronBuild => '式を組み立てる';
  @override
  String get cronParse => '解析 / 次回実行';
  @override
  String get cronFormat => '形式';
  @override
  String get cronPresets => 'クイックプリセット';
  @override
  String get cronFieldModeAny => '任意';
  @override
  String get cronFieldModeRange => '範囲';
  @override
  String get cronFieldModeStep => 'ステップ';
  @override
  String get cronFieldModeList => '指定値';
  @override
  String get cronFrom => '開始';
  @override
  String get cronTo => '終了';
  @override
  String get cronStep => 'ステップ';
  @override
  String get cronListHint => 'カンマ区切り（例：1,3,5）';
  @override
  String get cronExpr => '式';
  @override
  String get cronParseInput => '既存の式を解析';
  @override
  String get cronParseHint => 'Cron 式を貼り付け（例：0 0 * * *）';
  @override
  String get cronParseBtn => '解析';
  @override
  String get cronNextTimes => '直近の実行時刻';
  @override
  String get cronNoNext => '2099 年以前にこれ以上の実行はありません';
  @override
  String get cronParsedFields => 'フィールドの説明';
  @override
  String cronFieldLabel(CronFieldKey key) => switch (key) {
    CronFieldKey.second => '秒',
    CronFieldKey.minute => '分',
    CronFieldKey.hour => '時',
    CronFieldKey.day => '日',
    CronFieldKey.month => '月',
    CronFieldKey.week => '曜日',
    CronFieldKey.year => '年',
  };
  @override
  String cronFieldTip(CronFieldKey key) => kCronFieldMeta[key]!.tip;
  @override
  String cronModeLabel(CronMode mode) => switch (mode) {
    CronMode.any => cronFieldModeAny,
    CronMode.range => cronFieldModeRange,
    CronMode.step => cronFieldModeStep,
    CronMode.list => cronFieldModeList,
  };
  @override
  String cronFormatLabel(CronFormatValue format) => switch (format) {
    CronFormatValue.standard => '標準 (秒 分 時 日 月 曜日 年)',
    CronFormatValue.linux => 'Linux (分 時 日 月 曜日)',
  };
  @override
  String cronPresetLabel(int index) => switch (index) {
    0 => '1 秒ごと',
    1 => '30 秒ごと',
    2 => '1 分ごと',
    3 => '5 分ごと',
    4 => '毎時 0 分',
    5 => '毎日 00:00',
    6 => '毎週月曜 09:00',
    7 => '毎月 1 日 00:00',
    _ => '毎年 1 月 1 日 00:00',
  };
  @override
  CronLocale get cronLocale => CronLocale.en;

  @override
  String get mockTitle => 'データ生成';
  @override
  String get mockBanner =>
      'Mock.js 記法のテンプレートから JSON / JSONL / CSV / SQL データを一括生成。@cname、@integer、@date、|+1 の自動増分などに対応。';
  @override
  String get mockTemplate => 'テンプレート（JSON5）';
  @override
  String get mockTemplateHint => "例：{ 'id|+1': 1, 'name': '@cname' }";
  @override
  String get mockFormat => '出力形式';
  @override
  String get mockCount => '生成件数';
  @override
  String get mockTable => 'テーブル名（SQL）';
  @override
  String get mockCreateTable => 'CREATE TABLE を含める';
  @override
  String get mockCsvHeader => 'CSV ヘッダーを含める';
  @override
  String get mockGenerate => 'データを生成';
  @override
  String get mockOutputHint => '「データを生成」を押すとここに結果を表示します';
  @override
  String get mockEmptyTemplate => 'テンプレートは空にできません';
  @override
  String get mockParseError => 'テンプレートの解析に失敗しました。JSON5 構文を確認してください';
  @override
  String get mockRootError => 'テンプレートのルートはオブジェクト（{ ... }）である必要があります';
  @override
  String mockStats(int rows) => '$rows 件のレコードを生成しました';
}

class _Es extends GeneratorStrings {
  const _Es();

  @override
  String get copy => 'Copiar';
  @override
  String get copied => 'Copiado';
  @override
  String get clear => 'Limpiar';
  @override
  String get generate => 'Generar';
  @override
  String get output => 'Salida';
  @override
  String get result => 'Resultado';
  @override
  String get input => 'Entrada';
  @override
  String get options => 'Opciones';
  @override
  String get error => 'Error';
  @override
  String get inputEmpty => 'Introduce algún contenido';
  @override
  String get close => 'Cerrar';

  @override
  String get pwTitle => 'Generador de contraseñas';
  @override
  String get pwBanner =>
      'La generación y la evaluación de fuerza se realizan por completo en el dispositivo: la contraseña nunca sale de él. Se recomienda una longitud ≥ 12 combinando mayúsculas, minúsculas, dígitos y símbolos. La fuerza es solo una estimación heurística.';
  @override
  String get pwGenerateCard => 'Generar';
  @override
  String get pwStrengthCard =>
      'Comprobación de fuerza (escribe o pega cualquier contraseña)';
  @override
  String get pwLength => 'Longitud';
  @override
  String get pwCharset => 'Conjunto de caracteres';
  @override
  String get pwUpper => 'Mayúsculas A-Z';
  @override
  String get pwLower => 'Minúsculas a-z';
  @override
  String get pwDigit => 'Dígitos 0-9';
  @override
  String get pwSymbol => 'Símbolos !@#…';
  @override
  String get pwExcludeAmbiguous => 'Excluir caracteres ambiguos (IOlo01)';
  @override
  String get pwGenerate => 'Generar contraseña';
  @override
  String get pwPlaceholder =>
      'Pulsa el botón de arriba para generar una contraseña aleatoria';
  @override
  String get pwStrengthPlaceholder =>
      'Escribe o genera una contraseña para ver su fuerza';
  @override
  String get pwStrength => 'Fuerza';
  @override
  String get pwEntropy => 'Entropía estimada';
  @override
  String get pwOffline => 'Ataque offline (1 billón de intentos/s)';
  @override
  String get pwOnline => 'Ataque online (1.000 intentos/s)';
  @override
  String get pwCurrentStrength => 'Fuerza actual';
  @override
  String pwCheckText(PwCheck c) {
    switch (c.kind) {
      case PwCheckKind.length:
        return 'Longitud ${c.value ?? 0} (≥12 recomendado)';
      case PwCheckKind.mixedCase:
        return c.ok
            ? 'Mayúsculas y minúsculas mezcladas'
            : 'Usa mayúsculas y minúsculas';
      case PwCheckKind.digit:
        return c.ok ? 'Contiene dígitos' : 'Añade dígitos';
      case PwCheckKind.symbol:
        if (c.ok) {
          return c.label.contains('中文')
              ? 'Contiene CJK / símbolos'
              : 'Contiene símbolos';
        }
        return 'Añade símbolos o caracteres CJK';
      case PwCheckKind.notInWeakList:
        return c.ok
            ? 'No está en la lista de contraseñas comunes'
            : 'Aparece en la lista de contraseñas comunes';
      case PwCheckKind.noRepeatRun:
        return c.ok
            ? 'Sin caracteres repetidos en racha'
            : 'Tiene ${c.value ?? 0} caracteres idénticos seguidos';
      case PwCheckKind.noSequence:
        return c.ok
            ? 'Sin secuencias consecutivas'
            : 'Tiene una secuencia de teclado/letras/dígitos';
    }
  }

  @override
  String pwLevelLabel(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak => 'Muy débil',
    StrengthKey.weak => 'Débil',
    StrengthKey.medium => 'Aceptable',
    StrengthKey.strong => 'Fuerte',
    StrengthKey.veryStrong => 'Muy fuerte',
  };
  @override
  String pwLevelDesc(StrengthKey key) => switch (key) {
    StrengthKey.veryWeak =>
      'Se rompe trivialmente por fuerza bruta o diccionario: no la uses',
    StrengthKey.weak =>
      'Fácil de descifrar: aumenta la longitud y los tipos de caracteres',
    StrengthKey.medium =>
      'Sirve para uso cotidiano; refuérzala en cuentas sensibles',
    StrengthKey.strong =>
      'Difícil de romper por fuerza bruta con esta configuración',
    StrengthKey.veryStrong =>
      'Con el hardware actual tardaría muchísimo: muy segura',
  };
  @override
  String pwOfflineTime(String duration) =>
      'A 1 billón de intentos/s tardaría unos $duration';
  @override
  String pwOnlineTime(String duration) =>
      'A 1.000 intentos/s tardaría unos $duration';
  @override
  DurationLabels get durationLabels => const DurationLabels(
    year: 'años',
    month: 'meses',
    day: 'días',
    hour: 'horas',
    minute: 'minutos',
    second: 'segundos',
    lessThanSecond: 'menos de 1 segundo',
    overBillionYears: 'más de 10 mil millones de años',
  );

  @override
  String get htTitle => 'Generador htpasswd';
  @override
  String get htBanner =>
      'Genera líneas .htpasswd para autenticación básica de Apache / Nginx. Compatible con bcrypt (-B), APR1 (-m), SHA1 (-s) y texto plano (-p).';
  @override
  String get htMethod => 'Método de cifrado';
  @override
  String get htUsername => 'Usuario';
  @override
  String get htPassword => 'Contraseña';
  @override
  String get htRounds => 'Coste bcrypt (4-15)';
  @override
  String get htSalt => 'Sal APR1 (opcional)';
  @override
  String get htSaltHint => 'Déjalo vacío para generar una sal aleatoria';
  @override
  String get htGenerate => 'Generar htpasswd';
  @override
  String get htOutputHint => 'El resultado aparecerá aquí al pulsar Generar';
  @override
  String get htCommandHint =>
      'Comando equivalente: htpasswd -B/-m/-s/-p; añade la línea a tu archivo .htpasswd';
  @override
  String htMethodLabel(HtpasswdMethod method) => switch (method) {
    HtpasswdMethod.bcrypt => 'bcrypt (-B)',
    HtpasswdMethod.apr1 => 'APR1 / MD5 (-m)',
    HtpasswdMethod.sha1 => 'SHA1 (-s)',
    HtpasswdMethod.plain => 'Texto plano (-p)',
  };
  @override
  String htError(HtpasswdErrorKind kind) => switch (kind) {
    HtpasswdErrorKind.emptyUsername => 'El usuario no puede estar vacío',
    HtpasswdErrorKind.emptyPassword => 'La contraseña no puede estar vacía',
    HtpasswdErrorKind.usernameColon =>
      'El usuario no puede contener dos puntos (:)',
    HtpasswdErrorKind.usernameNewline =>
      'El usuario no puede contener saltos de línea',
    HtpasswdErrorKind.passwordColon =>
      'La contraseña no puede contener dos puntos (:)',
    HtpasswdErrorKind.passwordNewline =>
      'La contraseña no puede contener saltos de línea',
    HtpasswdErrorKind.invalidApr1Salt =>
      'La sal APR1 debe tener 1-8 caracteres de [./0-9A-Za-z]',
    HtpasswdErrorKind.unsupportedMethod => 'Método de cifrado no compatible',
  };

  @override
  String get giTitle => 'Generador .gitignore';
  @override
  String get giBanner =>
      'Elige plantillas de stack o añade reglas propias para generar un .gitignore con un clic, con deduplicación entre plantillas y avisos habituales.';
  @override
  String get giPresets => 'Combinaciones frecuentes';
  @override
  String get giTemplates => 'Plantillas de stack';
  @override
  String get giCustom => 'Reglas personalizadas';
  @override
  String get giCustomHint => 'Una regla por línea, p. ej. *.log o /dist/';
  @override
  String get giHeader => 'Comentario de cabecera';
  @override
  String get giGroupComments => 'Comentario de grupo antes de cada plantilla';
  @override
  String get giSortOrder => 'Salida en orden de la biblioteca';
  @override
  String get giDedupe => 'Deduplicar entre plantillas';
  @override
  String get giGenerate => 'Generar .gitignore';
  @override
  String get giEmpty =>
      'Selecciona al menos una plantilla o escribe reglas propias';
  @override
  String giCategory(String key) => switch (key) {
    'lang' => 'Lenguajes',
    'framework' => 'Frameworks y herramientas',
    'editor' => 'Editores / IDE',
    'os' => 'Sistemas operativos',
    _ => 'Otros',
  };
  @override
  String giPresetName(String id) => switch (id) {
    'frontend' => 'Frontend (Node + Vite)',
    'python' => 'Backend Python',
    'java' => 'Java / Maven',
    'kotlin' => 'Android / Kotlin',
    'go' => 'Servicio Go',
    'rust' => 'Proyecto Rust',
    'cpp' => 'C / C++ (CMake)',
    'php' => 'PHP / Laravel',
    'mobile' => 'Móvil (Flutter / nativo)',
    'ml' => 'Aprendizaje automático / ciencia de datos',
    _ => 'Base común (SO + editores + secretos)',
  };
  @override
  String giWarning(String code) => switch (code) {
    'gi-dedupe' => 'Se eliminaron reglas duplicadas entre plantillas',
    'gi-env-tip' => 'No se ha elegido la plantilla de variables de entorno / secretos: asegúrate de no subir .env ni similares',
    'gi-negation-first' => 'Una regla de excepción (!) aparece antes que las reglas de ignorar y puede no surtir efecto',
    'gi-anchored' => 'Una regla personalizada empieza por / y solo coincidirá en la raíz del repositorio',
    _ => code,
  };
  @override
  String giStats(int templates, int rules, int comments, int duplicates) =>
      '$templates grupos · $rules reglas · $comments comentarios · $duplicates duplicadas eliminadas';

  @override
  String get cronTitle => 'Expresión Cron';
  @override
  String get cronBanner =>
      'Construye expresiones Cron visualmente y consulta las próximas ejecuciones. Compatible con el formato estándar de 7 campos (seg min hora día mes semana año) y el de Linux de 5 campos.';
  @override
  String get cronBuild => 'Construir expresión';
  @override
  String get cronParse => 'Analizar / próximas ejecuciones';
  @override
  String get cronFormat => 'Formato';
  @override
  String get cronPresets => 'Ajustes rápidos';
  @override
  String get cronFieldModeAny => 'Cualquiera';
  @override
  String get cronFieldModeRange => 'Rango';
  @override
  String get cronFieldModeStep => 'Paso';
  @override
  String get cronFieldModeList => 'Valores';
  @override
  String get cronFrom => 'Inicio';
  @override
  String get cronTo => 'Fin';
  @override
  String get cronStep => 'Paso';
  @override
  String get cronListHint => 'Valores separados por coma, p. ej. 1,3,5';
  @override
  String get cronExpr => 'Expresión';
  @override
  String get cronParseInput => 'Analizar una expresión existente';
  @override
  String get cronParseHint => 'Pega una expresión Cron, p. ej. 0 0 * * *';
  @override
  String get cronParseBtn => 'Analizar';
  @override
  String get cronNextTimes => 'Próximas ejecuciones';
  @override
  String get cronNoNext => 'No hay más ejecuciones antes de 2099';
  @override
  String get cronParsedFields => 'Desglose de campos';
  @override
  String cronFieldLabel(CronFieldKey key) => switch (key) {
    CronFieldKey.second => 'seg',
    CronFieldKey.minute => 'min',
    CronFieldKey.hour => 'hora',
    CronFieldKey.day => 'día',
    CronFieldKey.month => 'mes',
    CronFieldKey.week => 'semana',
    CronFieldKey.year => 'año',
  };
  @override
  String cronFieldTip(CronFieldKey key) => kCronFieldMeta[key]!.tip;
  @override
  String cronModeLabel(CronMode mode) => switch (mode) {
    CronMode.any => cronFieldModeAny,
    CronMode.range => cronFieldModeRange,
    CronMode.step => cronFieldModeStep,
    CronMode.list => cronFieldModeList,
  };
  @override
  String cronFormatLabel(CronFormatValue format) => switch (format) {
    CronFormatValue.standard => 'Estándar (seg min hora día mes semana año)',
    CronFormatValue.linux => 'Linux (min hora día mes semana)',
  };
  @override
  String cronPresetLabel(int index) => switch (index) {
    0 => 'Cada segundo',
    1 => 'Cada 30 segundos',
    2 => 'Cada minuto',
    3 => 'Cada 5 minutos',
    4 => 'Cada hora en punto',
    5 => 'Diario a las 00:00',
    6 => 'Lunes a las 09:00',
    7 => 'Día 1 de cada mes a las 00:00',
    _ => '1 de enero a las 00:00',
  };
  @override
  CronLocale get cronLocale => CronLocale.en;

  @override
  String get mockTitle => 'Generador de datos';
  @override
  String get mockBanner =>
      'Genera datos JSON / JSONL / CSV / SQL a partir de plantillas con sintaxis Mock.js. Compatible con @cname, @integer, @date, incrementos |+1 y más.';
  @override
  String get mockTemplate => 'Plantilla (JSON5)';
  @override
  String get mockTemplateHint => "p. ej. { 'id|+1': 1, 'name': '@cname' }";
  @override
  String get mockFormat => 'Formato de salida';
  @override
  String get mockCount => 'Número de filas';
  @override
  String get mockTable => 'Nombre de tabla (SQL)';
  @override
  String get mockCreateTable => 'Incluir CREATE TABLE';
  @override
  String get mockCsvHeader => 'Incluir cabecera CSV';
  @override
  String get mockGenerate => 'Generar datos';
  @override
  String get mockOutputHint => 'El resultado aparecerá aquí al pulsar Generar';
  @override
  String get mockEmptyTemplate => 'La plantilla no puede estar vacía';
  @override
  String get mockParseError =>
      'No se pudo analizar la plantilla: revisa la sintaxis JSON5';
  @override
  String get mockRootError =>
      'La raíz de la plantilla debe ser un objeto ({ ... })';
  @override
  String mockStats(int rows) => 'Se generaron $rows filas';
}
