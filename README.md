# Dell PowerEdge T40 Hackintosh OpenCore EFI

基于 **OpenCore 1.0.9** 的 **Dell PowerEdge T40** 黑苹果引导配置，实测成功安装并稳定运行 **macOS Tahoe 26.7.3（25G342）**。

## 实测硬件配置

| 组件 | 型号 / 规格 | 驱动状态 |
| --- | --- | --- |
| 主板 / 机型 | Dell PowerEdge T40（`0GTK4K`，BIOS `1.22.0`） | 正常（UEFI 引导） |
| CPU | Intel Xeon E-2224G（Coffee Lake-S，4C/4T） | 正常（XCPM 原生电源管理） |
| 内存 | 32 GB（4 × 8 GB 2400 MHz DDR4） | 4 条插槽全部正常识别 |
| 核显 | Intel UHD Graphics P630（`8086:3E96`） | 正常（仿冒 `0x3E9B`，1536 MB，Metal 加速正常） |
| 有线网卡 | Intel I219-LM（`8086:15BB`） | 正常（`IntelMausi.kext`） |
| 声卡 | Realtek ALC3234（`0x10EC0255`） | `AppleALC.kext`（`layout-id=11`，默认暂关闭，进桌面可按需开启） |
| USB | Intel 300-series xHCI（`8086:A36D`） | `USBToolBox` + `UTBDefault`（建议进系统后用 USBToolBox 定制 ≤15 口 USBMap） |
| SMBIOS | `iMac20,1` | Tahoe 26 要求 2020+ 机型，`iMac19,1` 会被 `boot.efi` 拦截 |

---

## BIOS 推荐设置

开机按 `F2` 进入 Dell BIOS，核对以下关键选项：

- **Boot Sequence / Boot Mode**：`UEFI`
- **Enable Legacy Option ROMs（CSM）**：`Disabled`
- **Secure Boot**：`Disabled`
- **Fast Boot**：`Disabled`
- **SATA Operation**：`AHCI`（出厂默认是 `RAID On`，必须改为 `AHCI`）
- **Memory Map IO above 4 GB**：`Enabled`

---

## 使用前必做（重要）

1. **重新生成三码（SMBIOS）**：
   本仓库已对 `EFI/OC/config.plist` 中的 `PlatformInfo > Generic` 做了脱敏占位处理。使用前请用 **GenSMBIOS** 或 OpenCore 自带的 `macserial -g iMac20,1` 生成你自己的：
   - `SystemSerialNumber`
   - `MLB`
   - `SystemUUID`
   - `ROM`（建议填写本机真实有线网卡 MAC 地址）
2. **拷贝到 ESP 分区**：
   将 `EFI/` 文件夹复制到目标磁盘或安装 U 盘的 FAT32 ESP 分区根目录，并用对应版本的 `ocvalidate` 检查无误后启动。

---

## 核心适配说明

- **为什么用 `iMac20,1`**：macOS Tahoe 26 的 `PlatformSupport.plist` 已移除 `iMac19,1`，使用 `iMac19,1` 会在选择引导项后直接出现禁止符号（`StartImage failed - Aborted`）。
- **核显 UHD P630（`0x3E96`）与无 DVMT 选项的 BIOS**：
  Dell T40 BIOS 未暴露 DVMT 预分配选项，配置中通过 `AAPL,ig-platform-id = 0x3E9B0007`、`device-id = 0x3E9B`、`framebuffer-patch-enable = 01000000`、`framebuffer-stolenmem = 00003001`（19 MB）配合 `boot-args` 中的 `igfxonln=1` 点亮核显硬件加速。
  - **切勿**添加 `framebuffer-unifiedmem = 0x80000000`，会触发 `AppleIntelFramebufferController::getUnifiedMemorySize()` `assertmsg 0:3` 内核崩溃。
- **OpenCore 菜单键盘**：Dell 固件下需设置 `UEFI > Input > KeySupport = False` 并启用 `OpenUsbKbDxe.efi`。
- **4K 显示器缩放**：若使用 Dell P2715Q 等 4K 显示器且通过 mDP 仅识别到 `2560×1440`，可尝试更换标准 DP→DP 线材，或在桌面使用 **BetterDisplay** 开启 HiDPI（不建议强加 `-igfxmlr`，部分 mDP 接口会失信号黑屏）。
- **开启板载声卡**：进系统稳定后，可将 `config.plist` 中 `Kernel > Add > AppleALC.kext` 的 `Enabled` 改为 `true` 测试 `layout-id=11`（或按需尝试 `86` / `89` / `12`）。

---

## 目录结构

```text
.
├── EFI/
│   ├── BOOT/
│   │   └── BOOTx64.efi
│   └── OC/
│       ├── ACPI/               # SSDT-PLUG, SSDT-EC-USBX, SSDT-PMC, SSDT-AWAC
│       ├── ACPI-Sources/       # 对应 .dsl 源码
│       ├── Drivers/            # OpenRuntime, OpenHfsPlus, OpenUsbKbDxe, ResetNvramEntry 等
│       ├── Kexts/              # Lilu, VirtualSMC, WhateverGreen, IntelMausi, USBToolBox 等
│       ├── Tools/              # OpenShell 等诊断工具
│       ├── OpenCore.efi        # OpenCore 1.0.9
│       └── config.plist        # 已脱敏，已关闭 -v 与日志文件输出
├── .gitignore
└── README.md
```

---

## 致谢与参考

- [Acidanthera / OpenCorePkg](https://github.com/acidanthera/OpenCorePkg)
- [Dortania OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/)
