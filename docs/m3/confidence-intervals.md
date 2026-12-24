---
title: Confidence intervals
description: Choose an interval for a mean, variance or proportion, plan the sample size and connect the result to a test.
---

# Confidence intervals

## The idea

Two samples from the same machine rarely give the same average. A confidence interval shows how much uncertainty remains about the machine's true mean. Imagine taking fresh samples and drawing a new interval each time. Some intervals miss the true mean. The confidence level describes how often the method succeeds in the long run.

## Formulas

For a $95\%$ procedure, about $95\%$ of the intervals cover the fixed population parameter $\theta$ over many repetitions. The endpoints change with the sample. The percentage describes coverage of $\theta$, not the share of readings between the endpoints. A symmetric mean interval always contains $\bar x$.

For a point estimator $\hat\theta$, **unbiased** means $E\hat\theta=\theta$. **Consistent** means $\hat\theta$ converges in probability to $\theta$ as $n$ grows. Coverage describes the interval procedure.

**When to use which**

Take $n$ independent observations from the same population. Write $\bar x$ for their mean, $s$ for their sample standard deviation and $\sigma$ for the population standard deviation. At confidence $1-\alpha$, write $z=z_{\alpha/2}$ and $\nu=n-1$. Each cutoff leaves its stated area on the right.

| Confidence | $90\%$ | $95\%$ | $96\%$ | $98\%$ | $99\%$ |
| --- | --- | --- | --- | --- | --- |
| $z_{\alpha/2}$ | $1.645$ | $1.960$ | $2.054$ | $2.326$ | $2.576$ |

| Target and conditions | Interval |
| --- | --- |
| Normal mean, known $\sigma$ | $\bar x\pm z\sigma/\sqrt n$ |
| Normal mean, unknown $\sigma$ | $\bar x\pm t_{\alpha/2,\nu}s/\sqrt n$ |
| Mean, large sample and finite variance | $\bar x\pm zs/\sqrt n$ approximately |
| Proportion, many successes and failures | $\hat p\pm z\sqrt{\hat p(1-\hat p)/n}$ approximately |
| Normal variance | Use the two chi-square cutoffs below |

For $\sigma^2$, put the larger cutoff under the lower endpoint.

$$
\left(\frac{\nu s^2}{\chi^2_{\alpha/2,\nu} },\quad
\frac{\nu s^2}{\chi^2_{1-\alpha/2,\nu} }\right).
$$

Use $t$ for an exact normal mean interval with unknown spread. Some course solutions use the large-sample $z$ approximation even for normal data. For a pooled list of percentage readings from the same population, combine the observations and estimate their **mean**. For a count of successes $k$ in $n$ trials, estimate the **proportion** $\hat p=k/n$.

**Precision.** For a symmetric interval $(L,U)$ the margin is $e=(U-L)/2$. Higher confidence makes it wider on the same data. For a target margin, plan the sample size using

$$
n\ge(z\sigma/e)^2\quad\text{for a mean},\qquad
n\ge z^2p_*(1-p_*)/e^2\quad\text{for a proportion}.
$$

Use a pilot proportion $p_*$ for planning. Without one, $p_*=0.5$ gives the largest product, $0.25$. Round up. For strictly smaller width, the sample size must strictly exceed the bound.

**Tests.** A matching two-sided test rejects $H_0:\theta=\theta_0$ at level $\alpha$ when $\theta_0$ lies outside the $1-\alpha$ interval. For example, the two-sided large-sample mean test rejects for $\lvert z_0\rvert>z_{\alpha/2}$. Use the test level stated in the question, even if it differs from the interval’s $\alpha$. For a mean, divide $\bar x-\mu_0$ by its standard error. For $H_a:\mu<\mu_0$ use $C=(-\infty,-q_\alpha)$ and for $H_a:\mu>\mu_0$ use $C=(q_\alpha,\infty)$, with $q$ from the appropriate $z$ or $t$ curve.

## Worked example 1

A sensor gives independent normal readings with known $\sigma=3$. The readings are $32,33,28,31,34,29,30,32,33$. Find a $95\%$ mean interval. Is the mean above $29.5$ at level $0.05$?

1. Calculate $\bar x=282/9$ and standard error $3/\sqrt9=1$.
2. The interval uses $z_{0.025}\approx1.96$, giving $(29.373,33.293)$.
3. Test $H_0:\mu=29.5$ against $H_a:\mu>29.5$. We get $z_0\approx1.833>z_{0.05}\approx1.645$.

**Answer.** The one-sided test supports a mean above $29.5$ even though the two-sided interval includes it.

## Worked example 2

Two independent groups use different keyboards. Their correct entries per minute are $19,22,21,25,23,20,24,22$ for X and $17,21,18,20,19,18,20$ for Y. Assume normal readings with equal unknown variances. Find a $99\%$ interval for X and test whether X has a higher mean at $0.05$.

