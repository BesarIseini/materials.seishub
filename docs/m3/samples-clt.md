---
title: Samples and the central limit theorem
description: Learn how to choose between a sum and a mean and find probabilities for each.
---

# Samples and the central limit theorem

## The idea

Imagine measuring the same signal several times and reporting the average. Repeat the experiment tomorrow and you will probably get a different average. Some readings will run high and others low, so the average tends to vary less than a single reading. The central limit theorem tells us why a bell curve can describe those averages even when individual readings look quite different. It also helps with totals, where the spread grows as we add more readings.

## Formulas

A random sample $X_1,\dots,X_n$ consists of $n$ independent observations with the same distribution as $X$. Write $EX=\mu$ for the population mean and $DX=\sigma^2$ for the population variance. The standard deviation is $\sigma$. In $N(\mu,\sigma^2)$ the second entry is the variance.

The total is $S=\sum_{i=1}^n X_i$. The sample mean is $\bar X=S/n$. Independence lets us add variances. Dividing a random variable by $n$ divides its variance by $n^2$. This gives

$$
ES=n\mu,\qquad DS=n\sigma^2,\qquad
E\bar X=\mu,\qquad D\bar X=\frac{\sigma^2}{n}.
$$

**When to use which**

| What does the question measure? | Variable | Standard deviation |
| --- | --- | --- |
| One reading | $X$ | $\sigma$ |
| A total over the sample | $S$ | $\sigma\sqrt n$ |
| An average per reading | $\bar X$ | $\sigma/\sqrt n$ |

The standard deviation of the mean is its **standard error**. To find a probability, choose a row. Call its variable $Y$ and the cutoff $a$. Count how many standard deviations the cutoff lies above the mean.

$$
z=\frac{a-EY}{\sqrt{DY} },\qquad \Phi(z)=P\{Z\le z\},\qquad Z\sim N(0,1).
$$

For normal observations the sum and mean are exactly normal. Otherwise the central limit theorem (CLT) gives $P\{Y\le a\}\approx\Phi(z)$ for the sum or mean when $n$ is large and $0<DX<\infty$. Strong skewness can require a much larger sample. For a small sample from a very skewed population, use the exact distribution if available. The CLT says nothing about the shape of a single reading.

**Which area is it?** Write the event down first, then read the row.

| Event | Probability |
| --- | --- |
| At most, enough, below $a$ | $\Phi(z)$ |
| At least, more than $a$ | $1-\Phi(z)$ |
| Between $a$ and $b$ | $\Phi(z_b)-\Phi(z_a)$ |
| $\bar X$ differs from $\mu$ by less than $\varepsilon$ | $2\Phi\left(\varepsilon\sqrt n/\sigma\right)-1$ |

A table with only positive values is enough, because $\Phi(-z)=1-\Phi(z)$.

A **binomial** variable is a sum of $n$ independent $0$ and $1$ values, so the same idea works. This case is the de Moivre–Laplace theorem. With $q=1-p$,

$$
X\sim B(n,p)\quad\Rightarrow\quad X\approx N(np,npq),\qquad P\{X\le k\}\approx\Phi\left(\frac{k-np}{\sqrt{npq} }\right).
$$

For example, $X\sim B(400,0.1)$ has $np=40$ and $\sqrt{npq}=6$, so $P\{X\le46\}\approx\Phi(1.00)\approx0.841$.

If the population variance is unknown, the sample variance describes the spread of the readings. In this formula $S^2$ is the conventional symbol for sample variance. It does **not** mean the square of the total above.

$$
S^2=\frac{1}{n-1}\sum_{i=1}^n(X_i-\bar X)^2,\qquad n>1.
$$

Dividing by $n-1$ makes it unbiased, which means $ES^2=\sigma^2$. R's `var()` uses this version.

## Worked example 1

A sensor gives independent readings from $N(12,6^2)$ in millivolts. An alarm sounds if the mean of $16$ readings falls below $10.5$ millivolts. How likely is an alarm?

1. The alarm uses $\bar X$. Its mean is $12$ and its variance is $6^2/16=2.25$.
2. The standard error is $6/\sqrt{16}=1.5$. The cutoff lies below the mean, so expect a negative sign.
3. Calculate $z=(10.5-12)/1.5=-1.00$. The alarm event is the left tail. Since the readings are normal, $P\{\bar X<10.5\}=\Phi(-1.00)$ exactly.

**Answer.** The probability of an alarm is $0.159$ to three decimals.

## Worked example 2

A drawing program moves a pen along a line. Each independent command changes its position by $-2$, $1$ or $4$ pixels with probabilities $0.2$, $0.5$ and $0.3$, respectively. Starting at the origin, what is the approximate probability that the pen ends between positions $162$ and $225$ inclusive after $144$ commands? Use the CLT directly at the stated endpoints.

