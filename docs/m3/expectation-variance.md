---
title: Expectation, variance and covariance
description: Calculate a long-run average, measure its spread and see how dependence changes the variance of a total.
---

# Expectation, variance and covariance

## The idea

A game can pay a little on every turn or pay a large prize very rarely. The two games might earn you the same amount on average. Variance helps you tell how much a single turn can differ from that average. When you combine two games, it also matters whether they tend to pay out together. Covariance measures that tendency.

## Formulas

**When to use which**

| Given | How to find $E[g(X)]$ |
| --- | --- |
| Values $x_i$ with probabilities $p_i$ | Add $\sum_i g(x_i)p_i$. |
| Density $p(x)$ | Integrate $\int_{-\infty}^{\infty}g(x)p(x)\,dx$. |
| Joint masses $p_{ij}$ at $(x_i,y_j)$ | For a function of both inputs, use $\sum_{i,j}g(x_i,y_j)p_{ij}$. |
| An indicator $I_A$ equal to one on event $A$ and zero otherwise | $EI_A=P\{A\}$ and $DI_A=P\{A\}(1-P\{A\})$. |

Use $g(x)=x$ for the mean $EX$ and $g(x)=x^2$ for the second moment $E(X^2)$. A finite expectation requires absolute convergence. Check the sum or integral with $\lvert g\rvert$ if the range is infinite.

$$
DX=E[(X-EX)^2]=E(X^2)-(EX)^2,\qquad \sigma_X=\sqrt{DX}.
$$

For constants $a,b,c$, $Ec=c$, $Dc=0$, $E(aX)=aEX$ and $E(X+Y)=EX+EY$. These rules need no independence. In particular $E(aX+bY+c)=aEX+bEY+c$.

**Results worth knowing.** Write $q=1-p$ for the chance of failure.

| Model | $EX$ | $DX$ |
| --- | --- | --- |
| $B(n,p)$, successes in $n$ trials | $np$ | $npq$ |
| $Geo(p)$, trials through the first success | $1/p$ | $q/p^2$ |
| $NB(k,p)$, trials through success $k$ | $k/p$ | $kq/p^2$ |
| Hypergeometric, $n$ items drawn without replacement from $N$ with $m$ marked | $np$ with $p=m/N$ | $npq\frac{N-n}{N-1}$ |
| $P(\lambda)$, count in a fixed period | $\lambda$ | $\lambda$ |
| $U(a,b)$, uniform on an interval | $(a+b)/2$ | $(b-a)^2/12$ |
| $E(\lambda)$, time at rate $\lambda$ | $1/\lambda$ | $1/\lambda^2$ |
| $N(\mu,\sigma^2)$ | $\mu$ | $\sigma^2$ |

For an independent sample of size $n$, $E\bar X=\mu$, $D\bar X=\sigma^2/n$ and $ES^2=\sigma^2$ when $S^2$ uses divisor $n-1$. An estimator is unbiased if its expectation equals the parameter.

**Shortcuts for counts.** Add indicators to count successes. Their expectations add even when their outcomes depend on one another. For a random order of $N$ items with one target, the number of misses before it is uniform on $0,\ldots,N-1$. Its mean and variance are $(N-1)/2$ and $(N^2-1)/12$.

For two independent fair $d$-sided dice numbered from $1$, count pairs along each diagonal. Sum $j$ has probability $(d-\lvert j-d-1\rvert)/d^2$ for $2\le j\le2d$. The sum has mean $d+1$ and variance $(d^2-1)/6$.

**Two variables.** Put $c_{XY}=\mathrm{cov}(X,Y)=E(XY)-EX\cdot EY$. Then

$$
D(aX+bY+c)=a^2DX+b^2DY+2ab\,c_{XY}.
$$

Shifts disappear. Also $\mathrm{cov}(aX+b,cY+d)=ac\,c_{XY}$. For indicators, $E(I_AI_B)=P\{A\cap B\}$. For positive variances, $\rho_{XY}=c_{XY}/\sqrt{DX\,DY}$. A correlation of $-1$ means an exact falling line.

For independent inputs $E(XY)=EX\cdot EY$, so the cross term vanishes. Putting $a=1,b=-1$ proves $D(X-Y)=DX+DY$. This works for equal or different distributions.

For an independent pair, expand a polynomial term by term. For example,
$$
E(aX^2+bXY+cY)=a[DX+(EX)^2]+bEX\cdot EY+cEY.
$$
For a random number $N$ of trials, each with success chance $p$ given $N$, average the conditional mean $Np$ to get $pEN$. If each complete run succeeds with probability $u>0$, the mean number of independent runs through the first success is $1/u$.

## Worked example 1