1. For X, $\bar x=22$, $s_X=2$. Use X alone for its interval. With $t_{0.005,7}\approx3.499$ we get $22\pm t_{0.005,7}2/\sqrt8$, or $(19.525,24.475)$. In repeated sampling, $99\%$ of intervals built this way would cover $\mu_X$.
2. For Y, $\bar y=19$ and $s_Y^2=2$. Test $H_0:\mu_X=\mu_Y$ against $H_a:\mu_X>\mu_Y$.
3. Pool the variances. With $13$ degrees of freedom, $S_p=\sqrt{(7\cdot4+6\cdot2)/13}\approx1.754$.
4. Calculate $t_0=(22-19)/(S_p\sqrt{1/8+1/7})\approx3.305$. This exceeds $t_{0.05,13}\approx1.771$.

**Answer.** The interval estimates the mean for X alone, and the comparison supports a higher mean for X.

## Worked example 3

Two independent cutters produce normal length errors. X gives $42,45,41,43,46,44,43,40,43$ and Y gives $39,48,41,44,50,40,43$. Find a $99\%$ variance interval for X. Test each claim below at $0.05$.

1. For X, $s_X^2=3.5$ and $\nu s_X^2=8\cdot3.5=28$. Divide by the chi-square cutoffs $21.955$ and $1.344$, keeping full precision. The interval is $(1.275,20.827)$.
2. Is the variance above $2$? Test $H_0:\sigma_X^2=2$ against $H_a:\sigma_X^2>2$. Since $\chi_0^2=28/2=14<15.507$, do not reject.
3. Is X less variable than Y? Test equal variances against $\sigma_X^2<\sigma_Y^2$. With $s_Y^2\approx16.9524$, $f_0=s_X^2/s_Y^2\approx0.2065$. This lies in $C\approx(0,0.279)$ for $F_{8,6}$.

**Answer.** X shows less variation than Y, while its own data give insufficient evidence that its variance exceeds $2$.

## Worked example 4

Normal readings $12,14,16,18,20$ occur $4,12,20,10,4$ times in batch X. An independent normal batch Y has $45$ readings, mean $14.4$ and variance $16$. Use the large-sample method for means.

1. Expand the frequencies. For X, $n=50$, $\bar x=796/50=15.92$ and $s_X^2=215.68/49$. The approximate $95\%$ mean interval is $(15.338,16.502)$.
2. Test equal variances against unequal ones at $0.05$. The ratio $16/s_X^2\approx3.635$ exceeds the upper of the $F_{44,49}$ cutoffs $0.556,1.783$. Reject equality.
3. Test equal means against $\mu_Y<\mu_X$ at $0.05$. Use separate variances. We get $z_0=(14.4-15.92)/\sqrt{16/45+s_X^2/50}\approx-2.282<-1.645$.

**Answer.** The batches differ in variance and the evidence supports a lower mean for Y.

## Worked example 5

Of $225$ independent visits, $54$ used a shortcut. Estimate its use with $95\%$ confidence and plan a survey with total width at most $0.06$. Test a claimed share of $0.19$.

1. The observed share is $0.24$. There are $54$ successes and $171$ failures. The interval uses $\hat p$ in its standard error. Calculate $0.24\pm z_{0.025}\sqrt{0.24\cdot0.76/225}$ to get $(0.1842,0.2958)$.
2. Use $e=0.06/2=0.03$. The pilot gives $n\ge778.536$ approximately, so take $779$. Without pilot information take $1068$.
3. For a test, also check that $np_0$ and $n(1-p_0)$ are large. Test $H_0:p=0.19$ against $H_a:p\ne0.19$. The test uses the **null** share. Thus $z_0=(0.24-0.19)/\sqrt{0.19\cdot0.81/225}\approx1.912$. At $0.05$ this falls between $-1.96$ and $1.96$.
4. Against $p>0.19$, compare with $1.645$ at $0.05$ and $2.326$ at $0.01$.

**Answer.** The two-sided test does not reject, while the upper-tail test rejects at $0.05$ only.

## In R

| Task | Command |
| --- | --- |
| Mean and variance | `mean(x)`, `var(x)` |
| Cutoffs for a $95\%$ mean interval | `qnorm(.975)`, `qt(.975, v)` |
| Normal mean, unknown spread | `t.test(x, conf.level = .99)$conf.int` |
| Variance cutoffs | `qchisq(c(.995, .005), v)` |
| Compare variances | `var.test(x, y, alternative = "less")` |

In a frequency table with values $x_i$ and counts $n_i$, use `rep(values, counts)` for either a $t$ or a large-sample interval. For the sensor, print the mean, standard error, endpoints, statistic and one-sided cutoff.

```r
x <- c(32, 33, 28, 31, 34, 29, 30, 32, 33)
se <- 3/sqrt(length(x))
ci <- mean(x) + c(-1, 1)*qnorm(.975)*se
print(round(c(mean(x), se, ci, (mean(x)-29.5)/se, qnorm(.95)), 3))
```

```text
[1] 31.333  1.000 29.373 33.293  1.833  1.645
```

For the keyboards, also test X against a fixed mean of $23.5$. The last line compares the keyboards.

