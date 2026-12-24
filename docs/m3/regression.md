---
title: Correlation and regression
description: Measure a linear relationship, fit the line in the right direction and use it to predict a value.
---

# Correlation and regression

## The idea

Record page coverage and ink use for each print job. Plot the pairs to see whether the readings rise together. Correlation describes how closely the points follow a straight line. Regression lets you use one measurement to predict the other. Decide which measurement you know first.

## Formulas

**When to use which**

| What the task gives you | What to calculate |
| --- | --- |
| Paired observations | Centre both columns and calculate the three sums below. |
| Means and centred sums | Divide the cross-product sum by the predictor's sum of squares. |
| Means, standard deviations and correlation | Multiply $r$ by the response deviation divided by the predictor deviation. |
| A joint probability table | Weight each pair by its probability to find the population moments. |
| A scatter plot | Read direction from the trend and strength from how tightly the points follow a line. |

For $n$ pairs $(x_i,y_i)$, let $\bar x,\bar y$ be the sample means and $s_x,s_y$ the sample standard deviations. Write

$$
SS_x=\sum_i(x_i-\bar x)^2,\quad SS_y=\sum_i(y_i-\bar y)^2,
$$

$$
SS_{xy}=\sum_i(x_i-\bar x)(y_i-\bar y),\qquad
r=\frac{SS_{xy} }{\sqrt{SS_x SS_y} }.
$$

**Reading the sign.** Deviations with matching signs add to $SS_{xy}$. Opposite signs subtract. If either variable is constant, the denominator is zero and correlation is undefined.

| Value | What the points show |
| --- | --- |
| $r=1$ or $r=-1$ | Every point lies on one rising or falling line respectively. |
| $\lvert r\rvert$ near $1$ | A strong linear trend. The sign gives the direction. |
| $r$ near $0$ | Little linear trend. A curve may still fit closely. |

Always $-1\le r\le1$ when defined. Correlation alone cannot establish cause or rule out dependence. Plot the pairs first. One unusual point can change the slope considerably.

**Which variable comes first?** The response is the quantity you want to predict. A hat marks a fitted value.

| Given | Predict | Slope $\beta_1$ | Intercept $\beta_0$ |
| --- | --- | --- | --- |
| $x$ | $\hat y$ | $SS_{xy}/SS_x=r s_y/s_x$ | $\bar y-\beta_1\bar x$ |
| $y$ | $\hat x$ | $SS_{xy}/SS_y=r s_x/s_y$ | $\bar x-\beta_1\bar y$ |

Both lines pass through $(\bar x,\bar y)$. Swapping the columns leaves $r$ unchanged. It changes which errors we minimise.

**Least squares.** The course model is $Y_i=\beta_0+\beta_1x_i+\varepsilon_i$. The $x_i$ are treated as fixed. The mean follows a line and the errors are independent $N(0,\sigma^2)$ with the same variance at every $x$. You can still calculate a descriptive line without assuming normal errors.

In the notation $\hat y=ax+b$, $a$ is the fitted slope and $b$ the fitted intercept. The residual $e_i=y_i-\hat y_i$ measures the signed **vertical** gap. To fit both coefficients minimise

$$
S(a,b)=\sum_i(y_i-ax_i-b)^2.
$$

Set $\partial S/\partial a=0$ and $\partial S/\partial b=0$. These give $\sum_i x_i e_i=0$ and $\sum_i e_i=0$. Solving them gives the first row of the prediction table when $SS_x>0$.

![A point above a rising line. A solid vertical segment joins it to the line: this is the residual. A shorter dashed segment meets the line at a right angle and is not used.](/m3/residual.svg)

## Worked example 1

For sketching time $X$ in minutes and shape count $Y$, a studio reports $\bar x=48$, $s_x=8$, $\bar y=30$, $s_y=5$ and $r=0.625$. Estimate sketching time for a drawing with $37$ shapes.

