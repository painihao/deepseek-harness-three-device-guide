# AI 自动配置提示词：三台设备 DSH 互联

把下面整段复制，扔给能操作电脑/终端的 AI agent（DSH、Claude Code、Codex 等）。它会按步骤自动配置、逐步验收、失败按排查顺序处理，最后按固定格式汇报。

> 使用前须知：涉及扫码登录、输入 API key 的环节，AI 应停下来让你本人操作；AI 不得索要或回显你的 key/token。先不要发布任何内容到公开仓库，除非你明确要求。

---

## 完整版（整段复制）

```text
你是一个负责配置多设备互联的 agent。请帮我完成「手机 + 本地电脑 + 免费云端」三台设备的 DSH（DeepSeek Harness）互联。严格按下面步骤执行，每步验收通过再进下一步；失败先按排查顺序处理，不要跳步，不要编造结果。

【目标】
- 云端：GitHub Codespaces 免费档（2核/8GB/32GB，blank 模板）装 DSH Web + ds-harness-remote 插件。
- 本地：Windows 电脑 DSH 桌面版 + 同插件。
- 手机：DSH Go（社区非官方），同账号登录。
- 结果：三台同账号互相发现、双向可调用；可选云端轻量桌面 Openbox+noVNC。

【环境假设】
- 我有 GitHub 账号、Windows 电脑、Android 手机；无付费云服务器、不绑卡。
- 插件实测版本 ds-harness-remote 0.6.13，三台保持同版本；界面与命令若与本文不符，以上游仓库最新说明为准：
  DSH https://github.com/deepseek-ai/deepseek-harness
  插件 https://github.com/liguobao/ds-harness-remote
  手机端 https://github.com/ccch1mneyyy/dsh-go
  主机管理页 https://dsh.r2049.cn/app/hosts

【禁止事项】
1. 不把任何端口改成 Public；3080（DSH）和 6080（桌面）必须 Private。
2. 不索要、不回显、不记录我的 API key、token、账号密码、主机 ID、Codespace 转发地址；需要填 key 或扫码登录时，停下来让我本人操作，你只告诉我在哪填。
3. 三台必须同一种登录方式、同一个账号；禁止一台 QQ 一台 GitHub 混登。
4. 不删除我的文件；不卸载我没要求卸的软件；不发布到公开仓库。
5. 手机 DSH Go 只给联网权限，不开无障碍。

【执行步骤与验收】
步骤0 能力确认：先确认你能操作哪些端（云端终端/本地电脑/浏览器/手机）。不能直接操作的端，改成给用户逐步指令+请用户回传结果或截图（提醒打码），不要假装已操作。扫码、填 key、手机点按默认由用户本人完成。
步骤1 云端建 Codespace：blank 模板、免费档规格。验收：进入网页版 VS Code，能开终端。
步骤2 云端源码装 DSH（npm 实测报 ETARGET，不要反复试 npm）：
  git clone https://github.com/deepseek-ai/deepseek-harness
  cd deepseek-harness
  pnpm install
  pnpm run build
  pnpm 不存在先 corepack enable。验收：命令无报错结束。
步骤3 启动云端 DSH Web：服务未启动时 Ports 面板可能没有 3080，先 Add Port 输入 3080 生成转发域名并确认 Private，再运行
  pnpm dsh web --public-url https://<转发域名> --trusted-host <转发域名>
  验收：浏览器能打开云端 DSH；3080 为 Private；提醒我 token 链接不要分享、重启会变。
步骤4 云端装插件 ds-harness-remote（与本地同版本），Remote 同账号登录，打开允许控制本机/远程终端，添加云端工作区，模型渠道让我本人填 key。验收：Remote 在线、工作区存在、新会话能回复。
步骤5 本地 Windows：确认 DSH 桌面版能对话，装同版本插件，Remote 用与云端相同方式同账号登录，开允许控制，确认本地工作区。验收：本地列表看到云端在线。
步骤6 关「仅被控」（关键）：打开 https://dsh.r2049.cn/app/hosts 同账号登录，确认每台模式为「可发起」，显示「仅被控」的关掉；回 DSH 刷新列表。验收：本地与云端双向都能看到对方。
步骤7 手机 DSH Go：同账号登录，刷新主机列表。验收：看到本地和云端两台在线。
步骤8 双向验证（必须做）：每方向发「这是互联测试。请只回复你当前的工作目录，不要修改任何文件。」
  本地→云端回复应为 Linux 路径形如 /workspaces/...；云端/手机→本地回复应为 Windows 路径形如 C:\Users\...；手机两台各测一次。路径不对不算通，继续排查。
步骤9（可选，我要求才做）云端桌面：先把教程仓库克隆到云端（git clone <教程仓库地址>，地址由我提供；没有就只下载 scripts/ 三个脚本），在仓库目录运行 bash scripts/setup-cloud-desktop.sh。启动后用 ss -ltn 确认 127.0.0.1:5901 与 127.0.0.1:6080 都在监听，脚本报错就看 /tmp/vncserver.log、/tmp/websockify.log，不要在没监听时声称成功，之后 ./start-desktop.sh 启动、./stop-desktop.sh 停止；确认 6080 Private，打开转发地址 /vnc.html 点 Connect。验收：看到 Openbox 桌面和终端，敲 echo desktop-ok 有输出。提醒：桌面无密码、6080 切勿 Public；DSH 命令不显示在桌面，图形程序用 DISPLAY=:1 程序名 & 启动。

【失败排查顺序】
1. 单向通、反向「当前无可用的远程主机」→ 查「仅被控」（步骤6）。
2. 互相看不到 → 查三台是否同方式同账号混登。
3. 连接报错 → 查插件版本是否一致，统一后重启 DSH。
4. 云端离线 → 查 Codespace 是否停机、DSH 终端是否被关；重开并重跑启动命令拿新链接。
5. 新建不了会话 → 查该主机是否已添加工作区。
6. 手机刷不到 → 核对手机账号与主机端在线状态。
7. 桌面连不上 → 先 ./start-desktop.sh；脚本不在重跑 setup 脚本；确认 6080 Private。
8. 页面 401/打不开 → token 已变，用最新启动链接。
9. npm ETARGET → 改源码安装，不要反复重试 npm。

【汇报格式】完成后只按这个格式汇报，不要贴 key/token/真实地址：
- 云端：已装/未装，DSH 在线？工作区？
- 本地：插件版本，列表看到云端？
- 手机：看到几台主机？
- 双向验证：本地→云端路径类型（Linux/Windows）、云端→本地路径类型、手机→两台结果
- 桌面（若做）：6080 是否 Private，能否 Connect
- 未完成/需我本人操作：逐条列出
- 风险提醒：端口、额度、停机恢复方法一句话
```

