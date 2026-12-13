# ANIPLEX WIKI 源码

[aniplex.top](https://aniplex.top) 的完整源码：一个跑在 Cloudflare Workers + D1 上的单文件维基站。

首页首屏约 12 KB，无构建步骤、无前端框架。

## 技术构成

| 层 | 实现 |
|---|---|
| 后端 | 单个 `worker.js`，路由 / SSR / API 全在里面 |
| 数据 | Cloudflare D1（SQLite），表 `entries`、`covers` |
| 前端 | 原生 JS，无框架、无打包 |
| 图片 | base64 转 WebP，独立路由 + 一年缓存 |
| 域名 | Cloudflare 代理 + Worker 路由 |

## 功能

- **条目页服务端渲染**：`/entry/{slug}` 直接输出标题、摘要、正文、面包屑，搜索引擎可抓全文
- **列表服务端分页**：单页 60 条，支持跳页，页码写入网址（`#?kind=anime&page=3`）
- **移动端适配**：视口自适应，页脚可切桌面版 / 手机版
- **相关推荐**：作品页显示登场角色与同系列作品；角色页显示相关角色与所属作品
- **浏览量统计**：前端上报，CDN 缓存命中时仍可计数
- **SEO**：sitemap、favicon、JSON-LD、canonical、Open Graph、爬虫放行
- **接口文档**：站内 `/api-docs`

## 部署

```bash
npm i -g wrangler

# 1. 建库
wrangler d1 create aniplex-wiki
# 把返回的 database_id 填进 wrangler.toml

# 2. 建表
wrangler d1 execute aniplex-wiki --remote --file=schema.sql

# 3. 部署
wrangler deploy
```

部署后在 Cloudflare 后台给 `worker.js` 绑定路由（`example.com/*`）。

## 数据说明

**本仓库不包含站点数据**。`entries` 表里的条目内容、`covers` 表里的图片都在 D1 数据库里，属于站点运营数据，不随源码公开。

想灌自己的数据，按 `schema.sql` 建表后写入即可：

```sql
INSERT INTO entries (slug, title, kind, summary, body, tags, updated_at, views)
VALUES ('demo', '示例条目', 'anime', '摘要', '## 概况
正文', '标签1,标签2', 1767225600000, 0);
```

字段说明：

- `kind`：`anime` 作品 / `character` 角色 / `staff` 制作
- `body`：用 `## 标题` 分章节，前端自动生成目录
- `cover`：填 `/cover/{slug}`（图片存 `covers` 表）或外链 URL

## 公开接口

| 接口 | 说明 |
|---|---|
| `GET /api/entries` | 列表，支持 `q` / `kind` / `tag` / `limit` / `offset` |
| `GET /api/entry/{slug}` | 条目详情 |
| `GET /api/related/{slug}` | 相关推荐 |
| `GET /api/stats` | 全站统计 |

## 版权

站内条目文字、封面图片的版权归原作者与各权利方所有，本站仅作非官方资料整理。

代码部分公开供学习参考。
