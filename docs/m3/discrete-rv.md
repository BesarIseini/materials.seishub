---
title: Discrete random variables
description: Build a probability law, read its jumps and choose a count or waiting-time model from the experiment.
---

# Discrete random variables

## The idea

Several different groups of unfinished jobs can give the same count on a display. A probability law collects all the ways to reach each count. The distribution function adds the probabilities below a cutoff. At a jump, check the endpoint carefully.

## Formulas

A discrete random variable $X$ takes values in a finite or countable range $R_X$. Its masses $p_i=P\{X=x_i\}$ are nonnegative and sum to one. To find a missing multiplier, add the masses and solve that equation.

The course uses a **strict** distribution function.

$$
F(x)=P\{X<x\}=\sum_{x_i<x}p_i,\qquad
P\{a\le X<b\}=F(b)-F(a).
$$

It is nondecreasing and continuous from the left. Its limits at $-\infty$ and $+\infty$ are zero and one. The jump just after $x_i$ has size $F(x_i+)-F(x_i)=p_i$. For integer counts $P\{X\le j\}=F(j+1)$.

**When to use which**

Write $p$ for success probability and $q=1-p$. The trial models assume independent attempts with the same $p$.

| Experiment | Model and possible values | Probability of $j$ |
| --- | --- | --- |
| One yes or no result | $B(1,p)$ on $0,1$ | $p^jq^{1-j}$ |
| Successes in $n$ trials | $B(n,p)$ on $0,\ldots,n$ | $\binom nj p^j q^{n-j}$ |
| Trials through the first success | $Geo(p)$ on $1,2,\ldots$ | $q^{j-1}p$ |
| Trials through success $r$ | $NB(r,p)$ on $r,r+1,\ldots$ | $\binom{j-1}{r-1}p^rq^{j-r}$ |
| Marked items in a sample of $n$ from $N$ with $m$ marked, without replacement | Hypergeometric | $\binom mj\binom{N-m}{n-j}/\binom Nn$ |
| Events in a fixed period at a constant rate with independent increments | $P(\lambda)$ on $0,1,\ldots$ | $e^{-\lambda}\lambda^j/j!$ |

In a random ordering of $N$ items a target's position is uniform on $1,\dots,N$. Subtract one for preceding misses.

**Combining counts.** For independent integer inputs add $P\{X=i\}P\{Y=k-i\}$ over $i$ to find $P\{X+Y=k\}$. Group equal products or scores and add their masses. For an independent pair, multiply upper tails for the minimum, then subtract consecutive tails for its mass.

Independent binomial counts with a common $p$ add to $B(n_1+n_2,p)$. Their probability generating functions $(q+pt)^{n_i}$ multiply. Independent Poisson counts add their parameters. For a scaled cost $Y=cX$, $c>0$, copy each mass to $cj$. Then $EY=cEX$ and $DY=c^2DX$.

**Approximating a binomial count.** For many rare, independent successes use $P(np)$. If each of $3000$ lamps fails with probability $0.001$, then $np=3$ and the chance of fewer than $6$ failures is $\sum_{j=0}^5e^{-3}3^j/j!\approx0.9161$. At $40$ euros per lamp the cost $Y=40X$ has mean $40\cdot3=120$ and variance $40^2\cdot3=4800$.

To find an integer $k$ with $P\{X<k\}$ close to a target, compare neighbouring cumulative values at $k-1$. When $np$ and $nq$ are both large, put $z_j=(j-np)/\sqrt{npq}$. The local approximation is $e^{-z_j^2/2}/\sqrt{2\pi npq}$ for one count. For $a\le X\le b$ the course uses $\Phi(z_b)-\Phi(z_a)$ without continuity correction.

## Worked example 1

Three jobs independently miss deadlines with probabilities $0.40,0.60,0.75$. Find the law and distribution function of the late count $X$. How often will $X>1$ trigger a warning?

1. Let $A_i$ mean that job $i$ is late. Multiply the appropriate probabilities for each pattern. For instance $P\{X=0\}=0.60\cdot0.40\cdot0.25=0.06$.
2. For exactly one late job, add the three disjoint cases $0.04+0.09+0.18=0.31$. Exactly two give $0.06+0.12+0.27=0.45$. All three give $0.18$.

| $j$ | 0 | 1 | 2 | 3 |
| --- | --- | --- | --- | --- |
| $P\{X=j\}$ | 0.06 | 0.31 | 0.45 | 0.18 |

