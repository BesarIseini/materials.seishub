---
title: Continuous random variables
description: Turn a density into probabilities, recover missing parameters and choose a model for measurements or waiting times.
---

# Continuous random variables

## The idea

A stopwatch might display the same time twice because it rounds each reading. Imagine keeping more and more decimal places. The interval of times that round to that display gets narrower, and so does the area above it under the density curve. A single point has zero probability. The height of the curve tells you where observations are concentrated.

## Formulas

A random variable assigns a real number to each outcome. Its distribution function is $F(x)=P\{X<x\}$ in this course. It never decreases, is continuous from the left and tends to zero and one at the two ends of the real line.

For an absolutely continuous variable there is a nonnegative density $p$ with total integral one. Its distribution function is continuous everywhere, even when the density has a jump.

$$
F(x)=\int_{-\infty}^x p(t)\,dt,\qquad
P\{a<X<b\}=F(b)-F(a).
$$

Differentiate $F$ to recover $p$ wherever the density is continuous. A nondecreasing function cannot have a negative derivative. Heights may exceed one. Changing a density at a single point leaves every area unchanged. Since $P\{X=a\}=0$, either endpoint may be included.

**When to use which**

| Situation | Model or method | First step |
| --- | --- | --- |
| A density with an unknown factor | Normalisation | Integrate over all pieces and set the sum to one. |
| A formula for $F$ between unknown endpoints | Continuity | Match the middle piece to zero and one and check that it increases. |
| Equal chances for equal lengths | $U(a,b)$ | Divide the favourable length by $b-a$. |
| Time between events in a constant-rate Poisson process | $E(\lambda)$ | Express rate and time in matching units. |
| Normal measurements | $N(\mu,\sigma^2)$ | Standardise with $Z=(X-\mu)/\sigma$. |

For finite moments integrate $xp(x)$ and $x^2p(x)$ over the support. The first integral must converge absolutely. Then $DX=E(X^2)-(EX)^2$.

**Changing the variable.** For $Y=g(X)$ solve $g(X)<y$. On smooth monotone pieces, each allowed root $x$ of $g(x)=y$ with nonzero derivative contributes $p_X(x)/\lvert g'(x)\rvert$ to $p_Y(y)$. Add the contributions. A shifted square can have two roots. For $X>0$ and $c>0$, $\lvert X+c\rvert=X+c$, so simply shift the density.

If an output groups a whole interval into one value, assign that value the interval's probability. For example, $P\{\lfloor X\rfloor=j\}=F(j+1)-F(j)$. A final group from $c$ gets $1-F(c)$. For the sign of $X$, the negative and positive masses are $F(0)$ and $1-F(0)$.

## Worked example 1

A coating thickness has density $p(x)=3(x-2)^2/k$ on $(2,6)$ and zero elsewhere. Find $k$, the complete distribution function, the mean and the chance of a thickness between $3$ and $5$.

1. The integral is $[(x-2)^3]_2^6/k=64/k$. Thus $k=64$.
2. Integrate from the left edge to the requested point. Stop accumulating area beyond the right edge.

$$
F(x)=\begin{cases}
0 & x\le2,\\
(x-2)^3/64 & 2<x<6,\\
1 & x\ge6.
\end{cases}
$$

3. Subtract $F(3)=1/64$ from $F(5)=27/64$. The difference is $26/64=0.40625$. For a tail, $P\{X>4\}=1-F(4)=7/8$.
4. At $4$ the density is $12/64$, yet $P\{X=4\}=0$. At $9$ the density is zero and $F(9)=1$.
5. Set $u=x-2$. Then $EX=\int_0^4(u+2)3u^2/64\,du=5$.

**Answer.** The normalising denominator is $64$, the mean is $5$ and the interval probability is about $0.406$.

To work backwards from the middle formula, solve $(x-2)^3=0$ and $(x-2)^3=64$. These recover the endpoints $2$ and $6$.

## Worked example 2

A cutter's signed offset is uniform from $-2$ to an unknown $b$. An offset below $1$ occurs with probability $0.3$. Find the model and the chance that the second such offset occurs on cut five. Assume independent cuts.

