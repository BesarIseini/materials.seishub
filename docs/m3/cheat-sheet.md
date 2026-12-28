---
title: Mathematics 3 cheat sheet
description: The formulas and R commands of both midterms on two A4 pages, one page for each midterm.
---

# Mathematics 3 cheat sheet

## First midterm

### Counting

Multiply choices made one after another. Add cases that can't happen together. At least one = all minus none.

| Choose $k$ from $n$ | No repeats | Repeats |
| --- | --- | --- |
| order matters | $n!/(n-k)!$ | $n^k$ |
| order doesn't | $\binom nk$ | $\binom{n+k-1}k$ |

**Arrange** $n$ objects: in a line $n!$, around a circle $(n-1)!$, with identical copies $n!/(n_1!\cdots n_r!)$.

**Share** $k$ identical items among $n$ boxes: $\binom{n+k-1}k$. With no box empty: $\binom{k-1}{n-1}$.

## Events

| Words | Event | Probability |
| --- | --- | --- |
| not $A$ | $\bar A$ | $1-P(A)$ |
| at least one | $A\cup B$ | $P(A)+P(B)-P(AB)$ |
| only $A$ | $A\bar B$ | $P(A)-P(AB)$ |
| exactly one | $A\bar B+\bar AB$ | $P(A)+P(B)-2P(AB)$ |
| neither | $\bar A\bar B=\overline{A\cup B}$ | $1-P(A\cup B)$ |
| not both | $\bar A\cup\bar B=\overline{AB}$ | $1-P(AB)$ |

**Axioms:** $P(A)\ge0$, $P(\Omega)=1$, and probabilities of pairwise disjoint events add up.

**Classical:** favourable / all, if the outcomes are finitely many and equally likely. **Geometric:** favourable length or area / the whole.

## Conditional probability and Bayes

**Conditional:** $P(A\mid B)=P(AB)/P(B)$. **Product:** $P(AB)=P(B)P(A\mid B)$.

**Independent:** $P(AB)=P(A)P(B)$. Not the same as disjoint ($AB=\emptyset$).

**Total probability**, hypotheses $H_i$ disjoint and covering $\Omega$: $P(A)=\sum_iP(H_i)P(A\mid H_i)$.

**Bayes:** $P(H_j\mid A)=P(H_j)P(A\mid H_j)/P(A)$.

**System** of independent parts: in series $\prod p_i$, in parallel $1-\prod(1-p_i)$.

## Bernoulli trials

$n$ independent trials, success $p$, $q=1-p$: $P_n(k)=\binom nkp^kq^{n-k}$. At least one: $1-q^n$.

**Most likely number:** $np-q\le k_0\le np+p$.

**Large $n$, small $p$:** Poisson with $\lambda=np$.

**Large $np$ and $nq$**, with $z_k=(k-np)/\sqrt{npq}$: for one value $P_n(k)\approx e^{-z_k^2/2}/\sqrt{2\pi npq}$, from $a$ to $b$ successes $\Phi(z_b)-\Phi(z_a)$ (no continuity correction).

## Random variables

$F(x)=P\{X<x\}$, strictly less. $P\{a\le X<b\}=F(b)-F(a)$. The jump at $x$ is $P\{X=x\}$.

| Law | $P\{X=j\}$ | R |
| --- | --- | --- |
| $B(n,p)$ | $\binom njp^jq^{n-j}$ | `dbinom(j,n,p)` |
| $Geo(p)$ | $q^{j-1}p$ | `dgeom(j-1,p)` |
| $NB(r,p)$ | $\binom{j-1}{r-1}p^rq^{j-r}$ | `dnbinom(j-r,r,p)` |
| $P(\lambda)$ | $e^{-\lambda}\lambda^j/j!$ | `dpois(j,l)` |
| hypergeom. | $\binom mj\binom{N-m}{n-j}/\binom Nn$ | `dhyper(j,m,N-m,n)` |

$Geo$ and $NB$ count **all trials** up to the first and the $r$-th success. Hypergeometric: $n$ drawn without replacement from $N$, of which $m$ are marked.

**`p…` in R includes the value:** $P\{X\le k\}$ is `pbinom(k,n,p)`, so $P\{X\ge k\}$ is `1-pbinom(k-1,n,p)`.

