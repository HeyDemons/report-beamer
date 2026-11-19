# report-beamer

XeLaTeX Beamer 主题与组会论文报告模板：白底、左上角校徽、标题下紫色细线，中文宋体配 Times New Roman，16:9。

![preview](docs/preview.png)

## 快速开始

1. 在 GitHub 上点 **Use this template** 新建一个仓库，或直接 `git clone`。
2. `make logo` 下载南京大学紫色矢量校徽到 `assets/`。可选：不下载也能编译，左上角留空。
3. `make` 编译 `template.tex`，输出 `build/template.pdf`。

不用 make 时，`latexmk template.tex` 即可（`.latexmkrc` 已指定 XeLaTeX）。latexmk 会自动编译两遍，标题下的紫线需要第二遍才会出现。

**Overleaf**：上传全部文件，Menu → Compiler 选 XeLaTeX。校徽需先在本地 `make logo`，再把 `assets/nju-emblem-purple.pdf` 一起上传。

## 新建一份报告

1. 复制 `template.tex` 为 `main.tex`，逐页替换内容；用不到的版式直接删掉。
2. 论文图表放进 `assets/`，用 `\includegraphics` 引用。建议从原论文 PDF 裁成矢量 PDF，例如：
   ```sh
   pdfseparate -f 9 -l 9 paper.pdf page9.pdf
   pdfcrop --bbox "104 498 509 646" page9.pdf assets/paper-table-3.pdf
   ```
3. `make DECK=main` 编译，输出 `build/main.pdf`。

## 文件结构

| 文件 | 用途 |
| --- | --- |
| `beamerthemeGroupReport.sty` | 主题：页面框架、字体、配色和下表中的宏 |
| `template.tex` | 11 页示例，覆盖常用版式，图片用 mwe 宏包的占位图 |
| `assets/` | 校徽（`make logo` 下载）与论文图表 |
| `Makefile` | `make`、`make logo`、`make DECK=main`、`make clean` |
| `docs/preview.png` | README 预览图 |

## 版式

`template.tex` 按一次组会报告的顺序排列：

| 页 | 版式 | 主要用到 |
| --- | --- | --- |
| 1 | 封面 | `\titlepage`（`\title`、`\author`、`\institute`、`\date`） |
| 2 | 论文总览：三栏，每篇一句核心方法 | `columns`、`\key`、`\fm` |
| 3 | 论文分隔页 | `\papertitle` |
| 4 | Motivation：三个编号要点 | `\point` |
| 5 | 方法图 + 逐行说明 | `\includegraphics`、`\labelrow` |
| 6 | 实验设置：说明行 + 表格 | `\labelrow`、`\tableformat`、`L{}` / `Y` 列 |
| 7 | 结果图 + 图例 + 结论 | `\figlegend`、`\labelrow` |
| 8 | 左图右文 | `columns`、`\key`、`\detail` |
| 9 | 多篇对比表 + 一句总结 | `\tableformat`、`\takeaway` |
| 10 | 开放问题 | `\point` |
| 11 | 参考文献 | `\key`、`\detail`、`\href` |

## 宏

| 宏 | 用途 |
| --- | --- |
| `\papertitle{题名}{会议 年份}[一句话方法]` | 论文分隔页，第三个参数可选 |
| `\point{n}{标题}{正文}` | 带紫色圆形序号的要点，用于 Motivation 和开放问题 |
| `\labelrow[标签宽度]{标签}{正文}` | 左侧紫色标签 + 右侧正文；换行后正文对齐，默认宽度 5.3em |
| `\lead{…}` | 引导句，11.2pt |
| `\detail{…}` | 正文，9.3pt |
| `\takeaway{…}` | 紫色加粗的一句总结 |
| `\key{…}` | 紫色加粗 |
| `\fm{…}` | 灰色次要信息，例如任务名下方的评测模型 |
| `\figlegend{HEX}{标签}` | 与图中曲线同色的图例短线，颜色写十六进制、不带 # |
| `\tableformat` | 表格字号与行距，配合 booktabs 与 tabularx |
| `L{宽度}`、`Y` | 左对齐的定宽列与自适应列 |

## 写作约定

这些约定来自实际报告的反复修改，模板中的示例页都按此写成。

- 页面标题用英文；正文以中文为主，论文术语保留英文（Meta Agent、archive、validation set）。
- 每页只讲一件事；每条结论一行，用 `\\` 手动断行，避免行末只剩一两个字。
- 图表下方的结论必须能从本页图表直接读出。图中没有的数字、显著性检验和附录细节写在 `%` 注释里，留作 Q&A。
- 页面上不放灰色小字或补充说明。
- 论文分隔页和总览页只写方法，不写它要解决的问题；问题放在 Motivation。
- Motivation 用三个 `\point`：Problem、Key idea、Method。从第二篇起，第一点承接上一篇留下的局限，让几篇论文连成一条线。
- 数字逐一与原文核对，并在 `%` 注释中写明章节、图号和表号。

## 常见问题

- **frame 标题后的 `{…}` 没有显示**：beamer 会把 `\begin{frame}{标题}` 后紧跟的花括号当成副标题。在前面加 `\noindent`。
- **表格窄列里英文单词被连字符断开**（如 Veri-fied）：用 `\newline` 手动换行。
- **字体**：优先使用 Times New Roman 与宋体（Songti SC）；缺失时自动改用 TeX Live 自带的 TeX Gyre Termes 与 Fandol 宋体。
- **加了新图片但 PDF 没更新**：`make` 会根据 `assets/` 中的文件变化重新编译；直接用 latexmk 时加 `-g`。

## 自定义

在 `\usetheme{GroupReport}` 之后：

```latex
\setreportlogo{assets/my-logo.pdf}          % 换成其他校徽或去掉（文件不存在时角落留空）
\definecolor{reportpurple}{HTML}{1E5AA8}     % 换主色
```

其余颜色为 `reportink`（正文）、`reportmuted`（次要文字）、`reportrule`（浅色线）。

## 许可

代码以 MIT 许可发布。校徽是南京大学的标识，不随本仓库分发；`make logo` 从 [iori2333/njubeamer](https://github.com/iori2333/njubeamer) 下载其紫色矢量版本。
