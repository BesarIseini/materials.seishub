---
title: Bernoulli trials
description: Calculate exact counts and waiting times, find the most likely count and choose a normal or Poisson approximation.
---

# Bernoulli trials

## The idea

Imagine checking a row of seedlings for new leaves. You can inspect a fixed number and count how many have new leaves. You can also keep checking until you find the third one. Both questions use the same chance of success, but only the second requires the last inspection to be a success.

## Formulas

A Bernoulli scheme has a fixed number $n$ of independent trials. Each trial has two outcomes, with the same success probability $p$ and failure probability $q=1-p$. Choose what counts as success before calculating $p$.

For guessing among $m$ equally likely options with one correct answer, $p=1/m$. For a uniform point, divide the favourable length or area by the total. For two independent requirements in one trial, multiply their probabilities.

**When to use which**

| Question | Model or method |
| --- | --- |
| How many successes in $n$ trials? | $X\sim B(n,p)$, including independent draws with replacement. |
| How long through success $r$? | Negative binomial $NB(r,p)$, geometric $Geo(p)$ for $r=1$. |
| How many marked items without replacement? | Hypergeometric. With $m$ marked among $N$, all $n$ marked has probability $\binom mn/\binom Nn$, zero for $n>m$. Replace $m$ by $N-m$ for none marked. |
| How many arrivals in a fixed period? | A Poisson process with mean count $\lambda$ gives $P(\lambda)$. |
| Many trials with both $np$ and $nq$ large | de Moivre–Laplace near the centre. Use the local theorem for a point and the integral theorem for a range. |
| Many trials with rare successes and moderate $np$ | Approximate by $P(np)$. |

Any particular order with $k$ successes has probability $p^kq^{n-k}$. Choose their places to obtain

$$
P_n(k)=P\{X=k\}=\binom nk p^kq^{n-k},\qquad k=0,\ldots,n.
$$

Add these masses for a range. In particular $P\{X\ge k\}=1-P\{X\le k-1\}$ and $P\{X\ge1\}=1-q^n$.

Adding the success indicators gives $EX=np$ and $DX=npq$. Hence $E(X^2)=npq+(np)^2$. For each group estimate $p$ by its success fraction $X/n$. It is unbiased since $E(X/n)=np/n=p$.

Independent counts $X\sim B(n,p)$ and $Y\sim B(m,p)$ combine into $B(n+m,p)$ by joining the trials. For polynomial questions use $E(XY)=EX\cdot EY$ under independence and expand term by term.

## Worked example 1

Each of eight independently grown seedlings has probability $0.25$ of showing a new leaf. A tray qualifies if at least $37.5\%$ have one. Find the chance of exactly three and the chance that the tray qualifies.

1. For a required fraction $f$, take $\lceil nf\rceil$. Here the threshold is three. Exactly three has probability $\binom83(0.25)^3(0.75)^5\approx0.2076$.
2. The shorter sum covers zero, one and two. Subtract it from one.

$$
P\{X\ge3\}=1-\left[0.75^8+8(0.25)0.75^7+28(0.25)^2 0.75^6\right].
$$

3. For comparison, at least one has probability $1-0.75^8\approx0.8999$.

**Answer.** Exactly three has probability about $0.2076$, and the tray qualifies with probability about $0.3215$.

**Repeat the whole tray.** Call the unrounded tail $u$. The indicator of qualification follows $B(1,u)$. Among twelve independent trays the count $Y\sim B(12,u)$ gives $P\{Y\ge4\}\approx0.5724$. With many trays the integral approximation below also applies if both expected counts are large.

**Use the count as a test.** For $H_0:p=0.2$ against $H_a:p>0.2$, take critical domain $C=\{X\ge3\}$. Evaluate the same tail at each proposed $p$. At $0.2$ it is the type I error probability $0.2031$. At $0.25$ and $0.5$ the powers are about $0.3215$ and $0.8555$.

## Worked example 2

Keep the same success chance. How many independent seedlings give at least an $80\%$ chance of seeing a new leaf? What is the chance of finding the third success on inspection six?

1. For a target $0<\gamma<1$ and $0<p<1$, solve $q^n\le1-\gamma$. Dividing by the negative $\ln q$ reverses the inequality. Take $n=\lceil\ln(1-\gamma)/\ln q\rceil$.
2. Five inspections give about $0.7627$ and six give $0.8220$. This checks minimality.
3. Write $T_r$ for the trial of success $r$. Fix that last success and place the other $r-1$ among the preceding trials.

