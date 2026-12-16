# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 格式，
版本号遵循语义化版本（`major.minor.patch+YYMMDD` 构建号）。

## [Unreleased]

## [1.10.3] - 2026-12-16

### Fixed

- fix(list): 1.9.0 起列表正文最多 3 行并以省略号截断，点按只打开操作菜单、不展示正文，长短信和彩信文本无法阅读（1.8.0 列表显示完整正文，长按可选中）。长正文卡片显示「查看全文」；点按后操作表顶部为可选中、可滚动的完整正文，复制的也是这段全文

## [1.10.2] - 2026-12-12

依赖升级。界面与短信/彩信行为保持不变，`applicationId` 仍为 `com.dc16.sms`。

### Changed

- build(deps): 纳入 Dependabot #40–#44：Gradle wrapper 9.9.2 → 9.9.3、mockito-core 5.24.0 → 5.25.0、material_ui 1.12.0 → 1.13.0、cupertino_ui 1.1.7 → 1.1.8、Kotlin Android 插件 2.4.21 → 2.5.0

## [1.10.1] - 2026-12-01

### Fixed

- fix(release): 1.10.0 的 GitHub Release 用了 debug 签名，魅族 Flyme 覆盖安装 1.9.0 时提示「不兼容安装包」。1.10.1 改回与 1.9.0 相同的仓库内证书（`CN=sms`，SHA-256 `172fa47b…9ce3`）。标签发布不再退回 debug 签名，证书不对就中止发布
- ci: `tool/verify_release_apk.sh` 用 apksigner 核对证书，并核对 versionName / versionCode 与 pubspec 一致且高于 261201

## [1.10.0] - 2026-12-01

在 Flutter 3.50.1（Dart 3.14.0）上重新对齐工具链。界面与短信/彩信行为保持不变，`applicationId` 仍为 `com.dc16.sms`。

### Changed

- build: Flutter 3.50.1 / Dart 3.14.0。界面库迁到独立包 `material_ui` / `cupertino_ui`（3.50 起框架内 Material、Cupertino 已弃用）。文件选择和分享走系统界面，不需要兼容桥
- build(android): AGP 9.0.1 → 9.5.3（纳入 Dependabot #36）、Gradle 9.8.2 → 9.9.2（纳入 Dependabot #35，含 wrapper jar）、Kotlin 2.4.21；`compileSdk` / `targetSdk` 继续跟 Flutter（API 36）；minSdk 仍为 29
- build(android): 关闭 APK/AAB 里的 Google 依赖元数据块（`dependenciesInfo`），满足 IzzyOnDroid / F-Droid 的扫描要求（#9，感谢 @IzzySoft）
- ci: 用 `.github/flutter-version` 把 CI 钉在 Flutter 3.50.1。标签推送会打通用包和按 ABI 拆分的包（`armeabi-v7a` / `arm64-v8a` / `x86_64`，versionCode 不加 ABI 偏移），并发布 GitHub Release（附本段 changelog）。签名密钥齐全时用正式签名，否则回退 debug 签名并在发布说明里写明
- docs: 三语 README 更正签名材料不入库；新增 `docs/distribution.md` 与 fastlane 元数据（en-US / zh-CN / zh-TW）

### Added

- fastlane 目录（标题、短/长描述、1.10.0 更新说明、图标），供 F-Droid 与 IzzyOnDroid 读取
- 发布产物命名：`sms-<version>.apk`（通用包，IzzyOnDroid 主包）以及 `sms-<version>-<abi>.apk`

## [1.9.0] - 2026-09-28

1.9.0 在 1.8.0 之上做了一次结构性升级（界面 / 通道 / 彩信 / i18n / 分页），
`applicationId` 仍为 `com.dc16.sms`，可从 1.x 覆盖升级。

### Added

- feat(ui): Material 3 界面重构——列表卡片、日分组、筛选 Chip、动作 Sheet、
  删除确认与真实分块进度、设置 / 主题 / 权限子页、空态三态
- feat(theme): 8 色主题色盘 + 浅色 / 深色 / 跟随系统，偏好持久化
- feat(l10n): 简体 / 繁體 / English 三语，`flutter gen-l10n`；设置页可手动切换语言
- feat(mms): 彩信纳入浏览 / 筛选 / 删除 / 导出；默认短信应用时通知元数据入库
  （发件人 / 时间 / 主题），正文为文本 part 摘要或占位
