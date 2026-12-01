# 更新日志

本文件记录 report-beamer（Beamer 主题 `GroupReport`）各版本的重要变化。

格式参照 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循[语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### 新增

- `\setlabelrowwidth{宽度}`：统一修改 `\labelrow` 的默认标签宽度（原为固定的 5.3em），整份报告的正文可以从同一位置开始。

### 修复

- `\labelrow` 的标签比标签宽度还长时，会压在正文上；现在标签栏自动加宽到标签宽度加 0.8em，并在 `.log` 中给出警告。
- 中文段落最后一行可能只剩一个字（如“……才接近论 / 文。”）。`cjk=kai` 和 `cjk=hei` 开启 xeCJK 的 `CheckSingle`（`cjk=song` 保持 v1 的断行），这类段落把前一个字一起移到下一行；其他段落的断行不变。`\labelrow` 的正文末尾不再放 `\strut`（它会让 `CheckSingle` 失效），改用等高的竖直间距，行距不变。用 `\xeCJKsetup{CheckSingle=false}` 可恢复原来的断行。

## [2.0.1] - 2026-11-28

主题代码没有功能变化，只改了示例、文档和打包。

### 变更

- 示例换成新的虚构课题：答辩 `examples/defense.tex` 改为「基于时空图神经网络的城市交通流量预测方法研究」，开题 `examples/proposal.tex` 和中期 `examples/midterm.tex` 改为「面向微服务系统的日志异常检测方法研究」；`examples/refs.bib` 随之换成这两个方向的真实论文。实验数字仍是虚构的，结果页标注“示例数据，非真实实验结果”。
- 使用手册、模板、测试和主题注释中的演示用例改用通用例子（ResNet、GCN、Encoder / Adapter 等）。
- README 改写为项目首页：简介、效果图、特性、快速开始、选项一览、示例、文档入口、致谢与许可；原来的完整参考移到新的使用指南 `docs/guide.md`，并新增效果图 `docs/images/`。
- `make dist` 和 `make ctan` 的压缩包加入使用指南、效果图和 `CHANGELOG.md`；CTAN 包中 README 的链接指向包内路径。

## [2.0.0] - 2026-11-28

页面仍是 v1 的极简样式：白底，左上角南京大学校徽，标题下一条紫色细线。在此基础上新增了设计过的结构页，字体、颜色和校徽改为可配置，增加了引用、讲稿、高对比度等报告功能，并补充了示例、手册、测试、CI 和打包。

### 新增

- 主题选项（写在 `\usetheme[...]{GroupReport}` 中，取值大小写不敏感，写错的值会给出警告并改用默认值）：
  - `font=sans|serif`：西文字体；
  - `cjk=auto|kai|hei|song`：中文字体；
  - `math=auto|default`：数学字体；
  - `lang=zh|en`：界面语言（定理与图表名称、结束页文字、封面校名、“来源”“参考文献”）；
  - `sectionpage=false|true`：是否在每个 `\section` 前自动插入章节页；
  - `footline=number|info|none`：页脚样式；
  - `logo=emblem|none`：是否显示校徽；
  - `department=none|cs|software|ai|dii|eng|physics|chem`：封面和结束页的院系标志；
  - `progress=none|bar`：进度条；
  - `covered=invisible|transparent`：overlay 中尚未出现的内容隐藏，或以浅色预览；
  - `notes=hide|show|right`：讲稿备注；
  - `contrast=normal|high`：高对比度。
- 结构页：
  - 封面：左上角校徽与书法校名（`lang=en` 时为 NANJING UNIVERSITY），左对齐的标题、`\subtitle`、作者、单位和日期，右侧浅色校徽水印；标题过长时自动下移、收起校名，最后整体缩小并警告；
  - 章节页：两位数节号、节标题和短紫线，`sectionpage=true` 时自动插入，也可以用 `\sectionpage` 手动插入；
  - 结束页 `\closingframe[主文字][副文字]`，构图与封面一致；
  - 强调页：frame 选项 `[standout]`，紫色满版、白色大字。
- 页面元素：
  - 页面副标题；
  - 带圆形序号的目录；
  - 页脚 `n / N`，`footline=info` 时左侧加“作者 · 短标题”（放不下时截断）；
  - `\transition{…}`：在当前页页码左侧显示下一部分的提示；
  - `\appendix` 之后的备用页编号为 A1、A2……，不计入总页数；
  - `[allowframebreaks]` 的续页标题加 II、III……，只有一页时不加 I；
  - block、定理与证明、图表标题、参考文献、脚注和 listings 代码块的主题样式。
- 校徽、校名和 VI 色改由 TeX Live 中的 njuvisual 宏包绘制，通过 xsavebox 只绘制一次、在各页重复引用。新增 VI 素材宏 `\reportemblem`、`\reportname`（含 `\reportname*`）、`\reportmotto`、`\reportdeptemblem` 和条件 `\ifGRhasemblem`、`\ifGRhasdept`。
- 院系标志 `department=`：封面和结束页的校徽校名之后加院系标志（与校名之间同样的细分隔线，染成主色）；普通页面左上角仍是南京大学校徽。
- 颜色：
  - VI 辅助色 `reportmagenta`、`reportblue`、`reportyellow`，以及用于文字的深色版本 `reportmagentadark`、`reportbluedark`、`reportyellowdark`；
  - 浅色 `reportrulelight`、`reporttint`、`reportsurface`，图表中性色 `reportgrey`；
  - 加载 pgfplots 时自动启用的图表配色 `groupreport`（紫、品红、蓝、黄、灰，各配不同标记）。
- 全局 TikZ 样式 `report box`、`report fixed`、`report edit`、`report flow`、`report lab`。
- 图片来源行 `\figsource[文献键]{文字}`：图下一行灰色小字，紧跟在居中的图片后面时与图片右边缘对齐；写文献键时（biblatex）自动生成“来源：作者 年份”（`lang=en`：Source:）。
- biblatex 支持（任意样式，测试过 `authoryear` 和 `gb7714-2015`）：
  - 参考文献沿用主题样式：无图标，紫色编号，题名之后的信息为灰色；
  - `\slidecite{key}`：在页面底部、页脚之上列出本页的简短引用，同一页合并、每篇一次，超过一行以省略号截断；
  - `\printslidebibliography[选项]`：一行生成参考文献页，自动续页，每页从标题下方开始；
  - 强调页上的引用条用浅色常规字重；参考文献中的 URL、DOI 用正文字体。
- 进度条 `progress=bar`：标题紫线下方的 0.6pt 细条，按 n / N 增长；结构页、`[plain]` 页和附录页没有。超过 40 页的报告第一遍编译也不会溢出。
- 讲稿：`notes=show` 在每页之后加讲稿页，`notes=right` 把讲稿放在双倍宽页面的右半边，供 pdfpc 等演讲工具使用；讲稿页使用主题的字体和颜色，没有页码和标题的页面（无标题的强调页、结束页）不画页眉。`covered=transparent` 让尚未出现的内容以 18% 的浅色显示。
- 高对比度 `contrast=high`：用于效果较差的投影仪。文字颜色在白底和浅色底上都达到 7:1 以上，线条加深；标题紫线和 block 色条加粗，浅色底更浅，结构页不画水印。
- 中文排版：
  - 中文 `\emph` 改用另一款中文字体，使强调可见：楷体正文用细一级的黑体，黑体和宋体正文用楷体；西文仍是斜体；黑体正文粗体里的强调保持黑体粗体（不用程序加粗）；
  - 楷体和黑体正文的标点改用 CCT 样式（0.7 字宽，仍是大陆的全角字形），与西文相邻时不再留出大空；宋体正文保持 v1 的全角标点；中西文间距保持 xeCJK 的默认值。可用 `\xeCJKsetup{PunctStyle=...}` 改回；
  - 霞鹜文楷和 Kaiti SC 的引号是窄的西文式字形，这类楷体正文的中文标点因此取自强调字体（细一级的黑体；强调字体是 FandolHei 时取自 FandolKai），引号为全角；`\xeCJKsetup{PunctFamily=false}` 可改回；
  - 霞鹜文楷也可以按文件名使用（`LXGWWenKai-Regular.ttf` 和 `LXGWWenKai-Medium.ttf` 放在报告旁边），方便上传到 Overleaf 项目中。
- `examples/`：学位论文答辩（`defense.tex`）、开题报告（`proposal.tex`）、中期检查（`midterm.tex`）和英文学术报告（`english.tex`）四份示例，附 `refs.bib`。
- `docs/manual.tex`：用本主题排版的使用手册，`make manual` 输出 `build/manual.pdf`。
- `template.tex`：方法图页加上 `\figsource` 来源行，注释中说明全部主题选项和 biblatex 的用法。
- Makefile 目标：
  - `template`、`examples`、`manual`、`test`；
  - `dist`：生成用于 Overleaf “Upload Project” 的 zip，并在干净目录中解压、编译验证，验证通过后才放到 `build/`；
  - `ctan`：生成 CTAN 目录结构的 zip（只打包，不上传）。
- GitHub Actions 工作流 `.github/workflows/build.yml`：
  - push 到主分支、pull request 和手动触发时，在 TeX Live 容器中编译模板、示例、手册并运行回归测试，上传 PDF 和 zip；
  - 推送 `v*` 标签时，创建附带 PDF 和 zip 的 GitHub Release，说明取自本文件。
- 回归测试 `tests/check.sh`：
  - 测试文件为 `tests/stress.tex`（覆盖全部接口，含讲稿、overlay 和图片来源）、`tests/edge.tex`（边界情况）、`tests/biblatex.tex`（biblatex 支持，附 `tests/refs.bib`）、`tests/progress41.tex`（长报告的进度条）和 `tests/notespages.tex`（讲稿页）；
  - 在各选项组合下编译（每个新选项各一个变体，另有全部新选项同时打开的 `allopts`），也编译模板、示例和手册；汇总错误、缺字、溢出、页数、大小和时间，并生成缩略图；
  - 有失败时以非零状态退出；
  - 缺少 poppler 或 ImageMagick 时仍可运行，只是不生成缩略图；macOS 上 biber 无法运行时自动改用一份本机架构的副本（`scripts/biber-shim.sh`，Makefile 和打包脚本同样使用）。

### 变更

- 主题拆分为五个文件：
  - `beamerthemeGroupReport.sty`：入口、选项、报告用宏；
  - 颜色、字体、外层、内层主题各一个文件。

  复制主题时五个文件都要带上。
- 默认字体改为 Source Sans 3 + 霞鹜文楷；v1 的 Times New Roman + 宋体改由 `font=serif` 启用。字体按回退链查找，最终回退到 TeX Live 自带的字体；中文粗体只选用真正的粗体字重（只有最后的 FandolKai 例外）。
- 默认使用 unicode-math，数学字体与正文一致（Lete Sans Math，配 Source Sans 3 时缩小到 0.92 倍以与正文等高 / TeX Gyre Termes Math）；需要 v1 的数学字体时用 `math=default`。
- 主色 `reportpurple` 从 `#660361` 改为 VI 标准色 `#630360`。所有颜色固定为 sRGB 值。
- 页码从 `n` 改为 `n / N`。强调页、结束页和附录页不计入总页数。
- 没有标题的 `[plain]` 页不再显示校徽和紫线。两行的页面标题会把紫线下推，不再与紫线重叠。
- frame 的副标题（`\begin{frame}{标题}{副标题}` 或 `\framesubtitle`）现在会显示出来。

### 移除

- `make logo`：不再从第三方仓库下载校徽。v1 下载的 `assets/nju-emblem-purple.pdf` 不再使用，仍可通过 `\setreportlogo` 手动指定。

### 兼容性

- `\usetheme[font=serif,math=default]{GroupReport}` 可以保持 v1 的字体和版面，主要区别是新的封面。
- v1 的宏、四个颜色名和 `\setreportlogo` 都照常可用。
- 报告中自行定义的 `\transition`、`\inserttransition` 和页脚模板优先于主题的版本。

## [1.0.0] - 2026-11-19

### 新增

- XeLaTeX Beamer 主题 `GroupReport`，为单个文件 `beamerthemeGroupReport.sty`，页面比例 16:9。页面为白底，左上角放校徽，标题下有一条紫色细线。
- 字体：Times New Roman + 宋体（Songti SC）；缺少时改用 TeX Gyre Termes + Fandol。
- 颜色 `reportpurple`（`#660361`）、`reportink`、`reportmuted`、`reportrule`。
- 报告用宏：
  - `\papertitle`、`\point`、`\numdisc`、`\labelrow`；
  - `\lead`、`\detail`、`\takeaway`、`\key`、`\fm`；
  - `\figlegend`、`\tableformat`，以及列类型 `L{宽度}`、`Y`；
  - `\setreportlogo`。
- 组会论文报告模板 `template.tex`，共 11 页，按一次报告的顺序排列。
- Makefile：`make`、`make DECK=main`、`make logo`、`make clean`。其中 `make logo` 从第三方仓库下载紫色矢量校徽，校徽本身不随仓库分发。
- `.latexmkrc` 让 `latexmk` 默认使用 XeLaTeX。
- README：写作约定与常见问题。

[Unreleased]: https://github.com/HeyDemons/report-beamer/compare/v2.0.1...HEAD
[2.0.1]: https://github.com/HeyDemons/report-beamer/compare/v2.0.0...v2.0.1
[2.0.0]: https://github.com/HeyDemons/report-beamer/compare/4faa289...v2.0.0
[1.0.0]: https://github.com/HeyDemons/report-beamer/commit/4faa289