**Density:** $p(x)=F'(x)$, $\int_{-\infty}^\infty p=1$, $P\{a<X<b\}=\int_a^bp(x)\,dx$, $F(x)=\int_{-\infty}^xp(t)\,dt$.

| Law | Density | R |
| --- | --- | --- |
| $U(a,b)$ | $1/(b-a)$ on $(a,b)$ | `punif(x,a,b)` |
| $E(\lambda)$ | $\lambda e^{-\lambda x}$, $x>0$ | `pexp(x,l)` |
| $N(\mu,\sigma^2)$ | $e^{-(x-\mu)^2/(2\sigma^2)}/(\sigma\sqrt{2\pi})$ | `pnorm(x,m,s)` |

$E(\lambda)$: $P\{X>t\}=e^{-\lambda t}$. $N(\mu,\sigma^2)$: $F(x)=\Phi\left(\frac{x-\mu}\sigma\right)$, $\Phi(-z)=1-\Phi(z)$.

## Random vectors

$p_{ij}=P\{X=x_i,Y=y_j\}$, $X$ in the columns, $Y$ in the rows. All cells add up to 1.

**Marginals:** column sums $p_i$ for $X$, row sums $q_j$ for $Y$. **Given $Y=y_j$:** divide row $j$ by $q_j$.

**Independent:** $p_{ij}=p_iq_j$ in **every** cell. $F(x,y)=P\{X<x,Y<y\}$: add the matching cells.

## Second midterm

### Functions and moments

**$Y=g(X)$:** discrete: add the probabilities of equal values. Continuous: find $F_Y(y)=P\{g(X)<y\}$, then differentiate.

$EX=\sum x_ip_i$ or $\int xp(x)\,dx$. $E\,g(X)=\sum g(x_i)p_i$ or $\int g(x)p(x)\,dx$.

$DX=E(X^2)-(EX)^2$. $E(aX+b)=aEX+b$, $D(aX+b)=a^2DX$.

$c_{XY}=E(XY)-EX\,EY$, $\rho=c_{XY}/\sqrt{DX\,DY}$.

$D(aX+bY)=a^2DX+b^2DY+2ab\,c_{XY}$. Independent: $c_{XY}=0$.

**Chebyshev:** $P\{\lvert X-EX\rvert\ge\varepsilon\}\le DX/\varepsilon^2$.

| Law | $EX$ | $DX$ |
| --- | --- | --- |
| $B(n,p)$ | $np$ | $npq$ |
| $Geo(p)$; $NB(r,p)$ | $1/p$; $r/p$ | $q/p^2$; $rq/p^2$ |
| $P(\lambda)$ | $\lambda$ | $\lambda$ |
| $U(a,b)$ | $(a+b)/2$ | $(b-a)^2/12$ |
| $E(\lambda)$ | $1/\lambda$ | $1/\lambda^2$ |
| $N(\mu,\sigma^2)$ | $\mu$ | $\sigma^2$ |

## Samples and estimators

$\bar x$ `mean(x)`, $s^2=\sum(x_i-\bar x)^2/(n-1)$ `var(x)`, $s$ `sd(x)`, quartiles `quantile(x,type=2)`, $IQR=q_3-q_1$.

**CLT**, large $n$: $\sum X_i\approx N(n\mu,n\sigma^2)$, $\bar X\approx N(\mu,\sigma^2/n)$. Then $z=\frac{a-EY}{\sqrt{DY}}$ and $\Phi(z)$ = `pnorm(z)`.

**Simulate:** `x <- rexp(1e5,l)`, then `mean(x>=a)` estimates $P\{X\ge a\}$.

**Moments:** solve $EX=\bar x$. **ML:** maximise $\sum\ln p(x_i;\theta)$. **Unbiased:** $E\hat\theta=\theta$.

**$\chi^2_\nu$** is a sum of $\nu$ squares of independent $N(0,1)$. $t_\nu=Z/\sqrt{\chi^2_\nu/\nu}$, $F_{\nu,w}=(\chi^2_\nu/\nu)/(\chi^2_w/w)$.

## Tests

$H_0$ has the $=$. Reject if the statistic is in $C$, or if the p-value is below $\alpha$. Type I error $\alpha$, type II $\beta$, power $1-\beta$.

