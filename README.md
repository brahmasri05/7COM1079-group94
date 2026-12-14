<div align="center">

# Platform and Performance in Super Mario 64 Speedruns

### Do 120 Star runs take longer on an emulator than on an original N64 console?

**7COM1079 Team Research and Development Project · Group 94 · Dataset DS144**
University of Hertfordshire, 2026

![R](https://img.shields.io/badge/R-4.3-276DC3?logo=r&logoColor=white)
![tidyverse](https://img.shields.io/badge/tidyverse-base%20R%20only-1A162D)
![Dataset](https://img.shields.io/badge/dataset-DS144-E07B39)
![Test](https://img.shields.io/badge/test-Wilcoxon%20rank--sum-1B6CA8)

</div>

---

## Contents

1. [At a glance](#at-a-glance)
2. [The team](#the-team)
3. [Background](#background)
4. [Research question and hypotheses](#research-question-and-hypotheses)
5. [The data set](#the-data-set)
6. [Method](#method)
7. [Results](#results)
8. [What the results mean](#what-the-results-mean)
9. [Repository files](#repository-files)
10. [How to run the analysis](#how-to-run-the-analysis)
11. [References](#references)

---

## At a glance

| | |
|---|---|
| **Question** | Is mean completion time different on an N64 console and on an emulator? |
| **Data** | 423 verified 120 Star runs from speedrun.com (308 N64, 115 emulator) |
| **Test** | Wilcoxon rank-sum test, checked with Welch's t-test |
| **Result** | Emulator runs were **about 2.8 minutes slower** on average (p < 0.001) |
| **Decision** | **Reject the null hypothesis** |

---

## The team

All three members contributed equally, about one third each.

| Member | Student ID | What they did |
|---|---|---|
| **Brahmasri Kathi** | 25037299 | Chose and prepared the data set · wrote the introduction, research question and hypotheses · compiled the reference list · proofread the report · set up the GitHub repository |
| **V. Kandaswamy Murali** | 24176800 | Wrote the R script · made the box plot and histograms · ran the normality checks and hypothesis tests · added the `.gitignore` |
| **Kandula Nithin** | 24179262 | Reviewed the literature · interpreted the results · wrote the conclusions, limitations and group evaluation · saved the R output and figures |

Each member made two commits to this repository. All three reviewed the final report together.

---

## Background

**Speedrunning** means finishing a video game as fast as possible. Players submit their best times to leaderboards on [speedrun.com](https://www.speedrun.com/sm64), where runs from different platforms are ranked together.

Some players use the **original Nintendo 64 console**. Others use an **emulator**, software that runs the game on a PC. Emulators can add a small delay between pressing a button and seeing the result, and research shows that this kind of delay makes players perform worse. If one platform is linked to faster times, a single shared leaderboard may not be a fair comparison.

---

## Research question and hypotheses

> **Research question**
> Is there a difference in the mean completion time of verified 120 Star Super Mario 64 speedruns between runs played on an original N64 console and runs played on an emulator?

| | Hypothesis |
|---|---|
| **H0 (null)** | There is **no difference** in mean completion time between N64 and emulator runs. |
| **H1 (alternative)** | There **is a difference** in mean completion time between N64 and emulator runs. |

The test is **two-tailed**, because we did not assume in advance which platform would be faster. The significance level is **α = 0.05**.

---

## The data set

The data come from the **Super Mario 64 Speedruns** data set on Kaggle (mcpenguin), which was collected from the speedrun.com API.

- **Full data set:** five CSV files, one per category (0, 1, 16, 70 and 120 Star), each with up to about 500 leaderboard runs.
- **File used:** `data_120 Star.csv`, the 120 Star category, where the player collects every star in the game.
- **Filtering:** kept only **verified** runs on the **N64** and **emulator** platforms. Unverified and Virtual Console runs were removed so the two groups are clearly defined.

| Variable | Description |
|---|---|
| `place` | Position on the leaderboard |
| `submitted_date` | When the run was submitted |
| `primary_time_seconds` | Completion time in seconds (converted to minutes for the analysis) |
| `player_name`, `player_country` | Who played the run and where they are from |
| `platform` | `N64` (console), `EMU` (emulator) or `VC` (Virtual Console) |
| `verified` | Whether moderators have checked the run |

---

## Method

1. **Prepare the data.** Filter to verified N64 and emulator runs and convert times from seconds to minutes.
2. **Visualise.** Draw a **box plot** to compare the two platforms side by side, and **histograms with a fitted normal curve** to see the shape of each group.
3. **Check the assumptions.** Run the **Shapiro–Wilk test** on each group. Neither group was normally distributed (N64 p = 0.001; emulator p < 0.001).
4. **Test the hypotheses.** Because the data are not normal, use the **Wilcoxon rank-sum test**, which does not assume normality. Run **Welch's t-test** as well, to check the difference in means.

All code uses **tidyverse and base R only**, as the module requires.

---

## Results

> [!IMPORTANT]
> **The null hypothesis is rejected.** Verified emulator runs were on average **2.81 minutes (about 2.7%) slower** than N64 console runs.

### Summary statistics (minutes)

| Platform | Runs | Mean | SD | Median | Fastest | Slowest |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| N64 console | 308 | **105.91** | 4.77 | 105.74 | 95.23 | 115.32 |
| Emulator | 115 | **108.73** | 4.64 | 108.85 | 97.63 | 115.48 |

### Test results

| Test | Statistic | p-value | Meaning |
|---|---|---|---|
| Wilcoxon rank-sum (main test) | W = 11954 | **2.68 × 10⁻⁷** | The two platforms differ significantly |
| Welch's t-test (check) | t = −5.50, df = 209.65 | 1.09 × 10⁻⁷ | Agrees; 95% CI for the difference is 1.81 to 3.82 minutes |

### Figure 1: Completion time by platform

<p align="center">
  <img src="boxplot_time_by_platform.png" alt="Box plot of 120 Star completion times: the emulator box sits higher than the N64 box" width="650">
</p>

The whole emulator box sits higher than the N64 box, so emulator runs tend to be slower. The white diamonds mark each group's mean.

### Figure 2: Distribution of completion times

<p align="center">
  <img src="histogram_time_by_platform.png" alt="Histograms of completion times for N64 and emulator runs, each with a fitted normal curve" width="650">
</p>

Neither histogram follows its normal curve closely, which is why the Wilcoxon test was chosen. Both stop at about 115.5 minutes because the leaderboard only lists the top 500 runs.

---

## What the results mean

- **Platform matters.** On this leaderboard, completion times differ between N64 and emulator runs, so a single combined ranking may not compare players on equal terms.
- **Association, not cause.** The gap fits research showing that input delay hurts performance. But it could also reflect *who* chooses each platform: for example, the most dedicated runners may prefer original hardware.

> [!NOTE]
> **Limitations.** This is an observational study of one category's top 500 runs, which cuts off the slower end of each distribution, and player skill is not controlled. Future work could compare the same players across platforms, include submission date, and repeat the analysis for other categories.

---

## Repository files

| File | What it is |
|---|---|
| `data_120 Star.csv` | The data set file used (120 Star category) |
| `Analysis.R` | R code for data preparation, plots and statistical tests |
| `Rscript.log` | Output from running `Analysis.R`, including the test results |
| `boxplot_time_by_platform.png` | Figure 1: box plot of completion time by platform |
| `histogram_time_by_platform.png` | Figure 2: histograms with fitted normal curves |
| `Group94_DS144_Final_report.docx` | The final group report |
| `CONTRIBUTIONS.md` | Summary of each member's contribution |
| `.gitignore` | Stops RStudio and macOS temporary files being committed |

---

## How to run the analysis

**In RStudio,** open this folder and run in the Console:

```r
install.packages("tidyverse")   # only needed once
source("Analysis.R")
```

**From a terminal:**

```bash
Rscript Analysis.R > Rscript.log 2>&1
```

Both ways recreate the two figures and print the test results.

---

## References

- Erdil, E. and Sevilla, J. (2023) 'Power law trends in speedrunning and machine learning', *arXiv preprint*, arXiv:2304.10004.
- Halbhuber, D., Schauhuber, P., Schwind, V. and Henze, N. (2023) 'The effects of latency and in-game perspective on player performance and game experience', *Proceedings of the ACM on Human-Computer Interaction*, 7(CHI PLAY), Article 424.
- Hemmingsen, M. (2021) 'Code is law: subversion and collective knowledge in the ethos of video game speedrunning', *Sport, Ethics and Philosophy*, 15(3), pp. 435–460.
- mcpenguin (no date) *Super Mario 64 speedruns* [Data set]. Kaggle.
- Scully-Blaker, R. (2014) 'A practiced practice: speedrunning through space with de Certeau and Virilio', *Game Studies*, 14(1).
- Wickham, H. et al. (2019) 'Welcome to the tidyverse', *Journal of Open Source Software*, 4(43), p. 1686.

<div align="center">
<sub>Group 94 · 7COM1079 · University of Hertfordshire</sub>
</div>
