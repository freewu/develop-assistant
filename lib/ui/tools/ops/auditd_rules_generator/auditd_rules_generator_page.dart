import 'package:flutter/material.dart';

import '../../../../theme/app_theme.dart';
import '../../../widgets/result_row.dart';
import '../../../widgets/tool_controls.dart';
import '../../../widgets/tool_scaffold.dart';
import '../../generator/ops_l10n.dart';
import '../../other/ops_widgets.dart';
import '../../other/other_common.dart';
import 'auditd_rules_generator_core.dart';

const OpsL10n _l = OpsL10n(<String, List<String>>{
  'auditd 审计规则生成器': <String>[
    'auditd 審計規則產生器',
    'auditd rules generator',
    'auditd 監査ルールジェネレーター',
    'Generador de reglas auditd',
  ],
  '可视化生成 Linux auditd 规则文件，覆盖文件监控、系统调用、特权命令与全局控制，附部署验证与查询命令': <String>[
    '視覺化產生 Linux auditd 規則檔案，涵蓋檔案監控、系統呼叫、特權命令與全域控制，附部署驗證與查詢命令',
    'Visually generate a Linux auditd rules file covering file watches, syscalls, privileged commands and global controls, with deploy, verify and query commands',
    'Linux の auditd ルールファイルを視覚的に生成。ファイル監視、システムコール、特権コマンド、グローバル制御に対応し、デプロイ検証と検索コマンドも出力',
    'Genera visualmente el archivo de reglas de auditd para Linux con vigilancia de archivos, llamadas al sistema, comandos privilegiados y controles globales, además de comandos de despliegue, verificación y consulta',
  ],
  '场景预设': <String>['情境預設', 'Presets', 'シナリオプリセット', 'Preajustes'],
  '规则锁定': <String>['規則鎖定', 'rules locked', 'ルールロック', 'reglas bloqueadas'],
  '{w} 个 watch · {s} 组 syscall · 缓冲 {b}': <String>[
    '{w} 個 watch · {s} 組 syscall · 緩衝 {b}',
    '{w} watches · {s} syscall groups · backlog {b}',
    '{w} 個の watch · {s} 組の syscall · バッファ {b}',
    '{w} watch · {s} grupos syscall · búfer {b}',
  ],
  '全局控制与架构': <String>[
    '全域控制與架構',
    'Global controls & architecture',
    'グローバル制御とアーキテクチャ',
    'Controles globales y arquitectura',
  ],
  '主机架构': <String>[
    '主機架構',
    'Host architecture',
    'ホストアーキテクチャ',
    'Arquitectura del host',
  ],
  'x86_64（b64 + b32 兼容）': <String>[
    'x86_64（b64 + b32 相容）',
    'x86_64 (b64 + b32 compatible)',
    'x86_64（b64 + b32 互換）',
    'x86_64 (b64 + b32 compatible)',
  ],
  'x86_64（仅 b64）': <String>[
    'x86_64（僅 b64）',
    'x86_64 (b64 only)',
    'x86_64（b64 のみ）',
    'x86_64 (solo b64)',
  ],
  'aarch64 / arm64（仅 b64）': <String>[
    'aarch64 / arm64（僅 b64）',
    'aarch64 / arm64 (b64 only)',
    'aarch64 / arm64（b64 のみ）',
    'aarch64 / arm64 (solo b64)',
  ],
  'backlog 缓冲区（-b）': <String>[
    'backlog 緩衝區（-b）',
    'Backlog buffer (-b)',
    'backlog バッファ（-b）',
    'Búfer backlog (-b)',
  ],
  '失败模式（-f）': <String>[
    '失敗模式（-f）',
    'Failure mode (-f)',
    '失敗モード（-f）',
    'Modo de fallo (-f)',
  ],
  '0 · 静默丢弃': <String>[
    '0 · 靜默丟棄',
    '0 · silent drop',
    '0 · 静かに破棄',
    '0 · descartar en silencio',
  ],
  '1 · printk 告警（推荐）': <String>[
    '1 · printk 告警（建議）',
    '1 · printk warning (recommended)',
    '1 · printk 警告（推奨）',
    '1 · aviso printk (recomendado)',
  ],
  '2 · panic 内核崩溃': <String>[
    '2 · panic 核心崩潰',
    '2 · panic kernel crash',
    '2 · panic カーネルクラッシュ',
    '2 · panic y caída del kernel',
  ],
  '消息速率限制（-r，0 为不限）': <String>[
    '訊息速率限制（-r，0 為不限）',
    'Message rate limit (-r, 0 = unlimited)',
    'メッセージレート制限（-r、0 は無制限）',
    'Límite de velocidad (-r, 0 = ilimitado)',
  ],
  'backlog 等待时间（毫秒）': <String>[
    'backlog 等待時間（毫秒）',
    'Backlog wait time (ms)',
    'backlog 待機時間（ミリ秒）',
    'Tiempo de espera backlog (ms)',
  ],
  '开头 -D 清空已有规则': <String>[
    '開頭 -D 清空已有規則',
    'Start with -D to clear existing rules',
    '先頭の -D で既存ルールをクリア',
    'Empezar con -D para borrar reglas existentes',
  ],
  '--loginuid-immutable 固定登录审计 UID': <String>[
    '--loginuid-immutable 固定登入審計 UID',
    '--loginuid-immutable to pin login audit UID',
    '--loginuid-immutable でログイン監査 UID を固定',
    '--loginuid-immutable para fijar el UID de auditoría de sesión',
  ],
  '末尾 -e 2 锁定规则（修改需重启）': <String>[
    '結尾 -e 2 鎖定規則（修改需重啟）',
    'End with -e 2 to lock rules (reboot to modify)',
    '末尾の -e 2 でルールをロック（変更は再起動が必要）',
    'Terminar con -e 2 para bloquear reglas (reiniciar para modificar)',
  ],
  'printk：在内核日志打印告警（推荐）。缓冲区常用 8192–32768；-r 0 表示不限制消息速率（推荐）。生成规则会按主机架构为每个系统调用规则同时输出 arch=b64 与 arch=b32。':
      <String>[
        'printk：在核心日誌列印告警（建議）。緩衝區常用 8192–32768；-r 0 表示不限制訊息速率（建議）。產生規則會依主機架構為每個系統呼叫規則同時輸出 arch=b64 與 arch=b32。',
        'printk: log warnings to the kernel log (recommended). Common backlog values are 8192-32768; -r 0 means no rate limit (recommended). Syscall rules are emitted for arch=b64 and arch=b32 according to host architecture.',
        'printk：カーネルログに警告を出力（推奨）。バッファは通常 8192〜32768、-r 0 はレート制限なし（推奨）。システムコールルールはホストアーキテクチャに応じて arch=b64 と arch=b32 を同時に出力します。',
        'printk: registra avisos en el log del kernel (recomendado). Búfer habitual 8192–32768; -r 0 significa sin límite de velocidad (recomendado). Las reglas de syscall se generan para arch=b64 y arch=b32 según la arquitectura del host.',
      ],
  '文件与目录监控（watch）': <String>[
    '檔案與目錄監控（watch）',
    'File & directory watches',
    'ファイルとディレクトリ監視（watch）',
    'Vigilancia de archivos y directorios (watch)',
  ],
  '已选 {n} / {total}': <String>[
    '已選 {n} / {total}',
    'Selected {n} / {total}',
    '選択 {n} / {total}',
    'Seleccionados {n} / {total}',
  ],
  '已选 {n} / {total} 组': <String>[
    '已選 {n} / {total} 組',
    'Selected {n} / {total} groups',
    '選択 {n} / {total} 組',
    'Seleccionados {n} / {total} grupos',
  ],
  '全选': <String>['全選', 'Select all', 'すべて選択', 'Seleccionar todo'],
  '清空': <String>['清空', 'Clear', 'クリア', 'Limpiar'],
  '权限': <String>['權限', 'perm', '権限', 'permiso'],
  '自定义 watch 路径': <String>[
    '自訂 watch 路徑',
    'Custom watch paths',
    'カスタム watch パス',
    'Rutas watch personalizadas',
  ],
  '添加路径': <String>['新增路徑', 'Add path', 'パスを追加', 'Añadir ruta'],
  '请输入自定义 watch 路径': <String>[
    '請輸入自訂 watch 路徑',
    'Please enter a custom watch path',
    'カスタム watch パスを入力してください',
    'Introduce una ruta watch personalizada',
  ],
  '删除': <String>['刪除', 'Remove', '削除', 'Eliminar'],
  '（可选，同一路径不要与预置规则重复）': <String>[
    '（選填，同一路徑不要與預設規則重複）',
    '(optional; do not duplicate preset paths)',
    '（任意。プリセットと同一パスは重複させない）',
    '(opcional; no dupliques rutas de los preajustes)',
  ],
  '暂无自定义 watch。可添加业务配置、证书、密钥目录等需要监控写入与属性变更的路径。': <String>[
    '暫無自訂 watch。可新增業務設定、憑證、金鑰目錄等需要監控寫入與屬性變更的路徑。',
    'No custom watches yet. Add business configs, certificates or key directories that need write/attribute monitoring.',
    'カスタム watch はまだありません。業務設定、証明書、鍵ディレクトリなど、書き込みや属性変更を監視したいパスを追加できます。',
    'Aún no hay watch personalizados. Añade configuraciones, certificados o directorios de claves que necesiten vigilar escrituras y atributos.',
  ],
  'watch 权限：r 读取、w 写入、x 执行、a 属性变更；修改文件通常使用 -p wa。目录 watch 不会递归监控子目录，子目录需要单独添加。':
      <String>[
        'watch 權限：r 讀取、w 寫入、x 執行、a 屬性變更；修改檔案通常使用 -p wa。目錄 watch 不會遞迴監控子目錄，子目錄需要單獨新增。',
        'Watch perms: r read, w write, x execute, a attribute change; file modifications usually use -p wa. Directory watches are not recursive; add subdirectories separately.',
        'watch 権限：r 読み取り、w 書き込み、x 実行、a 属性変更。ファイル変更は通常 -p wa を使用。ディレクトリ watch はサブディレクトリを再帰監視しないため個別に追加してください。',
        'Permisos watch: r lectura, w escritura, x ejecución, a cambio de atributos; para modificar archivos suele usarse -p wa. La vigilancia de directorios no es recursiva; añade los subdirectorios por separado.',
      ],
  '系统调用与特权命令规则': <String>[
    '系統呼叫與特權命令規則',
    'Syscall & privileged command rules',
    'システムコールと特権コマンドのルール',
    'Reglas de syscall y comandos privilegiados',
  ],
  '特权命令路径列表（每行一个，生成 path + perm=x 规则，key=privileged）': <String>[
    '特權命令路徑清單（每行一個，產生 path + perm=x 規則，key=privileged）',
    'Privileged command paths (one per line, generates path + perm=x rules, key=privileged)',
    '特権コマンドのパス一覧（1 行に 1 つ、path + perm=x ルールを生成、key=privileged）',
    'Lista de rutas de comandos privilegiados (una por línea, genera reglas path + perm=x, key=privileged)',
  ],
  '这些规则要求路径真实存在：不同发行版可能位于 /usr/sbin 或 /sbin，未安装 sudo / polkit 等组件的精简系统请先删除不存在的路径；部署步骤会自动生成路径存在性检查命令。':
      <String>[
        '這些規則要求路徑真實存在：不同發行版可能位於 /usr/sbin 或 /sbin，未安裝 sudo / polkit 等元件的精簡系統請先刪除不存在的路徑；部署步驟會自動產生路徑存在性檢查命令。',
        'These rules require the paths to exist: locations vary between /usr/sbin and /sbin across distros; on minimal systems without sudo/polkit remove missing paths first. Deploy steps generate a path existence check.',
        'これらのルールはパスが実在する必要があります。ディストリビューションにより /usr/sbin や /sbin に置かれる場合があり、sudo や polkit などがない最小構成では存在しないパスを先に削除してください。デプロイ手順にパス存在確認コマンドが自動生成されます。',
        'Estas reglas requieren que las rutas existan: según la distribución pueden estar en /usr/sbin o /sbin; en sistemas mínimos sin sudo/polkit elimina primero las rutas inexistentes. Los pasos de despliegue generan una comprobación de existencia.',
      ],
  '自定义规则（高级）': <String>[
    '自訂規則（進階）',
    'Custom rules (advanced)',
    'カスタムルール（上級）',
    'Reglas personalizadas (avanzado)',
  ],
  '每行一条 audit 规则，原样追加到生成文件末尾': <String>[
    '每行一條 audit 規則，原樣附加到產生檔案結尾',
    'One audit rule per line, appended verbatim to the end of the file',
    '1 行に 1 つの audit ルール。生成ファイルの末尾にそのまま追加されます',
    'Una regla audit por línea, añadida tal cual al final del archivo generado',
  ],
  '支持 -w、-a、-A、-W 等 auditctl 规则语法；以 # 开头的注释行也会原样保留。不要在自定义规则里重复添加 -D 或 -e 2。':
      <String>[
        '支援 -w、-a、-A、-W 等 auditctl 規則語法；以 # 開頭的註解行也會原樣保留。不要在自訂規則裡重複加入 -D 或 -e 2。',
        'Supports auditctl rule syntax such as -w, -a, -A, -W; comment lines starting with # are preserved. Do not duplicate -D or -e 2 in custom rules.',
        '-w、-a、-A、-W などの auditctl 構文に対応。# で始まるコメント行もそのまま保持されます。カスタムルールで -D や -e 2 を重複して書かないでください。',
        'Admite sintaxis auditctl como -w, -a, -A, -W; las líneas de comentario con # se conservan. No dupliques -D ni -e 2 en las reglas personalizadas.',
      ],
  '校验结果': <String>[
    '校驗結果',
    'Validation result',
    '検証結果',
    'Resultado de validación',
  ],
  '共 {total} 条（错误 {err} / 警告 {warn}）': <String>[
    '共 {total} 條（錯誤 {err} / 警告 {warn}）',
    '{total} item(s) (errors {err} / warnings {warn})',
    '{total} 件（エラー {err} / 警告 {warn}）',
    '{total} elemento(s) (errores {err} / avisos {warn})',
  ],
  '校验通过，未发现错误或警告。': <String>[
    '校驗通過，未發現錯誤或警告。',
    'Validation passed with no errors or warnings.',
    '検証成功。エラーや警告はありません。',
    'Validación correcta sin errores ni avisos.',
  ],
  '错误': <String>['錯誤', 'Error', 'エラー', 'Error'],
  '警告': <String>['警告', 'Warning', '警告', 'Aviso'],
  '生成结果': <String>['產生結果', 'Generated result', '生成結果', 'Resultado generado'],
  '复制': <String>['複製', 'Copy', 'コピー', 'Copiar'],
  '已复制': <String>['已複製', 'Copied', 'コピーしました', 'Copiado'],
  '部署与验证': <String>[
    '部署與驗證',
    'Deploy & verify',
    'デプロイと検証',
    'Despliegue y verificación',
  ],
  '查询命令': <String>['查詢命令', 'Query commands', '検索コマンド', 'Comandos de consulta'],
  '说明与安全建议': <String>[
    '說明與安全建議',
    'Notes & security tips',
    '説明とセキュリティ推奨事項',
    'Notas y consejos de seguridad',
  ],
  '风险等级': <String>['風險等級', 'Risk level', 'リスクレベル', 'Nivel de riesgo'],
  '高': <String>['高', 'High', '高', 'Alto'],
  '中': <String>['中', 'Medium', '中', 'Medio'],
  '低': <String>['低', 'Low', '低', 'Bajo'],
  '安全基线（推荐）': <String>[
    '安全基準（建議）',
    'Security baseline (recommended)',
    'セキュリティベースライン（推奨）',
    'Línea base de seguridad (recomendada)',
  ],
  '最小化（身份与提权）': <String>[
    '最小化（身分與提權）',
    'Minimal (identity & escalation)',
    '最小構成（身元と権限昇格）',
    'Mínimo (identidad y escalada)',
  ],
  '等保 / OSPP 合规加固': <String>[
    '等保 / OSPP 合規強化',
    'MLPS / OSPP compliance hardening',
    '等保 / OSPP コンプライアンス強化',
    'Refuerzo de cumplimiento MLPS / OSPP',
  ],
  '容器 / K8s 宿主机': <String>[
    '容器 / K8s 主機',
    'Container / K8s host',
    'コンテナ / K8s ホスト',
    'Host de contenedores / K8s',
  ],
  '入侵排查（高强度）': <String>[
    '入侵排查（高強度）',
    'Incident response (high intensity)',
    '侵入調査（高強度）',
    'Investigación de incidentes (alta intensidad)',
  ],
  '身份与认证配置': <String>[
    '身分與認證設定',
    'Identity & authentication',
    'ID と認証設定',
    'Identidad y autenticación',
  ],
  '远程访问与密钥': <String>[
    '遠端存取與金鑰',
    'Remote access & keys',
    'リモートアクセスと鍵',
    'Acceso remoto y claves',
  ],
  '计划任务与系统启动': <String>[
    '排程任務與系統啟動',
    'Scheduled tasks & boot',
    'スケジュールタスクと起動',
    'Tareas programadas y arranque',
  ],
  '内核与引导文件': <String>[
    '核心與引導檔案',
    'Kernel & boot files',
    'カーネルとブートファイル',
    'Kernel y archivos de arranque',
  ],
  '审计自身保护': <String>[
    '審計自身保護',
    'Audit self-protection',
    '監査自体の保護',
    'Autoprotección de auditoría',
  ],
  '登录记录': <String>[
    '登入記錄',
    'Login records',
    'ログイン記録',
    'Registros de inicio de sesión',
  ],
  '容器与编排（按需选择）': <String>[
    '容器與編排（按需選擇）',
    'Containers & orchestration (optional)',
    'コンテナとオーケストレーション（必要に応じて）',
    'Contenedores y orquestación (opcional)',
  ],
  '用户账户文件': <String>[
    '使用者帳戶檔案',
    'User account file',
    'ユーザーアカウントファイル',
    'Archivo de cuentas de usuario',
  ],
  '新增用户、修改 shell/UID 等': <String>[
    '新增使用者、修改 shell/UID 等',
    'Create users, change shell/UID, etc.',
    'ユーザー追加、shell/UID 変更など',
    'Crear usuarios, cambiar shell/UID, etc.',
  ],
  '密码哈希文件': <String>[
    '密碼雜湊檔案',
    'Password hash file',
    'パスワードハッシュファイル',
    'Archivo de hashes de contraseñas',
  ],
  '密码修改、账户锁定状态变更': <String>[
    '密碼修改、帳戶鎖定狀態變更',
    'Password changes and account lock state changes',
    'パスワード変更やアカウントロック状態の変更',
    'Cambios de contraseña y de bloqueo de cuenta',
  ],
  '用户组文件': <String>['群組檔案', 'Group file', 'グループファイル', 'Archivo de grupos'],
  '用户组与成员变更': <String>[
    '群組與成員變更',
    'Group and member changes',
    'グループとメンバーの変更',
    'Cambios de grupos y miembros',
  ],
  '组密码文件': <String>[
    '群組密碼檔案',
    'Group password file',
    'グループパスワードファイル',
    'Archivo de contraseñas de grupo',
  ],
  '组密码与管理员变更': <String>[
    '群組密碼與管理員變更',
    'Group password and admin changes',
    'グループパスワードと管理者の変更',
    'Cambios de contraseña y administradores de grupo',
  ],
  'sudo 主配置': <String>[
    'sudo 主設定',
    'sudo main config',
    'sudo メイン設定',
    'Configuración principal de sudo',
  ],
  'sudo 权限规则变更': <String>[
    'sudo 權限規則變更',
    'sudo policy rule changes',
    'sudo 権限ルールの変更',
    'Cambios en las reglas de permisos sudo',
  ],
  'sudo 子配置目录': <String>[
    'sudo 子設定目錄',
    'sudo drop-in directory',
    'sudo サブ設定ディレクトリ',
    'Directorio de configuración adicional de sudo',
  ],
  'sudoers.d 下授权文件增删改': <String>[
    'sudoers.d 下授權檔案新增刪改',
    'Add, edit or delete files under sudoers.d',
    'sudoers.d 配下の認証ファイルの追加・変更・削除',
    'Añadir, editar o eliminar archivos en sudoers.d',
  ],
  'PAM 配置目录': <String>[
    'PAM 設定目錄',
    'PAM config directory',
    'PAM 設定ディレクトリ',
    'Directorio de configuración PAM',
  ],
  '登录认证模块配置变更': <String>[
    '登入認證模組設定變更',
    'Login auth module config changes',
    'ログイン認証モジュール設定の変更',
    'Cambios en la configuración de módulos de autenticación',
  ],
  'PAM 安全策略': <String>[
    'PAM 安全策略',
    'PAM security policy',
    'PAM セキュリティポリシー',
    'Política de seguridad PAM',
  ],
  'limits、access.conf 等策略文件': <String>[
    'limits、access.conf 等策略檔案',
    'limits, access.conf and other policy files',
    'limits、access.conf などのポリシーファイル',
    'Archivos de política como limits y access.conf',
  ],
  'SSH 配置与主机密钥': <String>[
    'SSH 設定與主機金鑰',
    'SSH config & host keys',
    'SSH 設定とホスト鍵',
    'Configuración SSH y claves de host',
  ],
  'sshd_config、主机私钥、authorized_keys 等变更': <String>[
    'sshd_config、主機私鑰、authorized_keys 等變更',
    'sshd_config, host private keys and authorized_keys changes',
    'sshd_config、ホスト秘密鍵、authorized_keys などの変更',
    'Cambios en sshd_config, claves privadas del host y authorized_keys',
  ],
  '系统 crontab': <String>[
    '系統 crontab',
    'System crontab',
    'システム crontab',
    'Crontab del sistema',
  ],
  '系统级定时任务配置': <String>[
    '系統級排程任務設定',
    'System-wide cron configuration',
    'システム全体の cron 設定',
    'Configuración de cron del sistema',
  ],
  'cron.d 目录': <String>[
    'cron.d 目錄',
    'cron.d directory',
    'cron.d ディレクトリ',
    'Directorio cron.d',
  ],
  '定时任务片段新增与修改': <String>[
    '排程任務片段新增與修改',
    'Cron fragment additions and edits',
    'cron フラグメントの追加と変更',
    'Añadir y editar fragmentos de cron',
  ],
  '用户 crontab 目录': <String>[
    '使用者 crontab 目錄',
    'User crontab directory',
    'ユーザー crontab ディレクトリ',
    'Directorio crontab de usuario',
  ],
  'crontab -e 创建/修改用户任务': <String>[
    'crontab -e 建立/修改使用者任務',
    'crontab -e creates or edits user jobs',
    'crontab -e でユーザータスクを作成・変更',
    'crontab -e crea o edita tareas de usuario',
  ],
  'systemd 自定义 Unit': <String>[
    'systemd 自訂 Unit',
    'systemd custom units',
    'systemd カスタム Unit',
    'Unidades systemd personalizadas',
  ],
  '新增或修改自定义 service/timer': <String>[
    '新增或修改自訂 service/timer',
    'Add or edit custom services/timers',
    'カスタム service/timer の追加・変更',
    'Añadir o editar service/timer personalizados',
  ],
  'systemd 系统 Unit': <String>[
    'systemd 系統 Unit',
    'systemd system units',
    'systemd システム Unit',
    'Unidades systemd del sistema',
  ],
  '系统自带 service 文件被篡改': <String>[
    '系統內建 service 檔案被篡改',
    'System service files tampered with',
    'システム付属の service ファイルの改ざん',
    'Archivos service del sistema manipulados',
  ],
  'vmlinuz、initramfs、grub 配置变更': <String>[
    'vmlinuz、initramfs、grub 設定變更',
    'vmlinuz, initramfs and grub config changes',
    'vmlinuz、initramfs、grub 設定の変更',
    'Cambios en vmlinuz, initramfs y configuración de grub',
  ],
  'auditd 主配置': <String>[
    'auditd 主設定',
    'auditd main config',
    'auditd メイン設定',
    'Configuración principal de auditd',
  ],
  '防止篡改审计日志目录、轮转与失败策略': <String>[
    '防止篡改審計日誌目錄、輪替與失敗策略',
    'Protect audit log dir, rotation and failure policy from tampering',
    '監査ログディレクトリ、ローテーション、失敗ポリシーの改ざん防止',
    'Protege el directorio de logs, la rotación y la política de fallos de auditoría',
  ],
  '审计规则目录': <String>[
    '審計規則目錄',
    'Audit rules directory',
    '監査ルールディレクトリ',
    'Directorio de reglas de auditoría',
  ],
  '监控审计规则文件被修改或删除': <String>[
    '監控審計規則檔案被修改或刪除',
    'Detect edits or deletion of audit rule files',
    '監査ルールファイルの変更や削除を監視',
    'Detecta cambios o borrado de archivos de reglas de auditoría',
  ],
  'lastlog 登录记录': <String>[
    'lastlog 登入記錄',
    'lastlog login records',
    'lastlog ログイン記録',
    'Registros de inicio de sesión lastlog',
  ],
  '最近登录信息被清空或篡改': <String>[
    '最近登入資訊被清空或篡改',
    'Recent login info cleared or tampered with',
    '最近のログイン情報の消去や改ざん',
    'Información de inicio de sesión reciente borrada o manipulada',
  ],
  'wtmp 成功登录记录': <String>[
    'wtmp 成功登入記錄',
    'wtmp successful login records',
    'wtmp 成功ログイン記録',
    'Registros de inicios exitosos wtmp',
  ],
  '登录/登出记录被删除或篡改': <String>[
    '登入/登出記錄被刪除或篡改',
    'Login/logout records deleted or tampered with',
    'ログイン・ログアウト記録の削除や改ざん',
    'Registros de inicio/cierre de sesión borrados o manipulados',
  ],
  'btmp 失败登录记录': <String>[
    'btmp 失敗登入記錄',
    'btmp failed login records',
    'btmp 失敗ログイン記録',
    'Registros de inicios fallidos btmp',
  ],
  '暴力破解失败记录被清除': <String>[
    '暴力破解失敗記錄被清除',
    'Brute-force failure records cleared',
    'ブルートフォース失敗記録の消去',
    'Registros de fuerza bruta eliminados',
  ],
  'Docker 配置目录': <String>[
    'Docker 設定目錄',
    'Docker config directory',
    'Docker 設定ディレクトリ',
    'Directorio de configuración de Docker',
  ],
  'daemon.json、证书与配置变更': <String>[
    'daemon.json、憑證與設定變更',
    'daemon.json, certificate and config changes',
    'daemon.json、証明書と設定の変更',
    'Cambios en daemon.json, certificados y configuración',
  ],
  'Docker Socket': <String>[
    'Docker Socket',
    'Docker Socket',
    'Docker ソケット',
    'Socket de Docker',
  ],
  'Docker API socket 属性与访问权限变更': <String>[
    'Docker API socket 屬性與存取權限變更',
    'Docker API socket attribute and access changes',
    'Docker API ソケットの属性とアクセス権限の変更',
    'Cambios de atributos y permisos del socket de API de Docker',
  ],
  'containerd 配置目录': <String>[
    'containerd 設定目錄',
    'containerd config directory',
    'containerd 設定ディレクトリ',
    'Directorio de configuración de containerd',
  ],
  'containerd config.toml 等变更': <String>[
    'containerd config.toml 等變更',
    'containerd config.toml changes',
    'containerd config.toml などの変更',
    'Cambios en containerd config.toml, etc.',
  ],
  'Kubernetes 配置目录': <String>[
    'Kubernetes 設定目錄',
    'Kubernetes config directory',
    'Kubernetes 設定ディレクトリ',
    'Directorio de configuración de Kubernetes',
  ],
  'kubelet、apiserver、kubeconfig 与 PKI 变更': <String>[
    'kubelet、apiserver、kubeconfig 與 PKI 變更',
    'kubelet, apiserver, kubeconfig and PKI changes',
    'kubelet、apiserver、kubeconfig、PKI の変更',
    'Cambios en kubelet, apiserver, kubeconfig y PKI',
  ],
  '时间修改': <String>['時間修改', 'Time changes', '時刻変更', 'Cambios de hora'],
  'adjtimex / settimeofday / clock_settime，防止篡改日志时间线': <String>[
    'adjtimex / settimeofday / clock_settime，防止篡改日誌時間線',
    'adjtimex / settimeofday / clock_settime to prevent log timeline tampering',
    'adjtimex / settimeofday / clock_settime。ログのタイムライン改ざんを防止',
    'adjtimex / settimeofday / clock_settime para evitar manipular la línea temporal de los logs',
  ],
  '主机名与域名': <String>[
    '主機名稱與網域',
    'Hostname & domain',
    'ホスト名とドメイン',
    'Nombre de host y dominio',
  ],
  'sethostname / setdomainname，检测系统标识变更': <String>[
    'sethostname / setdomainname，偵測系統識別變更',
    'sethostname / setdomainname to detect system identity changes',
    'sethostname / setdomainname。システム識別の変更を検知',
    'sethostname / setdomainname para detectar cambios de identidad del sistema',
  ],
  '身份切换与提权': <String>[
    '身分切換與提權',
    'Identity switching & escalation',
    'ID 切替と権限昇格',
    'Cambio de identidad y escalada',
  ],
  'setuid/setgid 等系统调用 + execve 时 uid!=euid 或 gid!=egid（setuid 程序）': <String>[
    'setuid/setgid 等系統呼叫 + execve 時 uid!=euid 或 gid!=egid（setuid 程式）',
    'setuid/setgid syscalls plus execve where uid!=euid or gid!=egid (setuid binaries)',
    'setuid/setgid などの syscall と、uid!=euid または gid!=egid の execve（setuid バイナリ）',
    'llamadas setuid/setgid más execve con uid!=euid o gid!=egid (binarios setuid)',
  ],
  '权限与属性修改': <String>[
    '權限與屬性修改',
    'Permission & attribute changes',
    '権限と属性の変更',
    'Cambios de permisos y atributos',
  ],
  'chmod / chown / xattr，按交互用户（auid>=1000）过滤降低守护进程噪声': <String>[
    'chmod / chown / xattr，依互動使用者（auid>=1000）過濾降低守護程序雜訊',
    'chmod / chown / xattr filtered by interactive user (auid>=1000) to reduce daemon noise',
    'chmod / chown / xattr。対話ユーザー（auid>=1000）で絞り込みデーモンのノイズを低減',
    'chmod / chown / xattr filtrados por usuario interactivo (auid>=1000) para reducir ruido de demonios',
  ],
  '文件删除与重命名': <String>[
    '檔案刪除與重新命名',
    'File deletion & rename',
    'ファイル削除とリネーム',
    'Borrado y renombrado de archivos',
  ],
  'unlink / unlinkat / rename / renameat，按交互用户过滤': <String>[
    'unlink / unlinkat / rename / renameat，依互動使用者過濾',
    'unlink / unlinkat / rename / renameat filtered by interactive user',
    'unlink / unlinkat / rename / renameat。対話ユーザーで絞り込み',
    'unlink / unlinkat / rename / renameat filtrados por usuario interactivo',
  ],
  '特权命令执行': <String>[
    '特權命令執行',
    'Privileged command execution',
    '特権コマンド実行',
    'Ejecución de comandos privilegiados',
  ],
  '对 sudo、su、passwd 等二进制执行做 path + perm=x 监控（路径可编辑）': <String>[
    '對 sudo、su、passwd 等二進位執行做 path + perm=x 監控（路徑可編輯）',
    'path + perm=x monitoring for executing sudo, su, passwd, etc. (paths editable)',
    'sudo、su、passwd などの実行を path + perm=x で監視（パスは編集可能）',
    'Vigilancia path + perm=x de la ejecución de sudo, su, passwd, etc. (rutas editables)',
  ],
  '内核模块加载/卸载': <String>[
    '核心模組載入/卸載',
    'Kernel module load/unload',
    'カーネルモジュールのロード/アンロード',
    'Carga y descarga de módulos del kernel',
  ],
  'init_module / finit_module / delete_module，检测内核 rootkit': <String>[
    'init_module / finit_module / delete_module，偵測核心 rootkit',
    'init_module / finit_module / delete_module to detect kernel rootkits',
    'init_module / finit_module / delete_module。カーネル rootkit を検知',
    'init_module / finit_module / delete_module para detectar rootkits del kernel',
  ],
  '挂载与卸载': <String>[
    '掛載與卸載',
    'Mount & unmount',
    'マウントとアンマウント',
    'Montaje y desmontaje',
  ],
  'mount / umount2，按交互用户过滤': <String>[
    'mount / umount2，依互動使用者過濾',
    'mount / umount2 filtered by interactive user',
    'mount / umount2。対話ユーザーで絞り込み',
    'mount / umount2 filtrados por usuario interactivo',
  ],
  '进程跟踪与命名空间': <String>[
    '行程追蹤與命名空間',
    'Process tracing & namespaces',
    'プロセストレースと名前空間',
    'Seguimiento de procesos y espacios de nombres',
  ],
  'ptrace / unshare / setns，排查进程注入、容器逃逸与调试行为': <String>[
    'ptrace / unshare / setns，排查行程注入、容器逃逸與除錯行為',
    'ptrace / unshare / setns to investigate injection, container escapes and debugging',
    'ptrace / unshare / setns。プロセス注入、コンテナエスケープ、デバッグ行為の調査に',
    'ptrace / unshare / setns para investigar inyección de procesos, escapes de contenedores y depuración',
  ],
  'backlog 缓冲区（-b）必须是 64 到 4194304 之间的整数': <String>[
    'backlog 緩衝區（-b）必須是 64 到 4194304 之間的整數',
    'Backlog buffer (-b) must be an integer between 64 and 4194304',
    'backlog バッファ（-b）は 64 から 4194304 の整数である必要があります',
    'El búfer backlog (-b) debe ser un entero entre 64 y 4194304',
  ],
  '失败模式（-f）只能为 0、1 或 2': <String>[
    '失敗模式（-f）只能為 0、1 或 2',
    'Failure mode (-f) must be 0, 1 or 2',
    '失敗モード（-f）は 0、1、2 のいずれかである必要があります',
    'El modo de fallo (-f) debe ser 0, 1 o 2',
  ],
  '消息速率限制（-r）必须是 0 到 10000 之间的整数（0 表示不限制）': <String>[
    '訊息速率限制（-r）必須是 0 到 10000 之間的整數（0 表示不限制）',
    'Message rate limit (-r) must be an integer between 0 and 10000 (0 = unlimited)',
    'メッセージレート制限（-r）は 0 から 10000 の整数である必要があります（0 は制限なし）',
    'El límite de velocidad (-r) debe ser un entero entre 0 y 10000 (0 = ilimitado)',
  ],
  'backlog 等待时间必须是 0 到 3600000 之间的整数（毫秒）': <String>[
    'backlog 等待時間必須是 0 到 3600000 之間的整數（毫秒）',
    'Backlog wait time must be an integer between 0 and 3600000 (ms)',
    'backlog 待機時間は 0 から 3600000 の整数（ミリ秒）である必要があります',
    'El tiempo de espera backlog debe ser un entero entre 0 y 3600000 (ms)',
  ],
  '自定义 watch 路径不能为空': <String>[
    '自訂 watch 路徑不能為空',
    'Custom watch path cannot be empty',
    'カスタム watch パスは空にできません',
    'La ruta watch personalizada no puede estar vacía',
  ],
  '自定义 watch 路径必须以 / 开头且不能包含空白字符：{path}': <String>[
    '自訂 watch 路徑必須以 / 開頭且不能包含空白字元：{path}',
    'Custom watch path must start with / and contain no whitespace: {path}',
    'カスタム watch パスは / で始まり空白文字を含まない必要があります：{path}',
    'La ruta watch personalizada debe empezar por / y sin espacios: {path}',
  ],
  'watch 路径重复：{path}': <String>[
    'watch 路徑重複：{path}',
    'Duplicate watch path: {path}',
    'watch パスが重複しています：{path}',
    'Ruta watch duplicada: {path}',
  ],
  '自定义 watch 权限无效（仅支持 r、w、x、a 的组合且不能重复）：{perm}': <String>[
    '自訂 watch 權限無效（僅支援 r、w、x、a 的組合且不能重複）：{perm}',
    'Invalid custom watch permissions (only unique combinations of r, w, x, a): {perm}',
    'カスタム watch 権限が無効です（r、w、x、a の重複なしの組み合わせのみ）：{perm}',
    'Permisos watch personalizados no válidos (solo combinaciones únicas de r, w, x, a): {perm}',
  ],
  '自定义 watch key 无效（仅允许字母、数字、下划线、点号和连字符）：{key}': <String>[
    '自訂 watch key 無效（僅允許字母、數字、底線、點號和連字號）：{key}',
    'Invalid custom watch key (letters, digits, underscore, dot and hyphen only): {key}',
    'カスタム watch key が無効です（英数字、アンダースコア、ドット、ハイフンのみ）：{key}',
    'Clave watch personalizada no válida (solo letras, dígitos, guion bajo, punto y guion): {key}',
  ],
  '特权命令路径必须是绝对路径且不能包含空白字符：{path}': <String>[
    '特權命令路徑必須是絕對路徑且不能包含空白字元：{path}',
    'Privileged command path must be absolute and contain no whitespace: {path}',
    '特権コマンドのパスは絶対パスで空白文字を含まない必要があります：{path}',
    'La ruta de comando privilegiado debe ser absoluta y sin espacios: {path}',
  ],
  '特权命令路径重复：{path}': <String>[
    '特權命令路徑重複：{path}',
    'Duplicate privileged command path: {path}',
    '特権コマンドのパスが重複しています：{path}',
    'Ruta de comando privilegiado duplicada: {path}',
  ],
  '已选择特权命令执行规则，但特权命令路径列表为空，不会生成 path + perm=x 规则': <String>[
    '已選擇特權命令執行規則，但特權命令路徑清單為空，不會產生 path + perm=x 規則',
    'Privileged command group is selected but the path list is empty; no path + perm=x rules will be generated',
    '特権コマンド実行ルールが選択されていますがパス一覧が空のため、path + perm=x ルールは生成されません',
    'El grupo de comandos privilegiados está activo pero la lista de rutas está vacía; no se generarán reglas path + perm=x',
  ],
  '特权命令执行规则通过 path + perm=x 监控，要求列表中每个二进制路径都真实存在；部署前请按部署步骤中的路径检查结果注释或删除缺失项，否则规则加载可能失败。':
      <String>[
        '特權命令執行規則透過 path + perm=x 監控，要求清單中每個二進位路徑都真實存在；部署前請依部署步驟中的路徑檢查結果註解或刪除缺失項，否則規則載入可能失敗。',
        'Privileged command rules use path + perm=x monitoring; every binary path in the list must exist. Before deployment, comment out or remove missing entries based on the path check in the deploy steps, or rule loading may fail.',
        '特権コマンドルールは path + perm=x で監視するため、一覧のすべてのバイナリパスが実在する必要があります。デプロイ前に手順内のパス確認結果に従って存在しない項目をコメントアウトまたは削除してください。さもないとルールのロードに失敗する可能性があります。',
        'Las reglas de comandos privilegiados usan path + perm=x; cada ruta binaria de la lista debe existir. Antes de desplegar, comenta o elimina las entradas ausentes según la comprobación de rutas de los pasos de despliegue, o la carga de reglas puede fallar.',
      ],
  '自定义规则不要重复添加 -D 或 -e 2': <String>[
    '自訂規則不要重複加入 -D 或 -e 2',
    'Do not duplicate -D or -e 2 in custom rules',
    'カスタムルールで -D や -e 2 を重複して追加しないでください',
    'No dupliques -D ni -e 2 en las reglas personalizadas',
  ],
  '自定义规则仅支持 -w、-a、-A、-W 开头的 auditctl 语法：{line}': <String>[
    '自訂規則僅支援 -w、-a、-A、-W 開頭的 auditctl 語法：{line}',
    'Custom rules only support auditctl syntax starting with -w, -a, -A, -W: {line}',
    'カスタムルールは -w、-a、-A、-W で始まる auditctl 構文のみ対応しています：{line}',
    'Las reglas personalizadas solo admiten sintaxis auditctl que empiece por -w, -a, -A, -W: {line}',
  ],
  '未启用开头 -D 清空已有规则：重复加载可能产生重复规则或冲突': <String>[
    '未啟用開頭 -D 清空已有規則：重複載入可能產生重複規則或衝突',
    '-D at the top is disabled: reloading may create duplicate rules or conflicts',
    '先頭の -D が無効です：再読み込みでルールが重複したり衝突する可能性があります',
    '-D al inicio está desactivado: recargar puede crear reglas duplicadas o conflictos',
  ],
  '未启用 --loginuid-immutable：登录审计 UID 可能被篡改': <String>[
    '未啟用 --loginuid-immutable：登入審計 UID 可能被篡改',
    '--loginuid-immutable is disabled: login audit UID may be tampered with',
    '--loginuid-immutable が無効です：ログイン監査 UID が改ざんされる可能性があります',
    '--loginuid-immutable está desactivado: el UID de auditoría de sesión puede manipularse',
  ],
  '已启用 -e 2 锁定规则：修改规则需重启系统，调试阶段请谨慎开启': <String>[
    '已啟用 -e 2 鎖定規則：修改規則需重啟系統，除錯階段請謹慎啟用',
    '-e 2 rule locking is enabled: modifying rules requires a reboot; enable with care while debugging',
    '-e 2 ルールロックが有効です：ルール変更には再起動が必要です。デバッグ中は慎重に有効にしてください',
    'El bloqueo de reglas -e 2 está activo: modificar reglas requiere reiniciar; actívalo con cuidado al depurar',
  ],
  '失败模式设为 2（panic）：缓冲区满会导致内核崩溃，生产环境请谨慎': <String>[
    '失敗模式設為 2（panic）：緩衝區滿會導致核心崩潰，正式環境請謹慎',
    'Failure mode 2 (panic): a full buffer crashes the kernel; use with care in production',
    '失敗モード 2（panic）：バッファが満杯になるとカーネルがクラッシュします。本番環境では慎重に',
    'Modo de fallo 2 (panic): un búfer lleno provoca un fallo del kernel; úsalo con cuidado en producción',
  ],
  '已设置消息速率限制 -r {rate}：超出速率的审计事件会被内核丢弃，可能影响审计完整性': <String>[
    '已設定訊息速率限制 -r {rate}：超出速率的審計事件會被核心丟棄，可能影響審計完整性',
    'Message rate limit -r {rate} is set: excess audit events are dropped by the kernel, which may affect audit completeness',
    'メッセージレート制限 -r {rate} が設定されています：レートを超えた監査イベントはカーネルに破棄され、監査の完全性に影響する可能性があります',
    'Límite de velocidad -r {rate} activado: el kernel descartará eventos de auditoría en exceso, lo que puede afectar la integridad',
  ],
  '未选择任何 watch 规则': <String>[
    '未選擇任何 watch 規則',
    'No watch rules selected',
    'watch ルールが選択されていません',
    'No se ha seleccionado ninguna regla watch',
  ],
  '未选择任何系统调用规则': <String>[
    '未選擇任何系統呼叫規則',
    'No syscall rules selected',
    'システムコールルールが選択されていません',
    'No se ha seleccionado ninguna regla de syscall',
  ],
  '失败模式 2（panic）会让内核在审计缓冲区满时崩溃，生产环境请改为 1': <String>[
    '失敗模式 2（panic）會讓核心在審計緩衝區滿時崩潰，正式環境請改為 1',
    'Failure mode 2 (panic) crashes the kernel when the audit buffer fills; use 1 in production',
    '失敗モード 2（panic）は監査バッファ満杯時にカーネルをクラッシュさせます。本番環境では 1 にしてください',
    'El modo de fallo 2 (panic) provoca un fallo del kernel cuando se llena el búfer de auditoría; usa 1 en producción',
  ],
  '未配置任何 watch 或系统调用规则，加载后不会监控任何行为': <String>[
    '未設定任何 watch 或系統呼叫規則，載入後不會監控任何行為',
    'No watch or syscall rules configured; nothing will be monitored after loading',
    'watch もシステムコールも設定されていません。ロード後も何も監視されません',
    'No hay reglas watch ni syscall configuradas; no se vigilará nada tras cargar',
  ],
  '未在开头添加 -D 清空已有规则，重复加载会叠加规则并产生重复告警': <String>[
    '未在開頭加入 -D 清空已有規則，重複載入會疊加規則並產生重複告警',
    '-D is missing at the top; reloading stacks rules and produces duplicate alerts',
    '先頭に -D がないため、再読み込みでルールが重なり重複アラートが発生します',
    'Falta -D al inicio; recargar acumula reglas y genera alertas duplicadas',
  ],
  '未固定 loginuid，攻击者可能篡改审计会话 UID 以掩盖来源': <String>[
    '未固定 loginuid，攻擊者可能篡改審計工作階段 UID 以掩蓋來源',
    'loginuid is not pinned; attackers may tamper with audit session UID to hide their origin',
    'loginuid が固定されていません。攻撃者が監査セッション UID を改ざんして出所を隠す可能性があります',
    'loginuid no está fijado; un atacante puede manipular el UID de sesión de auditoría para ocultar su origen',
  ],
  '启用了消息速率限制，超出速率的审计事件会被内核丢弃': <String>[
    '啟用了訊息速率限制，超出速率的審計事件會被核心丟棄',
    'Message rate limiting is enabled; excess audit events are dropped by the kernel',
    'メッセージレート制限が有効です。レートを超えた監査イベントはカーネルに破棄されます',
    'El límite de velocidad está activo; el kernel descartará los eventos de auditoría en exceso',
  ],
  '已启用 -e 2 锁定规则，后续修改需重启系统才能生效': <String>[
    '已啟用 -e 2 鎖定規則，後續修改需重啟系統才能生效',
    '-e 2 rule locking is enabled; later changes require a reboot to take effect',
    '-e 2 ルールロックが有効です。以後の変更は再起動後に反映されます',
    'El bloqueo de reglas -e 2 está activo; los cambios posteriores requieren reiniciar el sistema',
  ],
  '特权命令 path 规则要求二进制路径真实存在，部署前请先执行路径检查': <String>[
    '特權命令 path 規則要求二進位路徑真實存在，部署前請先執行路徑檢查',
    'Privileged path rules require the binaries to exist; run the path check before deploying',
    '特権コマンドの path ルールはバイナリが実在する必要があります。デプロイ前にパス確認を実行してください',
    'Las reglas path privilegiadas requieren que los binarios existan; ejecuta la comprobación de rutas antes de desplegar',
  ],
  'backlog 缓冲区小于 8192，突发审计事件时可能丢弃记录': <String>[
    'backlog 緩衝區小於 8192，突發審計事件時可能丟棄記錄',
    'Backlog buffer is below 8192; burst audit events may be dropped',
    'backlog バッファが 8192 未満です。突発的な監査イベント時に記録が破棄される可能性があります',
    'El búfer backlog es menor que 8192; los picos de eventos de auditoría pueden descartarse',
  ],
  '规则文件建议保存为 /etc/audit/rules.d/audit.rules 后执行 sudo augenrules --load；老系统或未启用 augenrules 时可直接写入 /etc/audit/audit.rules 并重启 auditd。':
      <String>[
        '規則檔案建議儲存為 /etc/audit/rules.d/audit.rules 後執行 sudo augenrules --load；舊系統或未啟用 augenrules 時可直接寫入 /etc/audit/audit.rules 並重啟 auditd。',
        'Save the rules file as /etc/audit/rules.d/audit.rules then run sudo augenrules --load; on older systems without augenrules write /etc/audit/audit.rules directly and restart auditd.',
        'ルールファイルは /etc/audit/rules.d/audit.rules として保存し sudo augenrules --load を実行することを推奨します。古いシステムや augenrules が無効な場合は /etc/audit/audit.rules に直接書き込み auditd を再起動してください。',
        'Guarda el archivo de reglas como /etc/audit/rules.d/audit.rules y ejecuta sudo augenrules --load; en sistemas antiguos sin augenrules escribe directamente /etc/audit/audit.rules y reinicia auditd.',
      ],
  'watch 与 path 规则引用的路径必须真实存在，否则规则加载会失败；部署步骤会自动生成路径存在性检查命令。': <String>[
    'watch 與 path 規則引用的路徑必須真實存在，否則規則載入會失敗；部署步驟會自動產生路徑存在性檢查命令。',
    'Paths referenced by watch and path rules must exist or loading fails; deploy steps generate a path existence check automatically.',
    'watch および path ルールが参照するパスは実在する必要があり、存在しないとルールのロードに失敗します。デプロイ手順でパス存在確認コマンドが自動生成されます。',
    'Las rutas referenciadas por reglas watch y path deben existir o la carga fallará; los pasos de despliegue generan una comprobación de rutas automáticamente.',
  ],
  '目录 watch 不会递归监控子目录，子目录需要单独添加。': <String>[
    '目錄 watch 不會遞迴監控子目錄，子目錄需要單獨新增。',
    'Directory watches are not recursive; add subdirectories separately.',
    'ディレクトリ watch はサブディレクトリを再帰監視しません。サブディレクトリは個別に追加してください。',
    'La vigilancia de directorios no es recursiva; añade los subdirectorios por separado.',
  ],
  'auditd 的 watch 规则与同一路径的 syscall 规则可能重复告警，请避免对同一路径同时配置 -w 与 -a always,exit -F path=...。':
      <String>[
        'auditd 的 watch 規則與同一路徑的 syscall 規則可能重複告警，請避免對同一路徑同時設定 -w 與 -a always,exit -F path=...。',
        'auditd watch rules and syscall rules on the same path may double-alert; avoid combining -w with -a always,exit -F path=... for one path.',
        'auditd の watch ルールと同じパスの syscall ルールは重複してアラートする可能性があります。同一パスに -w と -a always,exit -F path=... を同時に設定しないでください。',
        'Las reglas watch de auditd y las reglas syscall sobre la misma ruta pueden generar alertas duplicadas; evita combinar -w con -a always,exit -F path=... para una misma ruta.',
      ],
  '-e 2 锁定规则后需重启系统才能修改审计规则；调试完成、确认规则无误后再启用。': <String>[
    '-e 2 鎖定規則後需重啟系統才能修改審計規則；除錯完成、確認規則無誤後再啟用。',
    'After locking with -e 2, a reboot is needed to modify audit rules; enable only after debugging and verification.',
    '-e 2 でルールをロックすると、変更には再起動が必要です。デバッグを終えルールに問題がないことを確認してから有効にしてください。',
    'Tras bloquear con -e 2 se necesita reiniciar para modificar las reglas de auditoría; actívalo solo después de depurar y verificar.',
  ],
  'backlog 缓冲区与 -r 速率限制会影响审计完整性：事件速率过高时内核会丢弃告警，建议配合日志监控。': <String>[
    'backlog 緩衝區與 -r 速率限制會影響審計完整性：事件速率過高時核心會丟棄告警，建議配合日誌監控。',
    'Backlog size and -r rate limiting affect audit completeness: the kernel drops events at high rates, so pair with log monitoring.',
    'backlog バッファと -r レート制限は監査の完全性に影響します。イベントレートが高いとカーネルがアラートを破棄するため、ログ監視と併用してください。',
    'El tamaño del backlog y el límite -r afectan la integridad de la auditoría: el kernel descarta eventos con tasas altas, así que combínalo con monitorización de logs.',
  ],
  '定期使用 aureport / ausearch 检查审计日志，并将日志转发到远程 syslog 或 SIEM，防止本地日志被篡改。':
      <String>[
        '定期使用 aureport / ausearch 檢查審計日誌，並將日誌轉送到遠端 syslog 或 SIEM，防止本地日誌被篡改。',
        'Regularly check audit logs with aureport / ausearch and forward them to remote syslog or SIEM to prevent local tampering.',
        'aureport / ausearch で定期的に監査ログを確認し、ローカルログの改ざんを防ぐためリモート syslog や SIEM に転送してください。',
        'Revisa periódicamente los logs de auditoría con aureport / ausearch y envíalos a syslog remoto o SIEM para evitar manipulaciones locales.',
      ],
});