3. Add each mass only **after** its count. The sums give

$$
F(x)=\begin{cases}
0 & x\le0,\\
0.06 & 0<x\le1,\\
0.37 & 1<x\le2,\\
0.82 & 2<x\le3,\\
1 & x>3.
\end{cases}
$$

4. Thus $F(1.5)=F(2)=0.37$. For the warning, $P\{1<X\le3\}=0.45+0.18=0.63$.

**Answer.** The warning has probability $0.63$ and its indicator follows $B(1,0.63)$.

![The distribution function of the late count as a staircase. Every step is open on the left and filled on the right, so at x = 2 the filled point is on the lower step, at height 0.37.](/m3/late-count.svg)

## Worked example 2

A staircase starts at zero. Just after $-1$, $a$ and $3a$ it reaches $0.2$, $0.8$ and $1$, respectively. The mean is $3.4$ and $a>0$. Recover the law.

1. Subtract successive heights. The masses are $0.2$, $0.8-0.2=0.6$ and $1-0.8=0.2$.
2. The mean gives $-0.2+0.6a+0.2(3a)=3.4$, so $a=3$.
3. Check the endpoints. $P\{-1\le X<9\}=F(9)-F(-1)=0.8$. A value between jumps has zero mass.

**Answer.** Scores $-1,3,9$ have probabilities $0.2,0.6,0.2$.

## Worked example 3

Independent scans match with probability $0.3$. Compare five scans with stopping at a match.

1. For exactly two matches in five scans use $\binom52(0.3)^2(0.7)^3=0.3087$.
2. For the **second match on scan five**, fix the final success. Choose one earlier success. This gives $\binom41(0.3)^2(0.7)^3=0.12348$.
3. Needing at least six scans for two matches means at most one match in five. Its probability is $0.52822$. In general, $P\{T_r>n\}=P\{Z<r\}$ where $Z\sim B(n,p)$ and $T_r$ counts trials through success $r$.
4. Two misses followed by a match have probability $0.7^2\cdot0.3=0.147$. With a cap of five scans, five misses have probability $0.7^5=0.16807$. No sixth scan is required.

**Answer.** The stopping event has probability $0.12348$ and the fixed-count event $0.3087$.

**Without replacement.** Suppose three of eight records match. Choose the three match positions uniformly. The first match is at $j$ with probability $\binom{8-j}2/\binom83$ for $j=1,\ldots,6$. The latest possible first match is at six, with probability $1/56$.

## Worked example 4

A museum takes six objects at random from nine. Five have hidden labels. Each selected label is read independently with probability $0.5$. Find the chance of exactly two readings. Given two readings, how likely is it that four labels were selected?

1. Write $K$ for labels selected. Only four objects are unlabelled, so $K$ is at least two. Generally $\max(0,n-(N-m))\le K\le\min(n,m)$.
2. Divide $\binom5k\binom4{6-k}$ by $\binom96=84$. Given $K=k$, the read count $Y$ follows $B(k,0.5)$.

| $k$ | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- |
| Selections | 10 | 40 | 30 | 4 |
| $P\{Y=2\mid K=k\}$ | 0.25 | 0.375 | 0.375 | 0.3125 |

3. Multiply the rows, sum and divide by $84$. This gives $P\{Y=2\}\approx0.3571$.
4. Divide the $k=4$ contribution by the full probability.

**Answer.** Exactly two readings occur with probability about $0.3571$, and the conditional chance of four selected labels is $0.375$.

For equally likely allocations of $n$ identical objects among $d$ kinds, exactly $k$ kinds occur in $\binom dk\binom{n-1}{k-1}$ allocations out of $\binom{n+d-1}{d-1}$. Choose kinds, then split into positive groups. For independent selection with probability $p$ per kind, weight by $(1-p)^k$ for none selected.

## Worked example 5

A telescope logs $1,4,2,3,0,2,5,3$ events on eight equal nights. Assume a steady Poisson process. Estimate the rate and find the probability of fewer than $15$ events over seven nights.

