import 'app_language.dart';

/// 应用级文案（导航、设置、工具页外壳）。
///
/// 工具自己的文案放在各自目录的 `<tool>_lang.dart` 里，见 `lib/ui/tools/<tool>/`。
abstract class AppStrings {
  const AppStrings();

  /// 当前语言对应的文案表。
  static AppStrings of(AppLanguage language) => switch (language) {
    AppLanguage.zhHans => const _ZhHansStrings(),
    AppLanguage.zhHant => const _ZhHantStrings(),
    AppLanguage.en => const _EnStrings(),
    AppLanguage.ja => const _JaStrings(),
    AppLanguage.es => const _EsStrings(),
  };

  String get appTitle;
  String get navCommands;
  String get navTools;
  String get navHandbook;
  String get navSettings;

  String get toolsTitle;
  String get toolsOffline;

  /// 一个工具都没有时的空态标题与补充说明。
  String get toolsEmpty;
  String get toolsEmptyHint;

  /// 「12 个应用」这类计数文案，[count] 为工具数量。
  String toolsCount(int count);

  /// 分类筛选下拉里的「全部分类」。
  String get toolsCategoryAll;

  /// 工具分类名（工具页按分类分组展示）。
  String get toolsCategoryCodec;
  String get toolsCategoryCrypto;
  String get toolsCategoryHash;
  String get toolsCategoryValue;
  String get toolsCategoryFormatter;
  String get toolsCategoryGenerator;
  String get toolsCategoryOther;

  /// 网络工具分类名。
  String get toolsCategoryNetwork;

  /// 运维工具分类名。
  String get toolsCategoryOps;

  /// 工具页搜索框的提示语。
  String get toolsSearchHint;

  /// 工具页搜索时的分区标题。
  String get toolsSearchResults;

  /// 搜索没有结果时的标题与说明。
  String get toolsSearchEmpty;
  String get toolsSearchEmptyHint;

  /// 搜索框里清空按钮的提示。
  String get toolsSearchClear;

  /// 工具页置顶分区标题、图钉提示与计数。
  String get toolsPinned;
  String get pin;
  String get unpin;
  String pinnedCount(int count, int limit);
  String pinLimitReached(int limit);

  String get settingsTitle;
  String get settingsSubtitle;
  String get settingsAppearance;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get settingsLanguage;
  String get settingsLanguageHint;

  /// 桌面端的窗口行为（托盘）。
  String get settingsWindow;
  String get settingsTrayMinimize;
  String get settingsTrayHint;

  /// 设置页置顶设置卡片。
  String get settingsPinned;
  String get settingsPinnedLimit;
  String get settingsPinnedHint;

  /// 系统托盘菜单里的两个动作。
  String get trayShowWindow;
  String get trayQuit;

  /// 系统托盘菜单里的「显示主题」子菜单标题；语言子菜单标题复用 [settingsLanguage]。
  String get trayTheme;
  String get settingsAbout;
  String get aboutDescription;
  String get aboutVersion;
  String get aboutRepo;
  String get aboutRepoAction;
  String get aboutLinkCopied;

  /// 设置页的开发者信息与问题反馈。
  String get settingsDeveloper;
  String get aboutIssue;
  String get aboutIssueAction;
  String get linkOpenFailed;
  String get settingsFootnote;
}

class _ZhHansStrings extends AppStrings {
  const _ZhHansStrings();

