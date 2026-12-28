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

1. 在 GitHub 创建同名公开仓库 `jasonwjdeng/jasonwjdeng.github.io`，把本目录推送到 `main`。
2. 仓库 Settings → Pages → Build and deployment → Source 选 **GitHub Actions**。
3. 推送后 `.github/workflows/deploy.yml` 自动构建并部署到 `https://jasonwjdeng.github.io/`。

> 权限与限制：免费账号需公开仓库；每个账号仅 1 个用户站点；发布站点 ≤ 1 GB，带宽软限 100 GB/月，构建超时 10 分钟。
