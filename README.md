# 周了个报

一个本地优先的个人效率桌面应用，包含计时、倒计时、日历待办、便签和小记整理等功能。

## 目录结构

```text
周了个报/
├── index.html          # 全部界面与业务逻辑（HTML/CSS/JS）
├── macos/
│   └── main.swift      # macOS WKWebView 外壳源码
├── windows/
│   ├── main.js         # Electron 主进程源码
│   ├── package.json
│   └── icon.png
├── assets/
│   └── icon.png        # 应用图标
├── README.md
└── .gitignore
```

## 功能概览

- 计时与倒计时
- 日历、日视图时间线和待办管理
- 便签富文本编辑、图片、附件、标签、任务列表
- 小记提交、归档、回收站、搜索筛选、多选整理成文档
- 便签 / 小记任务与待办双向同步
- 本地数据存储，支持快捷键与提示音设置

## 开发与打包说明

- macOS App 使用 `macos/main.swift` 构建，界面资源为根目录 `index.html`。
- Windows 版使用 Electron 打包，将根目录 `index.html` 复制到 `resources/app/index.html`，主进程源码见 `windows/main.js`。
- 构建产物（`.app`、`.dmg`、`.zip`、`周了个报-win32-x64/`）已通过 `.gitignore` 排除，发布时请上传到 GitHub Releases。