  @override
  String get appTitle => '开发助手';
  @override
  String get navCommands => '命令';
  @override
  String get navTools => '工具';
  @override
  String get navHandbook => '手册';
  @override
  String get navSettings => '设置';
  @override
  String get toolsTitle => '工具';
  @override
  String get toolsOffline => '全部内置，离线可用';
  @override
  String get toolsEmpty => '暂无内置工具';
  @override
  String get toolsEmptyHint => '内置工具正在陆续补充，敬请期待。';
  @override
  String toolsCount(int count) => '$count 个应用';
  @override
  String get toolsCategoryAll => '全部分类';
  @override
  String get toolsCategoryCodec => '编解码';
  @override
  String get toolsCategoryCrypto => '加解密';
  @override
  String get toolsCategoryHash => '哈希';
  @override
  String get toolsCategoryValue => '值计算';
  @override
  String get toolsCategoryFormatter => '格式化';
  @override
  String get toolsCategoryGenerator => '生成器';
  @override
  String get toolsCategoryOther => '其他';
  @override
  String get toolsCategoryNetwork => '网络工具';
  @override
  String get toolsCategoryOps => '运维工具';
  @override
  String get toolsSearchHint => '搜索工具名称 / 分类名';
  @override
  String get toolsSearchResults => '搜索结果';
  @override
  String get toolsSearchEmpty => '没有匹配的工具';
  @override
  String get toolsSearchEmptyHint => '换个关键词试试，或者点右边的叉清空搜索框。';
  @override
  String get toolsSearchClear => '清空搜索';

  @override
  String get toolsPinned => '置顶工具';
  @override
  String get pin => '置顶';
  @override
  String get unpin => '取消置顶';
  @override
  String pinnedCount(int count, int limit) => '已置顶 $count / $limit';
  @override
  String pinLimitReached(int limit) => '每个页面最多置顶 $limit 项，可在设置页调整上限';
  @override
  String get settingsTitle => '设置';
  @override
  String get settingsSubtitle => '外观与语言，只保存在本机';
  @override
  String get settingsAppearance => '外观';
  @override
  String get themeSystem => '跟随系统';
  @override
  String get themeLight => '浅色';
  @override
  String get themeDark => '深色';
  @override
  String get settingsLanguage => '语言';
  @override
  String get settingsLanguageHint => '界面文案立即切换，选择会保存在本机。';
  @override
  String get settingsWindow => '窗口';
  @override
  String get settingsTrayMinimize => '关闭窗口时收进系统托盘';
  @override
  String get settingsTrayHint => '关掉窗口后应用仍在托盘里运行，点托盘图标或菜单项可以恢复。';
  @override
  String get settingsPinned => '置顶';
  @override
  String get settingsPinnedLimit => '每页置顶数量';
  @override
  String get settingsPinnedHint =>
      '点工具、命令或手册卡片右上角的图钉即可置顶或取消，置顶项排在所在页面最前面；每个页面分别计算上限。';

  @override
  String get trayShowWindow => '显示主界面';
  @override
  String get trayQuit => '退出';
  @override
  String get trayTheme => '显示主题';
  @override
  String get settingsAbout => '关于';
  @override
  String get aboutDescription => '命令 + 内置工具，全部离线可用。';
  @override
  String get aboutVersion => '版本';
  @override
  String get aboutRepo => '开源地址';
  @override
  String get aboutRepoAction => '复制链接';
  @override
  String get aboutLinkCopied => '仓库链接已复制';
  @override
  String get settingsDeveloper => '开发者';
  @override
  @override
  String get aboutIssue => '问题反馈';
  @override
  String get aboutIssueAction => '提交 Issue';
  @override
  String get linkOpenFailed => '无法打开链接，请稍后重试';
  @override
  String get settingsFootnote => '设置保存在本机，不会上传。';
}

class _ZhHantStrings extends AppStrings {
  const _ZhHantStrings();

