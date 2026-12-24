---
title: Parametric tests
description: Choose a test for a population claim and use the critical domain and p-value to explain the decision.
---

# Parametric tests

## The idea

A microphone can record a slightly different sound level each time you repeat a measurement. How large a difference would make you question its calibration? Start by assuming the calibration is correct. A test tells you how unusual the observed difference would be under that assumption. Decide in advance whether you care about a shift in either direction or only an increase or decrease.

## Formulas

The null hypothesis $H_0$ states the value we test. The alternative $H_a$ describes the departure we want to detect. Choose a significance level $\alpha$ before examining the data. It limits the risk of rejecting a true $H_0$ (a type I error). Missing a real departure is a type II error.

Write $n,m$ for sample sizes, $\bar X,\bar Y$ for sample means and $S_X,S_Y$ for sample standard deviations. For one sample use $S$. The population mean and standard deviation are $\mu,\sigma$. A subscript $0$ marks a proposed value.

Every test follows the same five steps:

1. Write $H_0$ and $H_a$. The claim you want to show goes into $H_a$. The equality always stays in $H_0$.
2. Choose the statistic and its distribution under $H_0$.
3. Find the critical domain $C$.
4. Calculate the statistic from the sample.
5. Decide, and say what it means in the words of the task.

**When to use which**

Assume independent observations and, for two samples, independent groups. For paired measurements, analyse the within-pair differences as one sample if the pairs are independent.

| Question and conditions | Statistic under $H_0$ |
| --- | --- |
| One normal mean, known $\sigma$ | $Z_0=(\bar X-\mu_0)\sqrt n/\sigma\sim N(0,1)$ |
| One normal mean, unknown $\sigma$ | $T_0=(\bar X-\mu_0)\sqrt n/S\sim t_{n-1}$ |
| One mean, large sample, unknown finite positive variance | $Z_0=(\bar X-\mu_0)\sqrt n/S\approx N(0,1)$ |
| Equal means, normal groups with equal unknown variances | Pooled $T_0\sim t_{n+m-2}$ |
| Equal means, both samples large with finite positive variances | $Z_0=(\bar X-\bar Y)/\sqrt{S_X^2/n+S_Y^2/m}\approx N(0,1)$ |
| One normal variance | $(n-1)S^2/\sigma_0^2\sim\chi^2_{n-1}$ |
| Equal variances, normal groups | $S_X^2/S_Y^2\sim F_{n-1,m-1}$ |

Two small normal samples and unknown variances need **two tests**. Test the variances with $F$ first. If they can be taken as equal, continue with the pooled $t$ test.

Large-sample rows use the CLT. Heavy skew can make the approximation poor. For small normal samples with unequal variances, use Welch's test for means. Pool only when a common variance is justified.

$$
S_p^2=\frac{(n-1)S_X^2+(m-1)S_Y^2}{n+m-2},\qquad
T_0=\frac{\bar X-\bar Y}{S_p\sqrt{1/n+1/m} }.
$$

The pooled deviation $S_p$ is the square root of the weighted variance. Each group contributes its degrees of freedom as a weight.

The **critical domain** $C$ contains values that lead to rejection. For a standard normal or $t$ statistic, let $q_a$ leave area $a$ on the right. Use $z_a$ or $t_{a,\nu}$ with $\nu$ degrees of freedom as appropriate.

| Direction in $H_a$ | Critical domain $C$ |
| --- | --- |
| Greater | $(q_\alpha,\infty)$ |
| Less | $(-\infty,-q_\alpha)$ |
| Different | $(-\infty,-q_{\alpha/2} )\cup(q_{\alpha/2},\infty)$ |

For $\chi^2$ and $F$, the curve is asymmetric. Write $f_{a;\,k,l}$ for the value that leaves area $a$ on the right. The two-sided domain has two different ends:

$$
C=(0,\,f_{1-\alpha/2;\,n-1,m-1})\cup(f_{\alpha/2;\,n-1,m-1},\,\infty),\qquad f_{1-\alpha/2;\,n-1,m-1}=\frac1{f_{\alpha/2;\,m-1,n-1} }.
$$

