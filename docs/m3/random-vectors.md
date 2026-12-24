---
title: Random vectors
description: Build a joint law, condition on observations and group outcomes by score.
---

# Random vectors

## The idea

One experiment can give two readings. A joint table shows which pairs occurred. Its margins describe each reading separately. Knowing one reading lets you discard some outcomes. The probabilities of the remaining outcomes must add up to one again.

## Formulas

A random vector $(X,Y)$ assigns a pair to each outcome. Put possible $x_i\in R_X$ in columns and $y_j\in R_Y$ in rows. The cells $p_{ij}=P\{X=x_i,Y=y_j\}$ are nonnegative and sum to one.

**When to use which**

| Task | Method |
| --- | --- |
| Build the law | Add weights of outcomes giving each pair. Use counts divided by the total for equally likely outcomes. |
| Find the marginals | Sum down column $i$ for $p_i=P\{X=x_i\}$. Sum across row $j$ for $q_j=P\{Y=y_j\}$. |
| Find $X$ given $Y=y_j$ | Divide row $j$ by $q_j>0$. Reverse the roles for $Y$ given $X=x_i$. |
| Test independence | Check $p_{ij}=p_iq_j$ everywhere. One mismatch proves dependence. |
| Law of $Z=g(X,Y)$ | Group cells by $g(x_i,y_j)$ and add their masses. |

For $P(B)>0$, discard cells outside $B$. Divide the surviving mass satisfying $A$ by all surviving mass for $P\{A\mid B\}$.

The course uses $F(x,y)=P\{X<x,Y<y\}$ with **strict** inequalities. Remove one restriction for a marginal, $F_X(x)=F(x,+\infty)$ or $F_Y(y)=F(+\infty,y)$.

::: tip Filling a quiz table
Use / for an impossible label, including its total. Write zero for an impossible pair of possible labels. Round last.
:::

## Worked example 1

Choose two stems randomly from three violet, two orange and two green stems. Find the law of violet and orange counts $(X,Y)$, $P\{X>Y\}$ and $X$ given $Y=1$.

1. Among $\binom72=21$ pairs, $\binom3x\binom2y\binom2{2-x-y}$ give $(x,y)$. The remaining $2-x-y$ stems are green.
2. Cell $(1,1)$ has $3\cdot2=6$ choices, one violet and one orange. Cell $(2,1)$ needs three stems, so its count is zero. Divide these counts by $21$.

| $Y$ against $X$ | 0 | 1 | 2 | Total |
| --- | ---: | ---: | ---: | ---: |
| 0 | 1 | 6 | 3 | 10 |
| 1 | 4 | 6 | 0 | 10 |
| 2 | 1 | 0 | 0 | 1 |
| Total | 6 | 12 | 3 | 21 |

3. Only $(1,0),(2,0)$ have $X>Y$. Divide row $Y=1$ by ten.
4. Both $X=2$ and $Y=1$ have positive probability. Their zero cell proves dependence.

**Answer.** $P\{X>Y\}=9/21\approx0.429$ and $X$ given $Y=1$ has masses $(0.4,0.6,0)$ on $0,1,2$.

**Variations of this task**

- **Two draws in order, without replacement.** If $X$ and $Y$ are the first and second label, multiply $P\{X=i\}$ by $P\{Y=j\mid X=i\}$. For balls $1,1,2$ this gives $P\{X=1,Y=1\}=\frac23\cdot\frac12=\frac13$.
- **Draw, return and draw again.** The rounds are independent. Multiply their probabilities and add all ways that give the same totals.
- **Only two colours.** With $m$ draws $Y=m-X$, so every column has a single nonzero cell.
- **Total weight or prize.** Find the law of the counts first. Then replace each count by the total it gives.

## Worked example 2

Distribute six identical files across three drives. All count triples are equally likely. Each occupied drive independently requests backup with probability $1/2$. Let $X$ count occupied drives and $Y$ requests. Find $X$ given $Y=0$.

1. Inserting two dividers among six files gives $\binom82=28$ allocations. Choose $k$ drives and split the files at $k-1$ of five gaps. This gives $\binom3k\binom5{k-1}=3,15,10$ allocations for $k=1,2,3$.
2. Given $X=k$, $Y\sim B(k,1/2)$. For $(2,1)$ either occupied drive alone can request backup, giving $(15/28)\cdot2(1/2)^2=30/112$.
3. Each cell equals $P\{X=k\}P\{Y=j\mid X=k\}$. Divide entries by $112$.

| $Y$ against $X$ | 1 | 2 | 3 | Total |
| --- | ---: | ---: | ---: | ---: |
| 0 | 6 | 15 | 5 | 26 |
| 1 | 6 | 30 | 15 | 51 |
| 2 | 0 | 15 | 15 | 30 |
| 3 | 0 | 0 | 5 | 5 |
| Total | 12 | 60 | 40 | 112 |

4. The first row gives $P\{Y=0\}=26/112$. Divide the row counts by $26$ to condition on no requests.

**Answer.** Given no requests, the law on $1,2,3$ is $(6,15,5)/26$.