1. The favourable length is $3$. Solve $3/(b+2)=0.3$ to get $b=8$.
2. The density is $1/10$ on $(-2,8)$ and zero elsewhere. The mean is $(-2+8)/2=3$ and the variance is $10^2/12$.
3. The chance of an offset above $1$ is $0.7$. For the second success on cut five, there must be one success among the first four and another on cut five.
4. This gives $\binom41(0.3)^2(0.7)^3=0.12348$. For the **first** success on cut four the answer would be $(0.7)^3(0.3)=0.1029$.

**Answer.** The offset follows $U(-2,8)$ and the chance of the second qualifying cut on trial five is about $0.1235$.

**Adding two uniforms.** For independent $U(0,1)$ inputs, the density of their sum at $s$ equals the length of $(0,1)\cap(s-1,s)$. Integrating the product of the two unit densities over that overlap gives $s$ on $(0,1]$, $2-s$ on $(1,2)$ and zero elsewhere.

If a random choice selects the interval, calculate the favourable fraction within each interval first. Multiply by the selection probabilities and add. When fitting an equal mixture of two exponentials with means $a,b$, the same weighting gives $EX=(a+b)/2$, hence $\hat a=2\bar x-b$ for known $b$.

## Worked example 3

Six independent gaps between pulses are $4,17,9,20,6,19$ minutes. Fit an exponential model. After seven quiet minutes, what is the chance of waiting at least five more? Find the median and compare waiting for the first pulse with waiting for three.

1. The mean is $75/6=12.5$ minutes. Set $1/\hat\lambda=12.5$. The rate is $0.08$ per minute, or $4.8$ per hour.
2. For $t\ge0$, $p(t)=\lambda e^{-\lambda t}$ and $P\{X>t\}=e^{-\lambda t}$. Dividing the two tails proves **memorylessness** for $s,t\ge0$.

$$
P\{X>s+t\mid X>s\}=\frac{e^{-\lambda(s+t)} }{e^{-\lambda s} }=e^{-\lambda t}.
$$

3. The fitted probability is $e^{-0.08\cdot5}\approx0.6703$. The median solves $e^{-\lambda m}=0.5$, so $m=\ln2/\lambda\approx8.6643$ minutes. Conversely, a known median gives $\lambda=\ln2/m$.
4. Add a second independent source at rate $0.04$ per minute. For neither to fire, multiply their tails. The first pulse now has rate $0.12$, so the chance of five quiet minutes is $e^{-0.12\cdot5}\approx0.5488$.
5. For three consecutive gaps from the original source, add the times. The total has a gamma distribution with shape $3$ and scale $1/0.08$. Its mean is $37.5$, its variance is $468.75$ and its chance of exceeding $30$ minutes is about $0.5697$.

**Answer.** The elapsed silence leaves the five-minute survival probability at $0.6703$, while the fitted median gap is about $8.66$ minutes.

For $m$ independent components of rate $\lambda$, a system that stops at the first failure has distribution function $1-e^{-m\lambda t}$ for $t\ge0$ and mean $1/(m\lambda)$.

## Worked example 4

A normal curve peaks at $34$ with height $1/(4\sqrt{2\pi})$. Find $P\{X<39\}$, $P\{X>29\}$ and the probability of being within two standard deviations of the mean.

1. The normal density is $p(x)=e^{-(x-\mu)^2/(2\sigma^2)}/(\sigma\sqrt{2\pi})$. The centre gives $\mu=34$ and the height gives $\sigma=4$. Thus $X\sim N(34,16)$.
2. The two cutoffs give $z=1.25$ and $z=-1.25$. The table gives $\Phi(1.25)\approx0.8944$. By symmetry $1-\Phi(-1.25)$ gives the same area.
3. The middle interval is $(26,42)$. Its probability is $2\Phi(2.00)-1\approx0.9545$.

**Answer.** Both requested one-sided probabilities are about $0.8944$ and the middle area is about $0.9545$.

If only $P\{\mu<X<c\}=r$ is known for $c>\mu$, the remaining right tail is $0.5-r$. To produce $N(m,s^2)$ from $X$, use $m+s(X-\mu)/\sigma$ for $s>0$. An independent normal sample has $\bar X\sim N(\mu,\sigma^2/n)$ at every size $n$. A taller peak means a smaller variance of the mean at equal sample sizes.