class AuditdRulesGeneratorPage extends StatefulWidget {
  const AuditdRulesGeneratorPage({super.key});

  @override
  State<AuditdRulesGeneratorPage> createState() =>
      _AuditdRulesGeneratorPageState();
}

class _AuditdRulesGeneratorPageState extends State<AuditdRulesGeneratorPage> {
  AuditInput _inp = kDefaultAuditInput;
  String _activeTab = 'rules';

  late final TextEditingController _backlogCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _waitCtrl;
  late final TextEditingController _privCtrl;
  late final TextEditingController _customRulesCtrl;
  late final TextEditingController _newPathCtrl;
  late final TextEditingController _newPermCtrl;
  late final TextEditingController _newKeyCtrl;

  @override
  void initState() {
    super.initState();
    _backlogCtrl = TextEditingController(text: '${_inp.backlog}');
    _rateCtrl = TextEditingController(text: '${_inp.rateLimit}');
    _waitCtrl = TextEditingController(text: '${_inp.backlogWait}');
    _privCtrl = TextEditingController(text: _inp.privilegedPaths);
    _customRulesCtrl = TextEditingController(text: _inp.customRules);
    _newPathCtrl = TextEditingController();
    _newPermCtrl = TextEditingController(text: 'wa');
    _newKeyCtrl = TextEditingController(text: 'custom');
  }

