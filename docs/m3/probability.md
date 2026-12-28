---
title: Events and probability
description: Describe events in symbols, prove the addition rule, and find probabilities by counting or by measuring.
---

# Events and probability

## The idea

An experiment has several possible outcomes, and we don't know in advance which one we get. An event is a set of outcomes, for example "the die shows an even number". Its probability says how large that set is compared with everything that can happen. With equally likely outcomes you count, and with a random point you measure a length or an area. Most mistakes come from two events that share outcomes: if you simply add their probabilities, the shared part is counted twice. So first write down what the outcomes are, and only then calculate.

## Formulas

The **sample space** $\Omega$ contains all possible outcomes. An event is a subset of $\Omega$. An elementary event contains one outcome. The certain event is $\Omega$ and the impossible event is $\emptyset$.

Event $A$ **implies** $B$ if $A\subseteq B$: whenever $A$ occurs, $B$ occurs too. If each implies the other, then $A=B$. The **opposite** event $\bar A$ occurs exactly when $A$ doesn't.

A **partition** splits $\Omega$ into nonempty sets that don't overlap and together cover all of it. The elementary events always form a partition, but there are others with larger sets.

**When to use which**

| Words | Event | Meaning |
| --- | --- | --- |
| Both | $AB=A\cap B$ | Intersection or product |
| At least one | $A\cup B$ | Includes both |
| Only $A$ | $A\bar B=A\setminus B$ | Remove the overlap |
| Exactly one | $A\bar B+\bar A B$ | Two disjoint pieces |
| Neither | $\bar A\bar B$ | Outside the union |
| Not both | $\bar A\cup\bar B$ | Outside the intersection |

Two events are **disjoint** if they can't occur together, $AB=\emptyset$. The sum of events means their union: we write $A+B$ when they are disjoint and $A\cup B$ in general.

**De Morgan's laws** give $\overline{A\cup B}=\bar A\bar B$ and $\overline{AB}=\bar A\cup\bar B$. Distribution works too, so $A(B\cup C)=AB\cup AC$.

**Probability space.** This is a triple $(\Omega,\mathcal F,P)$: a nonempty set of outcomes $\Omega$, the family of events $\mathcal F$ and a probability $P$. The family $\mathcal F$ must be a **$\sigma$-algebra**:

- $\Omega\in\mathcal F$,
- if $A\in\mathcal F$, then $\bar A\in\mathcal F$,
- if $A_1,A_2,\ldots\in\mathcal F$, then $\bigcup_iA_i\in\mathcal F$.

It follows that $\emptyset$ and all countable intersections are in $\mathcal F$ too. To check a family on a finite $\Omega$, look at every complement and at the union of every two sets. One missing set is enough to say no.

**Kolmogorov's axioms.** The probability $P:\mathcal F\to\mathbb R$ must satisfy

1. $P(A)\ge0$ for every event.
2. $P(\Omega)=1$.
3. For pairwise disjoint $A_i$, $P(\bigcup_{i=1}^\infty A_i)=\sum_{i=1}^\infty P(A_i)$.

Everything else is proved from these three:

- **Impossible event.** $P(\emptyset)=0$, because adding infinitely many copies of $P(\emptyset)$ must again give $P(\emptyset)$.
- **Opposite event.** $\Omega=A+\bar A$, so $1=P(A)+P(\bar A)$ and $P(\bar A)=1-P(A)$.
- **Bounds.** Both $P(A)$ and $P(\bar A)$ are at least $0$ and their sum is $1$, so $0\le P(A)\le1$.
- **Larger event.** If $A\subseteq B$, then $B=A+(B\setminus A)$, so $P(B)=P(A)+P(B\setminus A)\ge P(A)$.

**Which way to calculate?**

| Outcomes | Probability of $A$ |
| --- | --- |
| Finitely many, equally likely (classical) | $\lvert A\rvert/\lvert\Omega\rvert$, favourable over all |
| A list with different probabilities | Add the probabilities of the outcomes in $A$ |
| A random point of a line, region or body (geometric) | Favourable length, area or volume over the whole |

## Worked example 1

Record three beats using $1$ for a flash and $0$ for darkness. Describe “starts bright”, “all alike” and “exactly one flash”.

