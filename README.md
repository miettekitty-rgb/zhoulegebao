<div align="center">
  <img src="assets/icon.png" width="112" alt="周了个报应用图标">
  <h1>周了个报</h1>
  <p><strong>每天勾掉几件事，周五就有一份周报初稿。</strong></p>
  <p>⏱️ 计时 · 🍅 倒计时 · 📅 日历待办 · 📝 便签 · 🗂️ 小记 · 📄 周报</p>
  <p>
    <a href="https://github.com/miettekitty-rgb/zhoulegebao/releases/download/v1.0.0/zhoulegebao-1.0.dmg">
      <img src="https://img.shields.io/badge/Download-macOS%20DMG-000000?logo=apple&logoColor=white" alt="下载 macOS 版">
    </a>
    <a href="https://github.com/miettekitty-rgb/zhoulegebao/releases/download/v1.0.0/zhoulegebao-1.0-win32-x64.zip">
      <img src="https://img.shields.io/badge/Download-Windows%20x64-0078D6?logo=windows&logoColor=white" alt="下载 Windows 版">
    </a>
    <a href="https://github.com/miettekitty-rgb/zhoulegebao/releases">
      <img src="https://img.shields.io/github/v/release/miettekitty-rgb/zhoulegebao" alt="最新版本">
    </a>
    <img src="https://img.shields.io/badge/Local--First-数据保存在本地-2ea44f" alt="本地优先">
  </p>
</div>

> 🫠 **周五 17:55 的我**　「这周忙得脚不沾地，到底干了啥？」  
> 😎 **周一开始记待办的我**　「打开日历，点一下『周报推送』。」

**周了个报**是一款把计时、日历、待办、便签和小记放在一起的本地桌面应用。平时随手记，周五按周汇总进度；想给某个项目单独写复盘，挑出相关小记就能整理成文。

## ✨ 它能做什么

| 模块 | 能做什么 |
| --- | --- |
| ⏱️ **计时** | 开始计时，每完成一轮点「记一笔」，自动保留分段记录和合计时长。 |
| 🍅 **倒计时** | 1 / 5 / 15 / 25 分钟或 1 小时快捷开始，也可以自定义时长；支持提醒铃声、自定义音频和音量调节。 |
| 📅 **日历待办** | 月视图查看节日、放假和调休上班；双击日期进入当天时间线，安排全天事项或指定起止时间的待办。 |
| 📝 **便签** | 富文本编辑，支持高亮、插入图片、附件、书签和任务列表；一键把任务「加入待办」。 |
| 🗂️ **小记** | 把当前便签「小记一下」保存为记录；按书签分类、搜索、多选，整理成文档，支持复制或下载 `.txt`；可归档，误删可在回收站找回。 |
| 📄 **周报** | 选中目标周的任意一天，点击「周报推送」生成周一至周日的周报初稿；默认本地规则生成，也可接入兼容 OpenAI 的模型润色。 |

## 📥 下载与安装