1. Let $X_i$ be the signed movement on command $i$. The final position is the sum $S$. A backward move contributes a negative amount to the mean.
2. Weight each movement by its probability. This gives $EX_i=(-2)(0.2)+1(0.5)+4(0.3)=1.3$.
3. Square each movement before weighting to get $E(X_i^2)=(-2)^2(0.2)+1^2(0.5)+4^2(0.3)=6.1$. Thus $DX_i=6.1-1.3^2=4.41$.
4. The commands have the same bounded distribution. With this many independent moves we use $S\approx N(187.2,635.04)$, since $ES=144(1.3)=187.2$ and $DS=144(4.41)=635.04$.
5. The standard deviation is $\sqrt{635.04}=25.2$. The endpoints give $(162-187.2)/25.2=-1.00$ and $(225-187.2)/25.2=1.50$.
6. The area to the left of the upper endpoint includes positions below the interval. Subtract that extra area to get $P\{162\le S\le225\}\approx\Phi(1.50)-\Phi(-1.00)$.

**Answer.** The CLT gives a probability of about $0.775$ that the pen finishes inside the interval.

::: tip How good is the approximation?
The exact probability is $0.796$. The pen can only stop at every third position, and a smooth curve cuts off part of the two end positions. A continuity correction would repair most of this. The course does not use one, so standardise the endpoints as they are given.
:::

![A standard normal curve with the area between −1.00 and 1.50 shaded](/m3/clt-area.svg)

## Worked example 3

One measurement of a delay has variance $4$ (in square milliseconds). How many independent measurements are needed so that their mean differs from the true delay by at most $0.1$ milliseconds with probability at least $0.95$?

1. The event is $|\bar X-\mu|\le0.1$, so the last row of the table applies. Here $\varepsilon=0.1$ and $\sigma=\sqrt4=2$.
2. We need $2\Phi(0.1\sqrt n/2)-1\ge0.95$, which gives $\Phi(0.1\sqrt n/2)\ge0.975$.
3. The table gives $\Phi(1.96)\approx0.975$, so $0.1\sqrt n/2\ge1.96$ and $\sqrt n\ge39.2$.
4. Squaring gives $n\ge1536.64$. A sample size is a whole number, so always round up.

**Answer.** At least $1537$ measurements are needed.

## In R

The first block prints the standard error, the standardised cutoff and the alarm probability.

```r
se <- 6 / sqrt(16)
z <- (10.5 - 12) / se
print(round(c(se, z, pnorm(z)), 3))
```

```text
[1]  1.500 -1.000  0.159
```

The second prints $EX_i$, $DX_i$, $ES$, the standard deviation of $S$, both cutoffs, both left-tail probabilities and their difference. R takes the difference before rounding.

```r
x <- c(-2, 1, 4)
p <- c(0.2, 0.5, 0.3)
mu <- sum(x * p)
dx <- sum(x^2 * p) - mu^2
es <- 144 * mu
s <- sqrt(144 * dx)
z <- (c(162, 225) - es) / s
print(round(c(mu, dx, es, s, z, pnorm(z), diff(pnorm(z))), 3))
```

```text
[1]   1.300   4.410 187.200  25.200  -1.000   1.500   0.159   0.933   0.775
```

The third block finds the sample size. `ceiling` rounds up.

```r
z <- round(qnorm(0.975), 2)
print(c(z, (z * 2 / 0.1)^2, ceiling((z * 2 / 0.1)^2)))
```

```text
[1]    1.96 1536.64 1537.00
```

## Common mistakes

- Using the spread of a total for an average makes the average less precise as the sample grows. Divide $\sigma$ by $\sqrt n$ for the mean.
- Adding variances for dependent moves ignores covariance. Check whether an earlier move changes the next one.
- Looking up only the upper endpoint counts everything below it. Subtract the lower left-tail area for an interval.
- Dividing by the variance instead of the standard deviation gives a $z$ that is far too close to zero. Take the square root of $DS$ first.
- Rounding both probabilities first can change the last digit. For a table, look up $z$ to two decimals. In R keep full precision until printing.
- Stopping at $\sqrt n$ in a sample size task gives an answer that is far too small. Square it, then round up.

## Check yourself

What happens to the standard error if the sample size quadruples?

::: details Answer
It halves. The denominator grows by a factor of $\sqrt4=2$ while $\sigma$ stays fixed.
:::

What is the sample variance of $3,6,9$?

::: details Answer
The mean is $6$. The squared deviations sum to $18$, so $s^2=18/2=9$.
:::

If every command repeats the first random move, can you use the sum row?

::: details Answer
No. Once you know the first move, you know them all. The total is $nX_1$, with variance $n^2 DX_1$.
:::

## Practise this

- [Colloquium tasks: the central limit theorem](https://seishub.dev/selection.html?quiz=m3-colloquium-clt)
- [Samples and the central limit theorem](https://seishub.dev/selection.html?quiz=m3-samples-clt)