1. Two possibilities per beat give $2^3=8$ ordered strings.

$$
\Omega=\{000,001,010,011,100,101,110,111\}.
$$

2. The first two events are $\{100,101,110,111\}$ and $\{000,111\}$. They overlap at $111$.
3. A single flash gives $\{100,010,001\}$.

**Answer.** They contain $4,2,3$ outcomes respectively.

**Variations of this task**

- **None or not all.** Let $A,B,C$ mean flashes on the first, second and third beat. "None" is $\bar A\bar B\bar C$, which is only $000$. "Not all" is $\overline{ABC}=\bar A\cup\bar B\cup\bar C$, which is every string except $111$.
- **Exactly one of three.** For flashes on beats $A,B,C$ the event is $A\bar B\bar C+\bar A B\bar C+\bar A\bar B C$. Under equal weights its probability is $3/8$.
- **An experiment that stops early.** Stop at the first change, or after three beats. The outcomes are $01,10,000,001,110,111$. Don't continue a path that has already stopped. These outcomes are not equally likely: with fair beats, $01$ has probability $1/4$ but $001$ only $1/8$.
- **A zero product.** Choose three factors independently and uniformly from $0,1,2,3$. A zero product needs at least one zero, giving $1-(3/4)^3=37/64$.

## Worked example 2

Pick one of $40$ notebooks uniformly. Let $A$ mean a ribbon and $B$ a pocket. There are $26$ with ribbons, $23$ with pockets and $14$ with both. Prove the addition rule and find the chance of exactly one feature.

1. Everything in $A$ is either in $B$ or not, so $A=AB+A\bar B$. The two pieces are disjoint, so $P(A)=P(AB)+P(A\bar B)$ and therefore $P(A\bar B)=P(A)-P(AB)$.
2. The union is $B$ together with the part of $A$ outside it, $A\cup B=A\bar B+B$. These are disjoint too, so $P(A\cup B)=P(A\bar B)+P(B)$. Put in the result of step 1:

$$
P(A\cup B)=P(A)+P(B)-P(AB).
$$

3. Exactly one means $A\bar B+\bar AB$. By step 1 this has probability $P(A)-P(AB)+P(B)-P(AB)=P(A)+P(B)-2P(AB)$.
4. Here $26-14=12$ have only ribbons and $23-14=9$ only pockets.

**Answer.** Exactly one feature occurs with probability $21/40=0.525$.

![Two overlapping circles A and B. 12 notebooks are only in A, 14 in both, 9 only in B and 5 outside. The two parts with exactly one feature are shaded.](/m3/exactly-one.svg)

**Variations of this task**

- **Neither.** The union contains $26+23-14=35$ notebooks, so $5$ have neither feature and $P(\bar A\bar B)=5/40=0.125$.
- **A missing probability.** Solve the addition rule for what you need. From $P(A)=0.65$, $P(A\cup B)=0.875$ and $P(AB)=0.35$ we get $P(B)=0.875-0.65+0.35=0.575$.
- **An opposite event.** Only a pocket without a ribbon misses $A\cup\bar B$, giving $1-9/40=31/40$.
- **Restricted choices.** Among notebooks with pockets, $14$ of $23$ have ribbons, giving $P(A\mid B)=14/23$.
- **Bounds without knowing the overlap.** The union contains $A$, so $P(A\cup B)\ge P(A)=26/40$. Also $P(A\cup B)\le1$, so the addition rule gives $P(AB)\ge P(A)+P(B)-1=9/40$.
- **Equality in the union bound.** Since $P(AB)\ge0$, the addition rule gives $P(A\cup B)\le P(A)+P(B)$, with equality exactly when $P(AB)=0$. Two disjoint sets of $12$ and $9$ notebooks give equality.
- **Three events.** Add the three probabilities, subtract pairwise intersections and restore the triple intersection once. For three independent fair beats this gives $3/2-3/4+1/8=7/8$ for at least one flash.
- **Independent routes.** Two routes are open independently with probabilities $0.8$ and $0.6$. At least one is open with probability $0.8+0.6-0.8\cdot0.6=0.92$. If both lead to a gate that is open with probability $0.5$, independently of them, you get through with probability $0.92\cdot0.5=0.46$.
- **An extra route.** Add a third way around everything, open independently with probability $0.5$. You fail only if both the old journey and the new way fail, so you get through with probability $1-(1-0.46)(1-0.5)=0.73$.

