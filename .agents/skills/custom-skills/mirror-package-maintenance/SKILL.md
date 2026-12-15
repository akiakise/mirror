---
name: mirror-package-maintenance
description: 维护本仓库 Homebrew Tap 与 Scoop Bucket 的镜像清单：新增镜像、移除镜像、调整 Scoop bucket。负责改写 mirror-list.json、同步增删 Casks/*.rb 与 bucket/*.json、修订 README 的安装命令，并用 scripts/sync_casks.py --check 预检。当用户要求「加一个镜像」「新增 cask/bucket 包」「删掉某个镜像」「移除某某包」「改 bucket 来源」或提到 mirror-list.json、Casks、bucket 目录维护时使用。
---

# 镜像新增与移除

本 skill 固化 `mirror-list.json` 增删镜像的完整流程。核心事实：`Casks/*.rb`、`bucket/*.json`、清单中的 `version` / `state` 以及 README 的镜像清单表都由 `scripts/sync_casks.py` 生成，手工只维护清单条目、删除过期定义文件和 README 的安装命令段。

## 执行日志

执行全过程必须输出可观测进度并同步落盘，不能只在结束或失败时汇总：

1. 开始前在 `/tmp` 创建 `mirror-maintenance-<时间戳>.log`，写入启动记录，并在会话中给出路径；无法创建时报告原因并中止。
2. 每完成下面任一编号步骤，立即向会话输出一行结论（含包名、`生态/包名` 标识和成功、失败或跳过状态），同时追加到日志文件并刷新。
3. 结束时追加总结行：新增/移除的包、预检结果、待用户处理的后续动作。
4. 日志路径从启动起即可读取；预检、发布失败或中途取消时，已写内容保留，不随清理删除。

## 通用前置

1. 在仓库根目录执行 `git status --short --branch`，确认分支与未提交改动；保留用户已有改动，不擅自暂存或丢弃。
2. 已读本 skill 后仍按项目 `AGENTS.md` 执行 `git pull --ff-only --no-autostash`；失败则报告原因并等待，不在旧基线上继续。
3. 只改 `mirror-list.json`、`Casks/`、`bucket/`、`README.md`。不要手工编辑 `Casks/*.rb` 或 `bucket/*.json` 的下载地址、校验和、脚本，也不要手工维护 README 的 `mirror-catalog` 表。
4. 不创建 git 提交，提交由用户完成。

## 新增镜像

1. 确认生态与包名：Homebrew 用上游 cask 名（`Casks/` 对应 `homebrew-cask` 的 token），Scoop 用上游 bucket 文件名。包名须匹配脚本校验规则，Homebrew 为 `[a-z0-9]+([-@+.]…)*`，Scoop 为 `[a-z0-9]+([-_.]…)*`。
2. 在同一生态下追加条目：Homebrew 写 `"包名": {}`；Scoop 写 `"包名": {}`（上游 `Main`）、`"包名": {"bucket": "extras"}` 或 `"包名": {"bucket": "versions"}`。不要手写 `version` / `state`，它们由同步写入。
3. 预检：`python3 -B scripts/sync_casks.py --check`。该命令读取上游元数据与定义、校验下载地址和固定 SHA-256，不下载安装包、不写文件、不操作 Release。失败时按报错中止，不改写下载地址，也不为通过校验而放宽支持范围。
4. 允许镜像的条件：Homebrew 为单个顶层 `url` / `version` 声明；Scoop 支持顶层与 `architecture` 下载声明、地址与校验和一一对应；附件必须是带固定 SHA-256 的 HTTPS 直链，且后缀在脚本 `SUPPORTED_SUFFIXES` / `SCOOP_SUFFIXES` 内。含 `cookie`、`url_specs`、FossHub、SourceForge、`api.github.com` 等特殊来源的定义会被拒绝，遇到即报告不支持。
5. 修订 README 的安装说明，不要改 `mirror-catalog` 表。
   - Homebrew：在「安装 → Homebrew」代码块补 `brew install --cask akiakise/mirror/<包名>`，必须带完整 tap 前缀，避免命中上游同名 cask。
   - Scoop：一般不需要逐个包写安装命令，「安装 → Scoop」里已有的 `scoop bucket add` 和带前缀安装方式对新包通用。只有新包需要用户额外操作时才补说明：
     - 清单含 `suggest` 等依赖（例如 `chatgpt` 建议 `extras/vcredist2022`）时，说明本机缺少对应 bucket 的替代装法。
     - 用户本机已装同名上游包时，说明先 `scoop uninstall <包名>` 再用 `scoop install akiakise-mirror/<包名>` 安装，否则可能仍走上游同名包。
     - 安装或卸载脚本引用 `$bucketsdir\<桶名>\` 下的辅助文件时，说明需要先 `scoop bucket add` 对应上游 bucket，且目录名要与清单一致。
   - 新增了需要用户知情的安装约束时，README 的 Scoop 段和 skill 的交付说明都要同步，避免只管 skill 不改用户文档。
6. 交付时按生态给出安装方式：Homebrew 为 `brew install --cask akiakise/mirror/<包名>`；Scoop 为 `scoop bucket add akiakise-mirror https://github.com/akiakise/mirror` 后执行 `scoop install akiakise-mirror/<包名>`，并强调必须带 bucket 前缀。
7. 交付：本地不生成 `Casks/`、`bucket/` 文件。定义文件与 Release 由推送到 `main` 后触发的同步工作流生成，本地默认只跑预检，不执行会真实上传附件的 `python3 -B scripts/sync_casks.py`，除非用户明确要求。向用户说明：推送后由工作流生成包定义并发布 Release。

## 移除镜像

1. 从 `mirror-list.json` 对应生态删除该条目，保留 `homebrew`、`scoop` 两个命名空间本身。
2. 删除对应定义文件：Homebrew 为 `Casks/<包名>.rb`，Scoop 为 `bucket/<包名>.json`。这一步是 `AGENTS.md` 的强制要求，不能只删清单。
3. 预检：`python3 -B scripts/sync_casks.py --check`，确认剩余条目全部通过，并核对待处理包数是否等于清单条目数。
4. 修订 `README.md`，与新增流程对称地逐项清理：
   - Homebrew：删除「安装 → Homebrew」代码块里的 `brew install --cask akiakise/mirror/<包名>` 行。
   - Scoop：删除只针对该包的说明段，例如 `suggest` 依赖提示、`scoop uninstall <包名>` 再装的提示。通用的 `scoop bucket add` 和带前缀安装说明保留；若删完后 Scoop 段没有任何包可举例，保留通用说明即可，不要删空整节。
   - 镜像清单表由同步脚本整表重算，不要手工改；下次同步会自动去掉该行。
5. 全仓库检索残留引用：`rg -ni "<包名>" --glob '!.git' .`，确认除 `mirror-catalog` 表外没有遗漏的安装命令、说明段或文档引用。
6. 交付：说明 Release 不会立即消失。推送后该包失去清理保护，每日北京时间 00:00 的清理任务会删除「创建满 7 天、未被当前清单或包定义引用」的 Release 及附件，Git 标签保留。需要立刻清理时，提示用户本地运行 `python3 -B scripts/cleanup_releases.py` 预览；实际删除需用户自行执行 `--delete`。

## 调整 bucket

1. 仅 Scoop 条目可加或改 `bucket` 字段，取值 `main`、`extras` 或 `versions`；改动等价于换上游来源，需重新执行新增流程的预检步骤。
2. 切换 bucket 后若上游版本或定义变化，同步会为新版本创建 Release，旧版本 Release 由清理任务在失去引用 7 天后回收。

## 收尾核对

1. `git status --short` 应只出现预期文件：清单、增删的定义文件、README。
2. `git diff` 中 `Casks/`、`bucket/` 只能是新增或整文件删除，不应出现零散修改。
3. 回报：新增/移除的包、`--check` 结果、README 改动位置、Release 的后续行为、以及需要用户执行的提交或工作流触发动作。

## 禁止事项

- 不手工编辑生成文件，不手工改 README 展示表，不为让预检通过而修改校验和或放宽支持范围。
- 不删除 `Casks/LICENSE`，不删除仍在清单中的包定义。
- 不执行 `python3 -B scripts/cleanup_releases.py --delete` 等不可逆操作，除非用户明确要求。
- 不创建 git 提交、分支或标签。
