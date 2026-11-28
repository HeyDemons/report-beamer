<div align="center">

# report-beamer

**南京大学风格的组会与学术汇报 Beamer 主题**

[![build](https://github.com/HeyDemons/report-beamer/actions/workflows/build.yml/badge.svg)](https://github.com/HeyDemons/report-beamer/actions/workflows/build.yml)
[![release](https://img.shields.io/github/v/release/HeyDemons/report-beamer)](https://github.com/HeyDemons/report-beamer/releases/latest)
[![license](https://img.shields.io/github/license/HeyDemons/report-beamer)](LICENSE)
![XeLaTeX](https://img.shields.io/badge/engine-XeLaTeX-008080)
![16:9](https://img.shields.io/badge/aspect-16%3A9-630360)

[快速开始](#快速开始) · [示例](#示例) · [文档](#文档) · [下载](https://github.com/HeyDemons/report-beamer/releases/latest) · [更新日志](CHANGELOG.md)

</div>

白底、左上角校徽、标题下一条紫色细线，配上设计过的封面、章节页和结束页。主题名为 `GroupReport`，为组会讲论文而生，也适合开题、中期、答辩和英文学术报告。

*An unofficial XeLaTeX Beamer theme for Nanjing University group meetings and academic talks: minimal design, NJU visual identity drawn by [njuvisual](https://ctan.org/pkg/njuvisual), and careful Chinese typography. Documentation is in Chinese; `lang=en` switches all theme strings to English.*

![答辩示例：封面、要点页、方法图与结果图](docs/images/hero.png)

## 特性

- **极简的南大视觉。** 校徽、书法校名和院系标志由 TeX Live 自带的 njuvisual 宏包以矢量绘制，每页复用同一个 PDF 对象，不需要另外下载图片。主色是南大紫，取自 VI 标准色。
- **设计过的结构页。** 封面、目录、章节页、结束页和强调页风格统一。页面标题过长时紫线随之下移，不会压线。页脚显示 `n / N`，附录页单独编号。
- **认真的中文排版。** 默认搭配 Source Sans 3 和霞鹜文楷，也可选思源黑体或宋体。装了带粗体字重的中文字体时，粗体绝不用程序模拟，`\emph` 对中文同样有效，标点经过调整，西文后面不再出现半个字宽的空。
- **组会讲论文用的宏。** `\papertitle` 做论文分隔页，`\point` 做编号要点，`\labelrow` 写图下结论，`\figlegend` 画与曲线同色的图例。
- **引用与图片来源。** `\figsource` 在图下标注来源。接入 biblatex 后，`\slidecite` 在页底列出简短引用，参考文献页自动套用主题样式；国标 gb7714-2015 和作者-年份样式都测试过。
- **演讲时用得上的功能。** 进度条（`progress=bar`）、半透明预显后续内容（`covered=transparent`）、双屏讲稿（`notes=right`）、适合褪色投影仪的高对比度模式（`contrast=high`），以及封面上的院系标志（`department=cs`）。
- **开箱即用的示例。** 自带答辩、开题、中期检查和英文报告四个示例，另有一份 44 页、用本主题排版的使用手册。
- **有测试保障。** 近 30 项回归测试覆盖各个选项、示例和手册。推送到 `main` 或提交 Pull Request 时，GitHub Actions 会自动编译和测试；打标签时自动发布 Release。

## 预览

![目录、章节页、强调页与结束页](docs/images/structure.png)

## 快速开始

### 环境要求

- XeLaTeX，以及较新的 TeX Live（本仓库在 TeX Live 2026 上测试，CI 使用 `texlive/texlive:latest`）。TeX Live 完整安装已包含全部依赖；精简安装需要补哪些宏包，见[使用指南](docs/guide.md#快速开始)。
- 推荐安装[霞鹜文楷](https://github.com/lxgw/LxgwWenKai/releases)，至少要有 Regular 和 Medium 两个字重。没装也能编译，中文会回退到 TeX Live 自带的 Fandol 字体。

### 三种用法

1. **从模板新建仓库。** 在本页点 **Use this template**，或者直接 clone：
   ```sh
   git clone https://github.com/HeyDemons/report-beamer.git
   cd report-beamer
   make              # 编译 template.tex，输出 build/template.pdf
   ```
   接着复制 `template.tex` 为 `main.tex`，逐页改写内容，再用 `make DECK=main` 编译。
2. **在 Overleaf 上用。** 从 [Releases](https://github.com/HeyDemons/report-beamer/releases/latest) 下载 `report-beamer-v*.zip`，在 Overleaf 新建项目时选 Upload Project 上传，编译器选 XeLaTeX。字体和校徽在 Overleaf 上的注意事项见[使用指南](docs/guide.md#overleaf)。
3. **加入已有的报告。** 把五个 `beamer*GroupReport.sty` 复制到报告所在目录即可。

### 最小示例

```latex
\documentclass[aspectratio=169,10pt]{beamer}
\usetheme{GroupReport}        % 也可以加选项，例如 \usetheme[department=cs,progress=bar]{GroupReport}

\title{报告题目}
\subtitle{Subtitle in English}
\author{张三}
\institute{南京大学 计算机学院}
\date{2026 年 11 月}

\begin{document}
\begin{frame}[plain]\titlepage\end{frame}

\begin{frame}{Motivation}
  \point{1}{Problem：现有方法的局限}{用一个具体例子说明困难在哪里。}
  \point{2}{Key idea：本文改变了哪个环节}{说明修改的对象，以及为什么有望缓解前述困难。}
\end{frame}

\closingframe
\end{document}
```

用 `latexmk -xelatex main.tex` 编译。单独运行 `xelatex` 时要编译两遍，总页数才会正确。

## 主题选项

选项写在 `\usetheme[...]{GroupReport}` 的方括号里，用逗号分隔，大小写不敏感，写错的值会给出警告。每个选项的第一个取值是默认值。

| 选项 | 取值 | 说明 |
| --- | --- | --- |
| `font` | `sans` / `serif` | 西文字体：Source Sans 3，或 v1 用的 Times New Roman |
| `cjk` | `auto` / `kai` / `hei` / `song` | 中文字体。`auto` 时，`font=sans` 配霞鹜文楷，`font=serif` 配宋体 |
| `math` | `auto` / `default` | `auto` 用 unicode-math，让数学字体与正文协调；`default` 保持 beamer 原样 |
| `lang` | `zh` / `en` | 主题中所有文字的语言，包括定理名、图表名、结束页和封面校名 |
| `department` | `none` / `cs` / `software` / `ai` / `dii` / `eng` / `physics` / `chem` | 在封面和结束页加上院系标志 |
| `sectionpage` | `false` / `true` | 每个 `\section` 前自动插入一页章节页 |
| `footline` | `number` / `info` / `none` | 页脚：只显示页码；再加作者和短标题；不显示 |
| `progress` | `none` / `bar` | 标题紫线下的细进度条 |
| `covered` | `invisible` / `transparent` | 逐条出现时，尚未出现的内容是隐藏还是半透明预显 |
| `notes` | `hide` / `show` / `right` | `\note` 讲稿：不输出；单独成页；放在双屏的右半边 |
| `contrast` | `normal` / `high` | 高对比度：文字和线条更深，适合褪色的投影仪 |
| `logo` | `emblem` / `none` | 是否显示校徽 |

想保持 v1 的外观，用 `\usetheme[font=serif,math=default]{GroupReport}`。

## 示例

![答辩、开题、中期检查与英文报告的封面](docs/images/examples.png)

| 文件 | 场景 | 演示的功能 |
| --- | --- | --- |
| [`template.tex`](template.tex) | 组会论文汇报（12 页） | 论文分隔页、要点、图下结论、对比表、结束页 |
| [`examples/defense.tex`](examples/defense.tex) | 学位论文答辩 | `department=cs`、进度条、章节页、biblatex（gb7714-2015）、强调页、备用页 |
| [`examples/proposal.tex`](examples/proposal.tex) | 开题报告 | `department=software`、技术路线图、进度甘特图、参考文献页 |
| [`examples/midterm.tex`](examples/midterm.tex) | 中期检查 | 衬线字体（`font=serif`）、结果表、图片来源 |
| [`examples/english.tex`](examples/english.tex) | 英文学术报告 | `lang=en`、`department=ai`、半透明预显、讲稿 |

用 `make examples` 编译全部示例，输出在 `build/examples/`；编好的 PDF 也可以在 [Releases](https://github.com/HeyDemons/report-beamer/releases/latest) 下载。示例中的课题和实验数字都是虚构的，引用的是真实论文。

## 文档

- **[使用手册（PDF）](https://github.com/HeyDemons/report-beamer/releases/latest/download/manual.pdf)**：44 页，本身就是用这个主题排版的幻灯片，涵盖全部选项、结构页、宏、引用、中文排版和常见问题。源文件是 [`docs/manual.tex`](docs/manual.tex)，可用 `make manual` 自己编译。
- **[使用指南](docs/guide.md)**：完整的文字版参考，包括字体回退链、颜色与图表配色、TikZ 样式、写作约定、测试，以及从 v1 迁移的说明。
- **[更新日志](CHANGELOG.md)**：每个版本的变化。

## 开发

```sh
make test                         # 运行全部回归测试，每项都要求 0 错误、0 缺字
make test VARIANTS="default dept" # 只跑指定的几项
make dist                         # 生成 Overleaf 上传包，并在干净目录里验证能编译
make ctan                         # 生成 CTAN 目录结构的压缩包（只打包，不上传）
```

欢迎提 Issue 和 Pull Request。提交前请先跑一遍 `make test`；Pull Request 会自动在 CI 中编译和测试。发布新版本的步骤见[使用指南](docs/guide.md#持续集成与发布)。

## 致谢

- [njuvisual](https://ctan.org/pkg/njuvisual)（南京大学 Linux 用户组）：校徽、校名、校训和院系标志的矢量图形与 VI 标准色。
- [霞鹜文楷](https://github.com/lxgw/LxgwWenKai)、Adobe 的 [Source Sans 3](https://github.com/adobe-fonts/source-sans)、[思源黑体](https://github.com/adobe-fonts/source-han-sans) 和 [Source Code Pro](https://github.com/adobe-fonts/source-code-pro)，以及 Lete Sans Math。
- 设计上参考了 [Metropolis](https://github.com/matze/mtheme)、[SJTUBeamer](https://github.com/sjtug/SJTUBeamer) 和 Durham 等主题，只借鉴思路，没有使用它们的代码。

## 许可

代码以 [MIT](LICENSE) 许可发布。

本项目是非官方模板，与南京大学没有隶属关系。校徽、校名、校训和院系标志是南京大学及其院系的标识；本仓库不包含这些图形文件，它们在编译时由 njuvisual 宏包（LPPL 1.3c）绘制。使用时请遵守学校对标识使用的相关规定。