| 平台 | 下载 | 安装方式 |
| --- | --- | --- |
| 🍎 **macOS** | [zhoulegebao-1.0.dmg](https://github.com/miettekitty-rgb/zhoulegebao/releases/download/v1.0.0/zhoulegebao-1.0.dmg) | 打开 DMG，把「周了个报」拖入「应用程序」。 |
| 🪟 **Windows x64** | [zhoulegebao-1.0-win32-x64.zip](https://github.com/miettekitty-rgb/zhoulegebao/releases/download/v1.0.0/zhoulegebao-1.0-win32-x64.zip) | 完整解压 ZIP 后，运行 `周了个报.exe`。 |

> **小提示**
> - macOS 如果提示“无法验证开发者”，在应用上右键选择“打开”。
> - Windows 请先完整解压再运行，不要直接在压缩包里双击。
> - 更多版本和更新说明见 [Releases](https://github.com/miettekitty-rgb/zhoulegebao/releases)。

## 🚀 第一份周报，三步搞定

1. **记下任务**　在「日历」里选好日期，添加待办。试试把「改首页」写成「完成首页移动端适配」，周报里就能直接用。
2. **做完打勾**　完成一项勾一项。还在推进的任务保持未完成，方便回顾进度。
3. **生成初稿**　在「日历」里选中目标周的任意一天，点击「周报推送」。核对内容后，点「复制」就能贴到工作群或周报系统。

### 📋 生成的周报长什么样？

<img width="1908" height="1424" alt="周了个报周报示例" src="https://github.com/user-attachments/assets/b7a57dfc-b5e0-464d-85bb-d66ccf41e712" />

下面是一份示例，统计范围为周一至周日：

> 本周共记录待办 4 项，已完成 3 项，完成率 75%。主要完成：首页移动端适配、修复登录超时问题、更新新手指南。仍在推进：整理用户访谈反馈。
>
> **重点已完成**  
> ✓ 首页移动端适配（已完成）  
> ✓ 修复登录超时问题（已完成）  
> ✓ 更新新手指南（已完成）

> [!TIP]
> **不用 API Key 也能生成周报。** 默认在本地按规则汇总待办。想沿用团队模板，可以在「提示词设置」里接入兼容 OpenAI 的模型服务，自定义提示词后点击「重新生成」。

## 🧰 从周一开工到周五收尾

| 什么时候用 | 打开哪里 | 可以怎么做 |
| --- | --- | --- |
| 📅 周一排计划 | 日历 | 月视图查看节假日和调休，双击日期进入当天时间线，安排全天事项或指定起止时间。 |
| ⏱️ 想知道改稿花了多久 | 计时 | 开始计时，每改完一轮点「记一笔」，回头查看分段记录和合计时长。 |
| 🍅 只想专心写一会儿 | 倒计时 | 选 25 分钟开始专注，或自定义时长。还可以换上喜欢的提醒铃声、调整音量。 |
| 📝 开会时边听边记 | 便签 | 高亮关键结论，插入截图和附件，把行动项写成任务列表，加入待办。 |
| ✅ 会后跟进任务 | 便签、小记与待办 | 关联任务的完成状态双向同步：在日历里打勾，回看会议记录时也能看到进展。 |
| 🔎 周五找项目素材 | 小记 | 用书签分类、搜索筛选记录，多选后生成文档。整理完可以归档，误删的小记可在回收站找回。 |

## 📎 实战场景：把三次讨论整理成一份项目复盘

周一记下需求变更，周三贴上评审反馈，周五补上上线结果。每次写完便签，点 **「小记一下」** 保存一条记录。

等到复盘时：

1. 搜索项目名，点 **「多选」** 勾出这三条小记。
2. 点 **「查看已选」** 核对内容。
3. 点 **「生成文档」** 填写标题。
4. 复制全文，或下载为 `.txt` 文件。
5. 点 **「归档本次小记」** 收好原始记录。

**写周报看待办，做复盘选小记。** 想让会议里定下的任务出现在周报里，记得把它加入待办。

## 🔐 数据与隐私

- **本地优先**：待办、便签、小记、计时记录和设置默认保存在本机应用数据中，不需要注册账号。
- **默认不联网**：不配置模型时，周报由本地规则生成，不需要 API Key。
- **AI 润色是可选项**：只有主动填写 API 地址和 Key 后，才会把周报提示词中包含的待办内容和统计信息发送到你配置的兼容 OpenAI 的服务。
- **API 配置保存在本机**：API 地址、Key 和模型名称保存在本地；请求只会发往你填写的 API 地址。
- **小记可恢复**：删除的小记会进入回收站，可以随时找回；归档的小记会收进「已归档」。

## ⌨️ 便签编辑快捷键

| 操作 | 快捷键（macOS / Windows） |
| --- | --- |
| 加粗 | `⌘ / Ctrl + B` |
| 下划线 | `⌘ / Ctrl + U` |
| 删除线 | `⌘ / Ctrl + Shift + X` |
| 高亮 | `⌘ / Ctrl + Shift + H` |
| 放大字号 | `⌘ / Ctrl + +` |
| 缩小字号 | `⌘ / Ctrl + -` |
| 保存卡片编辑 | `⌘ / Ctrl + Enter` |

## ❓ 常见问题

**数据会上传到云端吗？**

默认不会。应用默认本地运行，只有你主动配置了兼容 OpenAI 的模型服务后，生成周报时才会把提示词中的待办和统计信息发送到该服务。

**不填 API Key 能用吗？**

可以。默认周报完全由本地规则汇总生成；AI 只是可选的润色方式。

**周报统计哪几天？**

统计范围为周一至周日。在「日历」中选中目标周的任意一天，点击「周报推送」即可。

**「小记」和「待办」有什么区别？**

待办用于生成周报；小记用于保存较长的记录和做项目复盘。把会议中的行动项加入待办后，它才会出现在周报里。

**小记删错了怎么办？**

删除的小记会进入「回收站」，可以在小记页面切换到「回收站」找回。

**支持哪些系统？**

目前提供 macOS 和 Windows x64 版本，见上方[下载与安装](#-下载与安装)。

## 🗂️ 项目结构

<details>
<summary>展开查看项目目录</summary>

```text
周了个报/
├── index.html         # 界面与业务逻辑（HTML / CSS / JS）
├── macos/
│   └── main.swift     # macOS WKWebView 外壳
├── windows/
│   ├── main.js        # Electron 主进程
│   ├── package.json
│   └── icon.png
├── assets/
│   └── icon.png       # 应用图标
├── README.md
└── .gitignore
```

</details>

## 🔗 相关链接

- [GitHub Releases](https://github.com/miettekitty-rgb/zhoulegebao/releases)
- [问题反馈 / 功能建议](https://github.com/miettekitty-rgb/zhoulegebao/issues)
- [项目源码](https://github.com/miettekitty-rgb/zhoulegebao)

---

<p align="center"><sub>每天勾掉几件事，周五就有一份周报初稿。</sub></p>
