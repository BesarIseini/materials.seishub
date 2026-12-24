---
title: Conditional probability and Bayes
description: Choose the right cases, calculate the chance of an observation and work backwards to its possible causes.
---

# Conditional probability and Bayes

## The idea

A scanner reads a boarding pass. A successful scan tells you something about the print quality. That can change the chance of another success if you keep the pass. A fresh pass starts with the original probabilities.

## Formulas

Write $AB=A\cap B$ for both events and $\bar A$ for the complement. Given $B$, only outcomes in $B$ remain possible. For $P(B)>0$,

$$
P(A\mid B)=\frac{P(AB)}{P(B)},\qquad P(AB)=P(B)P(A\mid B).
$$

**When to use which**

| Given | Method |
| --- | --- |
| Several steps in order | Multiply along a path, as in $P(ABC)=P(A)P(B\mid A)P(C\mid AB)$ when the conditions have positive probability. |
| Alternatives | Add disjoint paths. For overlapping events subtract the overlap once. |
| A cause for each path | Use total probability to find how often the observation occurs. |
| An observation and a question about its cause | Use Bayes to divide the relevant path by all paths giving the observation. |

**Independence.** If learning $B$ leaves $P(A)$ unchanged, multiply $P(A\mid B)=P(A)$ by $P(B)$ to get $P(AB)=P(A)P(B)$. Dividing proves the converse for $P(B)>0$. The product criterion also covers zero probabilities. Using the product without independence is invalid.

Disjoint events of positive probability are dependent because their intersection is empty. Independence survives complements since $P(A\bar B)=P(A)-P(AB)=P(A)P(\bar B)$ under independence.

Pairwise independence checks each pair. Mutual independence requires the product rule for every subset of at least two events. For two independent fair bits consider “first is one”, “second is one” and “bits agree”. Each has probability $1/2$, each pair $1/4$, but all three together have probability $1/4$ instead of $1/8$.

**Reliability.** For mutually independent parts with working probabilities $p_i$, a series system works with probability $\prod_i p_i$. Parallel backups work with probability $1-\prod_i(1-p_i)$. If part one is essential and either remaining part suffices, use $p_1[1-(1-p_2)(1-p_3)]$.

**Total probability and Bayes.** Choose hypotheses $H_i$ with positive probabilities that partition $\Omega$. Exactly one must happen. Exact counts work. Independent events of positive probability overlap, so they cannot form a partition. Usually you also need the prior probabilities.

Write $w_i=P(H_i)$ for the prior and $r_i=P(A\mid H_i)$ for the likelihood. The pieces $AH_i$ are disjoint and cover $A$. Add their probabilities and use the multiplication rule on each piece. This proves

$$
P(A)=\sum_i w_i r_i.
$$

For $P(A)>0$, dividing $P(AH_j)$ by that sum proves Bayes' formula

$$
P(H_j\mid A)=\frac{w_jr_j}{\sum_i w_i r_i}.
$$

For several possible causes add their numerators. Given $\bar A$, replace every $r_i$ by $1-r_i$. With two independent yes or no conditions, form all four combinations before grouping them.

## Worked example 1

Among library visits, $40\%$ include a loan $A$, $50\%$ a desk booking $B$ and $30\%$ both. Find the booking rate with and without a loan, then reverse the question.

1. Of all visits, $0.3$ include both. Thus $P(B\mid A)=0.3/0.4=0.75$.
2. Bookings without loans account for $0.5-0.3=0.2$. Divide by $0.6$ to get $P(B\mid\bar A)=1/3$.
3. Among bookings the loan fraction is $0.3/0.5=0.6$.

**Answer.** The two booking rates are $0.75$ and about $0.333$, while $0.6$ of bookings include a loan.

Adding the two totals counts $AB$ twice. Thus $P(A\cup B)=0.4+0.5-0.3=0.6$. Rearrange to recover a missing total. Also $P(A\cup\bar B)=1-P(\bar A B)=0.8$. These same subtractions work inside a given group.

## Worked example 2

A tray holds two glossy passes, three matte and five faded. A random pass scans successfully with probabilities $0.9,0.6,0.12$ respectively. After a success, how likely is a faded pass? Will the same pass scan again? Assume attempts are independent given the finish.

