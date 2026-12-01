# 分发 / Distribution

版本号写在 `pubspec.yaml`（`1.10.0+261201` = versionName + versionCode）。
Git 标签与现有约定一致，**不带 `v` 前缀**：`1.10.0`、`1.9.0`。
CI 里的 Flutter 版本钉在 [`.github/flutter-version`](../.github/flutter-version)。

## 签名

默认使用仓库里的 `android/key.properties` 和 `android/app/key/sms.keystore`，证书与 1.9.0 相同（SHA-256 `172fa47b456bfc4667320ae6d87b33c8791b8b2ade48b412dbd5005525909ce3`）。

下面四个 Actions secrets **都配置时**才覆盖仓库内的钥匙。标签发布在 `apksigner` 核对证书失败时直接失败，不会退回 debug 签名，也不会发布 GitHub Release。

## GitHub Actions secrets（可选覆盖）

| Secret | 内容 |
| --- | --- |
| `KEYSTORE_BASE64` | `android/app/key/sms.keystore` 的 base64（`base64 -w0 sms.keystore`） |
| `STORE_PASSWORD` | `key.properties` 的 `storePassword` |
| `KEY_PASSWORD` | `key.properties` 的 `keyPassword` |
| `KEY_ALIAS` | `key.properties` 的 `keyAlias` |

本地对应文件（已在 `.gitignore`，不要提交）：

```properties
storePassword=***
keyPassword=***
keyAlias=***
storeFile=key/sms.keystore
```

`storeFile` 相对 `android/app/`。没有 `android/key.properties` 时，`flutter build apk --release` 回退 debug 签名。

请沿用已经发给用户的那把密钥。换钥匙后，已安装的包不能覆盖升级。

## 标签发布

推送 `1.10.0` 这类标签会跑 [`.github/workflows/publish.yml`](../.github/workflows/publish.yml)：

1. 用钉死的 Flutter 跑 analyze、Dart 测试、Kotlin 单测
2. 打四个 release APK（见下）并写 `SHA256SUMS`
3. 从 `CHANGELOG.md` 取出对应版本的段落，创建 **非 draft** 的 GitHub Release

产物（versionCode 都是 pubspec 里的构建号，拆分包不加 ABI 偏移）：

| 文件 | 内容 |
| --- | --- |
| `sms-<version>.apk` | 通用包（armeabi-v7a + arm64-v8a + x86_64）。IzzyOnDroid 应抓这个 |
| `sms-<version>-armeabi-v7a.apk` | 仅 32 位 ARM |
| `sms-<version>-arm64-v8a.apk` | 仅 64 位 ARM |
| `sms-<version>-x86_64.apk` | 仅 x86_64 |
| `SHA256SUMS` | 上面四个文件的 sha256 |

本地 `flutter build apk` 不设 `sms.abiFilters` 时仍只打 `arm64-v8a`，和以前一样。

IzzyOnDroid 的更新地址：

```text
https://github.com/davidche1116/Sms/releases/download/%version%/sms-%version%.apk
```

`%version%` 是标签名，例如 `1.10.0`。

## F-Droid / IzzyOnDroid（#9）

仓库里已经做了扫描和元数据能做的部分。上架本身要维护者在两个仓库提交申请，这里做不到。

已完成：

- `android/app/build.gradle.kts` 里 `dependenciesInfo.includeInApk` / `includeInBundle` 都是 `false`，去掉 Google 才能读的依赖元数据块（@IzzySoft 在 #9 指出的那一项）
- [fastlane/metadata/android](../fastlane/metadata/android) 提供 `en-US`、`zh-CN`、`zh-TW` 的标题、短描述、长描述和 `261201` 更新说明，以及图标
- 上面的稳定 APK 文件名

还要维护者做：

1. 配好上一节的四个 secrets，并确认标签 `1.10.0` 的 Release 里 `sms-1.10.0.apk` 是正式签名（不是 debug）
2. 请 IzzyOnDroid 收录。抓取地址用上一节的 URL。签名必须稳定
3. 到 F-Droid 的 RFP 提交收录。F-Droid 从标签源码构建并用他们自己的钥匙签名，不使用 GitHub Release 里的 APK
4. 手机截图。现有 `assets/screenshot/ui.jpg` 是 1024×753 的拼图，不符合 fastlane 的手机截图比例，所以没有放进 `images/phoneScreenshots/`

### 构建配方（可复现说明）

