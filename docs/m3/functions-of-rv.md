---
title: Functions of random variables
description: Find the probabilities or density of a transformed variable by working back to the inputs that produce each result.
---

# Functions of random variables

## The idea

A camera records how far a mark lands from the centre of a line. The mark can land to the left or to the right. Once you square the signed distance, the record loses that distinction. To find how often a result occurs, ask which original positions could have produced it. Sometimes the number of possible positions changes halfway through the calculation.

## Formulas

Write $Y=g(X)$ for the new reading. First find its **range**, the values that $g$ can produce from the allowed inputs.

**When to use which**

| Input | What to do |
| --- | --- |
| Discrete $X$ | Add $P\{X=x\}$ over all $x$ giving the same output. |
| Continuous $X$, strictly increasing $g$ | Inside the range use $F_Y(y)=F_X(g^{-1}(y))$. |
| Continuous $X$, strictly decreasing $g$ | Reverse the inequality and use $1-F_X(g^{-1}(y))$. |
| Several possible inputs | Solve $g(X)<y$ and keep only the allowed parts of the event. |
| A discrete pair $(X,W)$ | Add the joint probabilities of the pairs giving the required result. |

For a continuous input the course writes $F_X(x)=P\{X<x\}$. For the transformations here, find $F_Y(y)=P\{g(X)<y\}$ and differentiate to get the density $p_Y(y)$. Below the range the distribution function is zero. Above the range it is one. The density is zero outside the range.

**A discrete example.** Let $X$ take $-1,0,1$ with probabilities $0.2,0.5,0.3$, and let $Y=X^2$. Both $-1$ and $1$ give $Y=1$, so add them: $P\{Y=1\}=0.2+0.3=0.5$ and $P\{Y=0\}=0.5$.

**Useful shortcuts**

| Input | Output | Result |
| --- | --- | --- |
| Any $X$ | $Y=aX+b$ | $EY=aEX+b$, $DY=a^2DX$ |
| $X\sim N(\mu,\sigma^2)$, $a\ne0$ | $Y=aX+b$ | $Y\sim N(a\mu+b,\ a^2\sigma^2)$ |
| $X\sim E(\lambda)$, $a>0$ | $Y=aX$ | $Y\sim E(\lambda/a)$ |
| $X\sim U(0,a)$ | $Y=X^2$ | $F_Y(y)=\sqrt y/a$ on $0<y<a^2$ |
| $Z\sim N(0,1)$, $c>0$ | $Y=Z^2$ | $P\{Y<c\}=2\Phi(\sqrt c)-1$ |
| $U\sim U(0,1)$ | $Y=-\ln(1-U)/\lambda$ | $Y\sim E(\lambda)$ |
| Two fair dice | $M$, the larger one | $P\{M=k\}=(2k-1)/36$ |

Three of these need a word of explanation:

- **Exponential.** A longer time scale lowers the rate. If a time is doubled, the rate is halved.
- **From a uniform number to an exponential one.** Solve $U=1-e^{-\lambda Y}$ for $Y$. This is how a computer generates such values.
- **The larger of two dice.** Both dice must be at most $k$, which has probability $(k/6)^2$. Subtract the same expression for $k-1$.

For a **binomial** $X$ and $Y=aX+b$, go back to $X$ first. If $X\sim B(7,0.3)$ and $Y=3X+2$, then $Y=11$ means $X=3$, so $P\{Y=11\}=\binom73 0.3^3 0.7^4\approx0.227$. With $EX=np=2.1$ and $DX=np(1-p)=1.47$ we get $EY=8.3$ and $DY=9\cdot1.47=13.23$.

For **two independent** discrete inputs, multiply the two probabilities for each pair, then add the pairs with the same result. If they are dependent, use the joint table.

## Worked example 1

A square tile has a random side length $X\sim U(2,6)$. Find the distribution function and density of its area $Y=X^2$. Evaluate both at $12$.

