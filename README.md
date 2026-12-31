# Homebrew 和 Scoop 软件镜像

此仓库同时作为 Homebrew Tap 和 Scoop Bucket，同步 [mirror-list.json](mirror-list.json) 中列出的软件，并将安装包镜像到 GitHub Releases。

## 镜像清单

下表由同步任务生成，仅供查看。点击包名可查看上游定义。

<!-- mirror-catalog:start -->
| 类型 | 包 | 上游版本 | 下载来源 |
| --- | --- | --- | --- |
| Homebrew | [`claude-code`](https://github.com/Homebrew/homebrew-cask/blob/HEAD/Casks/c/claude-code.rb) | `2.1.352` | GitHub Releases |
| Homebrew | [`chatgpt`](https://github.com/Homebrew/homebrew-cask/blob/HEAD/Casks/c/chatgpt.rb) | `26.1218.102019` | GitHub Releases |
| Homebrew | [`codex`](https://github.com/Homebrew/homebrew-cask/blob/HEAD/Casks/c/codex.rb) | `0.180.0` | GitHub Releases |
| Homebrew | [`visual-studio-code`](https://github.com/Homebrew/homebrew-cask/blob/HEAD/Casks/v/visual-studio-code.rb) | `1.151.1` | GitHub Releases |
| Homebrew | [`thebrowsercompany-dia`](https://github.com/Homebrew/homebrew-cask/blob/HEAD/Casks/t/thebrowsercompany-dia.rb) | `1.63.0,94068` | GitHub Releases |
| Scoop | [`chatgpt`](https://github.com/ScoopInstaller/Extras/blob/master/bucket/chatgpt.json) | `26.1218.14179.0` | GitHub Releases |
| Scoop | [`vscode`](https://github.com/ScoopInstaller/Extras/blob/master/bucket/vscode.json) | `1.151.1` | GitHub Releases |
| Scoop | [`llama.cpp-cu13`](https://github.com/ScoopInstaller/Versions/blob/master/bucket/llama.cpp-cu13.json) | `b13868` | GitHub Releases |
| Scoop | [`llama.cpp-cu13-dll`](https://github.com/ScoopInstaller/Versions/blob/master/bucket/llama.cpp-cu13-dll.json) | `b13868` | GitHub Releases |
<!-- mirror-catalog:end -->

## 安装

### Homebrew

```sh
brew tap akiakise/mirror https://github.com/akiakise/mirror
brew install --cask akiakise/mirror/claude-code
brew install --cask akiakise/mirror/chatgpt
brew install --cask akiakise/mirror/codex
brew install --cask akiakise/mirror/visual-studio-code
brew install --cask akiakise/mirror/thebrowsercompany-dia
```

仓库名为 `mirror` 而不是 `homebrew-mirror`，Homebrew 无法从 tap 名推导地址，必须显式指定仓库 URL。请用完整名称安装，以选择本 Tap 的同名 cask。

曾用旧地址添加过本 Tap 的，先执行 `brew untap akiakise/mirror` 再按上面的命令重新添加。

### Scoop

添加本仓库为 bucket，bucket 名可自取，示例使用 `akiakise-mirror`：

```powershell
scoop bucket add akiakise-mirror https://github.com/akiakise/mirror
```

安装镜像中的包时，必须带 bucket 前缀，否则可能命中同时存在的上游同名 bucket：

```powershell
scoop install akiakise-mirror/chatgpt
scoop install akiakise-mirror/vscode
scoop install akiakise-mirror/llama.cpp-cu13
scoop install akiakise-mirror/llama.cpp-cu13-dll
```

若需在 Windows 上使用 CUDA 13 GPU 后端，需要同时安装 `llama.cpp-cu13` 和提供对应运行时 DLL 的 `llama.cpp-cu13-dll`。

`chatgpt` 的清单声明了 `suggest`，安装时会提示建议安装 `extras/vcredist2022`。若本机没有 `extras` bucket，可改用 `scoop install vcredist2022`（来自已添加的 `main`），或自行从官方 `extras` 安装。

已安装同名包的，先卸载再装：

```powershell
scoop uninstall chatgpt
scoop install akiakise-mirror/chatgpt
scoop uninstall vscode
scoop install akiakise-mirror/vscode
scoop uninstall llama.cpp-cu13
scoop install akiakise-mirror/llama.cpp-cu13
scoop uninstall llama.cpp-cu13-dll
scoop install akiakise-mirror/llama.cpp-cu13-dll
```

`vscode` 的 `post_install` 引用 `$bucketsdir\extras\scripts\vscode\` 下的 `.reg` 辅助文件来生成右键菜单、文件关联和 GitHub 集成的注册表文件，卸载脚本随后会导入其中三个 `uninstall-*.reg`。需要本机已添加名为 `extras` 的上游 bucket（`scoop bucket add extras`），目录名要与清单一致。缺少该 bucket 时编辑器本体仍能安装，但这些注册表文件不会生成，卸载脚本的 `reg import` 会因此失败。

以后添加新包时，在 `mirror-list.json` 的 `scoop` 下写 `"包名": {}`（上游 `main`）、`"包名": {"bucket": "extras"}` 或 `"包名": {"bucket": "versions"}`，首次同步后即可用 `scoop install akiakise-mirror/<包名>` 安装。

两类镜像都只改写包定义中的下载地址，保留上游校验和、安装规则、安装卸载脚本和自更新行为。Scoop 仅支持固定 SHA-256 的 HTTPS 直链，不支持下载 Cookie 以及 FossHub、SourceForge、GitHub API 等特殊下载源，普通 GitHub Releases 直链不受此限制。Scoop 清单中的安装或卸载脚本原样保留，不改写其中的资源路径；脚本引用 `$bucketsdir\<桶名>\` 下的辅助文件时，需要本机已添加对应的上游 bucket（如 `extras`），且该 bucket 的目录名要与清单中写的一致。

## 自动同步

推送到 `main` 时会触发同步，工作流也会在每天北京时间（UTC+8）**00:00** 和 **12:00** 检查两类包。更改配置后，可在 **Actions → 同步 Homebrew 和 Scoop 镜像 → Run workflow** 手动运行。GitHub 的定时执行可能延迟。

有变化时，工作流会回写 `mirror-list.json` 的版本和同步状态，并更新 `Casks/*.rb`、`bucket/*.json` 和 README 展示表。默认分支须允许工作流推送。

同步任务实际写入镜像定义时，将本次成功写入的包按生态、包名和版本合并为一行记录。没有写入镜像定义的运行不追加记录。日志在每次写入时保留最近 30 天，见 [CHANGELOG.md](CHANGELOG.md)。

在 **Settings → Secrets and variables → Actions → Variables** 设置下列仓库变量：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `MIRROR_PROXY_PREFIX` | `https://gh-proxy.com/` | 拼接在 GitHub 下载地址前的 HTTPS 前缀。设置为 `direct` 可使用 GitHub 直连；不影响上游地址和 Release 上传。 |

每个包按上游主版本使用独立 Release。Homebrew 保留 `mirror-<cask>--<version>` 格式；Scoop 使用 `scoop-mirror-<包名>--<version>`，避免与同名 cask 冲突。同一个 Release 包含各受支持平台的安装包，包括 Homebrew 上游为旧版系统保留的版本；多附件时，文件名会标出平台和架构，例如 `macos-arm64`、`linux-intel`、`windows-x64`。

首次同步会记录上游定义和各平台安装包的状态，并将仍使用日期 Release 的 Homebrew 镜像迁移到各自的版本 Release。后续同步会固定 Homebrew Cask 默认分支的提交，逐包核对 Ruby 定义和 Homebrew API 快照。若快照滞后，且上游仅变更版本或 SHA-256，脚本会逐平台核对下载地址后同步。遇到无法从快照核实的平台或下载规则时，该包等待 API 更新，其他包继续同步。Scoop 直接检查上游 JSON。只有镜像定义变化的包才进入 Release 同步。

附件经 GitHub SHA-256 校验后才切换下载链接。若上传或回推失败，可重新触发同步。已发布的 Release 只补传缺失附件，保留现有附件；遇到同名附件校验不匹配时停止，需人工处理。请勿启用不可变发布，否则无法补传附件。

## 历史 Release 清理

独立清理任务每天北京时间（UTC+8）**00:00** 触发，与同步任务串行执行。已发布的镜像 Release 创建满 7 天后，只有在既不对应默认分支清单的主版本、也未被 `Casks/` 或 `bucket/` 中的包定义引用时才清理。旧日期 Release 同样受引用保护。删除前如果发现默认分支已变化，任务会停止。只删除 Release 及附件，保留 Git 标签。

清理任务将本次实际删除的 Release 合并为一行写入 `CHANGELOG.md`，版本化 Release 记录生态、包名和版本，旧日期 Release 记录原标签。后续清理出错时，已成功删除的 Release 仍会入日志。没有成功删除的 Release 时不追加记录。

## 项目维护

新增或移除镜像、修改同步逻辑及本地验证，见 [AGENTS.md](AGENTS.md)。

Homebrew 定义来自 [Homebrew/homebrew-cask](https://github.com/Homebrew/homebrew-cask)，许可见 [Casks/LICENSE](Casks/LICENSE)。Scoop 定义来自 [ScoopInstaller/Main](https://github.com/ScoopInstaller/Main)、[ScoopInstaller/Extras](https://github.com/ScoopInstaller/Extras) 或 [ScoopInstaller/Versions](https://github.com/ScoopInstaller/Versions)。
