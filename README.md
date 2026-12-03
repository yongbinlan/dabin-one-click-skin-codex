# 大硕主题中心 · Codex 图片换肤

Windows x64 Codex Desktop 的本地图片换肤 Skill。选择本机图片后，它通过已开启的本机 CDP 回环接口将样式注入当前 Codex 页面；不会改写 Codex 程序文件、`app.asar`、登录状态或账户配置。

**v2.7.3：** 修复背景样式覆盖与新版界面底板遮挡，补齐可点击查看的操作日志和准确退出状态。[下载完整包](https://github.com/yongbinlan/dabin-one-click-skin-codex/releases/tag/v2.7.3) · [更新与验证说明](docs/releases/v2.7.3.md)。使用另一套旧版桌面启动器时，请查看[独立提供的兼容补丁](compat/legacy-20261203/README.md)。

原展示名“大斌 · Codex 换肤”现统一为“大硕主题中心”。仓库地址、Skill 标识 `dabin-one-click-skin`、脚本文件名和调用参数保持兼容；本次不更换底层引擎。

<p align="center">
  <img src="assets/dabin-codex-skin-icon.png" width="180" alt="大硕主题中心图标">
</p>

> 新版图标以掀开的主题层表现本地换肤，右下角为 Codex 徽章。完整包附带 Windows 多尺寸 `.ico` 文件，可直接用于启动器桌面快捷方式。

## 界面预览

![大硕主题中心启动器界面](docs/images/launcher-interface-v2.7.png)

启动器采用海报背景、宣纸色工作台、朱红主操作和深墨文字。v2.7 将界面字体统一为中文系统字体优先、10 pt 以上的正文与按钮字级，并显式关闭 Windows 默认按钮配色，避免出现深色按钮上的黑字。v2.7.2 会记住上次选图，重启后自动恢复预览；可直接点击应用，连接检查由引擎自动完成。

## 使用方式

1. 打开 Codex Desktop，并进入能看到侧栏和输入框的主界面。
2. 双击 `scripts/StartDabinSkin.bat`。
3. 首次点击“选择图片”；再次打开会自动恢复上次图片，无需重复选择。
4. 确认预览后直接点击“应用到 Codex”；也可以先点击“检查连接”单独诊断。
5. 应用成功后状态显示“已应用”。需要移除效果时，点击“恢复原生”。

选择记录保存在本机 `runtime/launcher-selection.json`，不会上传或包含在安装包中。重启仅恢复预览，不自动应用主题；原图片移动、删除或记录损坏时，界面会提示重新选择。

支持 PNG、JPG/JPEG、BMP、WebP，单张图片最大 8 MB。用户消息会采用深色背景与白色文字，保证在图片主题下仍可阅读。

## 安装与启动

无需放进固定路径。下载或解压完整文件夹到任意本地位置后，直接双击：

```text
scripts/StartDabinSkin.bat
```

如需在 Codex 对话中调用，请在新对话中使用 `$skill-installer`，并提供仓库地址 `https://github.com/yongbinlan/dabin-one-click-skin-codex` 安装此 Skill；安装完成后重新开启一轮对话，再输入：

```text
使用 $dabin-one-click-skin（大硕主题中心），将这张图片应用到 Codex。
```

命令行用法、状态核验和故障排查见 [使用教程](docs/使用教程.md)。

## 桌面快捷方式图标（可选）

完整包附带 `assets/dabin-codex-skin-icon.ico`。若 Windows 为 `StartDabinSkin.bat` 显示通用批处理图标，可先为它创建快捷方式，再在“属性 → 快捷方式 → 更改图标”中选择该 `.ico` 文件。图标与启动器使用相同的深墨、朱红和宣纸白配色；不会影响启动参数或换肤行为。

## 技术边界

本仓库采用独立轻量引擎 `src/codex-skin.mjs`，提供本地选图、连接检查、应用、状态查询和恢复。它不是 [HeiGe Codex Skin Studio](https://github.com/HeiGeAi/heige-codex-skin-studio) 的完整主题菜单移植版；同样的展示名称不代表内置主题库、常驻管理和平台支持相同。两套引擎不要同时控制同一个 Codex 窗口。选择依据见 [引擎说明](docs/engine-choice.md)。

- 仅适用于 Windows x64、Node.js 22+、已运行的 Codex Desktop。
- 仅连接 `127.0.0.1:9341` 的本机调试接口。
- 图片和运行状态仅保存在 `runtime/`，已被 Git 忽略。
- 守护器会以主题 ID 和保存时间复核状态；旧一轮轮询读到过期主题时会跳过注入，保证最后一次选图优先。
- “恢复原生”会移除本次注入并停止本地守护控制器。

## 许可与图片

本仓库的换肤控制器、启动器界面、Skill 文档和样式均为本项目自行实现，采用 [MIT License](LICENSE)。主题图片及默认启动背景请仅在已获得相应授权的范围内使用和再分发；图片素材说明见 [assets/README.md](assets/README.md)。

可选旧版兼容补丁包含第三方代码差异上下文，来源与许可单独保存在 `compat/legacy-20261203/`，不属于上述独立实现声明。
