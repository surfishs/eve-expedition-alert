# 远征提示器 · eve-expedition-alert

一个盯 EVE 本地聊天日志的小工具：持续读取游戏写出的聊天记录，命中你关心的内容时用提示音和气泡提醒你，
不用一直切频道看屏。

## 这是什么

它不接触游戏进程，也不联网：只是把 EVE 写在 `Chatlogs` 目录里的文本日志当作数据源，
按你配置的频道与关键词做筛选，命中就提醒。除了读写自己所在目录下的配置文件与缓存，不改动任何其它文件。

配套的完整说明在 [使用说明.md](使用说明.md)，本文件只负责让第一次来的人看懂并跑起来。

## 主要功能

- **多账号**：左侧账号列表，每个账号独立配置日志目录、频道、关键词、屏蔽词，勾选「参与监控」才启动
- **日志目录自动搜索**：目录栏右侧「自动」按钮，先查常见位置，再在磁盘上有限深度查找目录名是 `Chatlogs`
  且文件头含 `Channel Name:` / `Listener:` 的目录；找到一个直接填，多个让你挑，找不到提示手动选
- **跟随日志轮转**：每 2 秒重查一次最新的日志文件，EVE 换文件后不会「失聪」
- **频道过滤**：只处理你配置的频道，频道名与日志文件名精确匹配（`中文` 不会把 `新中文` 的文件吃进来）
- **关键词命中即响**：命中就提醒，**没有冷却、没有去重**——同一个远征点发几次就响几次
- **屏蔽机制**：屏蔽玩家（支持 `*` / `?` 通配，不区分大小写）、整行屏蔽词，频道置顶与教程行自动忽略
- **提醒方式**：提示音（`wav` / `mp3`，可静音、可试听）＋ 气泡通知（默认关闭，程序自绘窗口，
  不受 Windows 通知设置影响，鼠标悬停暂停倒计时，点一下唤出主界面）
- **扫描面板**：扫描日志目录里的「角色 × 频道」，勾选后批量加入为账号；结果缓存在 `.scan_cache.json`，
  第二次打开直接命中缓存
- **常用候选词**：可自己维护一份词表，编辑关键词时快速插入
- **不写记录**：不落盘任何命中历史，界面里只显示当次会话内容，关掉即清空

## 安装与依赖

**平台**：Windows 10 / 11。程序用到 `winsound` 与 Win32 图标接口（`user32`、`MessageBeep`），没有跨平台实现。
目前只在 **Windows 10 22H2（build 19045）** 上实测过，Windows 11 未验证。

**运行环境**：Python 3.10+。源码模式已在 3.10.6 与 3.15.2 上跑通；发布用的 exe 由
Python 3.10.6 + PyInstaller 6.22.3 打包，**最终用户不需要安装 Python**。

程序不联网，也不需要数据库或额外的运行库。

依赖清单在 [requirements.txt](requirements.txt)：

```bash
pip install -r requirements.txt
```

| 依赖 | 作用 | 缺失时 |
|---|---|---|
| `pillow` | 图标与托盘的缩放、合成 | 托盘不可用，图标相关自检项会失败 |
| `pystray` | 系统托盘图标 | 只能当普通窗口用 |
| `playsound` | 播放 mp3 提示音 | 只能播放 wav |
| `pyinstaller` | 仅构建 exe 时需要 | 不影响直接运行源码 |

前三项都是**可选**依赖：源码里对它们的导入都做了容错，缺了程序照样能启动，只是对应功能降级。

## 获取程序

预编译版本发布在 **GitHub Releases**，当前为 **v1.0.0**：