A stall offers ten sealed prizes. Four contain $8$ tokens and six contain $2$. You pay $11$ tokens to choose three different prizes at random. Find the mean and variance of your net gain and the chance of making a profit.

1. Let $W$ count the larger prizes. Without replacement, $P\{W=j\}=\binom4j\binom6{3-j}/\binom{10}3$.
2. The gain is $G=8W+2(3-W)-11=6W-5$. Count the selections giving each gain.

| $W$ | 0 | 1 | 2 | 3 |
| --- | --- | --- | --- | --- |
| $G$ | $-5$ | $1$ | $7$ | $13$ |
| Selections out of $120$ | 20 | 60 | 36 | 4 |

3. Weight the gains by the last row and divide by $120$. This gives $EG=2.2$. Repeat with squared gains to obtain $E(G^2)=25$.
4. Thus $DG=25-2.2^2=20.16$. Only the first column loses money, so $P\{G>0\}=1-20/120$.

A quicker check uses the hypergeometric row with $n=3$ and $p=0.4$. It gives $EW=1.2$ and $DW=3\cdot0.4\cdot0.6\cdot\frac79=0.56$. Since $G=6W-5$, the moments are $EG=6\cdot1.2-5=2.2$ and $DG=36\cdot0.56=20.16$.

**Answer.** The expected gain is $2.2$ tokens, its variance is $20.16$ squared tokens and the chance of profit is about $0.8333$.

If a table gives $X$ and $Y$, add across the other variable to get each marginal. To find $E(XY)$, weight every cell by $xy$. For a conditional gain, keep the allowed cells and divide by their total probability before taking the mean.

## Worked example 2

A signed positioning error has density $(h-\lvert x\rvert)/9$ for $-h<x<h$ and zero elsewhere, with $h>0$. Find $h$, $EX$ and $DX$.

1. Both halves have equal area. Set $2\int_0^h(h-x)/9\,dx=h^2/9=1$. Hence $h=3$.
2. Positive and negative errors cancel in the mean, giving $EX=0$.
3. Squaring makes the two contributions equal. Calculate $E(X^2)=2\int_0^3 x^2(3-x)/9\,dx=1.5$.

**Answer.** The density extends from $-3$ to $3$, with mean zero and variance $1.5$.

**Another route.** The moment generating function $M_X(t)=E(e^{tX})$ gives $EX=M_X'(0)$ and $E(X^2)=M_X''(0)$ if it is finite near zero. Here $M_X(t)=\int_{-3}^3 e^{tx}p(x)\,dx$. Each derivative brings down a factor of $x$. At zero the exponential becomes one, giving the same two integrals.

## Worked example 3

Two independent scanners record $X\sim P(1.6)$ and $Y\sim P(2.4)$ tags. Find the mean and variance of the total and of the number of possible pairs with one tag from each scanner.

1. For a Poisson count, summing the exponential series gives $M_X(t)=e^{-\lambda}\sum_{j\ge0}(\lambda e^t)^j/j!=e^{\lambda(e^t-1)}$. Its first two derivatives at zero give $\lambda$ and $\lambda+\lambda^2$.
2. Independent sums multiply the generating functions. The rates add, so $X+Y\sim P(4)$. Both its mean and variance are $4$.
3. The pair count is $XY$. Independence gives $E(XY)=1.6\cdot2.4=3.84$.
4. The squares are independent too. Thus $E(X^2Y^2)=4.16\cdot8.16=33.9456$ and $D(XY)=33.9456-3.84^2=19.2$.

**Answer.** The total has mean and variance $4$, while the pair count has mean $3.84$ and variance $19.2$.

For independent inputs, $M_{aX+bY}(t)=M_X(at)M_Y(bt)$. For $N(\mu,\sigma^2)$ use $e^{\mu t+\sigma^2t^2/2}$, so an independent linear combination is normal when its variance is positive. For two independent $U(a,b)$ values the sum has generating function $[(e^{bt}-e^{at})/((b-a)t)]^2$ for $t\ne0$, obtained by integrating $e^{tx}/(b-a)$ and squaring. At zero it equals one.

## Worked example 4

Two sensors each report $-1$ or $1$. The pairs $(-1,-1),(-1,1),(1,-1),(1,1)$ have probabilities $0.3,0.2,0.2,0.3$. Are the sum $U=X+Y$ and difference $V=X-Y$ independent?

1. Adding the masses for each reading gives $EX=EY=0$ and $DX=DY=1$. Weighting the products gives $E(XY)=0.2$, so covariance and correlation both equal $0.2$.
2. Expand by bilinearity. The middle terms cancel because covariance is symmetric.

$$
\mathrm{cov}(U,V)=DX-\mathrm{cov}(X,Y)+\mathrm{cov}(Y,X)-DY=0.
$$