- feat(query): `querySms` 真分页（limit/offset）与 `total`；`partial`/`warnings`
  上报子查询部分失败；列表触底增量加载
- feat(import): CSV 导入写入系统短信库（与导出互逆，RFC4180 + BOM）；彩信行跳过
- feat(permission): 权限中心 + RoleManager 默认短信 + MIUI「通知类短信」引导
- feat(settings): 开源许可（showLicensePage）、问题反馈（GitHub Issues）、隐私说明

### Changed

- refactor: 架构拆为 `lib/features/{list,filter,delete,settings,widgets}` +
  `lib/services` + `lib/models`；原生层重写为 `SmsAccess` + `ChannelCodes` 线协议
- perf(query): 单 URI 优先 + 空表回落，去掉多 URI 重复扫描；分页只物化本页
- perf(list): SliverList 懒加载，日分组预计算
- build: ABI 仅 `arm64-v8a`；GitHub Actions 升级到最新主版本；
  签名仍使用随仓库的 `android/key.properties` + `android/app/key/sms.keystore`
- docs: 三语 README（en / zh / zh_TW）；通道契约与设计文档补齐

### Fixed

- fix(ui): 空态按钮在矮屏 / 横屏不再溢出裁切
- fix(ui): 筛选弹层键盘弹起时「重置 / 完成」固定底栏可见可点
- fix(ui): 弹层统一 SafeArea，适配手势导航底部非安全区
- fix(ui): 导出 / 导入进行中状态互不串用
- fix(i18n): `zh_TW` 不再被错配成简中；切换语言后设置行即时刷新
- fix(delete): `deleteSmsBatch` Map 明细，区分非默认与原生失败；部分成功可报告
- fix(query): 子查询失败不丢其它路已有行（`partial` + `warnings`）

## [1.8.0] - 2026-09-26

### Added

- feat(ui): 新增多选删除（AppBar 进入多选模式，列表项显示复选框，支持全选 / 逐条选择 / 退出多选，确认后批量删除选中项而非整列）
- feat(controller): SmsListController 新增选择态管理（`selectionMode` / `enterSelectionMode` / `exitSelectionMode` / `toggleSelection` / `selectAll` / `deleteSelected`）
- feat(l10n): 新增多选相关文案（`set_select` / `select_all` / `exit_select` / `selected_num` / `toast_no_selection`）三语同步

### Fixed

- fix(permission): READ_SMS 以 AppOps（MODE_ALLOWED）而非仅 checkSelfPermission 判定，修复掉默认短信后 Flyme 将 AppOps 置 ignore、申请不弹框且查询恒空
- fix(permission): 申请短信权限不再用 `Permission.sms.isGranted` 短路；一律 `request()` 并以原生 `checkSelfPermission` 复核。修复掉默认短信被系统强停后权限缓存假 true、toast「申请成功」却永远读不到短信
- fix(query): 无 READ_SMS 且非默认短信时显式返回 permission，不再把 OEM 的空游标当成「没有短信」
- fix(query): 新增原生 `querySms` 通道，按整表 + 收件箱/已发送/草稿多 URI 合并去重；只投影已知列、按列名安全取值。修复掉默认短信后 OEM 对 `content://sms` 返回空、有 READ_SMS 却看不到短信
- fix(query): 日常查询不再调用 sms_advanced（其 `readSms` 对 `creator` 等文本列 `getInt` 未捕获会打崩进程）；仅原生通道缺失时才回退插件，修复掉默认后的闪退
- fix(query): 原生行解析不用 `SmsMessage.fromJson`，`date` 为 null 时不再抛错清空整次查询
- fix(query): 查询不再以 `Permission.sms.isGranted` 作为前置门闩，修复交还默认短信角色后权限误报为拒绝、有 READ_SMS 却读不到任何短信
- fix(lifecycle): 从系统设置返回后自动重查短信列表
- fix(app): 首次短信查询推迟到首帧之后，避免国际化对象未初始化导致的潜在崩溃
- fix(default-sms): 查询默认短信应用发生平台异常时按失败处理（fail-safe），不再继续删除
- fix(query): 关键词过滤对 null 正文做空安全处理，不再强解包崩溃
- fix(query): 短信查询路径（全部/同号/同卡）统一捕获平台异常，失败时提示并复位加载状态
- fix(delete): 单条与批量删除增加错误处理；批量删除按快照执行并统计/汇报失败条数；跳过缺失 id 的条目
- fix(export): 导出后只删除本次导出的 CSV 文件，不再递归清空整个临时目录
- fix(export): CSV 中可空字段（id/threadId/sim/address/body/date/dateSent/kind/isRead）写空串而非 "null"
- fix(ui): 系统栏配置从 build 移到 initState，避免每帧触发平台通道调用
- fix(ui): 弹出菜单项文案改用 Expanded 约束，修复长文案横向溢出
- fix(export): await CSV 落盘后再分享，避免 saveTo 竞态导致分享到空/半截文件
- fix(default-sms): 还原默认短信应用真正调用 RoleManager 移交角色，而非仅启动设置页
- fix(default-sms): isDefaultSmsApp 区分「无法判定」与「非默认」，平台异常/MissingPlugin 不再误判为非默认
- build(android): debug 构建改回默认调试签名；release 签名在缺少 key.properties 时回退调试签名，贡献者无密钥也可本地出包