Flutter 的 release 包会带上引擎产物和构建时间戳，GitHub Actions 的 APK 和 F-Droid 构建机的 APK **不能**保证逐字节相同。下面把工具链钉死，让两边按同一配方编。

| 项 | 值 |
| --- | --- |
| Flutter | 3.50.1（`stable`，revision `ae9b586f34a8443573f82ef57c3bf914a908cbf7`） |
| Dart | 3.14.0 |
| JDK | 17 |
| Android Gradle Plugin | 9.5.3 |
| Gradle | 9.9.2 |
| Kotlin | 2.4.21 |
| compileSdk / targetSdk | Flutter 提供的 36 |
| minSdk | 29 |
| NDK | `flutter.ndkVersion`（3.50.1 为 `28.2.13676358`） |
| applicationId | `com.dc16.sms` |

```bash
flutter pub get
flutter gen-l10n
flutter build apk --release
```

F-Droid 元数据可按这个骨架写（versionCode 等于 pubspec 的 `+` 后面那段）：

```yaml
Categories:
  - Phone & SMS
License: MIT
AuthorName: davidche1116
WebSite: https://github.com/davidche1116/Sms
SourceCode: https://github.com/davidche1116/Sms
IssueTracker: https://github.com/davidche1116/Sms/issues
Changelog: https://github.com/davidche1116/Sms/blob/HEAD/CHANGELOG.md
AutoUpdateMode: Version
UpdateCheckMode: Tags
CurrentVersion: 1.10.0
CurrentVersionCode: 261201
```

构建步骤用 F-Droid 当前的 Flutter srclib，checkout 标签 `1.10.0`，JDK 17，然后执行上面的三条命令。不要打开 `dependenciesInfo`。

---

# Distribution (English)

Version lives in `pubspec.yaml` (`1.10.0+261201` = versionName + versionCode).
Tags follow the existing convention and have **no `v` prefix**: `1.10.0`, `1.9.0`.
CI pins Flutter in [`.github/flutter-version`](../.github/flutter-version).

## Signing

Tag builds use `android/key.properties` and `android/app/key/sms.keystore` from the repo (same certificate as 1.9.0, SHA-256 `172fa47b456bfc4667320ae6d87b33c8791b8b2ade48b412dbd5005525909ce3`). The four Actions secrets below override those files only when all four are set. If `apksigner` does not see that certificate, the tag job fails and does not publish a Release. There is no debug-key fallback on a tag.

## Signing secrets (optional override)

| Secret | Value |
| --- | --- |
| `KEYSTORE_BASE64` | base64 of `android/app/key/sms.keystore` (`base64 -w0 sms.keystore`) |
| `STORE_PASSWORD` | `storePassword` |
| `KEY_PASSWORD` | `keyPassword` |
| `KEY_ALIAS` | `keyAlias` |

Keep the keystore already shipped to users. A new key cannot update installed builds.

## Tag release

Pushing a tag such as `1.10.0` runs [`.github/workflows/publish.yml`](../.github/workflows/publish.yml): analyze, Dart tests, Kotlin tests, four release APKs, `SHA256SUMS`, and a published (not draft) GitHub Release whose body is the matching `CHANGELOG.md` section.

`sms-<version>.apk` is the universal APK (armeabi-v7a + arm64-v8a + x86_64) and the file IzzyOnDroid should download. Per-ABI files share that versionCode.

```text
https://github.com/davidche1116/Sms/releases/download/%version%/sms-%version%.apk
```

## F-Droid / IzzyOnDroid

In-repo preparation for issue #9:

- `dependenciesInfo.includeInApk` and `includeInBundle` are `false` (the encrypted Google dependency blob @IzzySoft reported)
- Fastlane metadata for `en-US`, `zh-CN`, and `zh-TW` under `fastlane/metadata/android`, including the launcher icon
- Stable APK names above

Still for the maintainer: add the signing secrets, confirm the tagged universal APK is release-signed, ask IzzyOnDroid to list that URL, and file an F-Droid RFP. F-Droid rebuilds from the tag and signs with its own key. Phone screenshots are not included; `assets/screenshot/ui.jpg` is a 1024×753 composite, not a phone frame.

Flutter release builds download an engine artifact and embed timestamps, so a GitHub Actions APK and an F-Droid rebuild are not byte-identical. The table in the Chinese section is the pinned recipe (`flutter pub get`, `flutter gen-l10n`, `flutter build apk --release` on Flutter 3.50.1, JDK 17, AGP 9.5.3, Gradle 9.9.2).
