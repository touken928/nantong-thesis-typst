#import "template/lib.typ": ntu-bachelor, acknowledgement, appendix, when-section

#show: ntu-bachelor.with(
  kind: "design", // "design"：毕业设计；"thesis"：毕业论文
  title: "指纹增强算法的设计与实现",
  author: "张三",
  major: "机器人工程",
  advisor: "李四",
  date: (year: 2026, month: 5, day: 30),
  keywords: ("指纹增强", "脊线方向", "Gabor 滤波", "质量评价"),
  keywords-en: ("Fingerprint Enhancement", "Ridge Orientation", "Gabor Filtering", "Quality Evaluation"),
  abstract: [
    本文为南通大学本科毕业设计／毕业论文 Typst 模板的精简示例，以指纹图像增强为示范主题，依次展示封面、诚信承诺书、中英文摘要、三级目录、正文章节、插图、公式、三线表、跨页续表、中英文参考文献、致谢与附录的排版效果。正式写作时请直接替换为真实研究内容与实验数据。
  ],
  abstract-en: [
    This document is a minimal example for the Nantong University undergraduate thesis and graduation design Typst template. Using fingerprint image enhancement as a placeholder topic, it demonstrates the cover page, declaration, bilingual abstracts, table of contents, numbered headings, figures, equations, three-line tables with automatic continuation, references, acknowledgements, and appendices. Replace all sample text and data with real research content before submission.
  ],
)

// 读取示例实验数据（首行为表头）。
#let samples = csv("data/measurements.csv").slice(1)
#let mean-col(idx) = {
  let parts = str(calc.round(samples.map(r => float(r.at(idx))).sum() / samples.len(), digits: 3)).split(".")
  parts.at(0) + "." + (parts.at(1, default: "") + "000").slice(0, 3)
}

= 绪#h(1em)论

== 研究背景

指纹图像增强旨在改善低质量脊线结构的清晰度，是数字图像处理@ruan2007 与生物特征识别@maltoni2009 中的经典问题。Hong 等提出基于局部方向与频率估计的 Gabor 滤波增强方法，有效提升了特征提取的稳定性@hong1998。

== 本文安排

第二章以流程图、公式和三线表展示核心排版元素，第三章给出简明结论，附录直接读取 `data/measurements.csv` 演示跨页长三线表的自动续表效果。

= 方法与实验

== 处理流程与指标

处理流程见@fig-pipeline，核心步骤包括方向与频率估计及滤波输出@hong1998。

#figure(
  grid(
    columns: (3.2cm, auto, 3.2cm, auto, 3.2cm),
    column-gutter: 0.4cm,
    align: center + horizon,
    box(width: 100%, stroke: 0.5pt, inset: 7pt)[原始图像],
    [→],
    box(width: 100%, stroke: 0.5pt, inset: 7pt)[方向与频率估计],
    [→],
    box(width: 100%, stroke: 0.5pt, inset: 7pt)[滤波输出],
  ),
  caption: [指纹增强处理流程],
) <fig-pipeline>

=== 评价指标

采用样本质量分数的算术均值作为演示指标，定义见@eq-mean：

$ overline(q) = 1 / N sum_(i=1)^N q_i $ <eq-mean>

其中，$N$ 为样本数，$q_i$ 为第 $i$ 个样本的质量分数。

== 实验汇总

@tab-summary 汇总了 `data/measurements.csv` 中 #samples.len() 条记录的平均质量分数。#when-section("appendix")[附录列出了完整样本记录（@tab-records）和均值计算程序（@code-mean）。]

#figure(
  table(
    columns: (1.5fr, 1fr, 1fr),
    align: center + horizon,
    table.header([处理方案], [样本数量], [平均质量分数]),
    [原始基线], [#samples.len()], [#mean-col(1)],
    [Gabor 滤波], [#samples.len()], [#mean-col(2)],
    [自适应滤波], [#samples.len()], [#mean-col(3)],
  ),
  caption: [各方案质量分数汇总（演示数据）],
) <tab-summary>

= 结#h(1em)论

本示例验证了模板在标题层级、图表公式交叉引用、数据驱动三线表自动续表以及中英文文献著录等方面的规范排版能力。正式写作时请围绕实际研究问题撰写完整结论与展望。

#bibliography("refs.bib")

#acknowledgement[
  感谢指导教师在选题与论文撰写过程中给予的悉心指导，感谢提供帮助的各位老师与同学。
]

#appendix(title: "完整样本记录与均值计算程序")[
  #figure(
    table(
      columns: (1fr, 1fr, 1fr, 1fr, 1.4fr),
      align: center + horizon,
      table.header([样本], [原始分数], [Gabor 分数], [自适应分数], [自适应耗时（ms）]),
      ..samples.flatten(),
    ),
    caption: [完整样本记录（演示数据）],
  ) <tab-records>

  #figure(
    ```python
    import csv
    from statistics import mean

    path = "data/measurements.csv"
    with open(path, encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))

    # 按表中各方案的顺序输出平均质量分数
    for key in ("baseline_score", "gabor_score", "adaptive_score"):
        score = mean(float(row[key]) for row in rows)
        print(f"{key}: {score:.3f}")
    ```,
    caption: [各方案平均质量分数的计算],
  ) <code-mean>
]
