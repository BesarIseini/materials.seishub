---
title: χ², t and F distributions
description: Recognise the distribution of a statistic and find areas and critical values on paper and in R.
---

# χ², t and F distributions

## The idea

A thermometer sometimes reads too high and sometimes too low. If you add its errors, opposite signs can cancel. Squaring each error first gives a measure of how much the readings vary. You can also compare that variation with the spread of another thermometer, or use it to judge how precise an average is. Each calculation leads to a different curve.

## Formulas

**When to use which**

| What are you looking at? | Distribution | Possible values |
| --- | --- | --- |
| A standardised normal reading | Standard normal $N(0,1)$ | Any real number |
| A sum of independent squared standard normals | Chi-square $\chi^2_n$ | Nonnegative |
| A normal sample mean standardised with the sample deviation | Student's $t_{n-1}$ | Any real number |
| A ratio of independent variances from normal samples, each divided by its population variance | Fisher's $F_{n-1,m-1}$ | Positive |

In the table $n$ counts the squared terms or the observations in the first sample, and $m$ counts the observations in the second sample.

The **degrees of freedom** tell you how many independent pieces of information contribute to the spread. First see how the curves are built. Here $n$ and $m$ count degrees of freedom.

1. Take independent $Z_i\sim N(0,1)$. Then $X=\sum_{i=1}^n Z_i^2\sim\chi^2_n$. Its mean is $EX=n$ and its variance is $DX=2n$.
2. Take a fresh $Z\sim N(0,1)$ independent of $X$. Then $T=Z/\sqrt{X/n}\sim t_n$. The denominator varies, so extreme values occur more often than under a standard normal curve.
3. Take $Y\sim\chi^2_m$ independent of $X$. Then $F=(X/n)/(Y/m)\sim F_{n,m}$. Read the numerator's degrees of freedom first. In particular $T^2\sim F_{1,n}$ because $Z^2\sim\chi^2_1$.

For $T\sim t_n$, $ET=0$ when $n>1$ and $DT=n/(n-2)$ when $n>2$. For example, $t_2$ has a mean but no finite variance. The curve is symmetric about zero and approaches $N(0,1)$ as $n$ grows.

**From a sample.** Now let $n$ be the number of independent observations from $N(\mu,\sigma^2)$. Write $\bar X$ for their mean and $S^2=\sum_i(X_i-\bar X)^2/(n-1)$ for their sample variance. Then

$$
\frac{(n-1)S^2}{\sigma^2}\sim\chi^2_{n-1},\qquad
\frac{\bar X-\mu}{S/\sqrt n}\sim t_{n-1}.
$$

The deviations from $\bar X$ sum to zero. Once you know all but one of them, the last is fixed. If instead you square the standardised deviations from the **known** mean $\mu$, their sum has $n$ degrees of freedom. These exact sample results require normality.

**Reading a table.** The subscript $\alpha$ gives the area to the **right**. For instance, $P\{T>t_{\alpha,\nu}\}=\alpha$ for $T\sim t_\nu$. R's quantile functions take the area to the **left** by default. A probability question gives the point and asks for area. A critical value question goes backwards.

::: tip Missing row
Use the printed $t$ row if available. If it is missing and $\nu>30$, the course allows the standard normal approximation. For $\chi^2$ you can interpolate between nearby rows. For an upper $F$ cutoff the course uses the next smaller printed degrees of freedom when needed. In R use the actual degrees of freedom.
:::

## Worked example 1

A thermometer has independent normal errors with variance $4$. In a batch of $15$ readings, how likely is a sample variance above $6$? Find the mean and variance of the chi-square variable you use.

1. Set $X=14S^2/4$. Since we estimated the average error, $X\sim\chi^2_{14}$.
2. The curve has mean $EX=14$ and variance $DX=2\cdot14=28$. These describe $X$, the scaled variance.
3. Multiply the threshold by the same factor. The event becomes $X>14\cdot6/4=21$.
4. A left-tail lookup includes all smaller values. Take its complement to get $P\{X>21\}=1-P\{X\le21\}$.

**Answer.** The probability that the sample variance exceeds $6$ is approximately $0.102$.

## Worked example 2

A report marks off a central area of $0.95$ on three curves. Find the positive cutoffs on the standard normal and $t_{14}$ curves and both endpoints on the $\chi^2_{14}$ curve.

1. The outside area is $1-0.95=0.05$. Split it equally to leave $\alpha=0.025$ in each tail.
2. For the standard normal curve, look for $\Phi(z)=0.975$. The table gives $z_{0.025}\approx1.96$.
3. In the $t$ table use row $14$ and column $0.025$. This gives $t_{0.025,14}\approx2.145$. Symmetry gives the negative endpoints for both curves.
4. The chi-square curve is asymmetric. At the lower endpoint the area on the **right** is $0.975$. Read $\chi^2_{0.975,14}\approx5.629$ and $\chi^2_{0.025,14}\approx26.119$.