The degrees of freedom swap places in the last formula. For "the variance has increased" use only the right end, with the whole $\alpha$ there.

The **p-value** is the probability under $H_0$ of a result at least as extreme in the direction or directions of $H_a$. Reject for $p<\alpha$ using the open domains above. Compare before rounding.

| Direction in $H_a$ | p-value for $z_0$ |
| --- | --- |
| Greater | $1-\Phi(z_0)$ |
| Less | $\Phi(z_0)$ |
| Different | $2(1-\Phi(\lvert z_0\rvert))$ |

## Worked example 1

An acoustic reference has a level of $40$ decibels. A microphone gives $25$ independent normal readings with known $\sigma=5$ decibels and mean $41.8$. At $\alpha=0.05$, is there evidence of a calibration shift?

1. Test $H_0:\mu=40$ against $H_a:\mu\ne40$. A shift in either direction matters.
2. Use $Z_0$ because $\sigma$ is known. The standard error is $5/\sqrt{25}=1$.
3. Each tail gets $0.05/2=0.025$. With $z_{0.025}\approx1.96$, the critical domain is approximately $C=(-\infty,-1.96)\cup(1.96,\infty)$.
4. The observed value is $z_0=(41.8-40)/1=1.80$. It lies outside $C$. The two-sided p-value is $2\Phi(-1.80)\approx0.072$.

**Answer.** We do not reject $H_0$ because these readings give insufficient evidence of a calibration shift.

## Worked example 2

A studio compares two wall coverings in separate, independently selected rooms. The sound reductions in decibels are $18,21,20,23,19,22$ for covering X and $16,19,17,20,18$ for covering Y. Assume normal reductions. Does X reduce sound more on average? Use $\alpha=0.05$.

First the variances:

1. Calculate $n=6$, $m=5$, $\bar x=20.5$, $\bar y=18$, $s_X^2=3.5$ and $s_Y^2=2.5$.
2. Test $H_0:\sigma_X^2=\sigma_Y^2$ against $H_a:\sigma_X^2\ne\sigma_Y^2$ with $f_0=3.5/2.5=1.4$ and $F_{5,4}$.
3. The ends are $f_{0.025;\,5,4}\approx9.364$ and $1/f_{0.025;\,4,5}\approx1/7.388\approx0.135$. Since $0.135<1.4<9.364$, we do not reject $H_0$. The variances can be taken as equal, so pooling is allowed.

Then the means:

4. Larger reductions favour X, so set $H_0:\mu_X=\mu_Y$ and $H_a:\mu_X>\mu_Y$.
5. The whole significance level $0.05$ goes into the right tail.
6. Use the pooled statistic. Its null distribution is $t_{6+5-2}=t_9$.
7. Find $t_{0.05,9}\approx1.833$. The critical domain is approximately $C=(1.833,\infty)$.
8. Pooling gives $s_p^2=(5\cdot3.5+4\cdot2.5)/9=27.5/9$, so $s_p\approx1.748$.
9. The standard error is $\sqrt{(27.5/9)(1/6+1/5)}\approx1.058$. Using the full expression gives $t_0=2.5/\sqrt{(27.5/9)(1/6+1/5)}\approx2.362$.
10. Since $t_0\in C$, reject $H_0$. The right-tail probability $P\{T\ge t_0\}\approx0.021$, where $T\sim t_9$, gives the same decision.

**Answer.** The measurements support a greater mean sound reduction with covering X at the chosen level.

## Worked example 3

A random bit generator should give a $1$ with probability $0.5$. A faulty one gives a $1$ with probability $0.8$. We look at $12$ independent bits and call the generator faulty if there are at least $10$ ones. How likely is each kind of error?

1. Set $H_0:p=0.5$ and $H_a:p=0.8$. The number of ones is $X\sim B(12,p)$, and $C=\{10,11,12\}$.
2. A type I error rejects a true $H_0$. Its probability is

$$
\alpha=P\{X\ge10\mid p=0.5\}=\frac{66+12+1}{2^{12} }=\frac{79}{4096}\approx0.019.
$$

