# 远征提示器 · eve-expedition-alert

EVE Online 聊天日志监控小工具：盯住 EVE 的 `Chatlogs` 目录，命中关键词（例如远征点报价 `6/10`）
就用提示音加气泡提醒你，不用一直盯着频道切来切去。

单文件 Python + Tkinter，纯本地运行，不联网、不写注册表。

![界面预览](docs/preview/界面预览.png)

## 特性

- **多账号**：一套程序管多个账号，每个账号有自己的日志目录、频道、关键词、屏蔽词
- **跟随日志轮转**：每 2 秒重查最新日志文件，EVE 切换文件后不会「失聪」
- **UTF-16 增量读取**：带不带 BOM 都能读，不会因为编码异常把读取线程搞挂
- **三级筛选**：整行屏蔽词 → 频道置顶/教程忽略 → 命中判定 → 求购行静默 → 去重 → 响铃
- **线程安全**：后台线程只往队列塞事件，界面统一由主线程刷新
- **提示音可选** wav / mp3，气泡通知可选（默认关闭），可最小化到托盘

| 扫描面板 | 编辑面板 |
|---|---|
| ![扫描面板](docs/preview/扫描面板预览.png) | ![编辑面板](docs/preview/编辑面板预览.png) |

| 悬停提示 | 图标（矢量重绘） |
|---|---|
| ![悬停提示](docs/preview/悬停提示预览.png) | ![图标](docs/preview/图标矢量预览.png) |

## 快速开始

1. 获取程序：从 [Releases](../../releases) 下载打包好的 `远征提示器.exe`，或按下面的「从源码运行」自己跑
2. 打开「编辑」面板，点日志目录栏右侧的「自动」按钮，自动定位到
   `…\Documents\EVE\logs\Chatlogs`
3. 填频道（例如 `WC Escalation`）与关键词（例如 `6-10,6/10,6=10`）
4. 打开该账号的「启用」开关，点「开始监控」

筛选逻辑、配置字段、界面说明都在 [使用说明.md](使用说明.md)。

## 从源码运行 / 打包

```bash
pip install -r requirements.txt

python expedition_alert.py              # 直接运行
python expedition_alert.py --selftest   # 无界面自检，结果写到 selftest.txt
build.bat                               # 打包到 dist\远征提示器.exe
```

- 运行环境：Windows，Python 3.10+（本项目开发于 3.10）
- `pillow` / `pystray` / `playsound` 都是**可选**依赖，缺了只是对应功能降级
- 打包用 PyInstaller onefile，图标已 base64 内嵌，`dist\` 里不需要额外的图标文件

## 目录结构

```
eve-expedition-alert\
├── expedition_alert.py     ← 主程序（单文件，Tkinter 界面）
├── build.bat               ← 一键打包脚本
├── requirements.txt        ← 依赖清单
├── config.example.json     ← 配置模板
├── 提醒音.wav              ← 默认提示音
├── icons\                  ← 构建用图标原件（ico / 托盘 png / 矢量 svg）
├── docs\preview\           ← 界面截图
├── dist\                   ← 打包产物（不纳入版本库）
├── 使用说明.md             ← 完整使用说明
└── .gitignore
```

## 配置

首次启动会在程序同目录自动生成 `config.json`。字段含义见 [使用说明.md](使用说明.md) 第四节；
也可以把 `config.example.json` 复制成 `config.json` 再改。
**个人字段（日志目录、角色名）请自行填写**，仓库里不包含任何人的本地路径与角色名。

## 已知边界

- 只认 `Chatlogs` 目录里文件名包含频道的 `.txt`，频道名要与文件名一致（EVE 本身就是这么命名的）
- 只读文件**末尾新增**内容；启动前的历史最多回放 `replay_lines` 行（默认 30），且不会响铃
- 气泡通知是程序自绘窗口，不受 Windows「专注助手 / 请勿打扰」影响
- 只支持 Windows（依赖 `winsound` 与 Win32 图标接口）

## 致谢

行为参考自「远征自动提示工具.exe」（原脚本 `收610.py`，作者 **诗衍**）。
本项目是针对该工具行为的独立重写实现，不包含原程序的代码。

## 许可证

[MIT](LICENSE)