  @override
  String get appTitle => '開發助手';
  @override
  String get navCommands => '命令';
  @override
  String get navTools => '工具';
  @override
  String get navHandbook => '手冊';
  @override
  String get navSettings => '設定';
  @override
  String get toolsTitle => '工具';
  @override
  String get toolsOffline => '全部內建，離線可用';
  @override
  String get toolsEmpty => '暫無內建工具';
  @override
  String get toolsEmptyHint => '內建工具正在陸續補充，敬請期待。';
  @override
  String toolsCount(int count) => '$count 個應用';
  @override
  String get toolsCategoryAll => '全部分類';
  @override
  String get toolsCategoryCodec => '編解碼';
  @override
  String get toolsCategoryCrypto => '加解密';
  @override
  String get toolsCategoryHash => '雜湊';
  @override
  String get toolsCategoryValue => '值計算';
  @override
  String get toolsCategoryFormatter => '格式化';
  @override
  String get toolsCategoryGenerator => '產生器';
  @override
  String get toolsCategoryOther => '其他';
  @override
  String get toolsCategoryNetwork => '網路工具';
  @override
  String get toolsCategoryOps => '運維工具';
  @override
  String get toolsSearchHint => '搜尋工具名稱 / 分類名';
  @override
  String get toolsSearchResults => '搜尋結果';
  @override
  String get toolsSearchEmpty => '沒有符合的工具';
  @override
  String get toolsSearchEmptyHint => '換個關鍵字試試，或點右邊的叉清空搜尋框。';
  @override
  String get toolsSearchClear => '清空搜尋';

  @override
  String get toolsPinned => '置頂工具';
  @override
  String get pin => '置頂';
  @override
  String get unpin => '取消置頂';
  @override
  String pinnedCount(int count, int limit) => '已置頂 $count / $limit';
  @override
  String pinLimitReached(int limit) => '每個頁面最多置頂 $limit 項，可在設定頁調整上限';
  @override
  String get settingsTitle => '設定';
  @override
  String get settingsSubtitle => '外觀與語言，只儲存在本機';
  @override
  String get settingsAppearance => '外觀';
  @override
  String get themeSystem => '跟隨系統';
  @override
  String get themeLight => '淺色';
  @override
  String get themeDark => '深色';
  @override
  String get settingsLanguage => '語言';
  @override
  String get settingsLanguageHint => '介面文字立即切換，選擇會儲存在本機。';
  @override
  String get settingsWindow => '視窗';
  @override
  String get settingsTrayMinimize => '關閉視窗時收進系統匣';
  @override
  String get settingsTrayHint => '關掉視窗後應用程式仍在系統匣執行，點圖示或選單項即可恢復。';
  @override
  String get settingsPinned => '置頂';
  @override
  String get settingsPinnedLimit => '每頁置頂數量';
  @override
  String get settingsPinnedHint =>
      '點工具、命令或手冊卡片右上角的圖釘即可置頂或取消，置頂項目排在所在頁面最前面；每個頁面分別計算上限。';

  @override
  String get trayShowWindow => '顯示主畫面';
  @override
  String get trayQuit => '結束';
  @override
  String get trayTheme => '顯示主題';
  @override
  String get settingsAbout => '關於';
  @override
  String get aboutDescription => '命令 + 內建工具，全部離線可用。';
  @override
  String get aboutVersion => '版本';
  @override
  String get aboutRepo => '開源位址';
  @override
  String get aboutRepoAction => '複製連結';
  @override
  String get aboutLinkCopied => '已複製倉庫連結';
  @override
  String get settingsDeveloper => '開發者';
  @override
  @override
  String get aboutIssue => '問題回報';
  @override
  String get aboutIssueAction => '提交 Issue';
  @override
  String get linkOpenFailed => '無法開啟連結，請稍後再試';
  @override
  String get settingsFootnote => '設定儲存在本機，不會上傳。';
}

class _EnStrings extends AppStrings {
  const _EnStrings();