| $H_a$ | $C$ | `alternative=` |
| --- | --- | --- |
| $>$ | above $q_\alpha$ | `"greater"` |
| $<$ | below $-q_\alpha$ | `"less"` |
| $\ne$ | beyond $\pm q_{\alpha/2}$ | `"two.sided"` |

$q_a$ cuts off area $a$ on the **right**: `qnorm(1-a)` for $Z_0$, `qt(1-a,v)` for $T_0$.

**p-value** from $Z_0$: right `1-pnorm(z0)`, left `pnorm(z0)`, two-sided `2*pnorm(-abs(z0))`. From $T_0$: `pt(t0,v)` instead of `pnorm(z0)`.

**Mean, $\sigma$ known** (or $n$ large, with $S$): $Z_0=(\bar X-\mu_0)\sqrt n/\sigma$.

**Mean, $\sigma$ unknown**, normal: $T_0=(\bar X-\mu_0)\sqrt n/S\sim t_{n-1}$. `t.test(x,mu=m0)`

**Pairs:** the same with the differences. `t.test(x,y,paired=TRUE)`

**Two means**, normal, equal variances: $T_0=\frac{\bar X-\bar Y}{S_p\sqrt{1/n+1/m}}\sim t_{n+m-2}$, $S_p^2=\frac{(n-1)S_X^2+(m-1)S_Y^2}{n+m-2}$. `t.test(x,y,var.equal=TRUE)`

**Two means, large samples:** $Z_0=(\bar X-\bar Y)/\sqrt{S_X^2/n+S_Y^2/m}$.

**Proportion:** $Z_0=(\hat p-p_0)/\sqrt{p_0(1-p_0)/n}$. Small $n$, $C=\{X\ge k\}$: `1-pbinom(k-1,n,p0)`.

**Variance**, normal: $(n-1)S^2/\sigma_0^2\sim\chi^2_{n-1}$. **Two variances:** $S_X^2/S_Y^2\sim F_{n-1,m-1}$. `var.test(x,y)`

**Fit:** $\chi_0^2=\sum(N_k-np_k)^2/(np_k)$, $\nu=r-1-s$ with $r$ classes and $s$ estimated parameters. `chisq.test(obs,p=probs)` (only if $s=0$)

**Independence:** $\chi_0^2=\sum(n_{ij}-E_{ij})^2/E_{ij}$ with $E_{ij}$ = row sum · column sum $/n$, $\nu=(r-1)(k-1)$. `chisq.test(tab,correct=FALSE)`

Both $\chi^2$ tests: reject above `qchisq(1-alpha,v)`. All expected counts at least 5, otherwise merge classes.

## Confidence intervals

Confidence $1-\alpha$, so $q_{\alpha/2}$ is `qnorm(1-alpha/2)` or `qt(1-alpha/2,n-1)`.

| For | Interval |
| --- | --- |
| $\mu$, $\sigma$ known or $n$ large | $\bar x\pm z_{\alpha/2}\,\sigma/\sqrt n$ |
| $\mu$, $\sigma$ unknown, normal | $\bar x\pm t_{\alpha/2}\,s/\sqrt n$ |
| $\sigma^2$, normal | $\frac{(n-1)s^2}{\chi^2_{\alpha/2}}$ to $\frac{(n-1)s^2}{\chi^2_{1-\alpha/2}}$ |
| proportion, $n$ large | $\hat p\pm z_{\alpha/2}\sqrt{\hat p(1-\hat p)/n}$ |

`t.test(x,conf.level=0.95)$conf.int` gives the second one.

**Sample size** for margin $e$, round up: $(z_{\alpha/2}\sigma/e)^2$ or $z_{\alpha/2}^2\,p(1-p)/e^2$ (no idea of $p$: use 0.5).

## Regression

$SS_x=\sum(x_i-\bar x)^2$, $SS_{xy}=\sum(x_i-\bar x)(y_i-\bar y)$, $r=SS_{xy}/\sqrt{SS_xSS_y}$. `cor(x,y)`

$\hat y=ax+b$, $a=SS_{xy}/SS_x=r\,s_y/s_x$, $b=\bar y-a\bar x$, residual $y_i-\hat y_i$. `lm(y~x)`