  @override
  void dispose() {
    _backlogCtrl.dispose();
    _rateCtrl.dispose();
    _waitCtrl.dispose();
    _privCtrl.dispose();
    _customRulesCtrl.dispose();
    _newPathCtrl.dispose();
    _newPermCtrl.dispose();
    _newKeyCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(AuditPreset p) {
    final next = applyAuditPatch(kDefaultAuditInput, p);
    setState(() {
      _inp = next;
      _backlogCtrl.text = '${next.backlog}';
      _rateCtrl.text = '${next.rateLimit}';
      _waitCtrl.text = '${next.backlogWait}';
      _privCtrl.text = next.privilegedPaths;
      _customRulesCtrl.text = next.customRules;
      _activeTab = 'rules';
    });
  }

  void _toggleWatch(String id, bool on) {
    setState(() {
      final ids = <String>[..._inp.watchIds];
      if (on) {
        if (!ids.contains(id)) ids.add(id);
      } else {
        ids.remove(id);
      }
      _inp = _inp.copyWith(watchIds: ids);
    });
  }

  void _setAllWatches(bool all) {
    setState(() {
      _inp = _inp.copyWith(
        watchIds: all
            ? <String>[for (final w in kWatchPresets) w.id]
            : const <String>[],
      );
    });
  }

  void _toggleSyscall(String id, bool on) {
    setState(() {
      final ids = <String>[..._inp.syscallIds];
      if (on) {
        if (!ids.contains(id)) ids.add(id);
      } else {
        ids.remove(id);
      }
      _inp = _inp.copyWith(syscallIds: ids);
    });
  }

  void _addCustomWatch() {
    final path = _newPathCtrl.text.trim();
    if (path.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l.t('请输入自定义 watch 路径'))));
      return;
    }
    final perm = _newPermCtrl.text.trim();
    final key = _newKeyCtrl.text.trim();
    setState(() {
      _inp = _inp.copyWith(
        customWatches: <CustomWatch>[
          ..._inp.customWatches,
          CustomWatch(
            path: path,
            perm: perm.isEmpty ? 'wa' : perm,
            key: key.isEmpty ? 'custom' : key,
          ),
        ],
      );
      _newPathCtrl.clear();
      _newPermCtrl.text = 'wa';
      _newKeyCtrl.text = 'custom';
    });
  }

  void _removeCustomWatch(int index) {
    setState(() {
      final list = <CustomWatch>[..._inp.customWatches]..removeAt(index);
      _inp = _inp.copyWith(customWatches: list);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = _l;
    final issues = validateAuditInput(_inp);
    final errors = issues.where((i) => i.level == IssueLevel.error).toList();
    final warnings = issues
        .where((i) => i.level == IssueLevel.warning)
        .toList();
    final rules = buildAuditRules(_inp);
    final deploy = buildDeployCommands(_inp);
    final query = buildQueryCommands(_inp);
    final risks = checkAuditRisks(_inp);
    final overall = overallAuditRisk(risks);
    final activeResult = switch (_activeTab) {
      'deploy' => deploy,
      'query' => query,
      _ => rules,
    };
    String issueText(AuditIssue i) {
      final vars = i.vars;
      if (vars == null || vars.isEmpty) return l.t(i.text);
      return l.tt(i.text, <String, String>{
        for (final e in vars.entries) e.key: '${e.value}',
      });
    }

    return ToolScaffold(
      title: l.t('auditd 审计规则生成器'),
      subtitle: l.t('可视化生成 Linux auditd 规则文件，覆盖文件监控、系统调用、特权命令与全局控制，附部署验证与查询命令'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherBanner(
            message: l.t(
              '可视化生成 Linux auditd 规则文件，覆盖文件监控、系统调用、特权命令与全局控制，附部署验证与查询命令',
            ),
          ),
          const SizedBox(height: 12),
          _buildPresets(l),
          const SizedBox(height: 12),
          _buildGlobal(l),
          const SizedBox(height: 12),
          _buildWatches(l),
          const SizedBox(height: 12),
          _buildSyscalls(l),
          const SizedBox(height: 12),
          _buildValidation(l, issues, errors, warnings, issueText),
          if (errors.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _buildResult(l, activeResult),
          ],
          const SizedBox(height: 12),
          _buildNotes(l, risks, overall),
        ],
      ),
    );
  }

  Widget _buildPresets(OpsL10n l) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(l.t('场景预设')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final p in kAuditPresets)
                Builder(
                  builder: (context) {
                    final merged = applyAuditPatch(kDefaultAuditInput, p);
                    final stats = l.tt(
                      '{w} 个 watch · {s} 组 syscall · 缓冲 {b}',
                      <String, String>{
                        'w': '${merged.watchIds.length}',
                        's': '${merged.syscallIds.length}',
                        'b': '${merged.backlog}',
                      },
                    );
                    final lock = merged.lockRules ? ' · ${l.t('规则锁定')}' : '';
                    return OpsSmallButton(
                      key: Key('auditd-preset-${p.key}'),
                      label: '${l.t(p.label)} · $stats$lock',
                      wrapText: true,
                      onTap: () => _applyPreset(p),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlobal(OpsL10n l) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(l.t('全局控制与架构')),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              LabeledField(
                label: l.t('主机架构'),
                child: ToolDropdown<AuditArch>(
                  value: _inp.arch,
                  width: 230,
                  options: <(String, AuditArch)>[
                    for (final o in kArchOptions) (l.t(o.label), o.value),
                  ],
                  onChanged: (v) =>
                      setState(() => _inp = _inp.copyWith(arch: v)),
                ),
              ),
              LabeledField(
                label: l.t('backlog 缓冲区（-b）'),
                child: SizedBox(
                  width: 140,
                  child: ToolField(
                    fieldKey: const Key('auditd-backlog'),
                    controller: _backlogCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(
                      () => _inp = _inp.copyWith(
                        backlog: int.tryParse(v.trim()) ?? 0,
                      ),
                    ),
                  ),
                ),
              ),
              LabeledField(
                label: l.t('失败模式（-f）'),
                child: ToolDropdown<int>(
                  value: _inp.failureMode,
                  width: 210,
                  options: <(String, int)>[
                    (l.t('0 · 静默丢弃'), 0),
                    (l.t('1 · printk 告警（推荐）'), 1),
                    (l.t('2 · panic 内核崩溃'), 2),
                  ],
                  onChanged: (v) =>
                      setState(() => _inp = _inp.copyWith(failureMode: v)),
                ),
              ),
              LabeledField(
                label: l.t('消息速率限制（-r，0 为不限）'),
                child: SizedBox(
                  width: 140,
                  child: ToolField(
                    fieldKey: const Key('auditd-ratelimit'),
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(
                      () => _inp = _inp.copyWith(
                        rateLimit: int.tryParse(v.trim()) ?? 0,
                      ),
                    ),
                  ),
                ),
              ),
              LabeledField(
                label: l.t('backlog 等待时间（毫秒）'),
                child: SizedBox(
                  width: 140,
                  child: ToolField(
                    fieldKey: const Key('auditd-backlogwait'),
                    controller: _waitCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(
                      () => _inp = _inp.copyWith(
                        backlogWait: int.tryParse(v.trim()) ?? 0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OpsCheckTile(
                key: const Key('auditd-clear'),
                label: l.t('开头 -D 清空已有规则'),
                checked: _inp.clearRules,
                onChanged: (v) =>
                    setState(() => _inp = _inp.copyWith(clearRules: v)),
              ),
              OpsCheckTile(
                key: const Key('auditd-loginuid'),
                label: l.t('--loginuid-immutable 固定登录审计 UID'),
                checked: _inp.loginuidImmutable,
                onChanged: (v) =>
                    setState(() => _inp = _inp.copyWith(loginuidImmutable: v)),
              ),
              OpsCheckTile(
                key: const Key('auditd-lock'),
                label: l.t('末尾 -e 2 锁定规则（修改需重启）'),
                checked: _inp.lockRules,
                onChanged: (v) =>
                    setState(() => _inp = _inp.copyWith(lockRules: v)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l.t(
              'printk：在内核日志打印告警（推荐）。缓冲区常用 8192–32768；-r 0 表示不限制消息速率（推荐）。生成规则会按主机架构为每个系统调用规则同时输出 arch=b64 与 arch=b32。',
            ),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatches(OpsL10n l) {
    final selected = _inp.watchIds.length;
    final total = kWatchPresets.length;
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(
            '${l.t('文件与目录监控（watch）')} · ${l.tt('已选 {n} / {total}', <String, String>{'n': '$selected', 'total': '$total'})}',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OpsSmallButton(
                key: const Key('auditd-watch-all'),
                label: l.t('全选'),
                onTap: () => _setAllWatches(true),
              ),
              OpsSmallButton(
                key: const Key('auditd-watch-clear'),
                label: l.t('清空'),
                onTap: () => _setAllWatches(false),
              ),
            ],
          ),
          for (final group in kWatchGroupOrder)
            if (kWatchPresets.any((w) => w.group == group)) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                l.t(group),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCol = constraints.maxWidth >= 620;
                  final tileWidth = twoCol
                      ? (constraints.maxWidth - 8) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final w in kWatchPresets)
                        if (w.group == group)
                          SizedBox(
                            width: tileWidth,
                            child: _WatchTile(
                              key: Key('auditd-watch-${w.id}'),
                              name: l.t(w.name),
                              path: w.path,
                              detail:
                                  '${l.t(w.desc)} · ${l.t('权限')} ${w.perm} · key ${w.key}',
                              checked: _inp.watchIds.contains(w.id),
                              onChanged: (v) => _toggleWatch(w.id, v),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ],
          const SizedBox(height: 14),
          Text(
            l.t('自定义 watch 路径'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 240,
                child: ToolField(
                  fieldKey: const Key('auditd-custom-path'),
                  controller: _newPathCtrl,
                  hint: '/opt/app/config.yml',
                ),
              ),
              SizedBox(
                width: 76,
                child: ToolField(
                  fieldKey: const Key('auditd-custom-perm'),
                  controller: _newPermCtrl,
                  hint: 'wa',
                ),
              ),
              SizedBox(
                width: 112,
                child: ToolField(
                  fieldKey: const Key('auditd-custom-key'),
                  controller: _newKeyCtrl,
                  hint: 'custom',
                ),
              ),
              OpsSmallButton(
                key: const Key('auditd-custom-add'),
                label: l.t('添加路径'),
                icon: Icons.add_rounded,
                onTap: _addCustomWatch,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l.t('（可选，同一路径不要与预置规则重复）'),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.2),
          ),
          const SizedBox(height: 6),
          if (_inp.customWatches.isEmpty)
            Text(
              l.t('暂无自定义 watch。可添加业务配置、证书、密钥目录等需要监控写入与属性变更的路径。'),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.45,
              ),
            )
          else
            for (var i = 0; i < _inp.customWatches.length; i++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: OpsValueRow(
                      label: _inp.customWatches[i].path,
                      value:
                          '-p ${_inp.customWatches[i].perm} -k ${_inp.customWatches[i].key}',
                    ),
                  ),
                  const SizedBox(width: 6),
                  OpsSmallButton(
                    key: Key('auditd-custom-remove-$i'),
                    label: l.t('删除'),
                    onTap: () => _removeCustomWatch(i),
                  ),
                ],
              ),
          const SizedBox(height: 10),
          Text(
            l.t(
              'watch 权限：r 读取、w 写入、x 执行、a 属性变更；修改文件通常使用 -p wa。目录 watch 不会递归监控子目录，子目录需要单独添加。',
            ),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyscalls(OpsL10n l) {
    final selected = _inp.syscallIds.length;
    final total = kSyscallGroups.length;
    final hasPriv = _inp.syscallIds.contains('privileged');
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(
            '${l.t('系统调用与特权命令规则')} · ${l.tt('已选 {n} / {total} 组', <String, String>{'n': '$selected', 'total': '$total'})}',
          ),
          for (final g in kSyscallGroups)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  OpsCheckTile(
                    key: Key('auditd-syscall-${g.id}'),
                    label: l.t(g.label),
                    checked: _inp.syscallIds.contains(g.id),
                    onChanged: (v) => _toggleSyscall(g.id, v),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 30, top: 3),
                    child: Text(
                      l.t(g.desc),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (hasPriv) ...<Widget>[
            const SizedBox(height: 4),
            LabeledField(
              label: l.t('特权命令路径列表（每行一个，生成 path + perm=x 规则，key=privileged）'),
              child: OpsTextArea(
                controller: _privCtrl,
                hint: '/usr/bin/sudo\n/usr/sbin/visudo',
                fieldKey: const Key('auditd-priv-paths'),
                maxLines: 8,
                onChanged: (v) =>
                    setState(() => _inp = _inp.copyWith(privilegedPaths: v)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.t(
                '这些规则要求路径真实存在：不同发行版可能位于 /usr/sbin 或 /sbin，未安装 sudo / polkit 等组件的精简系统请先删除不存在的路径；部署步骤会自动生成路径存在性检查命令。',
              ),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.2,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 12),
          LabeledField(
            label: l.t('自定义规则（高级）'),
            child: OpsTextArea(
              controller: _customRulesCtrl,
              hint: '-w /etc/myapp/config -p wa -k myapp',
              fieldKey: const Key('auditd-custom-rules'),
              maxLines: 4,
              onChanged: (v) =>
                  setState(() => _inp = _inp.copyWith(customRules: v)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.t('每行一条 audit 规则，原样追加到生成文件末尾'),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.2),
          ),
          const SizedBox(height: 3),
          Text(
            l.t(
              '支持 -w、-a、-A、-W 等 auditctl 规则语法；以 # 开头的注释行也会原样保留。不要在自定义规则里重复添加 -D 或 -e 2。',
            ),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidation(
    OpsL10n l,
    List<AuditIssue> issues,
    List<AuditIssue> errors,
    List<AuditIssue> warnings,
    String Function(AuditIssue) issueText,
  ) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(
            '${l.t('校验结果')} · ${l.tt('共 {total} 条（错误 {err} / 警告 {warn}）', <String, String>{'total': '${issues.length}', 'err': '${errors.length}', 'warn': '${warnings.length}'})}',
          ),
          if (issues.isEmpty)
            OpsNotice(
              message: l.t('校验通过，未发现错误或警告。'),
              lineKey: const Key('auditd-issues'),
            )
          else ...<Widget>[
            if (errors.isNotEmpty)
              OpsNotice(
                message:
                    '${l.t('错误')} (${errors.length})\n${errors.map(issueText).join('\n')}',
                isError: true,
                lineKey: const Key('auditd-errors'),
              ),
            if (errors.isNotEmpty && warnings.isNotEmpty)
              const SizedBox(height: 8),
            if (warnings.isNotEmpty)
              OpsNotice(
                message:
                    '${l.t('警告')} (${warnings.length})\n${warnings.map(issueText).join('\n')}',
                lineKey: const Key('auditd-warnings'),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildResult(OpsL10n l, String activeResult) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(l.t('生成结果')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OpsSmallButton(
                key: const Key('auditd-tab-rules'),
                label: 'audit.rules',
                filled: _activeTab == 'rules',
                onTap: () => setState(() => _activeTab = 'rules'),
              ),
              OpsSmallButton(
                key: const Key('auditd-tab-deploy'),
                label: l.t('部署与验证'),
                filled: _activeTab == 'deploy',
                onTap: () => setState(() => _activeTab = 'deploy'),
              ),
              OpsSmallButton(
                key: const Key('auditd-tab-query'),
                label: l.t('查询命令'),
                filled: _activeTab == 'query',
                onTap: () => setState(() => _activeTab = 'query'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OpsCodeBlock(
            text: activeResult,
            copyLabel: l.t('复制'),
            copiedLabel: l.t('已复制'),
            textKey: const Key('auditd-output'),
          ),
          const SizedBox(height: 8),
          Text(
            l.t(kAuditNotes.first),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotes(OpsL10n l, List<AuditRisk> risks, RiskLevel overall) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OtherSectionTitle(l.t('说明与安全建议')),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                '${l.t('风险等级')}：',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _RiskBadge(text: l.t(kAuditRiskLabel[overall]!), level: overall),
            ],
          ),
          const SizedBox(height: 8),
          for (final r in risks)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _RiskBadge(
                    text: l.t(kAuditRiskLabel[r.level]!),
                    level: r.level,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.t(r.text),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.8,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          for (final note in kAuditNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '•',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.t(note),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WatchTile extends StatelessWidget {
  const _WatchTile({
    super.key,
    required this.name,
    required this.path,
    required this.detail,
    required this.checked,
    required this.onChanged,
  });

  final String name;
  final String path;
  final String detail;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: checked ? AppColors.primaryContainer : AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: checked ? AppColors.primary : AppColors.outline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onChanged(!checked),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                checked
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 18,
                color: checked ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      path,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.2,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.8,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiskBadge extends StatelessWidget {
  const _RiskBadge({required this.text, required this.level});

  final String text;
  final RiskLevel level;

  Color get _color => switch (level) {
    RiskLevel.high => AppColors.error,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.low => AppColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: _color,
          fontSize: 10.8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
