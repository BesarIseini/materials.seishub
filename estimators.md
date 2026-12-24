---
title: Estimators
description: Use moments and maximum likelihood to estimate a parameter and check what the estimate means.
---

# Estimators

## The idea

A model describes your data, but one of its numbers is unknown. You know that waiting times are exponential, for example, but not how fast people are served. The data give a hint about that number. An estimator is a rule that turns a sample into a guess. The guess you get from today's sample is an estimate. Tomorrow's sample would give a slightly different one.

## Formulas

Let $X_1,\dots,X_n$ be independent observations from the same model. The unknown parameter is $\theta$. We write $x_i$ for an observed value, $\bar x$ for the observed mean and $\hat\theta$ for the estimate or its rule, depending on context.

**When to use which**

| What do you know? | Method | First step |
| --- | --- | --- |
| A mean that determines the parameter | Method of moments | Set $EX=\bar x$ |
| Two unknowns determined by two moments | Method of moments | Also set $E(X^2)=\sum x_i^2/n$ |
| A probability mass function or density | Maximum likelihood | Find the allowed parameter values and form $L$ |
| A proposed rule $T$ for estimating $\theta$ | Check for bias | Calculate $ET$ under the model |

A moment is an average of a power. The method of moments replaces a population average by its sample counterpart. The chosen moments must exist. If several parameter values give the same mean, that mean alone cannot tell them apart.

For maximum likelihood, hold the data fixed. Let $p(x_i;\theta)$ be the probability of the observed value in a discrete model or the density there in a continuous model. Independence gives the product

$$
L(\theta)=\prod_{i=1}^n p(x_i;\theta),\qquad
\ell(\theta)=\ln L(\theta)=\sum_{i=1}^n\ln p(x_i;\theta).
$$

The logarithm preserves order and turns multiplication into addition. Maximise $\ell$ where the likelihood is positive. Check any allowed endpoints too. An equation such as $\ell'(\theta)=0$ can miss a maximum on the boundary.

An estimator $T$ is **unbiased** if $ET=\theta$ for every allowed $\theta$. Imagine averaging the estimates from many fresh samples of the same size. This definition concerns the centre of that collection. It gives no guarantee that a particular estimate is close.

As the sample grows, a good estimator settles on the true value. That property is called **consistency**. An unbiased estimator whose variance goes to zero is consistent.

**Results worth knowing.** Derive them once, then use them to check your work.

| Model | $EX$ | Moments | Maximum likelihood |
| --- | --- | --- | --- |
| $P(\lambda)$ | $\lambda$ | $\bar x$ | $\bar x$ |
| $E(\lambda)$ | $1/\lambda$ | $1/\bar x$ | $1/\bar x$ |
| $B(m,p)$ with known $m$ | $mp$ | $\bar x/m$ | $\bar x/m$ |
| Geometric, values $1,2,\dots$ | $1/p$ | $1/\bar x$ | $1/\bar x$ |
| $N(\mu,\sigma^2)$, mean | $\mu$ | $\bar x$ | $\bar x$ |
| $N(\mu,\sigma^2)$, variance | – | $\sum(x_i-\bar x)^2/n$ | $\sum(x_i-\bar x)^2/n$ |
| $U(0,b)$ | $b/2$ | $2\bar x$ | $\max x_i$ |

The last row shows that the two methods can disagree.

## Worked example 1

Each log file uses $3$ kilobytes for a header and $2$ kilobytes per event. The number of events $Y$ per file follows $P(\lambda)$, a Poisson model with $EY=\lambda$. Independent files have sizes $7,5,11,9,5$ kilobytes. Estimate the mean number of events by moments. Is the rule unbiased?

1. Let $X$ be file size. The header occurs once per file, so $X=3+2Y$ and $EX=3+2\lambda$.
2. The sizes add to $37$ kilobytes. Their mean is $\bar x=37/5=7.4$.
3. Match the means. Solving $3+2\lambda=7.4$ gives $\hat\lambda=(7.4-3)/2=2.2$.
4. To check bias, return to the random sample. The rule is $T=(\bar X-3)/2$. Since $E\bar X=3+2\lambda$, we get $ET=(3+2\lambda-3)/2=\lambda$.

