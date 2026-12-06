---
name: hz_readme_section
description: README 追加本地服务器一键 host 与大厅改名说明
---

# Horizon — 在 32 位 Windows 7 上运行的 Minecraft 26.3

> **一句话**：把 **Minecraft Java 26.3** 的完整资源，跑在 **32 位 Windows 7** 上。
> 官方 26.3 需要 64 位 Java 与 64 位系统；这个移植版用 Rust 引擎（Horizon）+ OpenGL 3.3，
> 在只有 2 GB 用户地址空间的 32 位 Win7 里也能进世界、能联机、能开服。

- 游戏版本：**Minecraft 26.3**（资源与数据文件完整随包）
- 引擎：Horizon（Rust 原生重写，LGPL-3.0）
- 客户端：`horizon-client.exe`（PE32 / i386 / LAA，约 145 MiB）
- 渲染：OpenGL 3.3（不要求 Vulkan / DirectX 12）
- 平台：**Windows 7 SP1 32 位**及以上

## 内容

```
horizon-client.exe      游戏客户端（32 位；在 Releases 中下载）
开始游戏.bat            启动脚本（设置 HORIZON_HOME、WGPU_BACKEND=gl 后启动）
启动服务器.bat          一键开服：双击即让这台机器成为服务器
改名工具.bat            修改大厅里的玩家名（游戏内也能改，见下文）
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

## 开一台服务器（一键）

双击 `启动服务器.bat`，这台电脑立刻就是一台 Minecraft 服务器：

- 世界存档在 `server/world/`，端口默认 `25565`，可同时在线 8 人
- 第一次运行自动写入 `server/server.properties` 与 `server/eula.txt`
- **同一局域网的机器：打开「多人游戏」，列表里直接就能看到「Horizon 32-bit Server」，点进去即可**
  （服务器每 1.5 秒向局域网广播一次，协议与原版一致；实测 8 秒内收到 5 次广播）
- 想改端口/人数/难度，编辑 `server/server.properties`（`online-mode` 必须保持 `false`，
  本包默认已关，否则需要微软账号）
- 关掉窗口或在控制台输入 `stop` 即停止并保存

服务器端实测常驻不到 **250 MB**（离线世界、无渲染）。

## 大厅的「加入本地服务器」

大厅第三项是 **加入本地服务器**：点一下就连上本机 `启动服务器.bat` 占用的端口
（读 `server/server.properties` 的 `server-port`，改了端口按钮也跟着变），
无需先打开「多人游戏」列表。

## 在「加入本地服务器」里创建世界

大厅第三项「加入本地服务器」现在先进入创建世界界面，而不是直接进服：

1. 填世界名字（种子可留空）→ 点「创建新的世界」
2. 客户端把新世界拷进 `server/` 并改写 `server.properties` 的 `level-name=`
3. 服务器发现新世界后自动保存并退出（退出码 75），由 `启动服务器.bat` 的循环重新拉起、加载新世界
4. 客户端等端口稳定后自动连进去（最多 180 秒）

实测：创建 `CleanJoinWorld` → 服务器日志 `Preparing level "CleanJoinWorld"` →
客户端自动进服（49 个区块，玩家出生在 `(0.5, 68.0, 0.5)`，满血）。

> 前提：`server.properties` 里 `white-list=false`（本包默认已关）。

新世界的出生点由服务器按地形计算，不会再出现「在墙里窒息而亡」。

## 改玩家名（游戏内）

大厅 → **选项…** → **在线选项…** → 页面最下方 **玩家名**：

1. 点「修改玩家名」，把光标放进输入框
2. 直接打字（3–16 位，只能用字母、数字、下划线）
3. 点「保存」，写入 `home/horizon-player.txt`，**下次启动游戏生效**

联机时别人看到的就是这个名字。`改名工具.bat` 仍然保留，两者写的是同一个文件。

## 多台电脑连成一个服务器？

**做不到。** Horizon 的专用服务器是「一台机器一个世界」，官方没有把多台机器拼成一台的
集群/分片功能；跨机器的 Velocity 代理方案需要 Java，在 32 位 Win7 上跑不动，本包不采用。

能做到的是这三件事：

| 做法 | 怎么做 | 效果 |
| --- | --- | --- |
| 单机多核 | 启动服务器前设环境变量 `HORIZON_PARALLEL_TICK=1` | 服务器把 tick 分给多个辅助线程，人多时明显更流畅 |
| 预生成世界 | `server/server.properties` 加一行 `horizon-pregen=true`，进服后 `/pregen start <半径> [square\|circle]` | 把地形一次性生成好，玩家跑图不再卡 |
| 多机多服 | 每台电脑各跑一个 `启动服务器.bat`，把 `server-port` 改成不同值（25565 / 25566 …） | 玩家各连各的，人数分流 |

> 本 32 位移植里「服务器线程绑核」（`HORIZON_SERVER_CORE`）**没有保留**——它用的是
> Windows 10 的 CPU Sets 接口，Win7 加载会失败，所以这项优化在本包中无效。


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

想自己开服务器则双击 `启动服务器.bat`（见上一节）。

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

## 内存占用

同一场景（渲染距离 2）实测：

| 版本 | 常驻 | 分配器峰值 |
| --- | --- | --- |
| 移植前基线 | 589.2 MB | 807.9 MB |
| 2026-12-06 版（本版） | **380 MB** | **618 MB** |
| 2026-11-28 版 | 508.7 MB | 622.4 MB |
| 2026-12-05 版 | **345 MB** | **620 MB** |

用本仓库 Release 里的 `horizon-client.exe` 复测（服务器 + 客户端同机，客户端连入后）：

| 指标 | 数值 |
| --- | --- |
| 客户端常驻 | 380.2 MB |
| 分配器提交 | 375.4 MB |
| 分配器峰值 | 618.2 MB |
| 服务器常驻 | 约 250–300 MB |

入门步骤见 `说明.txt`。

## 已知限制

- 渲染后端只有 OpenGL，没有 Vulkan / DirectX 12 路径；部分特效与光影不可用。
- 手柄输入在此移植版中移除，仅支持键鼠。
- 32 位进程受 2 GB 用户空间限制，超大整合包可能内存不足（见上文 `increaseuserva`）。
- 一键服务器为局域网单人联机设计；开公网需自行端口映射并注意安全。
- 没有跨机器的集群/分片：多台电脑只能各开一台服务器分流（见上文）。
- 已在 Windows 10 x64 的 WOW64 环境完整验证（加载 → 渲染 → 建世界 → 联机 → 开服 →
  局域网广播 → 大厅内改名）；真实 Windows 7 实机仍建议先做一次冒烟测试。

## 许可与致谢

- 游戏代码来自 Horizon 项目，遵循 **LGPL-3.0**；本仓库对其的修改同样按 LGPL-3.0 发布。
- Minecraft 26.3 资源版权归 Mojang / Microsoft 所有，此处仅用于学习与研究，请勿用于商业用途。
- 字体：GNU Unifont（GPLv2+ 例外条款）。