  @override
  String get appTitle => 'Develop Assistant';
  @override
  String get navCommands => 'Commands';
  @override
  String get navTools => 'Tools';
  @override
  String get navHandbook => 'Handbook';
  @override
  String get navSettings => 'Settings';
  @override
  String get toolsTitle => 'Tools';
  @override
  String get toolsOffline => 'All built in, works offline';
  @override
  String get toolsEmpty => 'No tools yet';
  @override
  String get toolsEmptyHint => 'Built-in tools are being added one by one.';
  @override
  String toolsCount(int count) => '$count apps';
  @override
  String get toolsCategoryAll => 'All categories';
  @override
  String get toolsCategoryCodec => 'Encode';
  @override
  String get toolsCategoryCrypto => 'Crypto';
  @override
  String get toolsCategoryHash => 'Hash';
  @override
  String get toolsCategoryValue => 'Value Calc';
  @override
  String get toolsCategoryFormatter => 'Format';
  @override
  String get toolsCategoryGenerator => 'Generator';
  @override
  String get toolsCategoryOther => 'Other';
  @override
  String get toolsCategoryNetwork => 'Network';
  @override
  String get toolsCategoryOps => 'Ops';
  @override
  String get toolsSearchHint => 'Search tool or category name';
  @override
  String get toolsSearchResults => 'Results';
  @override
  String get toolsSearchEmpty => 'No matching tools';
  @override
  String get toolsSearchEmptyHint =>
      'Try another keyword, or tap the cross to clear the search.';
  @override
  String get toolsSearchClear => 'Clear search';

  @override
  String get toolsPinned => 'Pinned tools';
  @override
  String get pin => 'Pin';
  @override
  String get unpin => 'Unpin';
  @override
  String pinnedCount(int count, int limit) => 'Pinned $count / $limit';
  @override
  String pinLimitReached(int limit) =>
      'You can pin up to $limit items per page; change it in Settings';
  @override
  String get settingsTitle => 'Settings';
  @override
  String get settingsSubtitle =>
      'Appearance and language, stored on this device';
  @override
  String get settingsAppearance => 'Appearance';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get settingsLanguage => 'Language';
  @override
  String get settingsLanguageHint =>
      'UI text switches immediately; the choice is saved on this device.';
  @override
  String get settingsWindow => 'Window';
  @override
  String get settingsTrayMinimize => 'Minimize to the system tray on close';
  @override
  String get settingsTrayHint =>
      'The app keeps running in the tray after the window closes; click the tray icon or its menu to bring it back.';
  @override
  String get settingsPinned => 'Pinning';
  @override
  String get settingsPinnedLimit => 'Pin limit per page';
  @override
  String get settingsPinnedHint =>
      'Tap the pin at the top-right of a tool, command or handbook card to pin or unpin it. Pinned items come first on their page; the limit applies to each page separately.';

  @override
  String get trayShowWindow => 'Show window';
  @override
  String get trayQuit => 'Quit';
  @override
  String get trayTheme => 'Theme';
  @override
  String get settingsAbout => 'About';
  @override
  String get aboutDescription => 'Commands and built-in tools, all offline.';
  @override
  String get aboutVersion => 'Version';
  @override
  String get aboutRepo => 'Repository';
  @override
  String get aboutRepoAction => 'Copy link';
  @override
  String get aboutLinkCopied => 'Repository link copied';
  @override
  String get settingsDeveloper => 'Developer';
  @override
  @override
  String get aboutIssue => 'Feedback';
  @override
  String get aboutIssueAction => 'Submit an issue';
  @override
  String get linkOpenFailed => 'Could not open the link. Please try again.';
  @override
  String get settingsFootnote => 'Settings stay on this device.';
}

class _JaStrings extends AppStrings {
  const _JaStrings();

