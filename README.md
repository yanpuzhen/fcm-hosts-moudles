# Systemless FCM Hosts (Dynamic)

**作者:** [yanpuzhen](https://github.com/yanpuzhen)

这是一个 Systemless 的 Magisk/KernelSU 模块，旨在帮助中国大陆的 Android 设备连接 Google FCM (Firebase Cloud Messaging) 推送服务，从而提升通知的及时性。

## 功能特性

-   **动态更新**: 模块会每小时自动从 `fastly.jsdelivr.net` (CDN 加速) 下载最新的 hosts 文件，无需手动更新模块。
-   **Systemless**: 不会直接修改 `/system` 分区文件，安全无损。
-   **KernelSU WebUI**: 支持在 KernelSU 管理器中直接查看模块状态（最后更新时间、IP 数量等）。
-   **省电**: 轻量级后台服务，对续航几乎无影响。

## 安装说明

1.  从 [Releases](https://github.com/yanpuzhen/fcm-hosts-moudles/releases) 页面下载最新的 zip 包。
2.  通过 Magisk Manager 或 KernelSU Manager 安装。
3.  重启设备。

## 工作原理

模块会安装一个后台服务 `service.sh`，它会自动检测网络连接，并从 [fcm-hosts](https://github.com/yanpuzhen/fcm-hosts) 仓库获取最新的 `hosts.txt`。为了保证连接稳定性，采用了 `fastly.jsdelivr.net` 进行加速。

## 致谢

-   [Goooler](https://github.com/Goooler) 提供原始模块结构。
-   [fcm-hosts](https://github.com/yanpuzhen/fcm-hosts) 提供 hosts 数据源。