$$
P\{T_r=i\}=\binom{i-1}{r-1}p^rq^{i-r},\qquad i\ge r.
$$

4. Here $P\{T_3=6\}=10(0.25)^3(0.75)^3$. For a first success on trial four the calculation is $0.75^3(0.25)\approx0.1055$.

**Answer.** Six inspections suffice and the probability of the third success on inspection six is about $0.0659$.

For $T_3\ge6$, at most two successes occurred in the first five. This has probability about $0.8965$. If stopping at the $r$-th error, call an error a success in the model. More than half are wrong when $r/T_r>1/2$, or $T_r<2r$. Sum from trial $r$ through $2r-1$ using the error probability.

## Worked example 3

A parcel takes the express route with probability $0.4$, independently. Find the most likely express count among fourteen parcels and then among fifteen.

1. For $0<p<1$ compare neighbouring masses. Cancelling factorials gives

$$
\frac{P_n(k+1)}{P_n(k)}=\frac{n-k}{k+1}\frac pq.
$$

2. The ratio is at least one while $k\le np-q$. A most likely count $k_0$ therefore satisfies $np-q\le k_0\le np+p$.
3. For fourteen parcels, $5\le k_0\le6$. The ratio at five is one. For fifteen, $5.4\le k_0\le6.4$ leaves only six.

**Answer.** Five and six tie for fourteen parcels, while six alone is most likely for fifteen.

When the quiz asks for the smaller mode, enter five.

## Worked example 4

Each of $400$ independent frames needs a second exposure with probability $0.2$. Approximate the chance of exactly $90$ repeats and of $68$ through $90$ repeats. Find a capacity covering about $93.32\%$ of runs.

1. Set $\mu=np=80$, $s=\sqrt{npq}=8$ and $z_k=(k-\mu)/s$. Both expected counts are large. The table arguments are $z_{68}=-1.50$ and $z_{90}=1.25$.
2. **Local de Moivre–Laplace.** For $0<p<1$ fixed and $n$ large, use $P_n(k)\approx e^{-z_k^2/2}/\sqrt{2\pi npq}$ near the mean. One count occupies width $1/s$ on the standardised scale. Multiply the normal density by that width. In the form $e^{-x^2/2}/\sqrt a$, use $x=z_k$ and $a=2\pi npq$.

$$
P_n(90)\approx\frac{e^{-z_{90}^2/2} }{\sqrt{2\pi npq} }=\frac{e^{-1.25^2/2} }{8\sqrt{2\pi} }\approx0.0228.
$$

3. **Integral de Moivre–Laplace.** Use $P\{a\le X\le b\}\approx\Phi(z_b)-\Phi(z_a)$, where $\Phi$ is the standard normal distribution function. The course uses the stated endpoints without continuity correction.

$$
P\{68\le X\le90\}\approx\Phi(1.25)-\Phi(-1.50)\approx0.8275.
$$

4. A capacity of $90$ suffices with probability about $\Phi(1.25)=0.8944$. Overflow has probability about $0.1056$. For “at least $a$” use $1-\Phi(z_a)$ with the stated boundary too. For a target area $u$, solve $k\approx\mu+s\Phi^{-1}(u)$. Look up $0.9332$ inside the table. It gives $z\approx1.50$, so take $80+8(1.50)=92$.

**Answer.** The approximations are $0.0228$ and $0.8275$, with capacity about $92$ frames.

The exact point and interval probabilities are $0.0224$ and $0.8472$ to four decimals. To guarantee a probability threshold check the exact cumulative probabilities. For a table calculation round $z$ to two decimals. Keep full precision in R.

## Worked example 5

Each of $1200$ independent stamps has probability $0.0035$ of a smudge. Find $k$ so that the probability of fewer than $k$ smudges is close to $0.90$.

1. Successes are rare. Match the mean $EX=np=4.2$ and take $W\sim P(4.2)$.
2. Fewer than $k$ means sum through $k-1$. Use $P\{W<k\}=e^{-4.2}\sum_{j=0}^{k-1}4.2^j/j!$.
3. For $k=7,8$ the probabilities are about $0.8675,0.9361$. Compare distances to $0.90$.

**Answer.** Seven is closer, while eight is the first cutoff reaching at least $0.90$.

The exact binomial probabilities are about $0.8678$ and $0.9364$, giving the same choices.

## In R