  @override
  String get appTitle => '開発アシスタント';
  @override
  String get navCommands => 'コマンド';
  @override
  String get navTools => 'ツール';
  @override
  String get navHandbook => 'ハンドブック';
  @override
  String get navSettings => '設定';
  @override
  String get toolsTitle => 'ツール';
  @override
  String get toolsOffline => 'すべて内蔵、オフラインで動作';
  @override
  String get toolsEmpty => '内蔵ツールはまだありません';
  @override
  String get toolsEmptyHint => '内蔵ツールは順次追加していきます。';
  @override
  String toolsCount(int count) => '$count 個のアプリ';
  @override
  String get toolsCategoryAll => 'すべての分類';
  @override
  String get toolsCategoryCodec => 'エンコード';
  @override
  String get toolsCategoryCrypto => '暗号';
  @override
  String get toolsCategoryHash => 'ハッシュ';
  @override
  String get toolsCategoryValue => '値計算';
  @override
  String get toolsCategoryFormatter => 'フォーマット';
  @override
  String get toolsCategoryGenerator => 'ジェネレーター';
  @override
  String get toolsCategoryOther => 'その他';
  @override
  String get toolsCategoryNetwork => 'ネットワークツール';
  @override
  String get toolsCategoryOps => '運用ツール';
  @override
  String get toolsSearchHint => 'ツール名 / 分類名で検索';
  @override
  String get toolsSearchResults => '検索結果';
  @override
  String get toolsSearchEmpty => '該当するツールがありません';
  @override
  String get toolsSearchEmptyHint => '別のキーワードを試すか、右の × で検索をクリアしてください。';
  @override
  String get toolsSearchClear => '検索をクリア';

  @override
  String get toolsPinned => 'ピン留めしたツール';
  @override
  String get pin => 'ピン留め';
  @override
  String get unpin => 'ピン留めを解除';
  @override
  String pinnedCount(int count, int limit) => 'ピン留め $count / $limit';
  @override
  String pinLimitReached(int limit) =>
      '1 ページあたり最大 $limit 件までピン留めできます。設定で変更できます';
  @override
  String get settingsTitle => '設定';
  @override
  String get settingsSubtitle => '外観と言語、この端末にのみ保存';
  @override
  String get settingsAppearance => '外観';
  @override
  String get themeSystem => 'システム';
  @override
  String get themeLight => 'ライト';
  @override
  String get themeDark => 'ダーク';
  @override
  String get settingsLanguage => '言語';
  @override
  String get settingsLanguageHint => '画面の文言はすぐに切り替わります。選択はこの端末に保存されます。';
  @override
  String get settingsWindow => 'ウインドウ';
  @override
  String get settingsTrayMinimize => '閉じるときタスクトレイに格納する';
  @override
  String get settingsTrayHint => '閉じてもトレイで動作を続け、アイコンやメニューから元に戻せます。';
  @override
  String get settingsPinned => 'ピン留め';
  @override
  String get settingsPinnedLimit => '1 ページあたりの上限';
  @override
  String get settingsPinnedHint =>
      'ツール・コマンド・ハンドブックのカード右上のピンを押すとピン留め／解除できます。ピン留めした項目は各ページの先頭に表示され、上限はページごとに適用されます。';

  @override
  String get trayShowWindow => 'ウインドウを表示';
  @override
  String get trayQuit => '終了';
  @override
  String get trayTheme => '表示テーマ';
  @override
  String get settingsAbout => 'このアプリについて';
  @override
  String get aboutDescription => 'コマンドと内蔵ツール。すべてオフラインで使えます。';
  @override
  String get aboutVersion => 'バージョン';
  @override
  String get aboutRepo => 'リポジトリ';
  @override
  String get aboutRepoAction => 'リンクをコピー';
  @override
  String get aboutLinkCopied => 'リポジトリのリンクをコピーしました';
  @override
  String get settingsDeveloper => '開発者';
  @override
  @override
  String get aboutIssue => 'フィードバック';
  @override
  String get aboutIssueAction => 'Issue を送信';
  @override
  String get linkOpenFailed => 'リンクを開けませんでした。もう一度お試しください。';
  @override
  String get settingsFootnote => '設定はこの端末にのみ保存されます。';
}

class _EsStrings extends AppStrings {
  const _EsStrings();

  @override
  String get appTitle => 'Asistente de desarrollo';
  @override
  String get navCommands => 'Comandos';
  @override
  String get navTools => 'Herramientas';
  @override
  String get navHandbook => 'Manual';
  @override
  String get navSettings => 'Ajustes';
  @override
  String get toolsTitle => 'Herramientas';
  @override
  String get toolsOffline => 'Todo integrado, funciona sin conexión';
  @override
  String get toolsEmpty => 'Aún no hay herramientas';
  @override
  String get toolsEmptyHint =>
      'Las herramientas integradas se irán añadiendo poco a poco.';
  @override
  String toolsCount(int count) => '$count aplicaciones';
  @override
  String get toolsCategoryAll => 'Todas las categorías';
  @override
  String get toolsCategoryCodec => 'Codificación';
  @override
  String get toolsCategoryCrypto => 'Cifrado';
  @override
  String get toolsCategoryHash => 'Hash';