## Worked example 3

A mosaic kit has four square and five round tiles. Choose three tiles uniformly at once. Find the probability of exactly two squares, then of at least one.

1. Count the individual tiles even if several look alike. There are $\binom93=84$ selections.
2. Choose two squares and one round tile in $\binom42\binom51=30$ ways.
3. No square means three round tiles. Remove those $\binom53=10$ selections from all $84$.

**Answer.** The probabilities are $30/84\approx0.357$ for exactly two and $74/84\approx0.881$ for at least one.

**Variations of this task**

- **All from one group.** If we take just two tiles, both are round with probability $\binom52/\binom92=5/18$.
- **Order matters.** Draw two labels from $1$ through $6$ without replacement. The second exceeds the first by at least three in $3+2+1$ of $6\cdot5$ orders, giving $1/5$.
- **A missing kind.** With stocks $2,3,4$, a sample of three represents every kind in $2\cdot3\cdot4$ ways. The probability of missing at least one kind is $1-24/84=5/7$.
- **A complete pair.** Choose four pieces from five distinct pairs. Avoid a match by choosing four pairs and one side from each, giving $1-\binom54\cdot2^4/\binom{10}4=13/21$ for a match.
- **A given sum.** Roll two independent fair four-sided dice labelled $1$ through $4$. Sum six comes from $(2,4),(3,3),(4,2)$, giving $3/16$.
- **An upper limit.** Both dice are at most three in $3^2$ of $16$ outcomes. Its complement, at least one four, has probability $7/16$.
- **Parity.** Exclude two odd results to get at least one even result with probability $1-(2/4)^2=3/4$.
- **Unequal weights.** If labels $1,2,3$ have relative weights $1,2,3$, the last label has probability $3/(1+2+3)=1/2$.

## Worked example 4

Four of six ink pads are fresh. Pick two uniformly, use them and return them. Pick two again uniformly. How likely is at least one fresh pad in the second sample?

1. Each round has $\binom62=15$ possible pairs. What happens in the second round depends on the first, so split by $j$, the number of fresh pads used in the first round. After it there are $2+j$ used pads.
2. Count the opposite event, a second pair with only used pads, for each $j$.

| $j$ | First choices $\binom4j\binom2{2-j}$ | Second choices $\binom{2+j}2$ |
| --- | ---: | ---: |
| 0 | 1 | 1 |
| 1 | 8 | 3 |
| 2 | 6 | 6 |

3. There are $1+8\cdot3+6\cdot6=61$ unfavourable paths out of $15^2=225$.

**Answer.** At least one fresh pad has probability $164/225\approx0.729$.

**Variations of this task**

- **At least one used.** Exclude two fresh pads instead. There are $1\cdot6+8\cdot3+6\cdot1=36$ such paths, giving $1-36/225=0.84$.

## Worked example 5

Two timers start independently and uniformly during a twelve-minute window. Find the probability that their starts differ by more than four minutes.

1. Plot the times $(x,y)$ in a square of area $12^2=144$.
2. The event $\lvert x-y\rvert>4$ lies above $y=x+4$ or below $y=x-4$.
3. Each corner triangle has legs of length eight. Their combined area is $64$.

**Answer.** The probability is $64/144=4/9\approx0.444$.

![A square with side 12 and the lines y = x + 4 and y = x − 4. The two corners outside the band between the lines are shaded.](/m3/two-times.svg)

**Variations of this task**

- **Arrival deadline.** A visitor arriving uniformly over $45$ minutes can wait for a door to open. If it closes at minute $27$, the chance of entry is $27/45=0.6$.
- **Outside an inscribed shape.** A square in a unit disc with all vertices on the circle has diagonal $2$ and area $2$. A uniform point misses it with probability $1-2/\pi\approx0.363$.
- **A restricted region.** For a uniform point in the unit square, keep only $y<x$. The part also satisfying $y>x^2$ has area $\int_0^1(x-x^2)\,dx=1/6$, so its share of the triangle is $(1/6)/(1/2)=1/3$.