### Changed

- build: 最低 Dart SDK 要求提升至 `^3.13.4`（与最新 stable Flutter 3.47.5 自带的 Dart 版本一致）
- build(deps): `flutter pub upgrade` 升级锁文件内 7 个传递依赖（archive 4.3 / code_assets 2.1 / cupertino_ui 1.1.1 / image 4.10.1 / material_ui 1.4 / platform 3.2 / vector_math 2.4.3）；cross_file 0.4、material_color_utilities、test_api、cli_util 受 Flutter SDK 与 share_plus 约束暂无法升级
- refactor: 短信数据访问与过滤逻辑从 UI 层拆分至 `lib/services/`（`SmsRepository` / 纯函数过滤 / CSV 导出）
- ci: PR 触发补齐 `synchronize`/`reopened`，三个 workflow 增加 concurrency 并发控制
- test: 新增过滤逻辑与 CSV 导出单元测试，扩展 widget 测试（列表渲染、菜单项）
- docs(readme): 三语 README 新增隐私说明章节（数据不出设备、逐权限用途、删除不可恢复提示），并同步 CI 触发说明与项目结构
- refactor(export): 导出拆为保存/分享两阶段分别捕获，保存失败提示「保存失败」、分享失败提示「操作失败」（新增 l10n `toast_save_failed` 三语）
- perf(export): 导出改用 File.writeAsBytes 直接落盘，去掉 utf8→Uint8List.fromList→XFile.fromData 冗余全量拷贝，降低内存峰值
- refactor(ui): 短信列表项卡片从 main.dart 抽出为 `lib/widgets/message_item.dart` 的 `MessageItem` 组件，删除/移回收站/同卡/同号/复制等动作经回调注入，行为不变

## [1.7.0] - 2026-09-05

### Added

- docs(agents): 新增仓库 agent 协作说明（AGENTS.md）

### Fixed

- fix(sms-list): 整表刷新时重建 AnimatedList，修复多轮过滤后灰屏无内容
- fix(android): MainActivity 迁移 Activity Result API 并修正版本判断
- fix(android): 补齐 manifest 声明缺失的短信收发组件
- ci(workflows): 修复 Android SDK 安装步骤的 yes 管道 SIGPIPE 失败

### Changed

- build(deps): 更新依赖至最新并适配 permission_handler 13 / smart_dialog 5.3
- build(android): Kotlin 升级至 2.4.10
- ci(workflows): 升级 Actions 至最新稳定版并切 stable 通道
- test(widget): 重写默认计数器测试为带通道 mock 的冒烟测试

## [1.6.2] - 2026-08-10

### Fixed

- fix(android): 修复 ABI 过滤不生效，APK 仅打包 arm64-v8a

### Changed

- build(android): 升级 Android 工具链至 Gradle 9.1.0 / AGP 9.0.1 / Kotlin 2.3.20 并适配旧插件
- build(deps): 更新依赖至 csv 8 / share_plus 13 等并适配 API 变更；更新 Flutter、Dart 及其他依赖项