3. This cancellation works whenever the two variances agree. Yet $P\{U=2\}=0.3$ and $P\{V=2\}=0.2$. The two events cannot occur together. Their joint probability is zero rather than $0.06$.

**Answer.** The sum and difference are uncorrelated but dependent.

If $EZ=0$, then $E(Z^2)=DZ$. For comparison, keeping the cross term gives $D(2X-3Y+7)=4+9-12(0.2)=10.6$.

## Worked example 5

For $X\sim B(144,0.25)$, compare a guaranteed lower bound with a normal estimate for the chance of being strictly within two standard deviations of the mean.

1. We have $EX=36$, $DX=27$ and distance $e=2\sqrt{27}$.
2. Chebyshev's inequality gives $P\{\lvert X-EX\rvert\ge e\}\le DX/e^2$ for any positive $e$ and finite variance. Taking the complement gives a lower bound of $1-27/e^2=0.75$.
3. Both expected counts are large. Following the course, use the stated endpoints without a continuity correction. The normal estimate is $2\Phi(2.00)-1\approx0.9545$.

**Answer.** At least $0.75$ is guaranteed, while $0.9545$ is an approximation.

## In R

| Task | Command |
| --- | --- |
| Weight a list of values | `sum(x*p)` |
| Integrate a density times a function | `integrate(f, a, b)$value` |
| Build products for independent pairs | `outer(px, py)` |

For the prizes, print the masses, mean, second moment, variance and profit probability.

```r
w <- 0:3
p <- dhyper(w, 4, 6, 3)
g <- 6*w - 5
m <- sum(g*p)
print(round(c(p, m, sum(g^2*p), sum((g-m)^2*p), sum(p[g>0])), 4))
```

```text
[1]  0.1667  0.5000  0.3000  0.0333  2.2000 25.0000 20.1600  0.8333
```

For the error, check total area and both moments.

```r
f <- function(x) pmax(3-abs(x), 0)/9
moment <- function(j) integrate(function(x) x^j*f(x), -3, 3)$value
print(c(moment(0), moment(1), moment(2)))
```

```text
[1] 1.0 0.0 1.5
```

For the scanners, sum over counts through $60$. The omitted tails are too small to affect any displayed digit.

```r
k <- 0:60
px <- dpois(k, 1.6)
py <- dpois(k, 2.4)
p <- outer(px, py)
s <- outer(k, k, "+")
v <- outer(k, k, "*")
print(round(c(sum(s*p), sum((s-4)^2*p), sum(v*p),
              sum(v^2*p)-sum(v*p)^2), 4))
```

```text
[1]  4.00  4.00  3.84 19.20
```

For the sensors, compare the two marginal probabilities with the joint probability at the end.

```r
x <- c(-1, -1, 1, 1)
y <- c(-1, 1, -1, 1)
p <- c(.3, .2, .2, .3)
u <- x+y
v <- x-y
print(c(sum(x*p), sum(y*p), sum(x*y*p), sum(u*v*p),
        sum(p[u==2]), sum(p[v==2]), sum(p[u==2 & v==2])))
```

```text
[1] 0.0 0.0 0.2 0.0 0.3 0.2 0.0
```

For the binomial count, print the moments, bound and approximation.

```r
mu <- 144*.25
dx <- mu*.75
e <- 2*sqrt(dx)
print(round(c(mu, dx, 1-dx/e^2, 2*pnorm(e/sqrt(dx))-1), 4))
```

```text
[1] 36.0000 27.0000  0.7500  0.9545
```

## Common mistakes

- Squaring the mean skips the spread. Add $DX$ to recover $E(X^2)$.
- Subtracting independent variances ignores the squared coefficient. Both variances add.
- Multiplying means for dependent inputs can lose the covariance. Use the joint probabilities.
- Treating a bound as an estimate gives false precision. Keep the inequality sign.

## Check yourself

Each independent attempt succeeds with probability $0.2$. Compare the count in $15$ attempts with the wait for one success.

::: details Answer
The count has mean $3$ and variance $2.4$. The waiting time averages $5$ attempts.
:::

For the scanners, what is $E[(X+Y)^2-2XY]$?

::: details Answer
Use the total's second moment. The answer is $4+4^2-2(3.84)=12.32$.
:::

For $X\sim P(\lambda)$, is $P\{X>4\lambda\}\le1/9$ automatic?

::: details Answer
Chebyshev gives $1/(9\lambda)$ for $\lambda>0$, sufficient when $\lambda\ge1$. At $\lambda=0.2$ the event is at least one arrival, with probability $1-e^{-0.2}\approx0.1813>1/9$.
:::

## Practise this

- [Expectation, variance and covariance](https://seishub.dev/selection.html?quiz=m3-expectation-variance)
