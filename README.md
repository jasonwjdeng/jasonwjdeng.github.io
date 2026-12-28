# jasonwjdeng.github.io

码农水哥的个人技术站点，基于 MkDocs + Material 构建，由 GitHub Pages 托管。

## 本地预览

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/mkdocs serve
```

打开 http://127.0.0.1:8000 查看。

## 构建校验

```bash
.venv/bin/mkdocs build --strict
```

产物输出到 `site/`（已加入 `.gitignore`）。

## 新增文章

1. 在 `docs/posts/` 下新建 `.md`，建议使用英文短文件名（URL 更干净，不含中文 percent-encode）。
2. 开头写 front matter：

```yaml
---
title: 文章中文标题
series: 探秘设计模式
order: 3
date: 2026-01-01
---
```

3. 在 `mkdocs.yml` 的 `nav` 里登记该页面。
4. 站内互链使用相对路径（如 `factory-pattern.md`），不要保留微信公众号的 `mp.weixin.qq.com` 跳转链接。
5. 配图放在 `docs/assets/` 下，用相对路径引用。

## 发布到 GitHub Pages

本仓库用 `master` 存源码、`gh-pages` 存构建后的静态 HTML：

1. 在 GitHub 创建同名公开仓库 `jasonwjdeng/jasonwjdeng.github.io`，把本目录推送到 `master`。
2. 在 GitHub Settings → Pages → Build and deployment → Source 选 **Deploy from a branch**，Branch 选 `gh-pages`、Folder 选 `/ (root)`，保存。
3. 每次更新后在 `master` 上执行 `./deploy.sh`：构建到临时目录、加 `.nojekyll`，并以孤儿提交推送到 `gh-pages`。

> 权限与限制：免费账号需公开仓库；每个账号仅 1 个用户站点；发布站点 ≤ 1 GB，带宽软限 100 GB/月，构建超时 10 分钟。