```r
x <- c(19, 22, 21, 25, 23, 20, 24, 22)
y <- c(17, 21, 18, 20, 19, 18, 20)
one <- t.test(x, mu = 23.5, conf.level = .99)
two <- t.test(x, y, alternative = "greater", var.equal = TRUE)
print(round(c(mean(x), sd(x), one$conf.int, unname(one$statistic)), 3))
print(round(c(mean(y), var(y), unname(two$statistic), two$p.value), 4))
```

```text
[1] 22.000  2.000 19.525 24.475 -2.121
[1] 19.0000  2.0000  3.3045  0.0028
```

For the cutters, print both tests alongside the estimates.

```r
x <- c(42, 45, 41, 43, 46, 44, 43, 40, 43)
y <- c(39, 48, 41, 44, 50, 40, 43)
v <- length(x)-1
a <- v*var(x)
bounds <- a/qchisq(c(.995, .005), v)
f <- var.test(x, y, alternative = "less")
print(round(c(var(x), bounds, a/2, qchisq(.95, v)), 3))
print(round(c(var(y), unname(f$statistic), f$p.value), 4))
```

```text
[1]  3.500  1.275 20.827 14.000 15.507
[1] 16.9524  0.2065  0.0223
```

For the batches, expand counts with `rep` before computing the statistics.

```r
x <- rep(c(12, 14, 16, 18, 20), c(4, 12, 20, 10, 4))
n <- length(x)
ci <- mean(x) + c(-1, 1)*qnorm(.975)*sd(x)/sqrt(n)
z <- (14.4-mean(x))/sqrt(16/45 + var(x)/n)
print(round(c(n, mean(x), var(x), ci, 16/var(x),
              qf(c(.025, .975), 44, n-1), z), 3))
```

```text
[1] 50.000 15.920  4.402 15.338 16.502  3.635  0.556  1.783 -2.282
```

For the visits, print both sample size bounds before rounding up.

```r
p <- 54/225
ci <- p + c(-1, 1)*qnorm(.975)*sqrt(p*(1-p)/225)
z <- (p-.19)/sqrt(.19*.81/225)
need <- qnorm(.975)^2*c(p*(1-p), .25)/.03^2
print(round(c(p, ci, z, qnorm(.99), need), 4))
print(ceiling(need))
```

```text
[1]    0.2400    0.1842    0.2958    1.9118    2.3263  778.5357 1067.0719
[1]  779 1068
```

**Simulation task.** Independent attempts succeed with probability $0.2$. Count attempts through the first success. R counts failures, so add one. The counts are not normal, but the sample is large, so `t.test` gives a good approximate interval.

```r
set.seed(624)
g <- rgeom(180, prob = .2) + 1
print(summary(g))
hist(g, breaks = seq(.5, max(g)+.5, 1))
fit <- t.test(g, mu = 6)
print(round(c(fit$conf.int, fit$p.value), 4))
```

```text
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
  1.000   2.000   4.000   5.639   7.000  34.000 
[1] 4.8650 6.4128 0.3584
```

The interval covers the theoretical $EX=1/0.2=5$. The two-sided test of $6$ gives $p\approx0.3584$, so do not reject at $0.05$.

## Common mistakes

- Treating total width as the margin undersizes the sample. Halve the width first.
- Using $s$ for a variance loses the square. Use $s^2$.
- Applying the interval shortcut to the proportion test overlooks different standard errors. Calculate the test separately.
- Rounding a cutoff early can change the required integer. Keep full precision in R.

## Check yourself

A large-sample $95\%$ interval has centre $16$, lower end $14$ and $n=81$. Recover the upper end and $s$.

::: details Answer
$U=2\bar x-L=18$. Conversely $\bar x=(L+U)/2$. The margin gives $s=2\sqrt{81}/z_{0.025}\approx9.184$.
:::

Does the keyboard mean for X differ from $23.5$ at $0.01$? Is it lower at $0.05$?

::: details Answer
The statistic is $t_0=(22-23.5)\sqrt8/2$. The $99\%$ interval contains $23.5$, so the two-sided test does not reject. The left-sided test rejects because $t_0\approx-2.121<-1.895$.
:::

Independent runs stop at the second success. The trial counts $2,3,4,5,6$ have frequencies $15,14,11,6,4$. Estimate the success probability. Is the mean below $3.8$ at $0.05$?

::: details Answer
For $r$ successes per run the negative binomial likelihood is proportional to $p^{nr}(1-p)^{\sum x_i-nr}$. Its maximum gives $\hat p=r/\bar x=100/170\approx0.5882$. Expanding the counts gives $\bar x=3.4$, $s\approx1.262$. The large-sample $95\%$ interval is $(3.050,3.750)$. Reject $H_0:\mu=3.8$ in favour of a smaller mean since $z_0=(3.4-3.8)\sqrt{50}/s\approx-2.242<-1.645$.
:::

## Practise this

- [Colloquium 2, January 2025 · Group 1](https://seishub.dev/selection.html?quiz=m3-past-kol2-2025-01-g1)
- [Colloquium 2, January 2025 · Group 2](https://seishub.dev/selection.html?quiz=m3-past-kol2-2025-01-g2)