**Answer.** The unbiased moments estimator gives an estimated mean of $2.2$ events per file.

## Worked example 2

A plotter aims at a dot. The distances $r_i$ from the dot in millimetres are $0.6,1.2,0.9,1.5,0.8,1.1$. Assume the **squared** distances are independent and follow $E(\lambda)$ with rate $\lambda$. Estimate the rate by maximum likelihood. Then estimate the chance that the next mark lands farther than $1.5$ millimetres from the dot.

1. Set $x_i=r_i^2$. The model applies to these values. We have $n=6$, $\sum x_i=6.71$ and $\bar x=6.71/6\approx1.118$.
2. For $x\ge0$ the density is $\lambda e^{-\lambda x}$ with $\lambda>0$. Multiplying the densities gives $L(\lambda)=\lambda^n\exp(-\lambda\sum x_i)$.
3. Take logs and differentiate. We get $\ell(\lambda)=n\ln\lambda-\lambda\sum x_i$ and $\ell'(\lambda)=n/\lambda-\sum x_i$.
4. Setting the derivative to zero gives $\hat\lambda=n/\sum x_i=6/6.71\approx0.894$. The second derivative $-n/\lambda^2$ is negative throughout the allowed range. This point is the maximum.
5. As a check, $EX=1/\lambda$. Matching it to $\bar x$ gives the same rule. Agreement here does not establish unbiasedness.
6. A distance beyond $1.5$ means $X>1.5^2=2.25$. Insert the full rate estimate into the exponential upper tail $P\{X>2.25\}=e^{-2.25\lambda}$.

**Answer.** The estimated rate is $0.894$ per square millimetre, giving an estimated probability of $0.134$ for a mark outside the target radius.

## Worked example 3

This is the usual paper task: a density you have not seen before. The strength of a signal has density $p(x;\theta)=\frac{2x}{\theta}e^{-x^2/\theta}$ for $x>0$, where $\theta>0$. It is known that $E(X^2)=\theta$. Find the maximum likelihood estimator, the estimate for $1,2,2,3,1$, and check whether the estimator is unbiased.

1. Multiply the densities. The factors $2x_i$ do not contain $\theta$, so keep them together.

$$
L(\theta)=\frac{\prod 2x_i}{\theta^n}\,e^{-\frac1\theta\sum x_i^2}.
$$

2. Take logs. This gives $\ell(\theta)=\ln\prod2x_i-n\ln\theta-\frac1\theta\sum x_i^2$.
3. Differentiate by $\theta$. The first term is a constant and disappears.

$$
\ell'(\theta)=-\frac n\theta+\frac1{\theta^2}\sum x_i^2=0\quad\Rightarrow\quad\hat\theta=\frac1n\sum x_i^2.
$$

4. The derivative is positive below $\hat\theta$ and negative above it, so this is the maximum.
5. For the sample, $\sum x_i^2=1+4+4+9+1=19$ and $\hat\theta=19/5=3.8$.
6. For the bias, $E\hat\theta=\frac1n\sum E(X_i^2)=\frac1n\cdot n\theta=\theta$.

**Answer.** The estimator is the mean of the squares. It is unbiased, and here it gives $3.8$.

## Worked example 4

A variable takes the values $0$, $1$ and $3$ with probabilities $\frac{2p}5$, $\frac{3p}5$ and $1-p$. In a sample of $50$ these values came up $12$, $20$ and $18$ times. Estimate $p$ by both methods.