1. Use group sizes divided by ten. The three successful paths weigh $0.18,0.18,0.06$. Their sum is $0.42$.
2. Divide by $0.42$. The updated probabilities are $3/7,3/7,1/7$. On a failed scan the faded fraction is $0.5(0.88)/0.58=22/29$.
3. Keep the pass. Weight the next scan rates by the updated probabilities. This gives $(3\cdot0.9+3\cdot0.6+0.12)/7=0.66$.

**Answer.** Given success, the pass is faded with probability $1/7$ and scans again successfully with probability $0.66$.

**Fresh choices.** Replace and redraw independently each time. Given two successes, both passes were faded with probability $(1/7)^2=1/49$. At least one was faded with probability $1-(6/7)^2=13/49$. For $n$ fresh successes use $1-(6/7)^n$. With one retained pass use weights $w_i r_i^n$ instead. An impossible observation eliminates its branch.

**Typical stories**

- **Medical test.** The hypotheses are ill and healthy. For a positive result their likelihoods are the true positive and the false positive rate. For a negative result use one minus each.
- **Binary channel.** Given the input, the two output probabilities add to one. Complete each row before you start.
- **Knowing or guessing.** A student who knows the answer is right with probability $1$, one who guesses among $m$ options with probability $1/m$.
- **An impossible result.** After a tail, a coin with two heads is ruled out. Its likelihood is zero.
- **Only ratios are known.** For Bayes alone the likelihoods $0.9,0.6,0.12$ can be replaced by $15,10,2$, since the common factor cancels. For $P(A)$ you need the real values.

## Worked example 3

A jar contains two striped and four plain beads. Transfer one random bead to a jar with two striped and three plain beads. A random pair from the second jar has one of each. Was the transferred bead striped?

1. The prior probabilities are $2/6,4/6$. Both possibilities leave $\binom62=15$ pairs.
2. Transferring a striped bead gives $3\cdot3=9$ mixed pairs. A plain one gives $2\cdot4=8$.
3. The observation has probability $(2/6)(9/15)+(4/6)(8/15)=5/9$. Divide the first contribution by this total.

**Answer.** The probability of a striped transfer is $9/25=0.36$.

**Variations of this task**

- **Several draws in a row.** With $m$ marked items among $N$, the first $s$ draws without replacement are all marked with probability $\prod_{j=0}^{s-1}\frac{m-j}{N-j}$.
- **Unknown contents.** If you don't know how many marked items a bag holds, every possible number is a hypothesis with its own prior.
- **Comparing two draws.** For each first number, count how many of the remaining numbers qualify as the second one.
- **The item may go back.** If it can return to its own box, both boxes stay unchanged on that path. Treat it as a separate hypothesis.
- **Boxes poured together.** Weight the marked share of each box by the box's share of the pool.
- **An extra independent requirement.** Multiply by its probability.

## Worked example 4

A recording begins at a uniform time between zero and ten minutes. Starting before minute two gives one sample, from two to seven gives three, and later gives four. Each sample independently captures a pulse with probability $1/2$. Given exactly two captures, how likely was the middle interval?

1. The lengths give prior probabilities $0.2,0.5,0.3$.
2. Given $n$ samples use $B(n,1/2)$. Exactly two has probability $\binom n2(1/2)^n$, giving $0,3/8,6/16$.
3. Exactly two captures occur with probability $0.5(3/8)+0.3(6/16)=0.3$. Divide the middle contribution by $0.3$.

**Answer.** The conditional probability is $0.625$.

Fresh independent recordings take $1/0.3=10/3$ attempts on average through the first qualifying one. Among $m$ recordings the count follows $B(m,0.3)$.

**A count decides what happens.** If the number of successes $N\sim B(n,p)$ sets the chance of an alarm, the hypotheses are $N=0,\ldots,n$ and their priors are the binomial probabilities. Values of $N$ with the same alarm chance can be joined into one hypothesis.

**How many kinds were in the box?** A box holds six sweets of three kinds and all combinations are equally likely. Exactly $k$ kinds occur in $\binom3k\binom5{k-1}=3,15,10$ of the $28$ combinations for $k=1,2,3$. Each kind present is tasted independently with probability $1/2$. If nothing was tasted, multiply by $(1/2)^k$. The weights $1.5,3.75,1.25$ show that two kinds are the most likely, with probability $3.75/6.5\approx0.577$. For $n$ sweets of $d$ kinds use $\binom dk\binom{n-1}{k-1}$ out of $\binom{n+d-1}{d-1}$.

