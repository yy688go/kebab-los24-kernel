# OnePlus 8T (kebab) LineageOS 24.0 魔改 Schedutil 云编译

为官方 `LineageOS/android_kernel_oneplus_sm8250` (`lineage-24.0`) 添加 Nameless 风格的 `efficient_freq` 与 `up_delay` 逐级延迟升频过滤功能（适配骁龙 865 `fast_switch` 路径、纳秒高精度计时与并发安全锁）。

## 一、GitHub Actions 云编译步骤

1. 在 GitHub 上新建一个仓库（公开或私有均可）。
2. 将本目录（`kebab-los24-schedutil-builder`）内的所有文件推送到该仓库：
   ```bash
   cd kebab-los24-schedutil-builder
   git init
   git add .
   git commit -m "Initial commit: kebab LOS 24.0 schedutil builder"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/<仓库名>.git
   git push -u origin main
   ```
3. 打开 GitHub 仓库的 **Actions** 页面 -> 左侧选择 **Build OnePlus 8T (kebab) LOS 24.0 Kernel** -> 点击 **Run workflow**。
4. 等待约 10~15 分钟编译完成，在任务底部的 **Artifacts** 中下载 `kebab-los24-schedutil-kernel`，解压后得到：
   - `AnyKernel3-kebab-los24-schedutil-*.zip`（卡刷包）
   - `Image-kebab-los24-*`（裸内核镜像）

## 二、刷入说明（APatch Root 注意事项）

检测到你的设备正在使用 **APatch** Root。APatch 是通过修补 `boot.img` 内的内核 `Image` 实现的，**直接刷入未修补的 AnyKernel3 会覆盖掉 APatch 的 KernelPatch 导致暂时失去 Root**。

推荐的无损刷入流程：
1. **先备份当前 `boot.img`**（以防万一）：
   ```bash
   adb shell "su -c 'dd if=/dev/block/by-name/boot_$(getprop ro.boot.slot_suffix | tr -d _) of=/sdcard/boot_backup.img'"
   ```
2. 通过 Recovery（如 TWRP / Lineage Recovery）刷入 `AnyKernel3-kebab-los24-schedutil-*.zip`，或者在刷完后用官方同版本 `boot.img` 替换内核。
3. 刷入 AnyKernel3 后，如果直接开机暂时没有 Root：
   - 可在 Recovery 中把刚刷完的新 `boot` 分区 `dd` 出来（或直接把 `AnyKernel3` 刷完后的 `boot.img` 拉到手机），打开 **APatch App -> 修补镜像** 生成 `apatch_patched_*.img`，再 `fastboot flash boot apatch_patched_*.img` 即可同时拥有**魔改内核 + APatch Root**。

## 三、骁龙 865 三丛集调参示例

开机验证节点存在：
```bash
ls /sys/devices/system/cpu/cpufreq/policy*/schedutil/efficient_freq
```

基于一加 8T 实际频点表的参考配置（按需调整）：
```bash
# 小核 (policy0): 300MHz ~ 1804MHz
echo "1248000 1516800" > /sys/devices/system/cpu/cpufreq/policy0/schedutil/efficient_freq
echo "40 50" > /sys/devices/system/cpu/cpufreq/policy0/schedutil/up_delay

# 大核 (policy4): 710MHz ~ 2419MHz
echo "1382400 1766400" > /sys/devices/system/cpu/cpufreq/policy4/schedutil/efficient_freq
echo "40 50" > /sys/devices/system/cpu/cpufreq/policy4/schedutil/up_delay

# 超大核 (policy7): 844MHz ~ 2841MHz
echo "1516800 1977600" > /sys/devices/system/cpu/cpufreq/policy7/schedutil/efficient_freq
echo "50 60" > /sys/devices/system/cpu/cpufreq/policy7/schedutil/up_delay
```

如需关闭某个簇的限频过滤，写入 `0` 即可：
```bash
echo "0" > /sys/devices/system/cpu/cpufreq/policy0/schedutil/efficient_freq
echo "0" > /sys/devices/system/cpu/cpufreq/policy0/schedutil/up_delay
```
