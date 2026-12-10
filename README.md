# 情景英语 Everyday English — 学习网页（73 单元完整版）

改编自《English for Everyday Activities: A Picture Process Dictionary》(L. J. Zwier, New Readers Press) 的中英双语日常英语学习站。**73 单元全量完成（7 个板块）**：手机/电脑通用、家庭共学、随时访问、学习记录本地保存 + 导出/导入备份。

## 功能清单

- 首页目录：板块分组、单元卡片、搜索、进度统计
- 单元详情：场景插画（AI 原创）+ **竖版分镜漫画**（每格一幕、标注完整英文短句、点击可放大）+ 语法聚焦、分步流程（点句发音 + 关键词高亮）、角色对话、词汇卡（音标默认隐藏可展开）、特别注释、**中国场景对照**
- 发音：豆包语音生成的儿童音色配音（旁白/女孩/店员区分角色），整单元连读
- 学习记录：已学标记、收藏、进度条（localStorage 本地保存，页脚可导出/导入 JSON 备份）
- 练习：打字自测（看中文/听音频）、随机卡片复习、跟读打分（浏览器语音识别）
- 打印：A4 **横向**学习册/单单元学习单——每单元一页、左侧文字说明、右侧竖版分镜漫画；页内"打印本单元"与顶栏"打印学习册"共用同一版式
- 双语切换：中英对照 / 仅英文 / 仅中文

## 目录结构

```
eea-app/
├── index.html          # 单文件应用（内联 CSS/JS/数据），hash 路由
├── units_data.json     # 单元数据（内容源，已内联进 index.html）
├── audio_manifest.json # 配音清单（2442 条，音频文件名的权威依据）
├── build_data.py       # 数据/清单生成脚本
├── docs/
│   └── 需求大纲-EEA学习网页.md  # 项目需求大纲
└── assets/
    ├── img/            # 73 张单元场景插画 + 73 张竖版分镜漫画（AI 原创，扁平卡通）
    └── audio/          # 2442 条配音 mp3（u001_s1.mp3=单元1步骤1，_d=对话，_v=词汇）
```

## 数据 Schema（units_data.json）

| 字段 | 说明 |
|---|---|
| id | 3 位数字字符串（"001"…"073"） |
| section | 板块编号 1–7 |
| level | 难度等级 |
| en / zh | 单元英文/中文标题 |
| grammar / grammarZh | 语法标签（中英） |
| grammarNote | 语法聚焦（en / zh） |
| steps | 分步场景短句（en / zh） |
| dialogue | 角色对话（speaker / role / en / zh） |
| vocab | 词汇（verbs / nouns / others，含音标 ipa 与中文） |
| notes | 特别注释（en / zh） |
| china | 中国场景对照（en / zh） |

## 本地使用

直接双击打开 `index.html` 即可（数据已内联，音频/图片为相对路径，无需联网）。转发给他人时**连同 assets/ 目录一起发**，否则图片和配音会失效。

## 在线访问

在线链接（豆包云电脑托管，国内可直接访问，手机/电脑通用）：

**https://si2c0v1w8ze.doubaoapps.com/app/app_17ezea00f0p**

> 在线版已将 index.html + 插画 + 配音（assets/）整体打包发布，打开即有图有声。学习记录保存在**访问设备的浏览器本地**（localStorage），页面页脚提供「导出学习记录 / 导入学习记录」可随时备份与恢复。
>
> 更新发布：编辑 `assets/` 与 `index.html` 后，用仓库脚本 `bash scripts/deploy.sh` 一键发布（脚本自动同步 `_deploy_v2/`、剔除备份目录、打包前做 50.5MB 体积校验，体积超限直接中止；校验通过后 `lark-cli apps +deploy --dir .` 发布到 `app_17ezea00f0p`，同一链接自动更新）。
> 发布目录只允许 `_deploy_v2/`（仅 `index.html` + `assets/`）；**禁止**在仓库根目录或 `_deploy/`、`_deploy_web/` 上跑 `--dir .`，那些目录含备份素材，必然超出体积上限。

## 版权与内容说明

- **原书内容**：英文步骤句、词汇等改编自《English for Everyday Activities: A Picture Process Dictionary》（L. J. Zwier, New Readers Press），**原书版权归 New Readers Press 所有**；本仓库为其学习用途的二次创作/改编项目，非逐字复刻；
- **原创内容**：场景插画与分镜漫画全部为 AI 原创绘制；配音为豆包语音合成的儿童音色，均为本项目原创素材；
- **中国场景对照**：每单元附有贴合中国真实生活的场景对照（扫码支付、外卖、自动挡、地铁等），为原创扩展内容；
- 本仓库整体采用 **MIT 协议**开源（见 LICENSE），使用/转载时请同时保留原书版权声明与本说明。

## 版本发布 / Release

每次功能提交推送到 GitHub 后，用仓库内的发布脚本一键记录历史变化（打 tag + 创建中文 Release notes）：

```bash
./scripts/release.sh --dry-run              # 先预览：检测未发布提交 + 建议版本号
./scripts/release.sh                        # 自动发布（按建议版本号）
./scripts/release.sh --version v1.2.0       # 手动指定版本号
```

**版本号规则（语义化版本）**：`v主版本.次版本.修订号`。功能新增（feat/新增）→ 次版本 +1；修复/整理/文档（chore/fix/docs）→ 修订号 +1；重大重构 → 主版本 +1。

**流程说明**：
1. 提交并推送代码（`git push origin main`）
2. 运行 `./scripts/release.sh --dry-run` 检查建议版本与 Release notes
3. 运行 `./scripts/release.sh` 完成：自动 `git tag` → 推送 tag → 用 GitHub API 创建 Release（中文 notes 自动取自本次 commit message，可用 `--notes-file` 补充）

**为什么不自动（post-push hook）**：若在 `.git/hooks/post-push` 里每次推送都自动建 Release，会把中间的开发提交、小修补也全部发布成 Release，日常推送不稳定且历史噪音大；因此采用"显式脚本"方案——需要发布时运行一次脚本即可，稳定可控。

**权限说明**：脚本通过 `~/.git-credentials` 中的 GitHub PAT 调用 Releases API，需保证该 PAT 拥有 `repo` 权限（GitHub → Settings → Developer settings → Personal access tokens 中查看/调整）。

历史 Releases 见：https://github.com/Xiaohanzhi/everyday-english/releases

## 后续规划

- [ ] 中国场景拓展单元（扫码支付、外卖、高铁、共享单车等）
- [ ] 按需接入云数据库实现跨设备同步