1. For moments, $EX=1\cdot\frac{3p}5+3(1-p)=3-\frac{12p}5$.
2. The sample mean is $\bar x=(0\cdot12+1\cdot20+3\cdot18)/50=74/50=1.48$.
3. Solving $3-\frac{12p}5=1.48$ gives $\hat p=\frac5{12}\cdot1.52\approx0.633$.
4. For maximum likelihood, the frequencies become exponents. With a constant $c$ that does not contain $p$, $L(p)=c\,p^{12+20}(1-p)^{18}$.
5. Then $\ell'(p)=\frac{32}p-\frac{18}{1-p}=0$, so $32(1-p)=18p$ and $\hat p=\frac{32}{50}=0.64$.

**Answer.** Moments give $0.633$ and maximum likelihood gives $0.64$.

## In R

For the files, the output gives mean size followed by mean event count.

```r
x <- c(7, 5, 11, 9, 5)
print(c(mean(x), (mean(x) - 3) / 2))
```

```text
[1] 7.4 2.2
```

For the plotter, `mle` minimises the negative log-likelihood. Write it as minus the sum of the logs of the densities. For Poisson data use `dpois`, and for binomial data `dbinom`. The positive lower bound keeps the search away from zero. The output gives the sum and mean of squared distances, the fitted rate, the formula result and the upper-tail probability.

```r
library(stats4)
r <- c(0.6, 1.2, 0.9, 1.5, 0.8, 1.1)
x <- r^2
nll <- function(lambda) -sum(log(dexp(x, rate = lambda)))
fit <- mle(nll, start = list(lambda = 1), lower = 0.001)
rate <- 1 / mean(x)
print(round(c(sum(x), mean(x), unname(coef(fit)), rate,
              pexp(1.5^2, rate, lower.tail = FALSE)), 3))
```

```text
[1] 6.710 1.118 0.894 0.894 0.134
```

At the colloquium, printing `fit` is enough. The estimate stands under `Coefficients`. Compare it with the formula, as we did here. The last digits can differ a little because `mle` searches step by step.

The other two examples need one line each.

```r
x <- c(1, 2, 2, 3, 1)
f <- c(12, 20, 18)
m <- sum(c(0, 1, 3) * f) / sum(f)
print(round(c(mean(x^2), m, (3 - m) * 5 / 12, (f[1] + f[2]) / sum(f)), 3))
```

```text
[1] 3.800 1.480 0.633 0.640
```

## Common mistakes

- Dividing the whole file size by the event size counts the header as data. Remove the header first.
- Fitting a model to distances changes the units of the rate. Square each distance before fitting this model.
- Treating the exponential mean as the rate reverses their relationship. Use $1/\bar x$ for the rate.
- Forgetting that a frequency is an exponent uses each value only once. Raise each probability to the number of times its value came up.
- Passing the log-likelihood directly to `mle` sends the search downhill. Give it the negative log-likelihood.
- Using `var(x)` for a normal variance MLE changes the divisor. With unknown mean, the MLE divides by $n$. The unbiased sample variance divides by $n-1$.

## Check yourself

The mean is always $0$ in the model $N(0,\sigma^2)$. Can you find $\sigma^2$ from the first moment?

::: details Answer
No. The first moment is $0$ for every $\sigma^2$, so it says nothing. Use the second moment, $E(X^2)=\sigma^2$.
:::

For a normal sample $2,4,6$ with unknown mean, what are the two variance estimates?

::: details Answer
The mean is $4$ and the squared deviations sum to $8$. The maximum likelihood estimate is $8/3\approx2.667$. The unbiased estimate is $8/2=4$.
:::

For which $c$ is $c(3X_1-X_2)$ an unbiased estimator of $\theta$ if $EX=2\theta$?

::: details Answer
Its expectation is $c(3-1)\cdot2\theta=4c\theta$. It must equal $\theta$, so $c=1/4$.
:::

## Practise this

- [Colloquium tasks: maximum likelihood in R](https://seishub.dev/selection.html?quiz=m3-colloquium-mle)
- [Estimators: method of moments and maximum likelihood](https://seishub.dev/selection.html?quiz=m3-estimators)