1. The area lies between $4$ and $36$. Only the positive root is possible.
2. Inside this interval, $Y<y$ means $2<X<\sqrt y$. Divide the length of that interval by the full length $6-2=4$.
3. Differentiate the middle expression. The derivative of $\sqrt y$ is $1/(2\sqrt y)$.

$$
F_Y(y)=\begin{cases}
0 & y\le4,\\
(\sqrt y-2)/4 & 4<y<36,\\
1 & y\ge36.
\end{cases}
\qquad
p_Y(y)=\begin{cases}
1/(8\sqrt y) & 4<y<36,\\
0 & \text{elsewhere}.
\end{cases}
$$

**Answer.** The probability $P\{Y<12\}$ is about $0.366$ and the density $p_Y(12)$ is about $0.036$.

For $X\sim U(0,a)$ the same length argument gives $F_Y(y)=\sqrt y/a$ and $p_Y(y)=1/(2a\sqrt y)$ on $0<y<a^2$. Extend the distribution function by zero and one as above.

## Worked example 2

A square patch has area $X\sim E(0.32)$. Find the distribution function and density of its side length $Y=\sqrt X$. Evaluate both at $1.75$.

1. For $y\le0$, take $F_Y(y)=p_Y(y)=0$.
2. For $y>0$, square the threshold. This gives $F_Y(y)=P\{X<y^2\}=1-e^{-0.32y^2}$.
3. The chain rule supplies a factor $2y$, so $p_Y(y)=0.64y e^{-0.32y^2}$ for $y>0$.
4. At $y=1.75$ the exponent is $-0.32(1.75)^2=-0.98$.

**Answer.** The probability of a side shorter than $1.75$ is about $0.625$ and the density there is about $0.420$.

## Worked example 3

A signed error has density $p_X(x)=(2-\lvert x\rvert)/4$ for $-2<x<2$ and zero elsewhere. A display shows either a score $A=6-X^2$ or a cost $B=6+X^2$. Find both densities and evaluate $p_A(5.36)$ and $p_B(8.25)$.

1. Since $0\le X^2<4$, the score lies in $(2,6]$ and the cost in $[6,10)$.
2. For $0<u<4$, write $G(u)=P\{X^2<u\}=F_X(\sqrt u)-F_X(-\sqrt u)$. The two endpoints move apart as $u$ grows.
3. Differentiate both ends. The negative root contributes positively because its derivative and the subtraction each supply a minus sign.

$$
G'(u)=\frac{p_X(\sqrt u)+p_X(-\sqrt u)}{2\sqrt u}
=\frac{2-\sqrt u}{4\sqrt u}.
$$

4. For $2<y<6$, the score falls below $y$ when $X^2>6-y$. Hence $F_A(y)=1-G(6-y)$. For $6<y<10$, the cost gives $F_B(y)=G(y-6)$.
5. Differentiate again using the chain rule. For the score the two minus signs cancel. Write $d(u)=(2-\sqrt u)/(4\sqrt u)$ for the derivative above. The final densities are

$$
p_A(y)=\begin{cases}
d(6-y) & 2<y<6,\\
0 & \text{elsewhere},
\end{cases}
\qquad
p_B(y)=\begin{cases}
d(y-6) & 6<y<10,\\
0 & \text{elsewhere}.
\end{cases}
$$

**Answer.** Using $u=0.64$ and $u=2.25$ respectively gives $p_A(5.36)=0.375$ and $p_B(8.25)\approx0.083$.

## Worked example 4

A mark lands uniformly along a line from $-2$ to $5$. For its squared position $Y=X^2$, find the density and calculate $p_Y(1.44)$ and $P\{Y<12.25\}$.

1. The range is $[0,25)$. The event $-\sqrt y<X<\sqrt y$ must stay inside the original interval.
2. Until $y=4$ both roots fit. After that the left endpoint stays at $-2$. Divide the available length by $7$, then differentiate each piece.

