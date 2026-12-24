---
title: χ² tests
description: Use Pearson's statistic to check a distribution or test whether two categories are independent.
---

# χ² tests

## The idea

A server sends requests to several queues. Even if the routing rule works perfectly, the queues will rarely receive exactly their promised shares. A difference of a few requests matters more in a small queue than in a busy one. Pearson's test takes that into account when it adds up the differences. The same calculation works when you want to know whether the choice of queue depends on the type of request.

## Formulas

**When to use which**

| What do you have? | Test | Expected count | Degrees of freedom $\nu$ |
| --- | --- | --- | --- |
| One list of counts, probabilities given | Goodness of fit | $np_k$ | $r-1$ |
| One list, parameters fitted from it | Goodness of fit | $np_k$ from the fitted model | $r-1-s$ |
| Two categories recorded for each observation | Independence | Row total times column total divided by $n$ | $(r-1)(k-1)$ |

For **goodness of fit**, divide the possible outcomes into classes. Each observation belongs to exactly one class. Write $n$ for the sample size, $N_k$ for the count in class $k$ and $p_k$ for its probability under $H_0$. Include every possible outcome, even those you did not see.

$$
\chi_0^2=\sum_{k=1}^r\frac{(N_k-np_k)^2}{np_k}.
$$

For a ratio, divide each weight by the sum of the weights. For equally likely outcomes, use $p_k=1/r$. The counts add up to $n$, so the last count is fixed once you know the others. That costs one degree of freedom. The letter $s$ in $r-1-s$ counts parameters estimated from this sample.

For **independence**, use $r$ rows and $k$ columns. In cell $(i,j)$ write $n_{ij}$ for the observed count. The dot in a subscript means you added across that index.

$$
E_{ij}=\frac{n_{i\cdot}n_{\cdot j} }{n},\qquad
\chi_0^2=\sum_i\sum_j\frac{(n_{ij}-E_{ij})^2}{E_{ij} }.
$$

A shortcut for a table uses the same totals. Square each cell count, divide by its two margins and sum before subtracting one.

$$
\chi_0^2=n\left(\sum_i\sum_j\frac{n_{ij}^2}{n_{i\cdot}n_{\cdot j} }-1\right).
$$

Both tests need independent observations. The two labels on one observation are precisely what the independence test investigates. For the course approximation, every **expected** count must be at least $5$. In a fit test, combine a small class with a neighbour. Add both the observed and the expected counts. Recount the classes and check that $\nu>0$.

The probabilities must add up to $1$. If the last class of a Poisson fit is "2 or more", use $P\{X\ge2\}=1-p_0-p_1$, not $P\{X=2\}$. For a continuous model, take differences of the distribution function: $P\{a\le X<b\}=F(b)-F(a)$.

Under $H_0$ the statistic is approximately $\chi^2_\nu$. Squaring makes a shortage and an excess both contribute positively. Only large totals count against $H_0$, so the critical domain is always on the right.

$$
C=(\chi^2_{\alpha,\nu},\infty),\qquad
\text{p-value}=P\{X\ge\chi_0^2\},\quad X\sim\chi^2_\nu.
$$

Reject when $\chi_0^2\in C$. For a numerical decision, enter $1$ for rejection and $0$ otherwise. The examples use significance level $\alpha=0.05$.

## Worked example 1

A router should split independent requests among four queues in the ratio $5:3:2:2$. The counts were $52,45,26,21$. Does the split agree with the rule?

1. Under $H_0$ the probabilities follow the stated ratio. Under $H_a$ at least one differs.
2. The weights add to $12$ and the counts to $144$. Multiply each probability by $144$ to fill the expected row.

| Queue | A | B | C | D |
| --- | --- | --- | --- | --- |
| $p_k$ | $5/12$ | $1/4$ | $1/6$ | $1/6$ |
| $np_k$ | $60$ | $36$ | $24$ | $24$ |
| Contribution | $8^2/60$ | $9^2/36$ | $2^2/24$ | $3^2/24$ |

3. The four contributions give $\chi_0^2\approx3.858$. No parameter was fitted, so $\nu=4-1=3$.
4. The cutoff is $\chi^2_{0.05,3}\approx7.815$. The statistic falls outside $C\approx(7.815,\infty)$. R gives a p-value of $0.2772$.

**Answer.** We do not reject $H_0$ because the counts are consistent with the proposed split.

## Worked example 2