1. Time is the response. Fit $X$ on $Y$.
2. The slope is $0.625\cdot8/5=1$ minute per shape.
3. The intercept is $48-1\cdot30=18$. The line is $\hat x=18+y$.
4. Check the centre first. At $y=30$ the line gives $48$. Now substitute $37$.

**Answer.** The fitted sketching time is $55$ minutes.

## Worked example 2

A workshop measures insulation thickness $x$ in millimetres and heat loss $y$ in watts. Find the correlation, fit a line and predict the loss at $9$ millimetres. Find the residual for the third panel.

| $x$ | 2 | 4 | 6 | 8 | 10 | 12 |
| --- | --- | --- | --- | --- | --- | --- |
| $y$ | 33 | 28 | 29 | 23 | 20 | 17 |

1. The means are $\bar x=7$ and $\bar y=25$. For the first pair the centred values are $-5$ and $8$, giving a cross-product of $-40$.
2. Repeat across the rows. The sums are $SS_x=70$, $SS_y=182$ and $SS_{xy}=-110$.
3. We get $r=-110/\sqrt{70\cdot182}\approx-0.9746$. The trend is strongly negative. The third panel breaks the downward trend.
4. Given centred sums and means, start here. The slope is $-110/70=-11/7$ and the intercept is $25-(-11/7)7=36$. We need $SS_y$ only for the correlation.
5. Substitute into $\hat y=36-11x/7$. At $x=9$ the prediction is $21.8571$ watts to four decimals.
6. For the third panel, $\hat y(6)\approx26.5714$. The observed loss is $29$, so the residual is approximately $+2.4286$ watts.

**Answer.** The prediction is $21.86$ watts and the third residual is positive.

## Worked example 3

At a gallery, $X$ counts audio guides and $Y$ indicates a map request. Find covariance and correlation.

| $Y$ by $X$ | 0 | 1 | 2 | Total |
| --- | --- | --- | --- | --- |
| 0 | 0.16 | 0.24 | 0.10 | 0.50 |
| 1 | 0.04 | 0.21 | 0.25 | 0.50 |
| Total | 0.20 | 0.45 | 0.35 | 1 |

1. The column totals give $EX=1.15$ and $E(X^2)=1.85$. Thus $DX=1.85-1.15^2=0.5275$.
2. The row totals give $EY=0.5$ and $DY=0.25$.
3. Multiply each cell probability by $xy$. Only two products survive, giving $E(XY)=0.21+2\cdot0.25=0.71$.
4. Calculate $\mathrm{cov}(X,Y)=E(XY)-EX\cdot EY=0.135$. For a probability law use $\rho=\mathrm{cov}(X,Y)/\sqrt{DX\,DY}$.

**Answer.** The covariance is $0.135$ and the population correlation is approximately $0.3718$.

## Worked example 4

Four independent switches each turn on with probability $0.5$. Let $X$ count lit switches among the first two and $Y$ among all four. Build the joint law. What happens if the display counts switches that are off instead?

1. Write $Y=X+W$, where $W$ counts the last two. Both counts follow $B(2,0.5)$ independently. Multiply $P\{X=x\}$ by $P\{W=y-x\}$ for each cell.
2. Each of the $16$ patterns has equal probability. Divide every entry below by $16$ to obtain the probabilities.

| $Y$ by $X$ | 0 | 1 | 2 |
| --- | --- | --- | --- |
| 0 | 1 | 0 | 0 |
| 1 | 2 | 2 | 0 |
| 2 | 1 | 4 | 1 |
| 3 | 0 | 2 | 2 |
| 4 | 0 | 0 | 1 |
| Total | 4 | 8 | 4 |

3. For example, $P\{X=1,Y=3\}=2/16$. The marginal probabilities of $X$ are $1/4,1/2,1/4$. The counts are dependent. For example, $X=2$ and $Y=0$ are separately possible but cannot occur together.
4. Since $W$ is independent of $X$, $\mathrm{cov}(X,Y)=DX=0.5$. With $DY=1$, $\rho=\sqrt{2/4}\approx0.7071$.
5. Counting off switches replaces $Y$ by $4-Y$. Reverse the table rows above the total. The variance stays the same and the covariance changes sign.