$$
F_Y(y)=\begin{cases}
0 & y\le0,\\
2\sqrt y/7 & 0<y\le4,\\
(\sqrt y+2)/7 & 4<y<25,\\
1 & y\ge25.
\end{cases}
$$

$$
p_Y(y)=\begin{cases}
1/(7\sqrt y) & 0<y<4,\\
1/(14\sqrt y) & 4<y<25,\\
0 & \text{elsewhere}.
\end{cases}
$$

3. The two formulas for the distribution function meet at $y=4$. The density can be assigned any value at that single point without changing a probability.
4. The first root is $1.2$ and the second is $3.5$. Only the first has its negative partner inside the interval. Use $1/(7\cdot1.2)$ for the density and $(3.5+2)/7$ for the probability.

**Answer.** The density at $1.44$ is about $0.119$ and the probability below $12.25$ is about $0.786$.

## In R

| Task | Command |
| --- | --- |
| Uniform area and density at the input | `punif(x, a, b)`, `dunif(x, a, b)` |
| Exponential area and density | `pexp(x, rate)`, `dexp(x, rate)` |
| Binomial point probability | `dbinom(k, n, p)` |
| Standard normal left area | `pnorm(z)` |

For the tile and the patch, print the probability and then the density.

```r
y <- 12
print(round(c(punif(sqrt(y), 2, 6),
              dunif(sqrt(y), 2, 6)/(2*sqrt(y))), 3))
```

```text
[1] 0.366 0.036
```

```r
y <- 1.75
print(round(c(pexp(y^2, rate = .32),
              2*y*dexp(y^2, rate = .32)), 3))
```

```text
[1] 0.625 0.420
```

For the score and cost, add both root contributions.

```r
px <- function(x) pmax(2 - abs(x), 0) / 4
d <- function(u) (px(-sqrt(u)) + px(sqrt(u))) / (2*sqrt(u))
print(round(c(d(6-5.36), d(8.25-6)), 3))
```

```text
[1] 0.375 0.083
```

For the mark, print both probabilities and then both densities.

```r
y <- c(1.44, 12.25)
u <- sqrt(y)
print(round(punif(u, -2, 5) - punif(-u, -2, 5), 3))
print(round((dunif(u, -2, 5) + dunif(-u, -2, 5))/(2*u), 3))
```

```text
[1] 0.343 0.786
[1] 0.119 0.020
```

## Common mistakes

- Keeping duplicate outputs splits their probability. Combine matching rows.
- Keeping only the positive root loses possible inputs. Check each root against the original range.
- Substituting into a density alone misses the change in scale. Differentiate the distribution function.
- Treating a density as a probability confuses height with area. Use the distribution function for a threshold.

## Check yourself

$X$ takes $-3,0,2,3$ with probabilities $0.15,0.25,0.40,0.20$. Find the law of $X^2$ and $P\{3X-4>0\}$.

::: details Answer
The squares $0,4,9$ have probabilities $0.25,0.40,0.35$. Only $2$ and $3$ exceed $4/3$, giving $0.60$.
:::

For $X\sim N(4,4)$ and $Y=7-3X$, find $EY$, $DY$ and $P\{Y>2\}$ using a table.

::: details Answer
$EY=-5$ and $DY=36$. The standard deviation is $6$. Round $z=7/6$ to $1.17$ for the table, giving $1-\Phi(1.17)\approx0.121$.
:::

Independent $X,W$ take $(0,2)$ and $(1,3)$ with probabilities $(0.35,0.65)$ and $(0.60,0.40)$ respectively. Find the sum's law and $P\{XW=0\}$.

::: details Answer
Sums $1,3,5$ have probabilities $0.21,0.53,0.26$. The middle comes from $0+3$ and $2+1$. Only $X$ can be zero, so the product is zero with probability $0.35$.
:::

## Practise this

- [Colloquium tasks: functions of random variables](https://seishub.dev/selection.html?quiz=m3-colloquium-functions)
- [Functions of random variables](https://seishub.dev/selection.html?quiz=m3-functions-of-rv)