## Worked example 5

For $X\sim N(-1,4)$, find the distribution function of $Y=1/X$ at $0.25$ and $-0.25$.

1. Split at zero before multiplying by $X$. The point zero itself has probability zero.
2. Every negative input gives a result below $0.25$. Positive inputs must exceed $4$. Hence $F_Y(0.25)=F_X(0)+1-F_X(4)$.
3. Below $-0.25$ only $-4<X<0$ works. Thus $F_Y(-0.25)=F_X(0)-F_X(-4)$.

**Answer.** The two values are approximately $0.6977$ and $0.6247$, respectively.

## In R

| Task | Command |
| --- | --- |
| Integrate over the support | `integrate(f, a, b)$value` |
| Uniform or normal left area | `punif(x,a,b)`, `pnorm(x,mu,sigma)` |
| Exponential median | `qexp(.5, rate)` |
| Sample summaries | `mean(x)`, `var(x)`, `median(x)`, `diff(range(x))` |

For the coating, integrate only over the support. Print the lower area, interval, tail, full area, height and mean.

```r
d <- function(x) ifelse(x>2 & x<6, 3*(x-2)^2/64, 0)
F1 <- function(x) integrate(d, 2, min(6, max(2, x)))$value
print(round(c(F1(3), F1(5)-F1(3), 1-F1(4), F1(9), d(4),
              integrate(function(x) x*d(x), 2, 6)$value), 5))
```

```text
[1] 0.01562 0.40625 0.87500 1.00000 0.18750 5.00000
```

For the cutter, R counts failures before the requested success.

```r
b <- -2 + 3/.3
p <- punif(1, -2, b)
print(round(c(b, p, 1-p, dgeom(3, p), dnbinom(3, 2, p)), 4))
```

```text
[1] 8.0000 0.3000 0.7000 0.1029 0.1235
```

For the pulses, print the mean, rate, survival, median, combined survival and total-time tail.

```r
x <- c(4, 17, 9, 20, 6, 19)
rate <- 1/mean(x)
print(round(c(mean(x), rate, pexp(5, rate, lower.tail = FALSE),
              qexp(.5, rate), exp(-5*(rate+.04)),
              pgamma(30, shape = 3, rate = rate, lower.tail = FALSE)), 4))
```

```text
[1] 12.5000  0.0800  0.6703  8.6643  0.5488  0.5697
```

For the normal curve, print the height and three areas.

```r
print(round(c(dnorm(34, 34, 4), pnorm(39, 34, 4),
              pnorm(29, 34, 4, lower.tail = FALSE),
              pnorm(42, 34, 4)-pnorm(26, 34, 4)), 4))
```

```text
[1] 0.0997 0.8944 0.8944 0.9545
```

For the reciprocal, print the split probability and both answers.

```r
F2 <- function(x) pnorm(x, -1, 2)
print(round(c(F2(0), F2(0)+1-F2(4), F2(0)-F2(-4)), 4))
```

```text
[1] 0.6915 0.6977 0.6247
```

## Common mistakes

- Integrating beyond the support adds impossible values. Stop at its edge.
- Using a density height as a probability ignores width. Integrate instead.
- Passing a variance to `pnorm` changes the scale. Use its square root.
- Adding rates for consecutive waits describes a race. Add the times for a sequence.

## Check yourself

What are the sample summaries for the pulse gaps?

::: details Answer
The mean is $12.5$, sample variance $49.1$, median $13$ and range $16$.
:::

How do independent minima and maxima work? Find the mean maximum of four independent $U(0,1)$ values.

::: details Answer
For $n$ independent values with common $F$, the minimum has distribution function $1-(1-F)^n$ and the maximum has $F^n$. Here the maximum has density $4x^3$ on $(0,1)$ and mean $\int_0^1 4x^4\,dx=0.8$.
:::

If $F(x)=(x/b)^2$ on $(0,b)$ and $P\{X>1\}=0.75$, what is $b$?

::: details Answer
$1-1/b^2=0.75$ gives $b=2$ since $b>1$.
:::

## Practise this

- [Continuous random variables](https://seishub.dev/selection.html?quiz=m3-continuous-rv)