3. A type II error keeps a false $H_0$. Now $p=0.8$ is true and $X$ stays outside $C$, so $\beta=P\{X\le9\mid p=0.8\}\approx0.442$.
4. The **power** $1-\beta\approx0.558$ is the probability of catching a faulty generator.

**Answer.** A good generator is blamed in about $2\%$ of cases, but a faulty one is missed in about $44\%$. More bits would lower both.

## In R

| Task | Command |
| --- | --- |
| One mean, known $\sigma$ | `z.test(x, mu = m0, sigma.x = s)` from `library(BSDA)` |
| One mean, unknown $\sigma$ | `t.test(x, mu = m0)` |
| Two variances | `var.test(x, y)` |
| Two means, equal variances | `t.test(x, y, var.equal = TRUE)` |

These are two-sided. Add `alternative = "greater"` or `alternative = "less"` for one side. Reject $H_0$ when the p-value is below $\alpha$.

The first block prints the observed statistic, the positive cutoff and the two-sided p-value.

```r
alpha <- 0.05
z <- (41.8 - 40) / (5 / sqrt(25))
print(round(c(z, qnorm(1 - alpha/2), 2 * pnorm(-abs(z))), 3))
```

```text
[1] 1.800 1.960 0.072
```

The second starts with the variances: it prints $f_0$, both ends of the domain and the p-value.

```r
x <- c(18, 21, 20, 23, 19, 22)
y <- c(16, 19, 17, 20, 18)
v <- var.test(x, y)
print(round(c(unname(v$statistic), qf(0.025, 5, 4), qf(0.975, 5, 4), v$p.value), 3))
```

```text
[1] 1.400 0.135 9.364 0.767
```

The p-value is above $0.05$, so the pooled test may follow. It prints both means, both variances, degrees of freedom, the statistic, the cutoff and the p-value. The first argument to `t.test` is the group we expect to have the larger mean.

```r
test <- t.test(x, y, alternative = "greater", var.equal = TRUE)
df <- unname(test$parameter)
print(round(c(mean(x), mean(y), var(x), var(y), df,
              unname(test$statistic), qt(0.95, df), test$p.value), 3))
```

```text
[1] 20.500 18.000  3.500  2.500  9.000  2.362  1.833  0.021
```

The last block prints $\alpha$, $\beta$ and the power for the generator.

```r
a <- 1 - pbinom(9, 12, 0.5)
b <- pbinom(9, 12, 0.8)
print(round(c(a, b, 1 - b), 3))
```

```text
[1] 0.019 0.442 0.558
```

## Common mistakes

- Choosing the tail after seeing the means changes the false alarm risk. Use the research question to set $H_a$ first.
- Reading $S$ as a known $\sigma$ ignores estimation uncertainty. Use $t$ for a small normal sample with unknown spread.
- Dropping the factor $\sqrt n$ gives a statistic that is much too small. Divide by the standard error, not by the standard deviation.
- Leaving out `var.equal = TRUE` runs Welch's test in R. Request pooling when the common variance assumption applies.
- Negating an upper $F$ cutoff gives an impossible negative variance ratio. Find the lower quantile directly.
- Declaring equality after a large p-value overstates the evidence. A noisy sample can hide a real difference.

## Check yourself

What changes if we put Y first while testing the same claim?

::: details Answer
The statistic becomes $-2.362$ to three decimals. Use the left tail with `alternative = "less"`. The p-value stays $0.021$ to three decimals.
:::

What if both coverings had been tested in each room?

::: details Answer
The results would be paired. Form one difference per room and check the assumptions for those differences.
:::

Does the microphone p-value give the probability that the calibration is correct?

::: details Answer
No. It describes how often a difference this large or larger in either direction would occur assuming correct calibration.
:::

## Practise this

- [Colloquium tasks: parametric tests (paper and R)](https://seishub.dev/selection.html?quiz=m3-colloquium-tests)
- [Parametric tests](https://seishub.dev/selection.html?quiz=m3-parametric-tests)
