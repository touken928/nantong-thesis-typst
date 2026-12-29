# 南通大学本科毕业论文／毕业设计 Typst 模板

严格依据[学校发布的 2024 年本科格式要求模板](https://smkxxy.ntu.edu.cn/2024/0621/c2314a240363/page.htm)（存档见 [`docs/ntugraduatedesign.doc`](docs/ntugraduatedesign.doc)）制作，同时支持**毕业设计**与**毕业论文**。模板本身完全自包含在 `template/` 目录内，使用原生 Typst 语法写作，无需额外封装函数即可自动输出符合规范的封面、承诺书、中英文摘要、三级目录、三线表（含跨页续表）、公式编号与中英文参考文献。

查看最新示例：[毕业论文 PDF](https://github.com/touken928/nantong-thesis-typst/releases/latest/download/main.pdf)。

## 目录结构

```text
.
├── main.typ                       论文主文件（元信息、摘要、正文、文献、致谢、附录）
├── refs.bib                       参考文献 BibTeX 数据
├── data/                          示例数据与图表资源（可存放图片、CSV 等）
│   └── measurements.csv
├── template/                      完全自包含的本科模板（复用到其他项目时仅需复制此目录）
│   ├── lib.typ                    模板核心实现
│   └── assets/
│       ├── ntu-logo.png           校名
│       ├── ntu-badge.png          校徽
│       └── gb-t-7714-2015-numeric.csl
└── docs/                          学校官方 Word 格式模板（仅作对照参考，不参与编译）
    └── ntugraduatedesign.doc
```

日常写作只需维护 `main.typ`、`refs.bib` 以及 `data/` 中的图表和数据文件。

## 快速开始

1. 安装 [Typst](https://typst.app/) 0.15.1 或更新版本，克隆或下载本仓库。
2. 打开 `main.typ`，修改题目、姓名、专业、指导教师、日期以及中英文摘要和关键词。
3. 替换示例正文、图表、`data/` 与 `refs.bib`，编译 PDF：

```bash
typst compile main.typ main.pdf
```

使用 VS Code 时，安装 **Tinymist Typst** 扩展，打开项目文件夹并预览 `main.typ` 即可。

> 示例中的正文与 `data/measurements.csv` 数据仅用于演示排版效果，正式写作时请替换为真实研究内容。不同学院若有补充细则，请按学院规范核对。

## 格式对齐说明

模板参数直接对照官方 Word 模板（`docs/ntugraduatedesign.doc`）中的页面设置、样式表与批注要求实现：

- **页面与页眉页脚**：A4 纸张，上、下、右边距 2 cm，左侧含 0.5 cm 装订线共 2.5 cm；页眉距顶端 1.2 cm（小五号宋体左对齐 + 0.75 pt 底线），页脚距底端 1.5 cm（小五号 Times New Roman 居中）；前置部分大写罗马页码，正文从阿拉伯数字 1 开始。
- **封面与承诺书**：按官方比例排版校名、校徽、初号黑体加粗大标题、小二黑体题目框及四行底部信息；诚信承诺书与使用授权说明留空签名与日期以便手写。
- **摘要与目录**：中文摘要小四号宋体、英文摘要小四号 Times New Roman，1.5 倍行距（23.4 pt）、首行缩进 2 字符；关键词四号加粗引导、左对齐且续行与首词对齐。目录标题小三黑体加粗（3 倍行距、字间空 2 字符），一级四号宋体顶格，二级小四宋体缩进 2 字，三级小四楷体缩进 4 字。
- **标题与正文**：一级标题小三黑体加粗居中（另起一页，段前段后 0.5 行）；二级标题四号宋体加粗顶格（段前段后 0.5 行）；三级标题小四宋体加粗顶格（段前段后 0 行）。
- **插图、三线表与公式**：图题位于图下方居中、表题位于表上方居中，均为五号宋体、编号与标题空一格；表格默认排版为三线表，超出单页时自动续页、重复表头与底线并在右上方标注 `续表 x.y`；公式编号使用中文括号 `（x.y）` 右对齐。
- **参考文献**：另起一页，五号宋体／Times New Roman，固定行距 19 pt，悬挂对齐；正文上标 `[1]` 按首次引用顺序编号；期刊 `[J]`、会议 `[C]`、专著 `[M]`、学位论文 `[D]` 按学校规范输出，超过三位作者时中文用 `等`、外文自动用 `et al`。

## 切换论文或设计

在 `main.typ` 开头修改 `kind`：

```typst
kind: "design", // 毕业设计；毕业论文改为 "thesis"
```

也可在命令行临时切换并生成毕业论文 PDF：

```bash
typst compile --input kind=thesis main.typ main-thesis.pdf
```

封面大标题、左上角页眉和诚信承诺书中的名称会同步切换。如需自定义封面大标题或页眉，可设置：

```typst
cover-title: "课程设计报告",
header-title: "南通大学课程设计",
```

设为 `none` 时沿用 `kind` 对应的默认名称；自定义这两项不会修改诚信承诺书中的名称。

## 关闭不需要的部分

封面和正文始终保留，其余部分默认开启。在 `main.typ` 的 `sections` 中将对应项设为 `false` 即可关闭：

```typst
sections: (
  toc: false,
  acknowledgement: false,
  appendix: false,
),
```

| 配置项 | 对应部分 |
| --- | --- |
| `declaration` | 诚信承诺书及本论文使用授权说明 |
| `abstract` | 中文摘要与关键词 |
| `abstract-en` | 英文摘要与关键词 |
| `toc` | 目录 |
| `references` | 文献角标与参考文献列表 |
| `acknowledgement` | 致谢 |
| `appendix` | 全部附录 |

未列出的开关默认保持开启。关闭摘要后可省略对应摘要和关键词；开启时须提供 3–5 个关键词且中英文数量一致。也可通过命令行临时覆盖（命令行优先于源码），例如：

```bash
typst compile --input show-toc=false --input show-appendix=false main.typ main.pdf
```

## 写作方式（原生 Typst 语法）

- **章节标题**：直接使用 `=`、`==`、`===`，章节号与目录自动生成。
- **插图与公式**：使用原生 `#figure(..., caption: [...]) <fig-id>` 与 `$ ... $ <eq-id>`，正文通过 `@fig-id`、`@eq-id` 自动引用并随章节／附录更新编号。
- **三线表与跨页长表**：使用原生 `#figure(table(..., table.header(...), ...), caption: [...]) <tab-id>`。模板默认应用三线表样式，超出整页高度时自动跨页并重复表头、补全底线与 `续表` 标注；若确需全网格线表格，只需在 `table(...)` 中显式传入 `stroke: 0.5pt`。
- **参考文献**：在 `refs.bib` 中维护文献条目（外文专著版次可写为 `edition = {2nd ed.}`，中文写为 `edition = {2}`），正文用 `@key` 引用，在文末保留 `#bibliography("refs.bib")` 即可。关闭 `references` 后，文献角标与文献表自动隐藏且已有 `@key` 不会报错。
- **致谢与附录**：分别使用 `#acknowledgement[...]` 与 `#appendix(title: "标题")[...]`（`title` 可省略）。关闭附录时，可用 `when-section("appendix", otherwise: [...])[...]` 避免正文中的附录引用悬空。

### 代码块

在正文中用单反引号标记变量名或文件路径。独立代码块直接用三反引号包围，标注语言即可启用 Typst 的语法高亮。西文使用 Typst 内置的 DejaVu Sans Mono 等宽字体，中文注释沿用宋体。

代码块采用五号字、纯白背景和四边 0.5 pt 黑色边框。左侧行号从 1 开始，空行计数，自动折行不增加行号，跨页时连续编号。学校 Word 模板建议将设计验证用的源程序放在附录，代码块样式由本模板提供。

需要标题和交叉引用时，用 `#figure` 包住代码块。代码与图表独立计数，正文中显示为“代码 2.1”，附录中显示为“代码 A.1”。只保留标题时可设置 `numbering: none` 并去掉标签和引用。

````typst
均值计算方法见@code-mean。

#figure(
  ```python
  def mean_score(scores):
      return sum(scores) / len(scores)
  ```,
  caption: [计算平均质量分数],
) <code-mean>
````

也可将上例中的三反引号代码块替换为 `raw(read("data/mean.py"), lang: "python", block: true)`，直接排版已有的源文件。

## 字体配置

模板优先使用学校官方要求的 Windows 字体，未安装时按平台自动回退到对应的 macOS／Linux 开源字体：

| 用途 | 官方字体（Windows） | macOS 回退字体 | Linux 开源回退字体（Fandol） |
| --- | --- | --- | --- |
| 西文 | Times New Roman | Times New Roman | Liberation Serif |
| 宋体 | SimSun | Songti SC | FandolSong |
| 黑体 | SimHei | Heiti SC | FandolHei |
| 楷体 | KaiTi | Kaiti SC | FandolKai |

macOS 与 Linux 回退字体（CTeX／TeX Live 默认开源学术字体套装 **Fandol** + **Liberation Serif**）仅用于无官方字体环境下的本地预览与 CI 构建，不代表学校官方认可。Ubuntu／Debian 可通过以下方式安装并在编译时指定字体路径：

```bash
sudo apt-get install fonts-liberation texlive-lang-chinese
typst compile --font-path /usr/share/texlive/texmf-dist/fonts/opentype/public/fandol --input ntu-platform=linux main.typ main.pdf
```

运行 `typst fonts` 可检查系统可用字体。如需消除自动回退时的“未找到官方字体”警告，可显式指定平台：

```bash
typst compile --input ntu-platform=darwin main.typ main.pdf   # macOS
typst compile --input ntu-platform=linux main.typ main.pdf    # Linux
```

使用本地自行准备的官方字体目录（`fonts/` 已加入 `.gitignore`，不会提交入库）：

```bash
typst compile --font-path ./fonts --input ntu-platform=windows main.typ main.pdf
```

## 自动构建与发布

推送到 `main` 分支后，GitHub Actions（`.github/workflows/release.yml`）在 `ubuntu-latest` 上使用开源字体自动构建毕业论文示例 PDF（要求零编译警告）。当 PDF 内容与最新 Release 不同时自动创建新 Release 并保留历史版本；无变化时跳过发布。PDF 仅作为 Release 附件分发，不提交进 Git。

## 提交前核对

正式提交前请核对封面信息、中英文摘要与关键词数量、分页与页码、图表与公式编号、参考文献条数及格式，以及字体显示效果。若学院要求提交 Word 文档，请另按提交要求转换与复核。
