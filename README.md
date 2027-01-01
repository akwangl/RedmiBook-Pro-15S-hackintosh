# macOS on RedmiBook Pro 15S

> 当前 EFI 已支持 **macOS 15 (Sequoia)**。

## 配置

Type | Spec
:---------|:---------
Model Name | RedmiBook Pro 15S 2021
CPU | AMD Ryzen™ 7 5600H
RAM | 16 GB 3200 MHz DDR4
Wi-Fi | Intel® Wi-Fi 6 AX200
Audio | Realtek ALC256

## macOS 15 最新进展与驱动变更

相比早期版本，当前 EFI 主要做了以下更新以适配 macOS 15 (Sequoia)，SMBIOS 机型为 `MacBookPro16,3`：

驱动 | 版本 | 说明
:---------|:---------|:---------
TurboAPU.kext | 0.7.6 | 替代原 `BFixup` + `NootedRed` 方案提供 Vega APU 图形加速（`main` 分支最新构建版）
AppleALC.kext | 1.9.9 | Realtek ALC256 声卡驱动（注入 `layout-id = 21`，支持 3.5mm 二合一耳机与麦克风）
ForbiddenItlwm.kext | 0.8.0 | 替代 `AirportItlwm.kext` 用于 macOS 15 下的 Intel Wi-Fi 驱动
BTLEAdvFixup.kext | 0.9.15 (PR 构建版) | 配合 `BlueToolFixup.kext` (`2.7.3` PR 构建版)、`IntelBluetoothFirmware.kext` (`2.4.0`) 与 `-btleadv` 修复蓝牙与低功耗广播（见 [ForbiddenItlwm PR #212](https://github.com/retropineaple/ForbiddenItlwm/pull/212) 与 [BrcmPatchRAM PR #46](https://github.com/acidanthera/BrcmPatchRAM/pull/46)）
AMFIPass.kext | 1.4.1 | 配合 `-amfipassbeta` 处理 AMFI 校验
RyzenHV-sleepfix.kext | 0.7.8 | AMD SVM 虚拟化与运行 Docker/虚拟机时的睡眠唤醒修复（配合 `rhv_enable_svm=1 rhv_allow_users=1`）
RyzenXHCIBootFix.kext | 1.2.0 | 修复 AMD XHC USB 控制器引导与睡眠唤醒问题
USBMap.kext | 1.0 | USB 端口定制（将内置蓝牙、摄像头、指纹标记为内建 `UsbConnector = 255`，辅助睡眠唤醒）
VoodooI2C.kext / VoodooI2CHID.kext | 2.9.1 / 1.0 | 配合 `VoodooGPIO.kext` (`1.1`) 与 `VoodooInput.kext` (`1.1.6`)，驱动 Goodix I2C 触控板（GPIO 中断模式）与原生多指手势
RestrictEvents.kext | 1.1.7 ([weachy/RestrictEvents](https://github.com/weachy/RestrictEvents)) | 配合 `Lilu.kext` (`1.7.2`) 处理系统限制与兼容性修复（使用 weachy 分支构建版，非上游主线版本）
HoRNDIS.kext | 9.2 | Android USB RNDIS 共享网络驱动（备用联网）
LidWakeFix.kext | 1.0.0 ([KellanSo9/LidWakeFix](https://github.com/KellanSo9/LidWakeFix)) | 独立 IOKit 驱动，修复首次 S3 唤醒后 EC 停止发送 `_Q80` 导致后续合盖不睡眠的问题（紧急禁用参数 `-lidfixoff`）
NativeTouchID.kext | 1.0.1 ([akwangl/NativeTouchID](https://github.com/akwangl/NativeTouchID)) | 配合用户态守护进程 `ntidd` 驱动内置 ELAN `04F3:0C70`（`elan70`）指纹传感器，提供原生 Touch ID 支持

当前 `boot-args`：
```text
-amfipassbeta -btleadv rhv_enable_svm=1 rhv_allow_users=1 amfi_get_out_of_my_way=0x1 ipc_control_port_options=0 -itlwmwakereset
```

> 注：
> * 本 EFI 中的 `BTLEAdvFixup.kext`（`0.9.15`，来自 [ForbiddenItlwm PR #212](https://github.com/retropineaple/ForbiddenItlwm/pull/212)）与 `BlueToolFixup.kext`（`2.7.3`，来自 [BrcmPatchRAM PR #46](https://github.com/acidanthera/BrcmPatchRAM/pull/46)）均采用 **PR 附件构建版本，并非上游主线（mainline）正式发布版**，请注意区分并按需自行替换。
>   * **替换原因**：上游主线版本在 macOS 15 上对 `bluetoothd` / `BlueTool` 的 `__TEXT` 段打补丁时，易触发 APFS 压缩页哈希校验失败导致 `SIGBUS` 崩溃（长时间运行或睡眠唤醒后蓝牙异常/无响应）；这两个 PR 改用进程私有 COW 页写入并正确处理 macOS 13+ 的代码签名限制，同时保留了 Fast-Connect A2DP 修复（解决蓝牙耳机“已连接但无声音”）。
> * `RestrictEvents.kext`（`1.1.7`）使用的是 [weachy/RestrictEvents](https://github.com/weachy/RestrictEvents) 分支版本，**并非 Acidanthera 上游主线版本**。
>   * **替换原因**：使用上游主线版本运行一段时间后，Apple 自带应用会出现打不开的情况，通常需要执行 `sudo purge` 才能临时打开一次；改用 `weachy/RestrictEvents` 分支版本可避免该问题。
> * 仓库中的三码（`SystemSerialNumber` / `MLB` / `SystemUUID`）为公开示例值，使用前请自行生成并替换。
>
> 仓库 [Results/OEM](Results/OEM) 目录中附带了从 Windows 11 提取的原始 ACPI 表（含 `DSDT.aml`、`DSDT.dsl` 及各 `SSDT*.aml`，已移除包含系统激活密钥的 `MSDM.aml`），供制作或调试 ACPI 补丁参考。

## 虚拟化问题
当前 EFI 已集成 `RyzenHV-sleepfix.kext`（`0.7.8`，配合 `boot-args` 中的 `rhv_enable_svm=1 rhv_allow_users=1 amfi_get_out_of_my_way=0x1`），用于在 AMD 平台上开启与修复 SVM 硬件虚拟化支持（注意 BIOS 中需开启 SVM / 虚拟化选项）。

应用层（Docker Desktop / Parallels Desktop 等）需配合 [ryzen-hypervisor.framework](https://github.com/weachy/ryzen-hypervisor.framework) 初始化一次：

1. 克隆仓库 [weachy/ryzen-hypervisor.framework](https://github.com/weachy/ryzen-hypervisor.framework)：
   ```bash
   git clone https://github.com/weachy/ryzen-hypervisor.framework.git
   cd ryzen-hypervisor.framework
   ```
2. 前往 [OverlordDev/ryzen-hypervisor.framework v0.7.8](https://github.com/OverlordDev/ryzen-hypervisor.framework/releases/tag/v0.7.8) 下载 `ryzenhv-0.7.8-macos-x86_64.tar.gz`，放到上面的 `ryzen-hypervisor.framework` 目录中并解压：
   ```bash
   tar xzf ryzenhv-0.7.8-macos-x86_64.tar.gz
   xattr -dr com.apple.quarantine ryzenhv-0.7.8-macos-x86_64
   ```
3. 在仓库目录内执行 [rhv-init-apps.sh](https://github.com/weachy/ryzen-hypervisor.framework/blob/main/rhv-init-apps.sh) 初始化一次（会按需提示输入 `sudo` 密码）：
   ```bash
   # （可选）先做一次只读诊断检查
   ./rhv-init-apps.sh --check

   # 一键初始化（若解压目录名或位置不同，可追加 --rhv-dir /你的路径/ryzenhv-0.7.8-macos-x86_64）
   ./rhv-init-apps.sh
   ```

> 如需自动安装推荐版本的 Docker Desktop（4.43.2 / build 199162）或自动停止正在运行的虚拟机，可追加 `--stop-vms --stop-docker --install-docker` 参数；如需还原修改，可追加 `--undo`。

## 睡眠与电源管理
当前已正式支持 **ACPI S3 深度睡眠**并可稳定使用：通过新版 `SSDT-S3.aml`（配合 `_S3 to XS3 rename`，在 Darwin 下暴露 `_S3` 并对齐 `\CNSB=0` / `\DAS3=1`）+ `TurboAPU.kext`（S3 唤醒时等待 MP1 SMU 固件就绪并自动恢复）+ `SSDT-LID0.aml` + `SSDT-GPRW.aml` + `SSDT-FixXHC.aml` + `RyzenXHCIBootFix.kext`，可稳定进入 `ACPI: sleep states S3 S4 S5` 并在约 1 秒内由电源键或开盖（`PWRB` / `AppleACPILid`）唤醒（`RyzenHV-sleepfix.kext` 另用于解决运行 Docker 时的睡眠唤醒问题）。

推荐关闭不必要的唤醒源以保证睡眠稳定：
```shell
sudo pmset -a hibernatemode 0 powernap 0 womp 0 proximitywake 0 tcpkeepalive 0 standby 0
```

### 查看睡眠与唤醒日志
```shell
pmset -g log | grep -E "Sleep\s|Wake\s|DarkWake\s" | tail -n 30
# 或查看最近唤醒原因
log show --last 20m | grep "Wake reason"
```
![睡眠正常](images/睡眠正常.png)

ACPI文件 | 作用
:---------|:---------
SSDT-S3.aml | 配合 `_S3 to XS3 rename` 补丁在 macOS 下启用 S3 睡眠并同步 `\CNSB=0`、`\DAS3=1`
SSDT-LID0.aml | 配合 `HPTL->XPTL`、`_Q80->XQ80` 补丁修复盒盖睡眠与开盖唤醒
SSDT-GPRW.aml | 配合 `GPRW->XPRW` 补丁防止 USB/外设误唤醒
SSDT-BTIF.aml | 解决睡眠后电池百分比读数问题
SSDT-FixXHC.aml | 修复 USB 控制器（XHC）睡眠问题

### 实测睡眠记录（2026-12-28 ~ 2026-12-29，S3 启用版）
在 `hibernatemode 0`、`powernap 0`、`womp 0`、`proximitywake 0`、`tcpkeepalive 0`、`standby 0` 配置下，基于当前 S3 启用版 EFI（`SSDT-S3.aml` + `TurboAPU` `feat/s3-wake`）实测结果如下：

* **拔电过夜 S3 长睡（约 7.5 小时）**：`2026-12-28 23:43:42` 进入睡眠至 `2026-12-29 07:12:39`（`26937 secs`），期间 **0 次暗唤醒**，`WakeTime: 1.055 sec`；整夜仅消耗 `263 mAh`（`3647 → 3384 mAh`，约 **`0.96%/小时`**），唤醒后触控板、蓝牙与网络均正常、无崩溃。
* **拔电纯电池中长睡（约 2.5 小时）**：`2026-12-28 18:00:17` 进入睡眠至 `20:32:43`（`9146 secs`），期间 **0 次暗唤醒**，`WakeTime: 1.055 sec`，电池消耗 `182 mAh`（约 `2.26%/小时`）。
* **日间短/中时 S3 睡眠复测**：`14:16`（16 分钟、`WakeTime: 1.088 sec`）与 `21:24`（40 分钟、`WakeTime: 1.057 sec`）均正常唤醒；`TurboAPU` 探针记录 `down=5 up=5 fwWait=5 retry=0`（累计 5 次 S3 断电与唤醒等待全部一次恢复成功）。

```text
2026-12-28 14:16:08 +0800 Sleep  Entering Sleep state due to 'Software Sleep pid=175':TCPKeepAlive=disabled Using AC (Charge:100%) 1004 secs
2026-12-28 14:32:52 +0800 Wake   Wake from Normal Sleep [CDNVA] : due to PWRB/UserActivity Assertion Using AC (Charge:100%)
2026-12-28 18:00:17 +0800 Sleep  Entering Sleep state due to 'Idle Sleep':TCPKeepAlive=disabled Using Batt (Charge:100%) 9146 secs
2026-12-28 20:32:43 +0800 Wake   Wake from Normal Sleep [CDNVA] : due to PWRB/User Using BATT (Charge:100%)
2026-12-28 21:24:39 +0800 Sleep  Entering Sleep state due to 'Idle Sleep':TCPKeepAlive=disabled Using AC (Charge:95%) 2399 secs
2026-12-28 22:04:38 +0800 Wake   Wake from Normal Sleep [CDNVA] : due to PWRB/User Using AC (Charge:95%)
2026-12-28 23:43:42 +0800 Sleep  Entering Sleep state due to 'Idle Sleep':TCPKeepAlive=disabled Using Batt (Charge:100%) 26937 secs
2026-12-29 07:12:39 +0800 Wake   Wake from Normal Sleep [CDNVA] : due to PWRB/User Using BATT (Charge:100%)
```

### 已知限制：合盖外接 4K 显示器场景（目前无法解决）
* **测试场景**：盒盖外接 4K 显示器（C 口转 DP，`3840x2160 @ 60Hz`）、USB 2.4G 键盘、蓝牙鼠标。
* **实测表现**：可正常进入 `Normal Sleep` 并保持 0 暗唤醒（`2026-12-27 10:54:19` 入睡，持续 `3288 secs`），但**睡眠后无法通过 2.4G 键盘或蓝牙鼠标唤醒，只能通过开盖（或电源键）唤醒**（`WakeTime: 1.079 sec`，唤醒后外接屏与无线外设恢复正常）。
* **结论**：即使关闭 `SSDT-GPRW.aml` 与 `GPRW->XPRW` 依然无法通过 2.4G 唤醒，且 `IORegistry` 显示两颗 USB 控制器均为 `kUSBSleepSupported = No`、`kUSBSleepPortCurrentLimit = 0`，**目前该睡眠唤醒场景无法解决**。

![合盖外接4K屏场景](images/合盖外接4K屏场景.jpg)
![合盖外接4K屏唤醒限制](images/合盖外接4K屏唤醒限制.png)

外接显示器用户，使用`BetterDisplay`软件来管理内屏显示体验会更加（由于我是4k显示器，红米这个本HDMI接口是残的只能4K30Hz体验太差了，无奈使用C to DP外接）
![BetterDisplay](images/BetterDisplay.jpg)

## 白果网卡
目前仅测试过两块白果网卡`BCM94360CS2`、`BCM94360Z4`这两块网卡蓝牙正常， WI-FI无法使用。在windows中网卡是正常使用，Hackintool能够识别PCIE地址但是无法使用Wi-Fi

## 指纹识别（Touch ID）

当前 EFI 已集成 `NativeTouchID.kext`（`1.0.1`，基于 [akwangl/NativeTouchID](https://github.com/akwangl/NativeTouchID) `feat/elan70-sensor`），支持本机内置的 **ELAN USB `04F3:0C70`** 指纹传感器（`elan70` Match-on-Host 驱动，无需像 `goodix533c` 那样在 Windows 下导出 PSK），已在 macOS 15.8.4 下验证通过。

### 安装与使用步骤

1. **同步 EFI 并重启电脑**：确保 `EFI/OC/Kexts/NativeTouchID.kext` 已放入 ESP 并在 `config.plist` 的 `Kernel -> Add` 中位于 `Lilu.kext` 之后（本仓库 EFI 已配置好）。更新 EFI 后**需要重启电脑**使内核扩展生效。
2. **确认内核扩展已加载**：
   ```sh
   kmutil showloaded | grep -i NativeTouchID
   ```
3. **安装用户态守护进程（`ntidd`）**：解压仓库内的 [TouchID/NativeTouchID-1.0.1-elan70-RELEASE.zip](TouchID/NativeTouchID-1.0.1-elan70-RELEASE.zip) 并运行安装脚本：
   ```sh
   unzip TouchID/NativeTouchID-1.0.1-elan70-RELEASE.zip
   cd NativeTouchID-1.0.1-elan70-RELEASE
   sudo ./install_daemon.sh          # 如需将日志输出到 /var/log/ntidd.log，可追加 --debug
   ```
4. **检查守护进程与传感器状态**：
   ```sh
   sudo ntidctl status
   sudo ntidctl sensors    # 预期看到 elan70、present=1 / ready、pid=0x0c70、dim=80x80
   sudo ntidctl list
   ```
5. **录入指纹**：打开 **系统设置 → 触控 ID 与密码 → 添加指纹**，按提示完成 10 次按压录入。请稳妥按压并在每次按压之间完全抬起手指，避免轻触被质量门禁拒识。
6. **可选配置**：
   * **启用 `sudo` 指纹认证（`pam_tid`）**：
     ```sh
     sed "s/^#auth/auth/" /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local
     ```
     配置后在终端执行 `sudo -k true`，看到 `Password:` 时按指纹即可。
   * **Chrome 密码自动填充使用 Touch ID**：在 `chrome://password-manager/settings` 中开启「填写密码时使用屏幕锁定」（Chrome 默认关闭）。

### 支持情况与注意事项

* **已实测通过场景**：系统设置指纹录入、锁屏解锁、**S3 睡眠唤醒直接解锁**、密码 App 解锁、第三方 App / `LocalAuthentication` 弹窗、`sudo` 认证、Safari 与 Chrome 网页 Passkey（WebAuthn）、Safari 与 Chrome 表单密码自动填充。
* **S3 睡眠唤醒说明**：`config.plist` 的 `Kernel -> Patch` 中已包含一条针对 `as.vit9696.VirtualSMC`（`1.3.7`）的 1 字节内存补丁，将 `MSPS` 上次电源状态由静态 `0x04`（S4 休眠）修正为 `0x03`（S3 睡眠），避免 `biometrickitd` 在 S3 唤醒时误报 S5 重启锁定；冷开机/重启后首次登录仍正常要求输入密码。若后续升级 `VirtualSMC.kext`，请对应核对该补丁字节。
* **不支持的场景（黑苹果无硬件 Secure Enclave）**：App Store 购买/下载 Touch ID 确认（会回退为 Apple 账户密码验证）、Apple Pay 支付、FileVault 预启动解锁。
* **安全建议**：由于没有硬件 Secure Enclave，指纹模板保存在 `/var/db/NativeTouchID`（`root` 权限 `0700`/`0600`），建议开启 **FileVault** 全盘加密。
* **卸载方法**：
  ```sh
  cd NativeTouchID-1.0.1-elan70-RELEASE
  sudo ./install_daemon.sh uninstall          # 仅卸载守护进程，保留指纹模板
  sudo ./install_daemon.sh uninstall --purge  # 卸载并删除 /var/db/NativeTouchID 数据
  ```
  之后从 `EFI/OC/Kexts/` 和 `config.plist` 中移除 `NativeTouchID.kext` 并重启电脑即可。

## 内置麦克风
1. Set csr-active-config to 01000000.
2. [Download](https://github.com/qhuyduong/AMDMicrophone/releases/latest) the kext from Github Actions.
3. Copy it to /Library/Extensions/.

```shell
sudo cp -r AMDMicrophone.kext /Library/Extensions/
```

![BetterDisplay](images/内置麦克风.jpg)

## 感谢
- [JokerAB](https://github.com/JokerAB)、`Lynx`、[维奇](https://github.com/weachy) 提供的帮助，贾拉德大佬的bfix驱动
- [KellanSo9](https://github.com/KellanSo9) 贡献的 PR（[PR #19](https://github.com/akwangl/RedmiBook-Pro-15S-hackintosh/pull/19) 修复 S3 唤醒后合盖睡眠的 `LidWakeFix.kext`，以及 [PR #22](https://github.com/akwangl/RedmiBook-Pro-15S-hackintosh/pull/22) 将 ALC256 `layout-id` 优化为 `21` 修复 3.5mm 耳机麦）
