import 'package:flutter/material.dart';

import '../../../../l10n/app_i18n.dart';
import '../../../../theme/app_theme.dart';
import '../../../widgets/mono_field.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../generator_common.dart';
import 'nginx_config.dart';
import 'nginx_config_lang.dart';
import 'nginx_config_strings.dart';

class NginxConfigPage extends StatefulWidget {
  const NginxConfigPage({super.key});

  @override
  State<NginxConfigPage> createState() => _NginxConfigPageState();
}

class _NginxConfigPageState extends State<NginxConfigPage> {
  NginxConfig _c = NginxConfig();
  final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{};
  final TextEditingController _confCtrl = TextEditingController();
  final TextEditingController _deployCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _confCtrl.dispose();
    _deployCtrl.dispose();
    super.dispose();
  }

  Map<String, String> _allValues() => <String, String>{
    'site-name': _c.siteName,
    'server-name': _c.serverName,
    'listen-port': _c.listenPort,
    'cert-file': _c.certFile,
    'key-file': _c.keyFile,
    'root': _c.root,
    'index': _c.index,
    'charset': _c.charset,
    'client-max-body': _c.clientMaxBody,
    'redirect-to': _c.redirectTo,
    'error-page': _c.errorPage,
    'upstream': _c.upstream,
    'proxy-timeout': _c.proxyTimeout,
    'proxy-cache-time': _c.proxyCacheTime,
    'fastcgi': _c.fastcgi,
    'php-root': _c.phpRoot,
    'fastcgi-cache-time': _c.fastcgiCacheTime,
    'keepalive-timeout': _c.keepaliveTimeout,
    'hsts-max-age': _c.hstsMaxAge,
    'auth-file': _c.authFile,
    'ip-list': _c.ipList,
    'anti-leech-domains': _c.antiLeechDomains,
    'cors-origin': _c.corsOrigin,
    'limit-rate': _c.limitRate,
    'limit-burst': _c.limitBurst,
    'limit-conn-num': _c.limitConnNum,
  };

  void _syncControllers() {
    final values = _allValues();
    for (final entry in values.entries) {
      final ctrl = _fields[entry.key];
      if (ctrl != null && ctrl.text != entry.value) ctrl.text = entry.value;
    }
  }

  void _applyPreset(NginxPresetId id) {
    applyNginxPreset(_c, id);
    _syncControllers();
    setState(() {});
  }

  void _reset() {
    _c = NginxConfig();
    _syncControllers();
    setState(() {});
  }

  Widget _field(
    String key,
    String label,
    String Function() read,
    void Function(String) write, {
    String? hint,
    double width = 200,
  }) {
    final controller = _fields.putIfAbsent(
      key,
      () => TextEditingController(text: read()),
    );
    return SizedBox(
      width: width,
      child: LabeledField(
        label: label,
        child: ToolField(
          fieldKey: Key('nginx-$key'),
          controller: controller,
          hint: hint,
          onChanged: (v) => setState(() => write(v)),
        ),
      ),
    );
  }

  Widget _area(
    String key,
    String label,
    String Function() read,
    void Function(String) write,
    String hint,
  ) {
    final s = ngs;
    final controller = _fields.putIfAbsent(
      key,
      () => TextEditingController(text: read()),
    );
    return MonoField(
      fieldKey: Key('nginx-$key'),
      label: label,
      hint: hint,
      controller: controller,
      onCopy: () => copyGeneratorText(context, controller.text, 'nginx-$key'),
      copyTooltip: s.copy,
      minLines: 2,
      maxLines: 4,
      onChanged: (v) => setState(() => write(v)),
    );
  }

  Widget _toggle(
    String key,
    String label,
    bool value,
    void Function(bool) write,
  ) {
    return FilterChip(
      key: Key('nginx-toggle-$key'),
      label: Text(label),
      selected: value,
      onSelected: (v) => setState(() => write(v)),
      labelStyle: TextStyle(
        fontSize: 12,
        color: value ? AppColors.primary : AppColors.textSecondary,
      ),
      selectedColor: AppColors.primaryContainer,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: value ? AppColors.primary : AppColors.outline),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _copy(String text) async {
    if (text.isEmpty) return;
    await copyGeneratorText(context, text, 'nginx-conf');
  }

  void _setText(TextEditingController ctrl, String text) {
    if (ctrl.text != text) ctrl.value = TextEditingValue(text: text);
  }

  @override
  Widget build(BuildContext context) {
    final s = ngs;
    final text = toolText(kNginxConfigLang);
    final c = _c;
    final plan = buildNginxPlan(c);
    _setText(_confCtrl, plan.conf);
    _setText(_deployCtrl, plan.deploy.join('\n'));

    final isProxy = c.mode == NginxMode.proxy;
    final isPhp = c.mode == NginxMode.php;

    return ToolScaffold(
      title: text.name,
      subtitle: text.tagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeneratorBanner(message: s.banner),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.presets,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    for (var i = 0; i < NginxPresetId.values.length; i++)
                      Tooltip(
                        message: s.presetDesc(NginxPresetId.values[i]),
                        child: OutlinedButton(
                          key: Key('nginx-preset-$i'),
                          onPressed: () =>
                              _applyPreset(NginxPresetId.values[i]),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: BorderSide(color: AppColors.outline),
                            textStyle: TextStyle(fontSize: 12, fontFamily: appTextFontFamily(context)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                          ),
                          child: Text(s.presetName(NginxPresetId.values[i])),
                        ),
                      ),
                    TextButton.icon(
                      key: const Key('nginx-reset'),
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt_rounded, size: 15),
                      label: Text(s.reset),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(s.siteTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    _field(
                      'site-name',
                      s.siteName,
                      () => c.siteName,
                      (v) => c.siteName = v,
                      width: 170,
                    ),
                    _field(
                      'server-name',
                      s.serverName,
                      () => c.serverName,
                      (v) => c.serverName = v,
                      width: 280,
                    ),
                    _field(
                      'listen-port',
                      s.listenPort,
                      () => c.listenPort,
                      (v) => c.listenPort = v,
                      width: 120,
                    ),
                    _field(
                      'root',
                      s.root,
                      () => c.root,
                      (v) => c.root = v,
                      width: 240,
                    ),
                    _field(
                      'index',
                      s.index,
                      () => c.index,
                      (v) => c.index = v,
                      width: 190,
                    ),
                    _field(
                      'charset',
                      s.charset,
                      () => c.charset,
                      (v) => c.charset = v,
                      width: 120,
                    ),
                    _field(
                      'client-max-body',
                      s.clientMaxBody,
                      () => c.clientMaxBody,
                      (v) => c.clientMaxBody = v,
                      width: 140,
                    ),
                    _field(
                      'redirect-to',
                      s.redirectTo,
                      () => c.redirectTo,
                      (v) => c.redirectTo = v,
                      width: 260,
                    ),
                    _field(
                      'error-page',
                      s.errorPage,
                      () => c.errorPage,
                      (v) => c.errorPage = v,
                      width: 180,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _sectionTitle(s.modeTitle),
                ToolChoiceBar<NginxMode>(
                  keyPrefix: 'nginx-mode',
                  value: c.mode,
                  options: [
                    for (final m in NginxMode.values) (m, s.modeName(m)),
                  ],
                  onChanged: (v) => setState(() => c.mode = v),
                ),
                const SizedBox(height: 6),
                Text(
                  s.modeHint(c.mode),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _toggle('https', s.https, c.https, (v) => c.https = v),
                    _toggle('http2', s.http2, c.http2, (v) => c.http2 = v),
                    _toggle(
                      'redirect-https',
                      s.redirectHttps,
                      c.redirectHttps,
                      (v) => c.redirectHttps = v,
                    ),
                    _toggle(
                      'access-log',
                      s.accessLog,
                      c.accessLog,
                      (v) => c.accessLog = v,
                    ),
                    _toggle(
                      'error-log',
                      s.errorLog,
                      c.errorLog,
                      (v) => c.errorLog = v,
                    ),
                  ],
                ),
                if (c.https) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _field(
                        'cert-file',
                        s.certFile,
                        () => c.certFile,
                        (v) => c.certFile = v,
                        width: 300,
                      ),
                      _field(
                        'key-file',
                        s.keyFile,
                        () => c.keyFile,
                        (v) => c.keyFile = v,
                        width: 300,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (isProxy) ...[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionTitle(s.proxyTitle),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      _field(
                        'proxy-timeout',
                        s.proxyTimeout,
                        () => c.proxyTimeout,
                        (v) => c.proxyTimeout = v,
                        width: 150,
                      ),
                      _field(
                        'proxy-cache-time',
                        s.proxyCacheTime,
                        () => c.proxyCacheTime,
                        (v) => c.proxyCacheTime = v,
                        width: 150,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _area(
                    'upstream',
                    s.upstream,
                    () => c.upstream,
                    (v) => c.upstream = v,
                    'http://127.0.0.1:8080',
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _toggle(
                        'keep-host',
                        s.keepHost,
                        c.keepHost,
                        (v) => c.keepHost = v,
                      ),
                      _toggle(
                        'websocket',
                        s.websocket,
                        c.websocket,
                        (v) => c.websocket = v,
                      ),
                      _toggle(
                        'real-ip',
                        s.realIp,
                        c.realIp,
                        (v) => c.realIp = v,
                      ),
                      _toggle(
                        'upstream-keepalive',
                        s.upstreamKeepalive,
                        c.upstreamKeepalive,
                        (v) => c.upstreamKeepalive = v,
                      ),
                      _toggle(
                        'proxy-cache',
                        s.proxyCache,
                        c.proxyCache,
                        (v) => c.proxyCache = v,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (isPhp) ...[
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _sectionTitle(s.phpTitle),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      _field(
                        'fastcgi',
                        s.fastcgi,
                        () => c.fastcgi,
                        (v) => c.fastcgi = v,
                        width: 260,
                      ),
                      _field(
                        'php-root',
                        s.phpRoot,
                        () => c.phpRoot,
                        (v) => c.phpRoot = v,
                        width: 240,
                      ),
                      _field(
                        'fastcgi-cache-time',
                        s.fastcgiCacheTime,
                        () => c.fastcgiCacheTime,
                        (v) => c.fastcgiCacheTime = v,
                        width: 150,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _toggle(
                        'fastcgi-cache',
                        s.fastcgiCache,
                        c.fastcgiCache,
                        (v) => c.fastcgiCache = v,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(s.perfTitle),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    LabeledField(
                      label: s.expires,
                      child: ToolDropdown<String>(
                        key: const Key('nginx-expires'),
                        value: c.expires,
                        width: 130,
                        options: [
                          (s.expiresOff, ''),
                          for (final e in kExpiresOptions) (e, e),
                        ],
                        onChanged: (v) => setState(() => c.expires = v),
                      ),
                    ),
                    LabeledField(
                      label: s.gzipLevel,
                      child: ToolDropdown<String>(
                        key: const Key('nginx-gzip-level'),
                        value: c.gzipLevel,
                        width: 100,
                        options: [for (final lv in kGzipLevels) (lv, lv)],
                        onChanged: (v) => setState(() => c.gzipLevel = v),
                      ),
                    ),
                    _field(
                      'keepalive-timeout',
                      s.keepaliveTimeout,
                      () => c.keepaliveTimeout,
                      (v) => c.keepaliveTimeout = v,
                      width: 150,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _toggle('gzip', s.gzip, c.gzip, (v) => c.gzip = v),
                    _toggle(
                      'gzip-types',
                      s.gzipTypes,
                      c.gzipTypes,
                      (v) => c.gzipTypes = v,
                    ),
                    _toggle(
                      'cache-immutable',
                      s.cacheImmutable,
                      c.cacheImmutable,
                      (v) => c.cacheImmutable = v,
                    ),
                    _toggle(
                      'gzip-static',
                      s.gzipStatic,
                      c.gzipStatic,
                      (v) => c.gzipStatic = v,
                    ),
                    _toggle(
                      'sendfile',
                      s.sendfile,
                      c.sendfile,
                      (v) => c.sendfile = v,
                    ),
                    _toggle(
                      'open-file-cache',
                      s.openFileCache,
                      c.openFileCache,
                      (v) => c.openFileCache = v,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ToolCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(s.secTitle),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _toggle(
                      'server-tokens-off',
                      s.serverTokensOff,
                      c.serverTokensOff,
                      (v) => c.serverTokensOff = v,
                    ),
                    _toggle(
                      'security-headers',
                      s.securityHeaders,
                      c.securityHeaders,
                      (v) => c.securityHeaders = v,
                    ),
                    _toggle(
                      'deny-hidden',
                      s.denyHidden,
                      c.denyHidden,
                      (v) => c.denyHidden = v,
                    ),
                    _toggle(
                      'deny-backup',
                      s.denyBackup,
                      c.denyBackup,
                      (v) => c.denyBackup = v,
                    ),
                    _toggle('hsts', s.hsts, c.hsts, (v) => c.hsts = v),
                    _toggle(
                      'basic-auth',
                      s.basicAuth,
                      c.basicAuth,
                      (v) => c.basicAuth = v,
                    ),
                    _toggle(
                      'anti-leech',
                      s.antiLeech,
                      c.antiLeech,
                      (v) => c.antiLeech = v,
                    ),
                    _toggle('cors', s.cors, c.cors, (v) => c.cors = v),
                    _toggle(
                      'limit-methods',
                      s.limitMethods,
                      c.limitMethods,
                      (v) => c.limitMethods = v,
                    ),
                    _toggle('deny-ua', s.denyUa, c.denyUa, (v) => c.denyUa = v),
                    _toggle(
                      'limit-req',
                      s.limitReq,
                      c.limitReq,
                      (v) => c.limitReq = v,
                    ),
                    _toggle(
                      'limit-conn',
                      s.limitConn,
                      c.limitConn,
                      (v) => c.limitConn = v,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LabeledField(
                  label: s.ipMode,
                  child: ToolChoiceBar<NginxIpMode>(
                    keyPrefix: 'nginx-ip-mode',
                    value: c.ipMode,
                    options: [
                      for (final m in NginxIpMode.values) (m, s.ipModeName(m)),
                    ],
                    onChanged: (v) => setState(() => c.ipMode = v),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    if (c.hsts)
                      _field(
                        'hsts-max-age',
                        s.hstsMaxAge,
                        () => c.hstsMaxAge,
                        (v) => c.hstsMaxAge = v,
                        width: 170,
                      ),
                    if (c.basicAuth)
                      _field(
                        'auth-file',
                        s.authFile,
                        () => c.authFile,
                        (v) => c.authFile = v,
                        width: 260,
                      ),
                    if (c.antiLeech)
                      _field(
                        'anti-leech-domains',
                        s.antiLeechDomains,
                        () => c.antiLeechDomains,
                        (v) => c.antiLeechDomains = v,
                        width: 280,
                      ),
                    if (c.cors)
                      _field(
                        'cors-origin',
                        s.corsOrigin,
                        () => c.corsOrigin,
                        (v) => c.corsOrigin = v,
                        width: 250,
                      ),
                    if (c.limitReq) ...[
                      _field(
                        'limit-rate',
                        s.limitRate,
                        () => c.limitRate,
                        (v) => c.limitRate = v,
                        width: 140,
                      ),
                      _field(
                        'limit-burst',
                        s.limitBurst,
                        () => c.limitBurst,
                        (v) => c.limitBurst = v,
                        width: 120,
                      ),
                      _toggle(
                        'limit-no-delay',
                        s.limitNoDelay,
                        c.limitNoDelay,
                        (v) => c.limitNoDelay = v,
                      ),
                    ],
                    if (c.limitConn)
                      _field(
                        'limit-conn-num',
                        s.limitConnNum,
                        () => c.limitConnNum,
                        (v) => c.limitConnNum = v,
                        width: 150,
                      ),
                  ],
                ),
                if (c.ipMode != NginxIpMode.off) ...[
                  const SizedBox(height: 10),
                  _area(
                    'ip-list',
                    s.ipList,
                    () => c.ipList,
                    (v) => c.ipList = v,
                    '192.168.1.0/24',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (plan.errors.isNotEmpty)
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final code in plan.errors)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: ErrorLine(
                        key: Key('nginx-error-$code'),
                        message: s.error(code),
                      ),
                    ),
                ],
              ),
            ),
          if (plan.errors.isEmpty) ...[
            if (plan.warnings.isNotEmpty) ...[
              ToolCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final code in plan.warnings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                s.warning(code),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${s.outputTitle} · ${plan.fileName}',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        key: const Key('nginx-copy'),
                        onPressed: () => _copy(plan.conf),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: Text(s.copy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  MonoField(
                    fieldKey: const Key('nginx-conf'),
                    label: s.confLabel,
                    hint: s.confLabel,
                    controller: _confCtrl,
                    onCopy: () => _copy(_confCtrl.text),
                    copyTooltip: s.copy,
                    minLines: 10,
                    maxLines: 18,
                    readOnly: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ToolCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.deployLabel,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _copy(_deployCtrl.text),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: Text(s.copy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  MonoField(
                    fieldKey: const Key('nginx-deploy'),
                    label: s.deployLabel,
                    hint: s.deployLabel,
                    controller: _deployCtrl,
                    onCopy: () => _copy(_deployCtrl.text),
                    copyTooltip: s.copy,
                    minLines: 5,
                    maxLines: 12,
                    readOnly: true,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