| Task | Command |
| --- | --- |
| Exactly $k$ or at least $k$ | `dbinom(k,n,p)`, `1-pbinom(k-1,n,p)` |
| Trial of success $r$ | `dnbinom(i-r,r,p)` |
| Local, integral and inverse normal | `dnorm(z)/s`, `pnorm(z)`, `qnorm(a)` |
| Strict Poisson tail below $k$ | `ppois(k-1,lambda)` |

Check the tray, the batch and the rejection probabilities.

```r
n <- 8
p <- .25
u <- pbinom(2,n,p,lower.tail=FALSE)
print(round(c(dbinom(3,n,p),1-dbinom(0,n,p),u,
              pbinom(3,12,u,lower.tail=FALSE)), 4))
print(round(pbinom(2,n,c(.2,.25,.5),lower.tail=FALSE), 4))
```

```text
[1] 0.2076 0.8999 0.3215 0.5724
[1] 0.2031 0.3215 0.8555
```

Check the smallest trial count and the waiting times.

```r
p <- .25
m <- ceiling(log(.2)/log(1-p))
print(c(m, 1-(1-p)^c(m-1,m)))
print(round(c(dgeom(3,p), dnbinom(3,3,p),
              pnbinom(2,3,p,lower.tail=FALSE)), 4))
```

```text
[1] 6.0000000 0.7626953 0.8220215
[1] 0.1055 0.0659 0.8965
```

Compare every mass to the maximum, allowing for floating point error.

```r
for (n in c(14,15)) {
  p <- .4
  k <- 0:n
  prob <- dbinom(k,n,p)
  print(c(n*p-(1-p), n*p+p))
  print(k[abs(prob-max(prob)) < 1e-12])
}
```

```text
[1] 5 6
[1] 5 6
[1] 5.4 6.4
[1] 6
```

Compare the two approximations with exact answers.

```r
n <- 400
p <- .2
mu <- n*p
s <- sqrt(n*p*(1-p))
z <- (c(68,90)-mu)/s
print(c(mu,s,z))
print(round(c(dnorm(z[2])/s, diff(pnorm(z)),
              pnorm(z[2],lower.tail=FALSE),pnorm(z[2])), 4))
print(round(c(dbinom(90,n,p), pbinom(90,n,p)-pbinom(67,n,p)),4))
print(round(c(qnorm(.9332),mu+s*qnorm(.9332)), 2))
```

```text
[1] 80.00  8.00 -1.50  1.25
[1] 0.0228 0.8275 0.1056 0.8944
[1] 0.0224 0.8472
[1]  1.5 92.0
```

Check neighbouring Poisson cutoffs against the binomial.

```r
n <- 1200
p <- .0035
lambda <- n*p
j <- qpois(.90,lambda)
k <- j+0:2
print(lambda)
print(rbind(k, poisson=round(ppois(k-1,lambda),4),
               exact=round(pbinom(k-1,n,p),4)))
```

```text
[1] 4.2
          [,1]   [,2]   [,3]
k       7.0000 8.0000 9.0000
poisson 0.8675 0.9361 0.9721
exact   0.8678 0.9364 0.9723
```

## Common mistakes

- Subtracting through $k$ loses exactly $k$. Stop at $k-1$ for at least $k$.
- Counting all inspection orders ignores the stopping rule. Fix the final success.
- R counts failures before success $r$. Subtract $r$ from the trial number.
- A density alone has the wrong scale for one count. Divide by $s$.
- Rounding $np$ can miss a tie. Use the mode interval.

## Check yourself

Two independent spins each pay $0,1,3$ with probabilities $0.5,0.3,0.2$. Find the law of the number of top prizes and the chance of a total at most two.

::: details Answer
The count follows $B(2,0.2)$. Both spins must avoid the top prize, giving $0.8^2=0.64$.
:::

For $36$ independent waits through success three, $\bar t=8$ and $s=2$. Estimate $p$. Is the mean below nine at level $0.05$?

::: details Answer
$ET_3=3/p$ gives $\hat p=3/8=0.375$. For $H_0:\mu=9$, $H_a:\mu<9$, the course large-sample test gives $z_0=(8-9)/(2/\sqrt{36})=-3<-1.645$. Reject $H_0$.
:::

For the frames, compare Chebyshev and the normal approximation for $64<X<96$.

::: details Answer
Chebyshev gives $P\{\lvert X-EX\rvert\ge e\}\le DX/e^2$ for $e>0$ and finite variance. Inside two standard deviations the lower bound is $1-1/2^2=0.75$. The normal estimate is $2\Phi(2.00)-1\approx0.9545$.
:::

## Practise this

- [Bernoulli trials](https://seishub.dev/selection.html?quiz=m3-bernoulli)
