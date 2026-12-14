# =============================================================================
# 7COM1079 Team Research and Development Project - Group 94, Dataset DS144
# Super Mario 64 speedruns (speedrun.com leaderboard, 120 Star category)
#
# Research question: Is there a difference in the mean completion time of
# verified 120 Star Super Mario 64 speedruns played on an original Nintendo 64
# console (N64) compared with runs played on an emulator (EMU)?
#
# H0: mean time (N64) = mean time (EMU)
# H1: mean time (N64) != mean time (EMU)
#
# Packages: tidyverse and base R only.
# Run with:  Rscript Analysis.R > Rscript.log 2>&1
# =============================================================================

library(tidyverse)
options(pillar.sigfig = 5)  # show more digits in printed tables

# ---- 1. Load and prepare the data ------------------------------------------
runs <- read_csv("data_120 Star.csv", show_col_types = FALSE,
                 name_repair = "unique_quiet")

# Keep verified runs on the two platforms being compared; convert time to
# minutes so the plots are easier to read.
runs_120 <- runs %>%
  filter(verified == "Yes", platform %in% c("N64", "EMU")) %>%
  mutate(
    platform     = factor(platform, levels = c("N64", "EMU"),
                          labels = c("N64 console", "Emulator")),
    time_minutes = primary_time_seconds / 60
  )

cat("Number of verified runs per platform:\n")
print(count(runs_120, platform))

# ---- 2. Descriptive statistics ----------------------------------------------
summary_stats <- runs_120 %>%
  group_by(platform) %>%
  summarise(
    n      = n(),
    mean   = mean(time_minutes),
    sd     = sd(time_minutes),
    median = median(time_minutes),
    min    = min(time_minutes),
    max    = max(time_minutes)
  )
cat("\nDescriptive statistics (minutes):\n")
print(summary_stats, width = Inf)

# ---- 3. Main plot: box plot of completion time by platform ------------------
box_plot <- ggplot(runs_120, aes(x = platform, y = time_minutes, fill = platform)) +
  geom_boxplot(width = 0.5, outlier.shape = 21) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 3,
               fill = "white", colour = "black") +
  scale_fill_manual(values = c("N64 console" = "#1b6ca8", "Emulator" = "#e07b39")) +
  scale_y_continuous(limits = c(90, 120), breaks = seq(90, 120, 5)) +
  labs(
    title    = "Completion time of verified 120 Star runs by platform",
    subtitle = "Super Mario 64, speedrun.com leaderboard (white diamond = mean)",
    x        = "Platform",
    y        = "Completion time (minutes)",
    fill     = "Platform"
  ) +
  theme_minimal(base_size = 12)
ggsave("boxplot_time_by_platform.png", box_plot, width = 7, height = 5, dpi = 200)

# ---- 4. Supplementary plot: histograms with normal curve overlay -----------
bin_width <- 1  # one-minute bins

# Normal curve for each platform, scaled to the histogram counts
curve_data <- runs_120 %>%
  group_by(platform) %>%
  summarise(mu = mean(time_minutes), sigma = sd(time_minutes), n = n()) %>%
  crossing(time_minutes = seq(90, 120, by = 0.1)) %>%
  mutate(count = dnorm(time_minutes, mu, sigma) * n * bin_width)

hist_plot <- ggplot(runs_120, aes(x = time_minutes)) +
  geom_histogram(aes(fill = platform), binwidth = bin_width, boundary = 90,
                 colour = "white") +
  geom_line(data = curve_data, aes(y = count), colour = "black", linewidth = 0.8) +
  facet_wrap(~ platform, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = c("N64 console" = "#1b6ca8", "Emulator" = "#e07b39")) +
  scale_x_continuous(limits = c(90, 120), breaks = seq(90, 120, 5)) +
  labs(
    title    = "Distribution of 120 Star completion times by platform",
    subtitle = "Histogram (1-minute bins) with fitted normal curve",
    x        = "Completion time (minutes)",
    y        = "Number of runs (frequency)",
    fill     = "Platform"
  ) +
  theme_minimal(base_size = 12)
ggsave("histogram_time_by_platform.png", hist_plot, width = 7, height = 6, dpi = 200)

# ---- 5. Check normality to choose the test ----------------------------------
cat("\nShapiro-Wilk normality test per platform:\n")
n64_times <- runs_120$time_minutes[runs_120$platform == "N64 console"]
emu_times <- runs_120$time_minutes[runs_120$platform == "Emulator"]
print(shapiro.test(n64_times))
print(shapiro.test(emu_times))

# ---- 6. Hypothesis test -----------------------------------------------------
# The data are not normally distributed (Shapiro-Wilk p < 0.05), so the
# non-parametric Wilcoxon rank-sum (Mann-Whitney U) test is used as the main
# test. Welch's t-test is reported as a check on the difference in means.
cat("\nMain test - Wilcoxon rank-sum test (two-sided):\n")
wilcox_result <- wilcox.test(time_minutes ~ platform, data = runs_120,
                             alternative = "two.sided", exact = FALSE)
print(wilcox_result)

cat("\nSupporting test - Welch two-sample t-test (two-sided):\n")
t_result <- t.test(time_minutes ~ platform, data = runs_120,
                   alternative = "two.sided", var.equal = FALSE)
print(t_result)

cat("\nDecision at alpha = 0.05:",
    ifelse(wilcox_result$p.value < 0.05, "reject H0", "do not reject H0"), "\n")