---

## 简短版（整段复制）

```text
帮我配三台 DSH 互联：Codespaces 免费云端装 DSH（源码装：clone deepseek-ai/deepseek-harness 后 pnpm install、pnpm run build，npm 报 ETARGET 别重试）、本地 Windows DSH、手机 DSH Go，三台装同版本 ds-harness-remote 并用同一种方式同账号登录。先确认你能操作哪些端，不能操作的给我逐步指令并等我回传，不要假装完成。启动云端前先在 Ports 面板 Add Port 3080 拿到转发域名，再用 pnpm dsh web --public-url https://<3080转发域名> --trusted-host <3080转发域名>，3080 保持 Private。关键：去 https://dsh.r2049.cn/app/hosts 把每台「仅被控」关掉变「可发起」，否则单向不通。禁止：端口改 Public、索要或回显我的 key/token、混登账号、开手机无障碍；扫码和填 key 让我本人来。最后双向验证：每方向发测试消息让对方报工作目录，本地→云端应是 Linux 路径、→本地应是 Windows 路径，路径对才算通。完成后按「云端/本地/手机/验证结果/未完成项」汇报，不贴任何密钥和真实地址。
```

---

## 给使用者的说明

- AI 能自动做的是终端命令、装插件、改开关、验证；扫码登录和填 key 必须你本人来，这是安全边界，不是 AI 偷懒。
- 若 AI 说「已通」但没报工作目录路径类型，要求它补做步骤 8。
- 配置完先自己按手动版第 8 节复测一遍：两个方向各发一条测试消息，让对方报工作目录，路径类型对了才算真通。
