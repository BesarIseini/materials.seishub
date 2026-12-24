---
title: Working with R
description: Draw a sample, describe its spread and compare a simulated probability with the value from the model.
---

# Working with R

## The idea

Imagine a tray of parts with a few marked pieces. You draw a handful and count the marks. Put everything back, mix the tray and repeat the whole experiment. After many handfuls you can see which counts are common and how often the result meets a target. R can repeat the experiment and also calculate the probability directly from the model.

## Formulas

In R, `<-` saves a result under a name. Use `c(...)` to put values into a vector and `length(x)` to count them. Positions start at $1$, so `x[1]` gives the first result. A condition such as `x >= j` checks every entry.

**When to use which**

| Experiment | Model or command | What stays fixed? |
| --- | --- | --- |
| Choose particular items | `sample` | The list of available items and their chances |
| Count marked items in a draw without replacement | Hypergeometric | The population and draw sizes |
| Count successes in independent trials | $B(k,p)$ | The trial count $k$ and success chance $p$ |
| Wait for an event at a constant rate with independent arrivals | $E(\lambda)$ | The rate $\lambda$ per unit time |

Write $S$ for the number of simulations. Each entry of `x` is the result of **one complete experiment**. The statistical probability of an event $A$ is its relative frequency.

$$
\hat P(A)=\frac{\text{number of runs in which }A\text{ occurs} }{S}.
$$

For $A=\{X\ge j\}$, `mean(x >= j)` does the division. R treats a true comparison as $1$ and a false one as $0$. With many independent repetitions this fraction tends to the model probability. A different run can give a different answer.

**Reading R function names**

| Prefix | Question | Binomial example |
| --- | --- | --- |
| `d` | What is the probability at one count, or the density at a continuous value? | `dbinom(j, k, p)` |
| `p` | How much probability lies at or below the cutoff? | `pbinom(j, k, p)` |
| `q` | Which cutoff gives the requested cumulative probability? | `qbinom(a, k, p)` |
| `r` | Can I generate a sample? | `rbinom(S, k, p)` |

For a discrete variable, the course writes $F_X(j)=P\{X<j\}$. R's cumulative functions include the endpoint. For integer counts use the R cutoff $j-1$ to calculate that strict inequality. For continuous variables a single endpoint has probability zero.

**Describing a sample.** For $n$ observations the mean and sample standard deviation are

$$
\bar x=\frac1n\sum_i x_i,\qquad
s=\sqrt{\frac{\sum_i(x_i-\bar x)^2}{n-1} }.
$$

If a task gives $\sum x_i$ and $\sum x_i^2$, the variance needs no deviations:

$$
s^2=\frac{\sum x_i^2-\left(\sum x_i\right)^2/n}{n-1}.
$$

The **mode** is the most frequent value. There can be more than one. The **median** is the middle sorted value, or the average of the middle pair. For a course percentile with fraction $a$ strictly between zero and one, find position $i=na$. If $i$ is an integer, average entries $i$ and $i+1$. Otherwise take the next whole position. Use `type = 2` in R.

The quartiles $q_1,q_2,q_3$ use $a=0.25,0.50,0.75$. The interquartile range is $IQR=q_3-q_1$. Flag values strictly outside

$$
[q_1-1.5\cdot IQR,\ q_3+1.5\cdot IQR].
$$

A flagged value deserves a closer look. Check how it was recorded before deciding whether to keep it.

## Worked example 1

A rehearsal has seats numbered $21$ through $32$. Choose five different seats to inspect. Then pick a seat for each of five independent sound checks, allowing repeats. Finally, a box holds balls numbered $1,2,3$ that come up with chances $0.2,0.5,0.3$. Simulate $100$ draws with replacement and find the relative frequency of $2$.

1. Make the vector `21:32`. It contains $12$ seat numbers.
2. For inspection, each chosen seat leaves the pool. Use `replace = FALSE`.
3. For sound checks, every seat is available again on each draw. Use `replace = TRUE`.
4. Set the seed once before the two calls to reproduce the run below. The inspection gives $29,24,21,30,31$. The sound checks give $27,31,23,31,27$.
5. For the balls, pass the chances in the same order as the values with `prob = c(.2, .5, .3)`. In this run $2$ comes up $46$ times, so its relative frequency is $46/100=0.46$.