The mean of a conditional law works as usual. Here $E(Y\mid X=3)=3/2$.

**Variations of this task.** The same steps work whenever a first experiment decides how many trials follow, for example a card that decides how many shots you get. Find the law of $X$, use $B(k,p)$ for $Y$ given $X=k$ and multiply.

- **No trials.** If $X=0$ is possible, all of that column goes to $Y=0$.
- **Points.** If every success brings $c$ points, replace the row labels $j$ by $cj$.
- **Only yes or no.** If $Y$ is an indicator and $P\{Y=1\mid X=k\}=r_k$, column $k$ splits into $P\{X=k\}(1-r_k)$ and $P\{X=k\}r_k$.

## Worked example 3

A scanner stops after success or three attempts. Independent attempts succeed with probability $0.4$. Find the law of attempts $X$ and success indicator $Y$.

1. The first success at $j$ has probability $0.6^{j-1}(0.4)$. Only three misses give $Y=0$.
2. Two misses reach attempt three. Split their probability $0.36$ by its outcome.

| $Y$ against $X$ | 1 | 2 | 3 | Total |
| --- | ---: | ---: | ---: | ---: |
| 0 | 0 | 0 | 0.216 | 0.216 |
| 1 | 0.4 | 0.24 | 0.144 | 0.784 |
| Total | 0.4 | 0.24 | 0.36 | 1 |

3. Given $X\ge2$, the successful paths weigh $0.24+0.144$ out of $0.6$.

**Answer.** The last column includes both outcomes, and $P\{Y=1\mid X\ge2\}=0.64$.

**Variations of this task.** Write out the paths, multiply along each one and add the paths that give the same pair.

- **Total and first position.** Now make all three attempts. Two successes with the first at position one come from success–success–miss and success–miss–success. Together they have probability $2(0.4)^2(0.6)=0.192$.
- **Without and with the last trial.** Let $U$ count successes before the last trial and $V$ all of them. Then $V$ is $U$ or $U+1$, so $P\{U=i,V=i\}=P\{U=i\}q$ and $P\{U=i,V=i+1\}=P\{U=i\}p$.
- **Sometimes an extra trial.** Split only the paths that trigger it. If a coin is thrown three times, and once more after three equal sides, then HHH with probability $1/8$ splits into two paths of $1/16$. All mixed results keep $1/8$.
- **Drawing without replacement until a rule is met.** Update the fractions after every draw. For tickets $1,2,3$ drawn until an odd number, the path $2,1$ has probability $\frac13\cdot\frac12=\frac16$. It gives sum $3$ after two draws.
- **Searching in random order.** All orders are equally likely. A given wrong place is visited before the right one in half of them.

## Worked example 4

A pen starts at the origin. Two independent commands each move right, up or nowhere with probabilities $1/2,1/4,1/4$. Find the laws of position $(X,Y)$, $X+Y$ and $XY$.

1. Right then up and the reverse give $(1,1)$ with probability $2(1/2)(1/4)=4/16$. Entries are sixteenths.

| $Y$ against $X$ | 0 | 1 | 2 |
| --- | ---: | ---: | ---: |
| 0 | 1 | 4 | 4 |
| 1 | 2 | 4 | 0 |
| 2 | 1 | 0 | 0 |

2. Add diagonals for the sum. Only $(1,1)$ has positive product. The table gives $P\{X+Y\ge1\}=15/16$ and $D(XY)=0.25(0.75)=0.1875$.
3. The margins give $EX=1$, $EY=0.5$, $DX=0.5$, $DY=0.375$. With $E(XY)=0.25$, covariance is $-0.25$ and $\rho=-1/\sqrt3$.

**Answer.** The sum has masses $(1,6,9)/16$ on $0,1,2$, and the product has masses $(12,4)/16$ on $0,1$.

For $Z=\lvert X-Y\rvert$, group by distance from the diagonal. The masses are $(5,6,5)/16$ on $0,1,2$. Given $Y<2$, only one cell disappears, so $P\{X+Y=1\mid Y<2\}=6/15$.

**Variations of this task**

- **Coordinates after each step.** For the positions $S_1,S_2$ after one and two steps, multiply the probability of the first step $a$ by that of the second step $b-a$. This is $P\{S_1=a,S_2=b\}$.
- **Two dice.** Place each of the $36$ ordered pairs in its cell. Minimum $2$ and maximum $5$ come from $(2,5)$ and $(5,2)$, so that cell is $2/36$. Minimum and maximum both $2$ come only from $(2,2)$, so it is $1/36$. The sum and the absolute difference work the same way. For loaded dice multiply the face probabilities.
- **One ball with two properties**, such as parity and remainder. Go through the balls one by one and add $1/N$ to the cell of each.
- **Two indicators of “at least once”.** Find the absences first. Then
$$
P\{X=1,Y=1\}=1-P\{X=0\}-P\{Y=0\}+P\{X=0,Y=0\}.
$$
This cell is also $E(XY)$.

## Worked example 5