A display has four lights. On each of $250$ independent resets we count the lights that turn on. The counts for $0,1,2,3,4$ lights were $35,81,89,39,6$. Could a binomial model explain the data?

1. Test $H_0:X\sim B(4,p)$ for some common success probability $p$ against $H_a$ that no such model fits. The model assumes independent lights with the same chance of turning on.
2. Weight each outcome by its frequency. There were $400$ lights on across all resets, so $\bar x=400/250=1.6$. Maximum likelihood gives $\hat p=\bar x/4=0.4$.
3. For each $j$ from $0$ to $4$, calculate $250\binom4j 0.4^j 0.6^{4-j}$. The expected counts are $32.4,86.4,86.4,38.4,6.4$. All are large enough.
4. Start with $(35-32.4)^2/32.4$ and add the other four terms. This gives $\chi_0^2\approx0.659$. We fitted one parameter, so $\nu=5-1-1=3$.
5. The statistic is below $7.815$. R's default uses $4$ degrees of freedom because it receives only the probabilities. Recalculate the upper tail with $3$ to get $0.8829$.

**Answer.** We do not reject the fitted binomial model for the number of lights on.

## Worked example 3

A library records one visit per reader. Is the choice of room independent of arrival time? Find the contingency coefficient too.

| Arrival | Quiet | Group | Computer | Total |
| --- | --- | --- | --- | --- |
| Morning | 32 | 20 | 8 | 60 |
| Afternoon | 28 | 40 | 22 | 90 |
| Total | 60 | 60 | 30 | 150 |

1. Under $H_0$ arrival time and room choice are independent. Under $H_a$ they are associated.
2. For the first cell, $E_{11}=60\cdot60/150=24$. The expected rows are $(24,24,12)$ and $(36,36,18)$.
3. Add all six contributions. The first is $(32-24)^2/24$. Together they give $\chi_0^2\approx7.778$.
4. With $\nu=(2-1)(3-1)=2$, we get $C\approx(5.991,\infty)$. Reject $H_0$. The p-value is $0.0205$.
5. Here $C$ also denotes a **number**, the contingency coefficient. Calculate $C=\sqrt{\chi_0^2/(\chi_0^2+n)}\approx0.222$. For tables of the same size, larger values indicate stronger association.

**Answer.** Room choice is associated with arrival time, with contingency coefficient $0.222$.

## Worked example 4

At two workshops, $38$ of $60$ visitors and $37$ of $90$ visitors booked another session. Each visitor attended just one workshop. Is booking independent of the workshop?

1. Test independence under $H_0$ against association under $H_a$. Subtract bookings from each total to find the missing counts. The rows are $(38,22)$ and $(37,53)$.
2. Both columns total $75$, so split each row total equally under $H_0$. The expected rows are $(30,30)$ and $(45,45)$.
3. The course uses **no continuity correction**. Each difference has magnitude $8$, so $\chi_0^2=2(8^2/30)+2(8^2/45)\approx7.111$.
4. With $\nu=1$, the critical domain is approximately $(3.841,\infty)$. Reject $H_0$. The p-value is $0.0077$.

**Answer.** The data give evidence that booking rates differ between workshops.

## Worked example 5

The times between $80$ calls were grouped in minutes: $46$ in $[0,2)$, $20$ in $[2,4)$, $9$ in $[4,6)$ and $5$ in $[6,\infty)$. Are the times exponential with $\lambda=0.5$?

1. Test $H_0:X\sim E(0.5)$ with $F(x)=1-e^{-0.5x}$ against $H_a$ that the times follow another distribution. The value of $\lambda$ is given, so nothing is estimated.
2. Take differences of $F$. The last class is open, so it gets the rest: $1-F(6)$.

| Class | $[0,2)$ | $[2,4)$ | $[4,6)$ | $[6,\infty)$ |
| --- | --- | --- | --- | --- |
| $p_k$ | $0.6321$ | $0.2325$ | $0.0855$ | $0.0498$ |
| $80p_k$ | $50.57$ | $18.60$ | $6.84$ | $3.98$ |

3. The last expected count is below $5$. Merge the last two classes: observed $9+5=14$, expected about $10.83$.
4. Three classes remain. Their contributions give $\chi_0^2\approx1.448$.
5. Count the degrees of freedom **after** merging: $\nu=3-1=2$, so $C\approx(5.991,\infty)$. The statistic is outside $C$. The p-value is $0.4849$.

**Answer.** We do not reject $H_0$, so the exponential model with $\lambda=0.5$ fits the data.