1. Since $EX=\lambda$, match the mean to get $\hat\lambda=20/8=2.5$ per night.
2. Exactly three events have probability $e^{-2.5}2.5^3/3!\approx0.2138$. At least two have probability $1-e^{-2.5}(1+2.5)\approx0.7127$.
3. Half a night has mean $1.25$, so no events has probability $e^{-1.25}\approx0.2865$. Seven nights have mean $17.5$. Sum the masses through $14$.
4. Mark each event independently with probability $p$. Given $n$ events, the marked count follows $B(n,p)$. Multiply by the Poisson mass at $n$ for the joint probability. Summing over $n$ gives $P(\lambda p)$. At $p=0.4$ the fitted marked mean is $1$ per night.

**Answer.** The fitted probability of fewer than $15$ events in seven nights is about $0.2426$.

## In R

| Task | Command |
| --- | --- |
| Exactly $j$ or at least $j$ successes | `dbinom(j,n,p)`, `1-pbinom(j-1,n,p)` |
| First or later success at $j$ | `dgeom(j-1,p)`, `dnbinom(j-r,r,p)` |
| No marked items or at least two | `dhyper(0,m,N-m,n)`, `1-phyper(1,m,N-m,n)` |
| Poisson count below $j$ | `ppois(j-1,lambda)` |

Enumerate job patterns and accumulate masses.

```r
p <- c(.4, .6, .75)
b <- as.matrix(expand.grid(0:1, 0:1, 0:1))
prob <- apply(b, 1, function(v) prod(ifelse(v==1, p, 1-p)))
mass <- as.numeric(tapply(prob, rowSums(b), sum))
print(round(mass, 3))
print(round(cumsum(mass), 3))
```

```text
[1] 0.06 0.31 0.45 0.18
[1] 0.06 0.37 0.82 1.00
```

Recover the score masses and mean.

```r
p <- diff(c(0, .2, .8, 1))
a <- (3.4+p[1])/(p[2]+3*p[3])
x <- c(-1, a, 3*a)
print(c(p, a, sum(x*p), sum(p[x>=-1 & x<9])))
```

```text
[1] 0.2 0.6 0.2 3.0 3.4 0.8
```

Compare stopping and fixed counts.

```r
p <- .3
print(round(c(dgeom(2,p), (1-p)^5, dnbinom(3,2,p),
              pbinom(1,5,p), dbinom(2,5,p)), 5))
```

```text
[1] 0.14700 0.16807 0.12348 0.52822 0.30870
```

Print label counts' probabilities and both answers.

```r
k <- 2:5
p <- dhyper(k, 5, 4, 6)
hit <- dbinom(2, k, .5)
print(round(c(p, sum(p*hit), p[3]*hit[3]/sum(p*hit)), 4))
```

```text
[1] 0.1190 0.4762 0.3571 0.0476 0.3571 0.3750
```

Inspect nightly counts before fitting.

```r
x <- c(1, 4, 2, 3, 0, 2, 5, 3)
print(summary(x))
hist(x, breaks = seq(-.5, max(x)+.5, 1))
lam <- mean(x)
print(round(c(lam, dpois(3,lam), 1-ppois(1,lam),
              dpois(0,lam/2), ppois(14,7*lam), .4*lam), 4))
```

```text
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
   0.00    1.75    2.50    2.50    3.25    5.00 
[1] 2.5000 0.2138 0.7127 0.2865 0.2426 1.0000
```

## Common mistakes

- Unequal chances break the binomial model. Add patterns.
- Including a jump at the cutoff changes $F(j)$. Count only smaller values.
- Using the trial number in `dnbinom` counts too many failures. Subtract the successes.
- Ignoring stock limits assigns probability to impossible draws. Check both ends.

## Check yourself

Masses on $1$ through $5$ are proportional to the value. What is the multiplier?

::: details Answer
The weights sum to $15$, so multiply by $1/15$.
:::

Each batch has four independent trials with $p=0.25$. What is the chance that at least one of three independent batches has two or more successes?

::: details Answer
For $Z\sim B(4,0.25)$ one batch qualifies with probability $u=1-P\{Z\le1\}\approx0.2617$. Use the unrounded value in $1-(1-u)^3\approx0.5976$.
:::

Two independent draws each pay $0,2,5$ with probabilities $0.5,0.3,0.2$. What is the chance of a total at most $4$?

::: details Answer
Both draws must avoid $5$. The probability is $(0.5+0.3)^2=0.64$.
:::

## Practise this

- [Colloquium 1 tasks: a discrete random variable](https://seishub.dev/selection.html?quiz=m3-colloquium1-discrete)
- [Discrete random variables](https://seishub.dev/selection.html?quiz=m3-discrete-rv)