  @override
  String get toolsCategoryValue => 'Cálculo';
  @override
  String get toolsCategoryFormatter => 'Formato';
  @override
  String get toolsCategoryGenerator => 'Generador';
  @override
  String get toolsCategoryOther => 'Otros';
  @override
  String get toolsCategoryNetwork => 'Herramientas de red';
  @override
  String get toolsCategoryOps => 'Operaciones';
  @override
  @override
  String get toolsSearchHint => 'Buscar herramienta o categoría';
  @override
  String get toolsSearchResults => 'Resultados';
  @override
  String get toolsSearchEmpty => 'Ninguna herramienta coincide';
  @override
  String get toolsSearchEmptyHint =>
      'Prueba con otra palabra o toca la cruz para limpiar la búsqueda.';
  @override
  String get toolsSearchClear => 'Limpiar búsqueda';

  @override
  String get toolsPinned => 'Herramientas fijadas';
  @override
  String get pin => 'Fijar';
  @override
  String get unpin => 'Quitar';
  @override
  String pinnedCount(int count, int limit) => 'Fijados $count / $limit';
  @override
  String pinLimitReached(int limit) =>
      'Puedes fijar hasta $limit elementos por página; cámbialo en Ajustes';
  @override
  String get settingsTitle => 'Ajustes';
  @override
  String get settingsSubtitle =>
      'Apariencia e idioma, guardados en este dispositivo';
  @override
  String get settingsAppearance => 'Apariencia';
  @override
  String get themeSystem => 'Sistema';
  @override
  String get themeLight => 'Claro';
  @override
  String get themeDark => 'Oscuro';
  @override
  String get settingsLanguage => 'Idioma';
  @override
  String get settingsLanguageHint =>
      'Los textos de la interfaz cambian al instante; la elección se guarda en este dispositivo.';
  @override
  String get settingsWindow => 'Ventana';
  @override
  String get settingsTrayMinimize => 'Minimizar a la bandeja al cerrar';
  @override
  String get settingsTrayHint =>
      'La aplicación sigue en la bandeja tras cerrar la ventana; pulsa el icono o su menú para recuperarla.';
  @override
  String get settingsPinned => 'Elementos fijados';
  @override
  String get settingsPinnedLimit => 'Límite por página';
  @override
  String get settingsPinnedHint =>
      'Toca el alfiler en la esquina superior derecha de una tarjeta de herramienta, comando o manual para fijarla o quitarla. Los elementos fijados aparecen primero en su página; el límite se aplica a cada página por separado.';

  @override
  String get trayShowWindow => 'Mostrar ventana';
  @override
  String get trayQuit => 'Salir';
  @override
  String get trayTheme => 'Tema';
  @override
  String get settingsAbout => 'Acerca de';
  @override
  String get aboutDescription =>
      'Comandos y herramientas integradas, todo sin conexión.';
  @override
  String get aboutVersion => 'Versión';
  @override
  String get aboutRepo => 'Repositorio';
  @override
  String get aboutRepoAction => 'Copiar enlace';
  @override
  String get aboutLinkCopied => 'Enlace del repositorio copiado';
  @override
  String get settingsDeveloper => 'Desarrollador';
  @override
  @override
  String get aboutIssue => 'Comentarios';
  @override
  String get aboutIssueAction => 'Enviar un issue';
  @override
  String get linkOpenFailed =>
      'No se pudo abrir el enlace. Inténtalo de nuevo.';
  @override
  String get settingsFootnote => 'Los ajustes se quedan en este dispositivo.';
}