## In R

| Task | Command |
| --- | --- |
| Fixed probabilities | `chisq.test(obs, p = probs)` |
| Equal probabilities | `chisq.test(obs)` |
| Check expected counts | `fit$expected` |
| Independence without correction | `chisq.test(tab, correct = FALSE)` |
| Cutoff and upper tail | `qchisq(1-alpha, v)`, `pchisq(s, v, lower.tail = FALSE)` |

For the queues, print the expected counts, then the statistic, cutoff and p-value.

```r
obs <- c(52, 45, 26, 21)
w <- c(5, 3, 2, 2)
fit <- chisq.test(obs, p = w / sum(w))
print(fit$expected)
print(round(c(unname(fit$statistic), qchisq(.95, 3), fit$p.value), 4))
```

```text
[1] 60 36 24 24
[1] 3.8583 7.8147 0.2772
```

For the lights, compare the default and adjusted degrees of freedom after the estimate and statistic. The last number is the adjusted p-value.

```r
obs <- c(35, 81, 89, 39, 6)
phat <- sum((0:4) * obs) / (4 * sum(obs))
fit <- chisq.test(obs, p = dbinom(0:4, 4, phat))
v <- length(obs) - 1 - 1
s <- unname(fit$statistic)
print(round(fit$expected, 3))
print(round(c(phat, s, unname(fit$parameter), v,
              pchisq(s, v, lower.tail = FALSE)), 4))
```

```text
[1] 32.4 86.4 86.4 38.4  6.4
[1] 0.4000 0.6588 4.0000 3.0000 0.8829
```

For room choice, the last value is the coefficient. R applies no correction to this table.

```r
tab <- matrix(c(32, 20, 8, 28, 40, 22), nrow = 2, byrow = TRUE)
fit <- chisq.test(tab)
s <- unname(fit$statistic)
print(fit$expected)
print(round(c(s, qchisq(.95, 2), fit$p.value, sqrt(s/(s+sum(tab)))), 4))
```

```text
     [,1] [,2] [,3]
[1,]   24   24   12
[2,]   36   36   18
[1] 7.7778 5.9915 0.0205 0.2220
```

For bookings, switch off the default correction for a $2\times2$ table.

```r
tab <- matrix(c(38, 22, 37, 53), nrow = 2, byrow = TRUE)
fit <- chisq.test(tab, correct = FALSE)
print(round(c(unname(fit$statistic), qchisq(.95, 1), fit$p.value), 4))
```

```text
[1] 7.1111 3.8415 0.0077
```

For the calls, print the expected counts before merging. Then merge and test.

```r
p <- diff(c(pexp(c(0, 2, 4, 6), rate = 0.5), 1))
print(round(80 * p, 2))
obs <- c(46, 20, 9 + 5)
fit <- chisq.test(obs, p = c(p[1:2], p[3] + p[4]))
print(round(c(unname(fit$statistic), qchisq(.95, 2), fit$p.value), 4))
```

```text
[1] 50.57 18.60  6.84  3.98
[1] 1.4478 5.9915 0.4849
```

## Common mistakes

- Passing weights as probabilities gives the wrong total. Divide by their sum first.
- Dividing by the observed count can even divide by zero. Use the expected count.
- Counting classes before merging gives too many degrees of freedom. Merge first, then count.
- Counting the totals as cells uses the data twice. Leave the margins out of the R matrix.
- Using the printed p-value after fitting a parameter keeps too many degrees of freedom. Recompute the tail.

## Check yourself

Three equally likely exits were used $24,28,38$ times. Reject equal use at $0.05$?

::: details Answer
Each expected count is $90/3=30$. The statistic is $3.467$ to three decimals, below $5.991$ for $2$ degrees of freedom. Do not reject.
:::

Seven classes and two fitted parameters. Neighbours with observed counts $2,8$ have expectations $3,9$. What changes?

::: details Answer
Combine them into one class with $10$ observed and $12$ expected. If the other classes are large enough, $6$ remain and $\nu=6-2-1=3$.
:::

Could a very small statistic lead to rejection here?

::: details Answer
No. It means the counts are close to their expectations. Only the upper tail belongs to the critical domain.
:::

## Practise this

- [Pearson's χ² tests](https://seishub.dev/selection.html?quiz=m3-chi-square-tests)
- [Colloquium tasks: χ² tests (paper and R)](https://seishub.dev/selection.html?quiz=m3-colloquium-chi-square)
