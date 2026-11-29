# Horizon — 在 32 位 Windows 7 上运行的 Minecraft 26.3

> **一句话**：把 **Minecraft Java 26.3** 的完整资源，跑在 **32 位 Windows 7** 上。
> 官方 26.3 需要 64 位 Java 与 64 位系统；这个移植版用 Rust 引擎（Horizon）+ OpenGL 3.3，
> 在只有 2 GB 用户地址空间的 32 位 Win7 里也能进世界、能联机。

- 游戏版本：**Minecraft 26.3**（资源与数据文件完整随包）
- 引擎：Horizon（Rust 原生重写，LGPL-3.0）
- 客户端：`horizon-client.exe`（PE32 / i386 / LAA，约 145 MiB）
- 渲染：OpenGL 3.3（不要求 Vulkan / DirectX 12）
- 平台：**Windows 7 SP1 32 位**及以上

## 为什么特别

Minecraft 26.3 的资源量（28,000+ 文件、750 MB）与内存需求，原本是按 64 位 JVM 设计的。
这个版本做了三件事，才让它在 32 位系统上站住：

1. **32 位兼容层**：去掉 Win8/10 专有 API（CPU Sets、`GetCurrentThreadStackLimits`、`CoIncrementMTAUsage`），
   用 TIB + `VirtualQuery` 计算线程栈；每访客线程栈从 136 MiB 压到 20 MiB，主线程加 `LARGE_ADDRESS_AWARE`。
2. **中文界面**：内置 1337 条简体中文文案（与英文一一对应），中文由 GNU Unifont（114,432 字形）渲染，
   不再出现「方块字」；默认语言就是 `zh_cn`。
3. **低内存**：默认渲染距离 2、模拟距离 2；同场景实测常驻约 **509 MB**、峰值约 **622 MB**
   （移植前基线 589 MB / 808 MB）。

## 内容

```
horizon-client.exe      游戏客户端（32 位；在 Releases 中下载）
开始游戏.bat            启动脚本（设置 HORIZON_HOME、WGPU_BACKEND=gl 后启动）
说明.txt                离线说明（中文）
resources/              完整 26.3 资源：方块模型与贴图、音效、语言文件、字体等（28,173 个文件）
home/                   默认配置目录（options.txt 已设为简体中文）
api-ms-win-*.dll        三个兼容桩 DLL（Win7 缺少的 API 转发）
combase.dll             兼容桩
libgcc_s_dw2-1.dll      MinGW 运行库
libwinpthread-1.dll     MinGW 线程库
```

> **两个大文件不在 Git 历史里**：`horizon-client.exe`（约 145 MiB）与 `resources/horizon-data.bin`
> （约 118 MiB）超过 GitHub 单文件 100 MiB 上限，放在本仓库的 **Releases** 里下载，
> 按相同路径放回文件夹即可运行。其余文件（含全部资源与 DLL）都在仓库中。

首次运行会在 `home/` 下生成 `logs/`、`saves/` 等目录；删掉 `home/` 即可恢复默认配置。

## 支持的系统

| 项目 | 要求 |
| --- | --- |
| 操作系统 | **Windows 7 SP1 32 位**及以上；64 位系统（含 Win10/11 的 WOW64）同样可运行 |
| 处理器 | 双核 2 GHz 以上 |
| 内存 | 最低 2 GB，建议 3 GB（32 位进程默认 2 GB 用户空间） |
| 显卡 | 支持 OpenGL 3.3 的显卡与驱动 |
| 磁盘 | 约 1.1 GB |
| 运行库 | 无需安装；MinGW 运行库已随包提供 |

> 32 位 Windows 7 默认只有 2 GB 用户地址空间。若加载大型整合包或高渲染距离时提示内存不足，可用管理员权限执行
> `bcdedit /set increaseuserva 3072` 后重启，把用户空间提升到 3 GB。

## 运行

1. 把整个 `Horizon-Win7-x86` 文件夹复制到本地磁盘（不要只复制 exe）。
2. 双击 `开始游戏.bat`。
3. 首次进入世界需要生成地形，约 40 秒；之后从「继续」进入。

启动脚本等价于：

```bat
set HORIZON_HOME=%~dp0home
set WGPU_BACKEND=gl
horizon-client.exe --player-dir "%~dp0home" --resources "%~dp0resources" --render-distance 2
```

## 操作

| 按键 | 功能 |
| --- | --- |
| W A S D | 移动 |
| 空格 | 跳跃 / 上升（创造模式） |
| Shift | 潜行 / 下降 |
| 鼠标左键 | 破坏方块 |
| 鼠标右键 | 放置方块 / 使用 |
| E | 物品栏 |
| T 或 / | 聊天 / 指令 |
| Esc | 暂停菜单 |
| F3 | 调试信息 |
| F11 | 全屏 |

## 从源码构建

需要 Rust nightly（`i686-win7-windows-gnu` target）、MinGW32 工具链：

```bat
set PATH=D:\tools\mingw32\mingw32\bin;%USERPROFILE%\.cargo\bin;%PATH%
set CFLAGS_i686_win7_windows_gnu=-D_WIN32_WINNT=0x0601 -DWINVER=0x0601
set RUSTFLAGS=-C link-arg=-Wl,--allow-multiple-definition
cargo +nightly-x86_64-pc-windows-gnu build --profile release ^
  -Zbuild-std=std,panic_abort --target i686-win7-windows-gnu ^
  -p horizon-game --no-default-features --features audio,horizon-extras,system-allocator
```

产物在 `target/i686-win7-windows-gnu/release/horizon-client.exe`。

## 已知限制

- 渲染后端只有 OpenGL，没有 Vulkan / DirectX 12 路径；部分特效与光影不可用。
- 手柄输入在此移植版中移除，仅支持键鼠。
- 32 位进程受 2 GB 用户空间限制，超大整合包可能内存不足（见上文 `increaseuserva`）。
- 已在 Windows 10 x64 的 WOW64 环境完整验证（加载 → 渲染 → 建世界 → 联机）；真实 Windows 7 实机仍建议先做一次冒烟测试。

## 许可与致谢

- 游戏代码来自 Horizon 项目，遵循 **LGPL-3.0**；本仓库对其的修改同样按 LGPL-3.0 发布。
- Minecraft 26.3 资源版权归 Mojang / Microsoft 所有，此处仅用于学习与研究，请勿用于商业用途。
- 字体：GNU Unifont（GPLv2+ 例外条款）。