**Answer.** The inspection covers five different seats, while the sound checks revisit seats $31$ and $27$. The share of $2$ is $0.46$, near its chance $0.5$.

## Worked example 2

A printer finishes twelve jobs in $14,11,16,10,27,13,11,18,12,15,13,12$ seconds. Describe these times and check for outliers.

1. Sort the times. The endpoints are $10$ and $27$, giving a range of $17$ seconds.
2. The sum is $172$, so $\bar x=172/12\approx14.333$. With $\sum x_i^2=2698$ the variance is $s^2=(2698-172^2/12)/11\approx21.152$. Taking the square root gives $s\approx4.599$.
3. The values $11$, $12$ and $13$ each appear twice, more than any other, so all three are modes.
4. The quartile positions are $3,6,9$. Average each entry with its successor. The results are $q_1=(11+12)/2=11.5$, median $q_2=13$ and $q_3=(15+16)/2=15.5$.
5. The middle half spans $IQR=4$. The fences are $11.5-1.5\cdot4=5.5$ and $15.5+1.5\cdot4=21.5$.

**Answer.** The median job takes $13$ seconds and the only flagged time is $27$ seconds.

::: tip Why R can show different quartiles
The default `quantile` method interpolates. Here it gives $11.75$ and $15.25$. Use the course rule for both quartiles and the IQR. A boxplot is a useful visual check, but its hinges can differ from the course quartiles.
:::

## Worked example 3

A batch holds $72$ tiles, including $18$ marked for a display. A machine takes $13$ different tiles at random. Simulate $850$ batches, draw a histogram and compare the chance of at least $5$ marked tiles with the exact answer. Describe the simulated counts.

1. Let $X$ count the marked tiles in one draw. There are $18$ marked and $54$ unmarked. Use `rhyper` because a tile cannot appear twice in the same draw. Start each new run with the full batch.
2. Centre a histogram bar on each integer. Boundaries halfway between integers keep adjacent counts separate. The first bar records zero marked tiles.
3. In this run, $163$ draws meet the target. The simulated probability is $163/850\approx0.1918$.
4. The event includes $5$. Subtract the probability of at most $4$ from one. Counting possible selections gives the same result.

$$
P\{X\ge5\}=1-P\{X\le4\}
=\sum_{j=5}^{13}\frac{\binom{18}j\binom{54}{13-j} }{\binom{72}{13} }
\approx0.1859.
$$

5. The simulated mean is $3.2847$, the standard deviation is $1.3945$ and the median is $3$. Compare the mean with $EX=13\cdot18/72=3.25$.

**Answer.** The simulated share $0.1918$ is close to the theoretical probability $0.1859$.

## Worked example 4

A detector records flashes with independent exponential gaps averaging $8$ seconds. Simulate $1200$ gaps, plot them and estimate the probability of waiting at least $11$ seconds. Compare the result and the sample summaries with the model.

1. The mean is $1/\lambda$, so the rate is $1/8=0.125$ per second.
2. Generate the gaps with `rexp`. A histogram should have many short gaps and a tail extending to the right. Here `breaks = 20` suggests a number of bins to R.
3. The simulation has $300$ gaps of at least $11$ seconds. Their share is $300/1200=0.25$.
4. The exact upper tail is $P\{X\ge11\}=e^{-11/8}\approx0.2528$. Use the cutoff $11$ directly because a gap is continuous.
5. The simulated mean, standard deviation and median are $7.8978$, $7.6314$ and $5.4630$ seconds. The model gives $EX=8$ and $DX=8^2$, so its standard deviation is also $8$. Solving $e^{-t/8}=0.5$ gives median $8\ln2\approx5.545$.

**Answer.** About a quarter of the simulated waits last at least $11$ seconds, close to the model's $0.2528$.

## In R

