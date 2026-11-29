# iOS 15 fork notes

本仓库是 [Reukix/Reloc](https://github.com/Reukix/Reloc)（AGPL-3.0）的 iOS 15.0 部署目标移植版，未改动定位注入逻辑。

## 改动清单（相对上游 v1.0.6）

1. `project.yml`：`IPHONEOS_DEPLOYMENT_TARGET` 16.0 → 15.0。
2. 新增 `Reloc/Core/Swift/RelocCompat.swift`：NavigationStack / ViewThatFits / presentationDetents / presentationDragIndicator / toolbarBackground / ShapeStyle.gradient / AppIntents 的 iOS 15↔16 兼容层（iOS 16+ 行为与上游完全一致）。
3. `RelocAppIntents.swift`：全部类型加 `@available(iOS 16.0, *)`（AppIntents 框架 iOS 16 起可用；iOS 15 上快捷指令动作不存在，其余功能不受影响）。
4. UI 调用点替换为兼容助手（7 处 NavigationStack、12 处 shortcuts 刷新、MapPickerView/RelocTheme 若干修饰符）。

## 运行时依赖说明

- 核心虚拟外设通道（`CoreAccessories.framework` 的 `ACCTransportClient`）通过 dlopen + ObjC 运行时动态调用，且启动时做 ABI 签名校验：
  - iOS 15.3.1 运行时头文件已确认与上游调用的 7 个方法签名完全一致（见 fork 记录）；
  - 若系统 ABI 不兼容，App 会在协议日志给出 `incompatible_abi` 之类错误并优雅退出，不会闪退。
- MFi-v3 凭据（`Reloc/Resources/MFi/certificate.p7b` / `identity.pk8`）仍需自备，与上游一致。

## 构建方式

GitHub Actions（`workflow_dispatch` 触发）在 macOS runner 上 `xcodegen generate` + `xcodebuild` 产出未签名 IPA；用自签工具（SideStore / AltStore / Sideloadly 等）签名后安装。