**Answer.** The correlation changes from about $0.7071$ to $-0.7071$.

For the first $k$ of $n$ independent trials with the same success probability strictly between zero and one, the shared variance gives $\rho=\sqrt{k/n}$ with total successes and $-\sqrt{k/n}$ with total failures.

## In R

| Task | Command |
| --- | --- |
| Sample covariance and correlation | `cov(x,y)`, `cor(x,y)` |
| Fit either direction | `lm(y ~ x)`, `lm(x ~ y)` |
| Intercept, slope and residuals | `coef(fit)`, `resid(fit)` |
| Predict from a new input | `predict(fit, data.frame(x = 9))` |

For the drawing, print slope, intercept and time.

```r
b1 <- .625*8/5
b0 <- 48-b1*30
print(c(b1, b0, b0+b1*37))
```

```text
[1]  1 18 55
```

For the panels, print correlation, intercept, slope, prediction and residual.

```r
x <- c(2, 4, 6, 8, 10, 12)
y <- c(33, 28, 29, 23, 20, 17)
fit <- lm(y ~ x)
plot(x, y)
abline(fit)
print(round(c(cor(x,y), unname(coef(fit)),
              unname(predict(fit, data.frame(x = 9))),
              unname(resid(fit)[3])), 4))
```

```text
[1] -0.9746 36.0000 -1.5714 21.8571  2.4286
```

For the gallery, use the joint probabilities as weights.

```r
p <- rbind(c(.16, .24, .10), c(.04, .21, .25))
ex <- sum((0:2)*colSums(p))
ey <- sum((0:1)*rowSums(p))
dx <- sum((0:2)^2*colSums(p))-ex^2
dy <- ey*(1-ey)
exy <- sum(p*outer(0:1, 0:2))
cv <- exy-ex*ey
print(round(c(ex, ey, dx, dy, exy, cv, cv/sqrt(dx*dy)), 4))
```

```text
[1] 1.1500 0.5000 0.5275 0.2500 0.7100 0.1350 0.3718
```

For the switches, enumerate all patterns.

```r
bits <- expand.grid(a = 0:1, b = 0:1, c = 0:1, d = 0:1)
x <- bits$a + bits$b
y <- rowSums(bits)
print(table(y, x))
print(round(c(cor(x,y), cor(x,4-y)), 4))
```

```text
   x
y   0 1 2
  0 1 0 0
  1 2 2 0
  2 1 4 1
  3 0 2 2
  4 0 0 1
[1]  0.7071 -0.7071
```

## Common mistakes

- Sorting one column alone breaks the pairs. Keep each observation together.
- Measuring the shortest gap changes the fitting problem. Use vertical residuals for $Y$ on $X$.
- Solving the first line backwards predicts with the wrong errors. Fit the reverse line.
- Predicting far beyond the measured range assumes the trend continues. Check the range first.

## Check yourself

Which plot has the smallest $r$, the largest $r$ and the value nearest zero among a narrow rising band, a falling band and a circular cloud?

::: details Answer
The falling band gives the smallest, the rising band the largest and the cloud the one nearest zero.
:::

Can you rank slopes from correlations alone, or correlations from slopes alone?

::: details Answer
In general no. Multiplying the response by $10$ multiplies its slope by $10$ and leaves $r$ unchanged.
:::

If $y=8-3x$ for every pair and $x$ varies, what is $r$?

::: details Answer
Every point lies on a falling line, so $r=-1$. For $y=8+3x$ it would be $1$.
:::

## Practise this

- [Colloquium 2, 2022](https://seishub.dev/selection.html?quiz=m3-past-kol2-2022)
- [Colloquium 2, 18.01.2023 · Group I](https://seishub.dev/selection.html?quiz=m3-past-kol2-2023-01-g1)