## Worked example 5

Three of eight prints have a seal. Choose two without replacement. Drying time is uniform on $(0,6)$ minutes if both are sealed and on $(4,12)$ otherwise. Given a time between three and six minutes, how likely are two seals?

1. Both have seals with probability $\binom32/\binom82=3/28$.
2. Intersect the requested interval with each possible range. The fractions are $3/6$ and $2/8$.
3. The total is $(3/28)(1/2)+(25/28)(1/4)=31/112$.

**Answer.** Two seals have posterior probability $(3/56)/(31/112)=6/31\approx0.1935$.

## In R

| Task | Command |
| --- | --- |
| Condition within rows | `prop.table(tab,1)` |
| Total and updated weights | `sum(prior*lik)`, `joint/sum(joint)` |
| Draw, count or time | `dhyper`, `dbinom`, `punif` |

Read the two booking rates, reverse probability and unions.

```r
tab <- matrix(c(.3,.1,.2,.4), 2, byrow=TRUE)
print(round(c(prop.table(tab,1)[,1], prop.table(tab,2)[1,1],
              1-tab[2,2], 1-tab[2,1]), 3))
```

```text
[1] 0.750 0.333 0.600 0.600 0.800
```

Compare a retained pass with two fresh choices.

```r
prior <- c(2,3,5)/10
r <- c(.9,.6,.12)
joint <- prior*r
u <- sum(joint)
post <- joint/u
print(round(c(joint, u, post), 3))
print(round(c(sum(post*r), post[3]^2, 1-(1-post[3])^2,
              prior[3]*(1-r[3])/(1-u)), 3))
```

```text
[1] 0.180 0.180 0.060 0.420 0.429 0.429 0.143
[1] 0.660 0.020 0.265 0.759
```

Count mixed pairs after the transfer.

```r
prior <- c(2,4)/6
lik <- dhyper(1, c(3,2), c(3,4), 2)
joint <- prior*lik
print(round(c(lik, sum(joint), joint/sum(joint)), 3))
```

```text
[1] 0.600 0.533 0.556 0.360 0.640
```

Choose the sample count.

```r
prior <- diff(punif(c(0,2,7,10),0,10))
lik <- dbinom(2,c(1,3,4),.5)
u <- sum(prior*lik)
print(c(prior, lik, u))
print(round(c(prior[2]*lik[2]/u, 1/u), 3))
```

```text
[1] 0.200 0.500 0.300 0.000 0.375 0.375 0.300
[1] 0.625 3.333
```

Mix the uniform intervals.

```r
h <- dhyper(2,3,5,2)
lik <- punif(6,c(0,4),c(6,12))-punif(3,c(0,4),c(6,12))
u <- sum(c(h,1-h)*lik)
print(round(c(h, lik, u, h*lik[1]/u), 4))
```

```text
[1] 0.1071 0.5000 0.2500 0.2768 0.1935
```

## Common mistakes

- Reversing the condition changes the denominator. Divide by what you know.
- Equal weighting ignores unequal group sizes. Use the actual shares.
- Overlapping hypotheses double count outcomes. Split them into disjoint cases.
- Reusing the original priors after a successful first scan loses information. Update them.

## Check yourself

Two lamps independently light with probability $1/2$. One randomly inspected lamp is dark. How likely are two dark lamps?

::: details Answer
Let $K\sim B(2,1/2)$ count lit lamps. Given $K=k$, the likelihood is $1-k/2$. The observation has probability $1/2$, so the posterior is $(1/4)/(1/2)=1/2$.
:::

Let $N\sim P(2)$ count arrivals. A bell never rings for zero arrivals, rings half the time for one and always rings for more. Given a ring, how likely was one arrival?

::: details Answer
The ring probability is $P\{N\ge2\}+P\{N=1\}/2=1-2e^{-2}$. Divide the one-arrival contribution $e^{-2}$ by this total.
:::

Two independent uniform readings on $(0,1)$ sum to less than one. How likely is the first above $1/2$?

::: details Answer
Divide the smaller triangle's area $1/8$ by the conditioning area $1/2$ to get $1/4$.
:::

## Practise this

- [Colloquium 1 tasks: total probability and Bayes](https://seishub.dev/selection.html?quiz=m3-colloquium1-conditional)
- [Conditional probability, independence and Bayes](https://seishub.dev/selection.html?quiz=m3-conditional-probability)