### Docs

- docs(readme): 更新开发环境配置和构建说明

## [1.6.1] - 2025-07-25

### Fixed

- fix(main): 优化日期范围选择逻辑

## [1.6.0] - 2025-07-24

### Added

- feat(main): 新增按日期筛选短信功能

### Changed

- refactor(share): 优化短信列表分享功能
- refactor: 优化代码结构和类型
- build(dependencies): 更新多个依赖至最新版本

## [1.5.5] - 2025-04-17

### Changed

- build(dependencies): 更新多个依赖至最新版本

## [1.5.4] - 2025-04-02

### Added

- feat(main): 新增按 SIM 卡筛选短信功能
- ci: 新增 remove-old-artifacts 工作流，自动清理旧 artifact

### Changed

- 跟随 Flutter 官方迁移：本地化消息生成到源码目录，弃用 synthetic package
- docs(readme): README 多语言完善，优化翻译
- 更新依赖项版本

## [1.5.3] - 2024-12-23

### Fixed

- 修正文档拼写

### Changed

- ci: artifact 保留期设置（retention-days）
- 更新依赖

## [1.5.2] - 2024-11-05

### Added

- 一次删除超过 3000 条短信时增加提示

### Changed

- 更新依赖

## [1.5.1] - 2024-10-23

### Changed

- 升级 Flutter，更新依赖

## [1.5.0] - 2024-10-10

### Added

- 新增语言：English、繁體中文

### Changed

- 调整 CI 编译脚本

## [1.3.0] - 2024-10-01

### Added

- 长按短信新增号码复制
- 短信列表新增卡 1 / 卡 2（SIM）标识显示

### Changed

- 发布脚本新增产物上传并优化
- 应用图标大小调整

## [1.2.9] - 2024-09-25

### Added

- 新增发布脚本（fastforge 打包）

### Changed

- 更新依赖

## [1.2.8] - 2024-09-13

### Added

- 短信正文支持文字选择操作，交互改为长按触发

### Changed

- 升级 Flutter 3.24.2，并跟进 3.26.0-0.1.pre beta

## [1.2.7] - 2024-09-02

### Changed

- 升级 AGP 与 Gradle、Flutter 3.24.1，更新依赖

## [1.2.6] - 2024-08-21

### Fixed

- 优化模拟器上"还原默认短信应用"行为
- 无短信时分享操作给出提示

### Changed

- 优化模拟器图标显示
- 移除冗余的全量列表变量，列表改为局部更新

## [1.2.5] - 2024-08-16

### Fixed

- 统一所有插件的 kotlin_version 与 AGP 版本，解决不改插件源码无法编译的问题

### Changed

- 更新依赖

## [1.2.4] - 2024-08-13

### Changed

- 列表分割线增加边距
- 更新依赖

## [1.2.3] - 2024-08-07

### Added

- pubspec 增加 repository 元信息

### Changed

- 升级 Flutter 3.24.0 stable 并启用 Impeller
- Android 系统导航栏样式设置

## [1.2.2] - 2024-08-02

### Added

- 新增短信复制到剪切板功能

### Changed

- 主题色调整得更鲜艳
- 跟进 Flutter 3.24.0-0.2.pre beta，更新依赖

## [1.2.1] - 2024-07-30

### Fixed

- 首次进入且无权限时取消 loading 显示

### Changed

- 跟进 Flutter 3.24.0-0.1.pre beta

## [1.2.0] - 2024-07-25

### Added

- 一键导出短信到 CSV 文件

### Changed

- 优化搜索关闭逻辑

## [1.1.6] - 2024-07-25

### Added

- 列表增删条目加入动画效果（AnimatedList）

## [1.1.5] - 2024-07-24

### Changed

- 删除单条短信时只做局部刷新，不再刷新整个列表

## [1.1.3] - 2024-07-23

### Removed

- 移除误提交到 dist 目录的初版 APK

### Changed

- 界面调整

## [1.1.2] - 2024-07-23

### Added

- 项目首个版本：短信查询、关键字过滤、同号搜索、单条/批量删除等基础功能

（版本号 1.1.4 与 1.4.x 未被使用，历史中不存在对应发布。）
