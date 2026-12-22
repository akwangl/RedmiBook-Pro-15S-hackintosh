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

相比早期版本，当前 EFI 主要做了以下更新以适配 macOS 15 (Sequoia)：

驱动 | 版本 | 说明
:---------|:---------|:---------
TurboAPU.kext | 0.7.3 | 替代原 `BFixup` + `NootedRed` 方案提供 Vega APU 图形加速（`NootedRed.kext` `1.3.4` 仍在 `Kexts/` 中保留，但在 `config.plist` 中默认禁用）
ForbiddenItlwm.kext | 0.8.0 | 替代 `AirportItlwm.kext` 用于 macOS 15 下的 Intel Wi-Fi 驱动
BTLEAdvFixup.kext | 0.9.14 | 配合 `BlueToolFixup.kext` (`2.7.2`)、`IntelBluetoothFirmware.kext` (`2.4.0`) 与 `-btleadv` 修复蓝牙
AMFIPass.kext | 1.4.1 | 配合 `-amfipassbeta` 处理 AMFI 校验
RyzenHV-sleepfix.kext | 0.7.8 | 睡眠与 AMD SVM 虚拟化相关修复（配合 `rhv_enable_svm=1 rhv_allow_users=1`）
HoRNDIS.kext | 9.2 | Android USB RNDIS 共享网络驱动（备用联网）

当前 `boot-args`：
```text
-amfipassbeta -btleadv rhv_enable_svm=1 rhv_allow_users=1 amfi_get_out_of_my_way=0x1 ipc_control_port_options=0
```

> 注：如果不需要使用 `TurboAPU`，可在 `config.plist` 中禁用 `TurboAPU.kext` 并重新启用 `NootedRed.kext`；仓库中的三码（`SystemSerialNumber` / `MLB` / `SystemUUID`）为公开示例值，使用前请自行生成并替换。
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

## ~~睡眠问题~~
~~通过ACPI补丁可以开启S3睡眠，但是会有些问题（第二个C口外界设备会导致秒醒）睡眠日志如下~~
```text
2024-09-03 09:52:49.341426+0800 0x75       Default     0x0                  0      0    kernel: (AppleACPIPlatform) AppleACPIPlatformPower Wake reason: GP17
2024-09-03 09:52:49.341427+0800 0x75       Default     0x0                  0      0    kernel: (AppleACPIPlatform) AppleACPIPlatformPower Wake reason: GP17
```
~~当前问题尚未能解决，如果改问题解决请联系我。~~

### 查看睡眠唤醒
```text
log show --last 20m | grep "Wake reason"
```
![睡眠正常](images/睡眠正常.png)

ACPI文件 | 作用
:---------|:---------
SSDT-BATT-fix | 修复电池循环
SSDT-BTIF.aml | 解决睡眠后电池百分比读数问题

> 这两个同时开启，电池百分比会用一段时间突然显示低电量（5%）实际上充电口是绿灯

电源设置
![电池](images/s3/电池-1.jpg)
![电池接电源](images/s3//电池-2.jpg)

> 电池选项中请设置1分钟后睡眠，如果不设置在唤醒盒盖时内屏显示器无法关闭。

外接显示器用户，使用`BetterDisplay`软件来管理内屏显示体验会更加（由于我是4k显示器，红米这个本HDMI接口是残的只能4K30Hz体验太差了，无奈使用C to DP外接）
![BetterDisplay](images/BetterDisplay.jpg)

## 白果网卡
目前仅测试过两块白果网卡`BCM94360CS2`、`BCM94360Z4`这两块网卡蓝牙正常， WI-FI无法使用。在windows中网卡是正常使用，Hackintool能够识别PCIE地址但是无法使用Wi-Fi

## 内置麦克风
1. Set csr-active-config to 01000000.
2. [Download](https://github.com/qhuyduong/AMDMicrophone/releases/latest) the kext from Github Actions.
3. Copy it to /Library/Extensions/.

```shell
sudo cp -r AMDMicrophone.kext /Library/Extensions/
```

![BetterDisplay](images/内置麦克风.jpg)

## 感谢
[JokerAB](https://github.com/JokerAB)、`Lynx`、[维奇](https://github.com/weachy) 提供的帮助，贾拉德大佬的bfix驱动