| Task | Command |
| --- | --- |
| Repeat a run | `set.seed(seed)` before generating data |
| Frequency and relative frequency | `table(x)`, `prop.table(table(x))` |
| Draw with unequal chances | `sample(1:3, 100, replace = TRUE, prob = c(.2,.5,.3))` |
| Quick description | `summary(x)`, `sd(x)`, `median(x)` |
| Course quartiles | `quantile(x, c(.25,.5,.75), type = 2)` |
| Generate counts or gaps | `rhyper(S, m, n, k)`, `rexp(S, rate)` |
| Arrivals in a fixed time | `rpois(S, lambda)` |
| Trials up to the first success | `rgeom(S, p) + 1` |
| Compare tails | `mean(x >= j)`, `1-phyper(j-1,m,n,k)`, `1-pexp(j,rate)` |
| Inspect the shape | `hist(x)`, `boxplot(x)` |

For the seats, run both draws in order.

```r
set.seed(341)
ids <- 21:32
print(sample(ids, 5, replace = FALSE))
print(sample(ids, 5, replace = TRUE))
```

```text
[1] 29 24 21 30 31
[1] 27 31 23 31 27
```

For the balls, print the frequencies and the relative frequency of $2$.

```r
set.seed(206)
b <- sample(1:3, 100, replace = TRUE, prob = c(.2, .5, .3))
print(table(b))
print(mean(b == 2))
hist(b, breaks = seq(.5, 3.5, 1))
```

```text
b
 1  2  3 
23 46 31 
[1] 0.46
```

For the jobs, print the sorted times and the two sums, then the mean, median, standard deviation, quartiles, fences and flagged value.

```r
x <- c(14, 11, 16, 10, 27, 13, 11, 18, 12, 15, 13, 12)
q <- unname(quantile(x, c(.25,.5,.75), type = 2))
fence <- q[c(1,3)] + c(-1,1)*1.5*IQR(x, type = 2)
print(sort(x))
print(c(sum(x), sum(x^2)))
print(table(x))
print(round(c(mean(x), median(x), sd(x), q, fence), 3))
print(x[x < fence[1] | x > fence[2]])
boxplot(x)
```

```text
 [1] 10 11 11 12 12 13 13 14 15 16 18 27
[1]  172 2698
x
10 11 12 13 14 15 16 18 27 
 1  2  2  2  1  1  1  1  1 
[1] 14.333 13.000  4.599 11.500 13.000 15.500  5.500 21.500
[1] 27
```

For the tiles, the histogram counts start at zero marked tiles. The next line gives both probabilities, mean, standard deviation and median.

```r
set.seed(403)
x <- rhyper(850, m = 18, n = 54, k = 13)
h <- hist(x, breaks = seq(-.5, max(x)+.5, by = 1), col = "skyblue")
print(h$counts)
print(round(c(mean(x >= 5), 1-phyper(4, 18, 54, 13),
              mean(x), sd(x), median(x)), 4))
```

```text
[1]  11  65 174 248 189 112  38  13
[1] 0.1918 0.1859 3.2847 1.3945 3.0000
```

For the flashes, the five summaries follow the same order.

```r
set.seed(917)
x <- rexp(1200, rate = 1/8)
h <- hist(x, breaks = 20, col = "skyblue")
print(round(c(mean(x >= 11), 1-pexp(11, rate = 1/8),
              mean(x), sd(x), median(x)), 4))
```

```text
[1] 0.2500 0.2528 7.8978 7.6314 5.4630
```

## Common mistakes

- Resetting the seed inside a loop repeats the same draw. Set it once before the run.
- Entering the whole population as `n` in `rhyper` counts marked items twice. Use the unmarked count.
- Subtracting the cumulative probability at the target drops that count. Move back one integer for “at least”.
- Passing the mean to `rexp` changes the time scale. Supply its reciprocal as the rate.
- Using `summary` for the course quartiles can change the fences. Set `type = 2` explicitly.

## Check yourself

Which sorted entry gives the upper quartile for nine observations?

::: details Answer
The position is $9\cdot0.75=6.75$. Take the seventh entry.
:::

What changes if every tile goes back immediately after it is drawn?

::: details Answer
The chance of a marked tile stays $18/72$ on each independent draw. Use `rbinom(850, 13, 18/72)`.
:::

How would you calculate the exact chance of at least four marked tiles without replacement?

::: details Answer
Subtract the chance of at most three. Use `1-phyper(3, 18, 54, 13)`.
:::

## Practise this

- [Colloquium tasks: simulation in R](https://seishub.dev/selection.html?quiz=m3-colloquium-simulation)