Recover the middle cell from cumulative values. Find $Y$ given $X<2$.

1. For $a\le X<b,c\le Y<d$ subtract the two unwanted strips and restore their overlap.

$$
P\{a\le X<b,c\le Y<d\}=F(b,d)-F(a,d)-F(b,c)+F(a,c).
$$

2. Choose consecutive boundaries. Here $F(2,2)=F(1.5,1.5)=11/16$. Subtract $F(1,2)=3/16$ and $F(2,1)=5/16$, then add $F(1,1)=1/16$.
3. The first two columns have total $F_X(2)=12/16$. Their row counts are $5,6,1$.

**Answer.** The cell weighs $4/16$ and the conditional law is $(5,6,1)/12$.

## In R

| Task | Command |
| --- | --- |
| Marginals and a conditional row | `colSums(J)`, `rowSums(J)`, `J[j,]/sum(J[j,])` |
| Independence | `all.equal(J, outer(rowSums(J),colSums(J)))` |
| Group outcomes by score | `tapply(w,score,sum)` |

Run in order. Start with stems.

```r
J <- outer(0:2, 0:2, function(y,x)
  choose(3,x)*choose(2,y)*choose(2,2-x-y))/choose(7,2)
print(round(rbind(colSums(J), rowSums(J), J[2,]/sum(J[2,])), 3))
print(round(sum(J[col(J)>row(J)]), 3))
```

```text
      [,1]  [,2]  [,3]
[1,] 0.286 0.571 0.143
[2,] 0.476 0.476 0.048
[3,] 0.400 0.600 0.000
[1] 0.429
```

Condition on no requests.

```r
k <- 1:3
px <- choose(3,k)*choose(5,k-1)/choose(8,2)
T2 <- sapply(k, function(i) px[i]*dbinom(0:3,i,.5))
print(round(T2*112))
print(round(T2[1,]/sum(T2[1,]), 3))
```

```text
     [,1] [,2] [,3]
[1,]    6   15    5
[2,]    6   30   15
[3,]    0   15   15
[4,]    0    0    5
[1] 0.231 0.577 0.192
```

Split the last attempt.

```r
p <- .4
q <- 1-p
J3 <- rbind(c(0,0,q^3), p*q^(0:2))
print(J3)
print(sum(J3[2,2:3])/sum(J3[,2:3]))
```

```text
     [,1] [,2]  [,3]
[1,]  0.0 0.00 0.216
[2,]  0.4 0.24 0.144
[1] 0.64
```

Enumerate commands coded stay, right, up.

```r
s <- expand.grid(a=0:2, b=0:2)
p <- c(.25,.5,.25)
w <- p[s$a+1]*p[s$b+1]
x <- (s$a==1)+(s$b==1)
y <- (s$a==2)+(s$b==2)
J4 <- xtabs(w ~ y+x)
print(J4*16)
print(tapply(w,x+y,sum))
print(tapply(w,x*y,sum))
```

```text
   x
y   0 1 2
  0 1 4 4
  1 2 4 0
  2 1 0 0
     0      1      2 
0.0625 0.3750 0.5625 
   0    1 
0.75 0.25 
```

Recover a cell.

```r
Fxy <- function(a,b) sum(w[x<a & y<b])
corners <- c(Fxy(2,2),Fxy(1,2),Fxy(2,1),Fxy(1,1))
print(corners*16)
print(c(sum(corners*c(1,-1,-1,1)), Fxy(2,Inf)))
```

```text
[1] 11  3  5  1
[1] 0.25 0.75
```

## Common mistakes

- Swapping axes changes the condition. Read the labels first.
- A joint cell still includes the chance of the condition. Divide by its total.
- Equal means cannot prove independence. Check the products.
- Including the boundary in $F$ adds a whole jump. Use strict inequalities.

## Check yourself

Independent indicators have $P\{Y=1\}=0.6$ and $P\{X=1,Y=0\}=0.12$. Complete the table.

::: details Answer
$P\{X=1\}=0.12/0.4=0.3$. In increasing order the rows are $(0.28,0.12)$ and $(0.42,0.18)$. Hence $E(XY)=0.18$.
:::

A point is uniform on $x,y>0$, $x+y<2$. Are its coordinates independent?

::: details Answer
The density is $1/2$, the reciprocal of the area. Integrating over $y$ gives $p_X(x)=(2-x)/2$ on $(0,2)$. Each coordinate can exceed one, but never together. They are dependent. For a joint density $p$, independence requires $p(x,y)=p_X(x)p_Y(y)$ almost everywhere.
:::

For the pen, find the law of net gain $G=3(X+Y)-4$ and its moments.

::: details Answer
Gains $-4,-1,2$ have masses $(1,6,9)/16$. Profit has probability $9/16$, $EG=0.5$ and $DG=3.375$.
:::

## Practise this

- [Colloquium 1 tasks: a random vector](https://seishub.dev/selection.html?quiz=m3-colloquium1-vectors)
- [Random vectors: joint tables](https://seishub.dev/selection.html?quiz=m3-random-vectors)