**Answer.** The positive cutoffs are $1.96$ and $2.145$, while the central chi-square interval runs from about $5.629$ to $26.119$.

## Worked example 3

On a $t_{11}$ curve, shade everything outside $-1.7$ and $1.7$. Find the mean, variance, unshaded area and total shaded area.

![The t curve with 11 degrees of freedom, with both tails beyond −1.7 and 1.7 shaded](/m3/t-tails.svg)

1. Both moments exist. We get $ET=0$ and $DT=11/9\approx1.222$.
2. Let $A=P\{T<1.7\}\approx0.941$. The area below $-1.7$ is $1-A$ by symmetry.
3. The middle has area $P\{\lvert T\rvert<1.7\}=A-(1-A)=2A-1$. The two tails together have area $2(1-A)$. Use the unrounded $A$ in both.

**Answer.** The middle covers about $0.883$ and the shaded tails together cover about $0.117$.

## Worked example 4

An $F_{7,12}$ curve has a marker with area $0.05$ to its left. Find the marker using a table that gives only upper cutoffs.

1. If $F=(X/7)/(Y/12)$, then $1/F=(Y/12)/(X/7)\sim F_{12,7}$.
2. For a positive marker $b$, $F<b$ means $1/F>1/b$. The lower tail becomes an upper tail.
3. Look up $f_{0.05;12,7}\approx3.575$. Take the reciprocal using the full value in R.

$$
f_{1-\alpha;n,m}=\frac{1}{f_{\alpha;m,n} }.
$$

**Answer.** The lower marker is $f_{0.95;7,12}\approx0.280$.

## In R

| Task | Command |
| --- | --- |
| Left area up to $x$ | `pnorm(x)`, `pt(x, v)`, `pchisq(x, v)`, `pf(x, n, m)` |
| Right area beyond $x$ | Add `lower.tail = FALSE` |
| Right-tail cutoffs | `qnorm(1-a)`, `qt(1-a, v)`, `qchisq(1-a, v)`, `qf(1-a, n, m)` |
| Lower chi-square cutoff with area $a$ on the left | `qchisq(a, v)` |

For the thermometer, print the mean, variance, threshold and upper area.

```r
v <- 15 - 1
x <- v * 6 / 4
print(round(c(v, 2*v, x, pchisq(x, v, lower.tail = FALSE)), 3))
```

```text
[1] 14.000 28.000 21.000  0.102
```

For the three curves, print the normal and Student cutoffs followed by the two chi-square endpoints.

```r
a <- .025
v <- 14
print(round(c(qnorm(1-a), qt(1-a, v), qchisq(a, v),
              qchisq(1-a, v)), 3))
```

```text
[1]  1.960  2.145  5.629 26.119
```

For the shaded graph, print the variance, left area, middle area and both tails together.

```r
v <- 11
b <- 1.7
print(round(c(v/(v-2), pt(b, v), 2*pt(b, v)-1,
              2*pt(b, v, lower.tail = FALSE)), 3))
```

```text
[1] 1.222 0.941 0.883 0.117
```

For the marker, compare the reciprocal with a direct lower lookup. The last value is the upper cutoff in the original order.

```r
upper <- qf(.95, 12, 7)
print(round(c(upper, 1/upper, qf(.05, 7, 12), qf(.95, 7, 12)), 3))
```

```text
[1] 3.575 0.280 0.280 2.913
```

## Common mistakes

- Squaring the sum introduces cross terms. Square each standard normal before adding.
- Using $n$ after centring at the sample mean ignores a constraint. Use $n-1$.
- Entering $\alpha$ directly in `qt` finds the lower endpoint. Enter $1-\alpha$ for the upper one.
- Negating an upper chi-square cutoff leaves the range of the variable. Look up the lower cutoff separately.
- Taking a reciprocal without swapping the degrees of freedom uses the wrong curve. Reverse their order first.

## Check yourself

An independent normal sample contains $18$ readings. Which distribution describes $(\bar X-\mu)\sqrt{18}/S$?

::: details Answer
It has the $t_{17}$ distribution. Estimating the mean leaves $17$ degrees of freedom for the sample variance.
:::

Each shaded tail covers $0.04$. How much lies between them?

::: details Answer
The tails cover $2\cdot0.04=0.08$, leaving $0.92$ in the middle.
:::

A standard normal variable is divided by the square root of a scaled chi-square variable built from that same normal reading. Can you use the Student construction?

::: details Answer
No. The numerator and the chi-square variable must be independent. Reusing the reading breaks that assumption.
:::

## Practise this

- [χ², t and F distributions](https://seishub.dev/selection.html?quiz=m3-chi-t-f)