**[→ 下载页面](https://github.com/surfishs/eve-expedition-alert/releases)**

发布包是一个压缩包，解压后得到一个可直接运行的目录：

```
远征提示器\
├── 远征提示器.exe     ← 双击运行
├── 提醒音.wav         ← 默认提示音
├── config.json        ← 配置（首次启动会读取并自动保存）
└── 使用说明.md        ← 完整说明
```

免安装，不需要预先装 Python。缺了 `提醒音.wav` 也能跑，只是提示音会退化成系统提示音。

不想用预编译版本，可以直接跑源码或自己构建，见下面两节。

## 运行方式

### 方式一：运行打包好的 exe

双击 `远征提示器.exe` 即可。它需要和 `提醒音.wav`、`config.json` 放在同一目录
（`build.bat` 打包时会自动把这两样拷进 `dist\`）。

### 方式二：直接运行源码

```bash
python expedition_alert.py
```

源码方式与 exe 方式都会把配置、缓存、自检输出放在**程序文件所在目录**（源码模式是 `.py` 所在目录，
exe 模式是 exe 所在目录），与启动时的当前工作目录无关。

### 自检

```bash
python expedition_alert.py --selftest
```

无界面跑一遍内置检查，结果写进同目录的 `selftest.txt`，全部通过时进程退出码为 0。
排查环境问题（缺依赖、缺提示音）时先跑这个。

### 运行时会产生哪些文件

程序运行后会在同目录生成下面这些文件，它们都是本机数据，已在 `.gitignore` 中排除：

| 文件 | 说明 |
|---|---|
| `config.json` | 你的配置，程序自动读写 |
| `候选词.json` | 常用词表，程序会按默认值生成 |
| `.scan_cache.json` | 日志扫描缓存，删掉只影响下次启动速度 |
| `selftest.txt` | 自检输出 |

## 从源码构建

构建入口是仓库根目录的 [build.bat](build.bat)，它会调用 PyInstaller 打出一个单文件、无控制台的 exe：

```bat
build.bat
```

产物：`dist\远征提示器.exe`。

脚本做了这些事，值得了解，因为漏掉任何一步都会让成品出问题：

| 步骤 | 说明 |
|---|---|
| `--onefile --noconsole` | 打成单个 exe，双击不弹黑框 |
| `--icon icons\提醒器图标.ico` | 写入 exe 图标 |
| `--hidden-import pystray._win32` | 托盘用的是动态加载的 Win32 后端，不显式声明会被漏掉，且**不会报错**，只是成品少了托盘功能 |
| `--exclude-module numpy/matplotlib/pandas/scipy` | 控制体积，这几个包用不到 |
| 构建后拷贝资源 | 把 `提醒音.wav` 和配置拷进 `dist\`；没有 `config.json` 时用 `config.example.json` 顶替 |

**解释器如何选择**：脚本默认用 `python`；如果它没装 PyInstaller，会自动回退到 `py -3.10`。
想指定自己的解释器，用环境变量覆盖：

```bat
set PYTHON=py -3.10
build.bat
```

显式指定后如果那个解释器没装 PyInstaller，脚本会直接报错退出，不会偷偷换成别的。

## 配置项

配置写在与程序同目录的 `config.json` 里。文件不存在时，首次启动会按内置默认值创建一份。
仓库里的 [config.example.json](config.example.json) 就是这份默认配置，可以复制成 `config.json` 后修改——
里面的日志目录、角色名之类的个人字段都是空的，需要你自己填。

`profiles` 是账号数组，每个账号一套独立设置：

| 字段 | 默认值 | 作用 |
|---|---|---|
| `name` | `""` | 账号显示名，留空则显示成「账号1/账号2」 |
| `enabled` | `true` | 是否启用该账号 |
| `log_dir` | `""` | EVE 聊天日志目录（指向 `…\Documents\EVE\logs\Chatlogs`） |
| `character` | `""` | 角色名；留空表示不按角色区分 |
| `channels` | `""` | 要关注的频道，多个用逗号、顿号或分号分隔 |
| `keywords` | `""` | 命中即提醒的关键词 |
| `block_words` | `收,收购,求购,WTB,buy` | 整行屏蔽词，正文出现就直接丢弃这一行 |
| `block_players` | `""` | 屏蔽玩家，支持 `*` / `?` 通配符（如 `Echo*`） |

其余分组：

| 字段 | 默认值 | 作用 |
|---|---|---|
| `sound.file` | `提醒音.wav` | 提示音文件；留空则用系统提示音 |
| `sound.mute` | `false` | 静音，只弹气泡不响铃 |
| `notify.bubble` | `false` | 是否弹气泡通知 |
| `notify.seconds` | `8` | 气泡停留秒数 |
| `notify.max_stack` | `3` | 气泡最多堆叠几个 |
| `tail.poll_interval` | `0.4` | 读日志间隔（秒），追求更跟手可以压到 0.2 |
| `tail.rotate_check_seconds` | `2.0` | 多久检查一次是否换了新日志文件 |
| `tail.replay_lines` | `30` | 启动时回放多少行历史（只显示、不响铃） |
| `window.geometry` | `820x620` | 窗口初始尺寸 |
| `window.close_to_tray` | `true` | 点关闭时最小化到托盘而不是退出 |

改完不必手动保存，输入框改动会在约 0.8 秒后自动写回。

## 默认资源：提醒音.wav

`提醒音.wav` 是随附的默认提示音，被 `config.json` 的 `sound.file` 引用，也是 exe 运行时的外部依赖，
必须和 exe 放在同一目录（`build.bat` 会自动拷贝）。

- 想换声音：把它替换成你自己的 `wav` 即可，或者在界面里选择其它文件；
- 想用 mp3：需要安装 `playsound`；
- 文件缺失或 `sound.file` 留空：回退到系统提示音，不会静默失败。

图标则相反，**不需要**任何外部文件——窗口与托盘图标都以 base64 直接编在源码里，
exe 自身的图标在构建时由 `--icon` 写入；`icons\` 下的原件只在重新打包或改图标时才用到。

## 界面截图

主界面：

![主界面](docs/preview/界面预览.png)

扫描面板 —— 列出日志目录里的角色与频道，勾选后批量加入为账号：

![扫描面板](docs/preview/扫描面板预览.png)

编辑账号配置：

![编辑面板](docs/preview/编辑面板预览.png)

鼠标悬停提示：

![悬停提示](docs/preview/悬停提示预览.png)

图标（矢量重绘，多尺寸，透明背景）：

![图标](docs/preview/图标矢量预览.png)

## 目录结构

```
eve-expedition-alert\
├── expedition_alert.py     ← 主程序（单文件，Tkinter 界面）
├── build.bat               ← 构建入口
├── requirements.txt        ← 依赖清单
├── config.example.json     ← 默认配置模板
├── 提醒音.wav              ← 默认提示音
├── icons\                  ← 构建用图标原件
├── docs\preview\           ← 界面截图
├── 使用说明.md             ← 完整使用说明
├── README.md               ← 本文件
├── LICENSE
├── .gitignore
├── .gitattributes
└── dist\                   ← 构建产物，不纳入版本库
```

## 许可证

[MIT](LICENSE) © 2026 surfishs

## 相关文档

- [使用说明.md](使用说明.md) —— 功能细节、筛选逻辑、界面操作与配置说明
- [CHANGELOG.md](CHANGELOG.md) —— 版本变更记录
- [requirements.txt](requirements.txt) —— 依赖清单