## In R

| Task | Command |
| --- | --- |
| List ordered outcomes | `expand.grid` |
| Count or find the fraction satisfying a condition | `sum(ok)`, `mean(ok)` |
| Exactly $j$ marked in a sample | `dhyper(j,m,N-m,k)` |

Count all strings, bright starts, constant strings, one flash and any flash.

```r
b <- as.matrix(expand.grid(0:1,0:1,0:1))
hits <- rowSums(b)
print(c(nrow(b), sum(b[,1]==1), sum(hits==0 | hits==3),
        sum(hits==1), sum(hits>=1)))
```

```text
[1] 8 4 2 3 7
```

Find either, ribbon only, pocket only, exactly one and neither.

```r
n <- 40
a <- 26
b <- 23
both <- 14
either <- a+b-both
print(c(either,a-both,b-both,a+b-2*both,n-either)/n)
```

```text
[1] 0.875 0.300 0.225 0.525 0.125
```

Count tile selections and check the three probabilities.

```r
total <- choose(9,3)
ways <- choose(4,2)*choose(5,1)
print(c(total,ways))
print(round(c(dhyper(2,4,5,3),dhyper(0,4,5,3),
              1-dhyper(0,4,5,3)),3))
```

```text
[1] 84 30
[1] 0.357 0.119 0.881
```

Weight the second draw.

```r
j <- 0:2
w <- dhyper(j,4,2,2)
none <- choose(2+j,2)/15
allFresh <- choose(4-j,2)/15
print(w*15)
print(round(c(1-sum(w*none),1-sum(w*allFresh)),3))
```

```text
[1] 1 8 6
[1] 0.729 0.840
```

Check the two time regions, deadline and disc.

```r
p <- (12-4)^2/12^2
print(round(c(p,1-p,punif(27,0,45),1-2/pi),3))
```

```text
[1] 0.444 0.556 0.600 0.363
```

## Common mistakes

- **Counting outcomes that aren't equally likely.** The classical rule doesn't work when paths have different lengths. Add their probabilities instead.
- **Adding events that overlap.** $P(A)+P(B)$ counts the outcomes in $AB$ twice. Subtract $P(AB)$ once.
- **Mixing up "not all" and "none".** "Not all" allows some to happen. "None" allows nothing to happen.
- **Thinking that probability zero means impossible.** The impossible event has probability zero, but so has every single point when you choose a random point of an interval.
- **Giving infinitely many outcomes the same probability.** For outcomes $1,2,3,\ldots$ this can't work: equal positive numbers add up to infinity and zeros add up to zero, never to one.
- **Mixing order in the count.** If the favourable outcomes are counted with order, all outcomes must be counted with order too.

## Check yourself

On $\Omega=\{1,2,3,4,5\}$ take $\emptyset,\Omega,\{1,2\},\{3,4,5\}$. Is this a $\sigma$-algebra?

::: details Answer
Yes. It contains $\Omega$. The complement of every set is there, since $\{1,2\}$ and $\{3,4,5\}$ are complements of each other. Every union gives one of the four sets again. Without $\{3,4,5\}$ it would not be one, because the complement of $\{1,2\}$ would be missing.
:::

Six people sit in a row at random. How likely is it that John and Jane get the two middle seats? And how likely is it that three particular people sit next to each other when seven people sit around a round table?

::: details Answer
In the row, John and Jane can swap ($2!$) and so can the others ($4!$), out of $6!$ orders: $2!\,4!/6!=1/15$. At the round table there are $6!$ orders in all. Treat the three people as one block: five units around the table give $4!$ orders, and the block has $3!$ inside. The probability is $4!\,3!/6!=1/5$.
:::

Four keys are randomly returned to four numbered hooks. How likely is no correct match?

::: details Answer
Start with all $4!=24$ orders. Subtract those with a particular key correct, add back those with two correct, and so on. If $j$ particular keys are correct, the others can go in $(4-j)!$ ways, so the count is $24-4\cdot3!+6\cdot2!-4\cdot1!+1=9$. The probability is $9/24=3/8$. For three keys the same way gives $2/6=1/3$.
:::

## Practise this

- [Events and probability](https://seishub.dev/selection.html?quiz=m3-probability)
