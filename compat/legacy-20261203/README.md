# 旧版桌面启动器兼容修复

仅适用于根目录包含 `DabinLauncher.ps1`、`DabinSkin.ps1`、`engine/src/windows-runtime.mjs` 和 `engine/scripts/windows/lib/common.ps1` 的已验证旧版部署。它与本仓库 `scripts/StartDabinSkin.bat` 使用的独立引擎不同，不要把两套目录合并。

补丁修正两处进程枚举：官方 npm 安装的 Codex CLI 与桌面应用同时运行时，不再把其特定 vendor 路径误判为第二套桌面程序。未知位置的同名程序仍保留原有归属检查。另为旧启动器补充 UTF-8 日志、错误提示、操作期间防重复点击和退出码读取。

`fix.patch` 是源代码差异，不包含第三方引擎完整包、用户主题图片、运行状态或控制令牌。其中第三方代码上下文来自 [HeiGe Codex Skin Studio](https://github.com/HeiGeAi/heige-codex-skin-studio)，保留其 [MIT 许可](UPSTREAM-LICENSE.txt)；补丁新增实现由本项目维护。这不改变独立引擎的来源说明。

## 安装

先关闭旧启动器窗口。在本发布包根目录打开 PowerShell，把下面路径替换为实际旧启动器目录：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\RepairLegacyLauncher.ps1 -LegacyRoot "D:\Apps\MyCodexSkin" -CheckOnly
```

预检通过后去掉 `-CheckOnly` 再执行。需要已安装 Git。脚本按 `manifest.json` 核对四个文件的修复前哈希、检查补丁可应用性，再在旧目录的 `logs/legacy-repair-时间/` 保留原文件。版本不同、修改过或只有部分文件已修复时，会拒绝覆盖；全部已修复时直接返回。

脚本只更新这四个代码文件，不结束后台进程、不删除锁、不修改主题状态、不切换图片。修复后重新打开旧启动器。正在运行的旧后台仍可能缓存旧代码，需要先正常停止该后台，再通过原启动器启动；不要同时运行两套控制器。

## 遇到 LOCK_HELD

代码补丁不等同于解除当前运行锁。先保留日志，核对锁记录中的 PID、进程启动时间及完整命令是否属于这一套引擎。仍在工作时等待操作完成；如果确认属于故障后台，先停止该后台，再由原引擎进行失效持有者恢复。不要手动删除锁文件、修改权限、结束同名但归属不明的进程，或覆盖 `state.json`。

本次本机故障还涉及长期存活的旧控制器：历史权限检查错误之后未正常释放操作锁。已通过保留状态、核对精确进程身份后重启控制器恢复；此恢复不能安全地泛化为对所有电脑自动杀进程的脚本。

## 验证与回退

补丁已在修复前文件副本上通过预检、应用、结果哈希比对、重复执行和版本不匹配拒绝检查。对应本机旧版修复已通过按钮应用和实际 Codex 背景截图确认；不保证其他修改版能直接应用。

更新后先使用原引擎的状态检查，再确认 Codex 主界面确实出现选定背景、文字清楚。不能仅以 `active` 判断视觉结果。需要回退时，关闭相关启动器及后台，将备份目录中的四个文件按相对路径复制回原位；保留主题状态和锁记录，不删除它们代替恢复。
