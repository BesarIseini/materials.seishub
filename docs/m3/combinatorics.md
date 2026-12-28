---
title: Combinatorics
description: Choose the right counting rule, handle restrictions, and calculate probabilities from the counts.
---

# Combinatorics

## The idea

Combinatorics counts possibilities without listing them. Suppose you pick two people from a group. If they do the same job, it doesn't matter who was picked first, so John and Jane is the same choice as Jane and John. If one is the cook and the other the cashier, swapping them gives a different result. Two questions decide almost every task. Does the order (or the role) matter? Can the same thing be chosen more than once? Answer them first, and the formula follows.

## Formulas

**Product rule.** If a first choice can be made in $a$ ways and after each of them a second one in $b$ ways, there are $ab$ results together. If $b$ depends on what was chosen first, split into cases.

**Sum rule.** If the cases can't happen together, add their counts. If they overlap, subtract the shared part, because it was counted twice.

$$
\lvert A\cup B\rvert=\lvert A\rvert+\lvert B\rvert-\lvert A\cap B\rvert.
$$

**When to use which**

Choose $k$ objects from $n$. **Variations** ($V$) take the order into account, **combinations** ($C$) don't.

| Order matters? | No repetition | Repetition allowed |
| --- | --- | --- |
| Yes | $V_n^k=n!/(n-k)!$ | $\bar V_n^k=n^k$ |
| No | $C_n^k=\binom nk$ | $\bar C_n^k=\binom{n+k-1}k$ |

Here $n!=n(n-1)\cdots1$ and $0!=1$. Without repetition $0\le k\le n$. Choosing a set and then ordering it gives $V_n^k=C_n^k k!$, so

$$
\binom nk=\frac{n!}{k!(n-k)!}.
$$

A **permutation** arranges all $n$ objects. If they are all different there are $P_n=n!$ orders. If some are identical, with $n_1$ copies of the first kind, $n_2$ of the second and so on, swapping identical copies changes nothing. Every visible order was then counted $n_1!\cdots n_r!$ times, so divide by that.

$$
P_n(n_1,\ldots,n_r)=\frac{n!}{n_1!\cdots n_r!}.
$$

**Complement.** "At least one" is everything minus "none".

**Probability.** Divide the favourable outcomes by all outcomes, if all are equally likely. Count both in the same way: if one takes the order into account, the other must too.

## Worked example 1

How many even three-digit numbers use the digits $0,1,2,3,4,5$ without repeating a digit?

1. The last digit must be $0,2$ or $4$. Separate zero because it cannot start the number.
2. If zero comes last, five digits can start the number and four remain for the middle. This gives $5\cdot4=20$.
3. Either nonzero even ending leaves four nonzero choices for the start. Four digits including zero remain for the middle, giving $2\cdot4\cdot4=32$.

**Answer.** The two cases give $20+32=52$ even numbers.

**Variations of this task**

- **Allow repetition.** Dropping the even restriction gives $5\cdot6^2=180$ numbers with repetition. Only the first digit excludes zero.
- **Keep the digits distinct.** Without the even restriction the count is $5\cdot5\cdot4=100$. After the first digit, zero becomes available.
- **Nonzero digits.** With digits $1$ through $5$, three places give $5^3=125$ strings with repetition and $5\cdot4\cdot3=60$ without it.
- **Even with no zero available.** With digits $1$ through $5$ and no repetition, either even ending leaves four choices for the start and three for the middle. This gives $2\cdot4\cdot3=24$.
- **Mixed options.** Four questions offer $2,3,3,4$ answers respectively. Choosing one per question gives $2\cdot3^2\cdot4=72$ completed forms.
- **Alternative lengths.** Tags use three symbols with repetition. Lengths two and three give disjoint cases, so there are $3^2+3^3=36$ tags.
- **At least one digit.** A four-place code uses three letters and two digits, with repetition. Remove codes made entirely of letters to get $5^4-3^4=544$.
- **Exactly one digit.** Choose its position and its value, then fill every other place with a letter. The same alphabet gives $4\cdot2\cdot3^3=216$ codes.

## Worked example 2

Three of nine musicians can tune a piano. Choose four musicians including at least one tuner. Then appoint a conductor and a different timekeeper. Count the groups with and without assigned roles.

1. Ignoring roles, the nine musicians give $\binom94=126$ groups.
2. The six other musicians alone form $\binom64=15$ groups. Removing these leaves $111$. Starting by picking a tuner would count a group with two tuners twice.
3. Each acceptable group offers four choices for conductor and three for timekeeper.

**Answer.** There are $111$ groups and $111\cdot4\cdot3=1332$ groups with assigned roles.

**Variations of this task**

- **Only the roles matter.** Choose three different soloists for three different parts directly from nine musicians. The count is $V_9^3=9\cdot8\cdot7=504$.
- **Exactly two tuners.** Choose the tuners and the other musicians separately. There are $\binom32\binom62=45$ groups.
- **A forbidden pair.** From all four-person groups remove those containing both specified members. Fixing them leaves two places, so $126-\binom72=105$ groups remain.
- **A uniform group.** A random group of four includes a tuner with probability $111/126=37/42$.
- **Neither of two skills.** Of $24$ performers, $13$ sing, $11$ dance and $5$ do both. Exactly $24-(13+11-5)=5$ do neither.

## Worked example 3

Assign six guides to six named stages, one per stage. Alternatively, form morning and evening teams with three guides each. Four photographers each join either team. Count both plans.

1. Fill the named stages in order. The choices decrease from six to one.
2. Choose three morning guides. The other three automatically work evenings.
3. Each photographer has two options. All four can join the same team.

**Answer.** There are $6!=720$ stage assignments and $\binom63\cdot2^4=20\cdot16=320$ shift assignments.

**Variations of this task**

- **Identical copies.** Hang three gold, two silver and two copper discs in a line. Swapping matching discs changes nothing, so there are $7!/(3!2!2!)=210$ orders.
- **Fixed positions.** Specifying the first and last guides in a line of six leaves $4!=24$ arrangements of the middle four.
- **Together in a row.** Bind two particular guides into a block. Arrange five units and order the pair inside its block, giving $5!2!=240$ orders.
- **Apart in a row.** Remove the orders with that block. This leaves $720-240=480$.
- **Around a circle.** Fix one guide to remove rotations, then seat the other five in $5!=120$ ways. The course counts a reflected order separately.
- **Together around a circle.** The pair becomes one of five units. Circular orders and internal orders give $4!2!=48$, so the chance of sitting together is $48/120=2/5$.

## Worked example 4

Five identical parcels go to four named lockers. All lists of nonnegative counts summing to five are equally likely. Find the law of $X$, the number of occupied lockers.

1. Use **stars and bars**. Put the five parcels in a row and separate the four lockers with three dividers. Two dividers next to each other mean an empty locker. There are eight places in the row, and the dividers take three of them, so there are $\binom83=56$ allocations.
2. For exactly $k$ occupied lockers, first choose which ones, in $\binom4k$ ways. Each of them must get at least one parcel. So put the $k-1$ dividers into the four gaps **between** the parcels, at most one in each gap, in $\binom4{k-1}$ ways.
3. Multiply the two choices and divide by $56$.

| $k$ | $\binom4k\binom4{k-1}$ | $P\{X=k\}$ |
| --- | ---: | ---: |
| 1 | 4 | $1/14$ |
| 2 | 24 | $3/7$ |
| 3 | 24 | $3/7$ |
| 4 | 4 | $1/14$ |

**Answer.** Two and three occupied lockers tie for the largest probability, each with $3/7$.

![Five parcels and three dividers in a row. The lockers get 2, 0, 1 and 2 parcels, and the two dividers next to each other leave the second locker empty.](/m3/stars-and-bars.svg)

**Variations of this task**

- **No empty boxes.** To share $k$ identical items among $n$ named boxes with none empty ($k\ge n$), put $n-1$ dividers into the $k-1$ gaps, in $\binom{k-1}{n-1}$ ways. Here $\binom43=4$ allocations use every locker.
- **A lower limit.** Reserve two parcels for the first locker. The other three can go anywhere, giving $\binom63=20$ allocations.
- **An upper limit.** To allow at most two in the first locker, exclude allocations with at least three there. This leaves $56-\binom53=46$.
- **Different objects.** If the parcels are all different, each one can go to any of the four lockers, in $4^5=1024$ ways together. If these are equally likely, the lists of counts no longer are.

**A second stage.** Tasks often go on with a second random step. Suppose each occupied locker sends a notification with probability $1/2$, independently of the others, and let $Y$ be the number of notifications.

1. If $k$ lockers are occupied, then $Y\sim B(k,1/2)$. So multiply $P\{X=k\}$ by $\binom kj/2^k$ to get $P\{X=k,Y=j\}$. For example, $P\{X=2,Y=1\}=\frac{24}{56}\cdot\frac24=\frac3{14}$.
2. For no notifications, add over all $k$ (total probability):

$$
P\{Y=0\}=\frac1{56}\left(\frac42+\frac{24}4+\frac{24}8+\frac4{16}\right)=\frac{11.25}{56}=\frac{45}{224}\approx0.201.
$$

3. Now suppose there was no notification. By Bayes, divide each term by the sum of all four. For $k=2$ this gives $6/11.25=8/15$. Together the probabilities of $1,2,3,4$ occupied lockers are $\frac8{45},\frac{24}{45},\frac{12}{45},\frac1{45}$. Before, two and three lockers were equally likely. Now two are twice as likely as three.

## Worked example 5

A map shows four stops on one straight track and six on a parallel track. Choose three distinct stops uniformly. How many triangles can they form, and with what probability?

1. There are $\binom{10}3=120$ triples. A triple fails precisely when its stops all lie on one track.
2. Subtract $\binom43+\binom63=4+20$ collinear triples.
3. Check by choosing two stops from one track and one from the other. This gives $\binom42\cdot6+4\binom62=36+60=96$.

**Answer.** There are $96$ triangles, so the probability is $96/120=0.8$.

**Variations of this task**

- **Exact composition.** From ten cards with four stars, choose a hand with two stars and one ordinary card in $\binom42\binom61=36$ ways.
- **The law of the number drawn.** Take seven cards from that deck at once. Only six have no star, so at least one star is drawn, and the possible numbers are $1$ to $4$, not $0$ to $4$. The law is hypergeometric, $P\{X=j\}=\binom4j\binom6{7-j}/\binom{10}7$. For two stars this is $0.3$.
- **With replacement.** Return and shuffle after each draw. Exactly two stars in four draws has probability $\binom42(0.4)^2(0.6)^2=0.3456$.
- **At least two.** Remove the cases of zero and one star. The same four draws give $1-0.6^4-4(0.4)0.6^3=0.5248$.
- **The second star comes exactly on the fourth draw.** The last draw must be a star, so only the place of the first star is free among the first three draws. This gives $\binom31(0.4)^2(0.6)^2=0.1728$, less than the $0.3456$ for two stars anywhere in four draws.

## In R

| Task | Command |
| --- | --- |
| Select $k$ from $n$ | `choose(n,k)` |
| Fill $k$ different posts | `choose(n,k)*factorial(k)` |
| Fixed stock or fresh trials | `dhyper` or `dbinom` |

Count all numbers, distinct digits, then distinct digits with even endings.

```r
d <- expand.grid(a=0:5,b=0:5,c=0:5)
ok <- with(d,a!=0 & a!=b & a!=c & b!=c)
print(c(sum(d$a!=0),sum(ok),sum(ok & d$c%%2==0)))
```

```text
[1] 180 100  52
```

Compare unrestricted groups, eligible groups, roles and the forbidden pair.

```r
teams <- choose(9,4)-choose(6,4)
print(c(choose(9,4),teams,teams*4*3,choose(9,4)-choose(7,2)))
```

```text
[1]  126  111 1332  105
```

Check both festival plans and the discs.

```r
print(c(factorial(6),choose(6,3)*2^4,
        factorial(7)/(factorial(3)*factorial(2)^2)))
```

```text
[1] 720 320 210
```

Find the locker counts and update after silence.

```r
k <- 1:4
count <- choose(4,k)*choose(4,k-1)
weight <- count*dbinom(0,k,.5)
print(count)
print(c(sum(count),sum(weight)/sum(count)))
print(round(weight/sum(weight),4))
```

```text
[1]  4 24 24  4
[1] 56.0000000  0.2008929
[1] 0.1778 0.5333 0.2667 0.0222
```

Check triangles and the four possible star counts in seven draws.

```r
total <- choose(10,3)
good <- total-choose(4,3)-choose(6,3)
print(c(total,good,good/total))
print(round(dhyper(1:4,4,6,7),4))
```

```text
[1] 120.0  96.0   0.8
[1] 0.0333 0.3000 0.5000 0.1667
```

## Common mistakes

- **Using order for a group without roles.** A committee is a set, so use $\binom nk$. Multiply by the number of ways to give out the roles only if there are roles.
- **Picking the required person first.** For "at least one tuner", choosing a tuner and then anyone else counts a group with two tuners twice. Count all groups minus those with none.
- **Forgetting the order inside a block.** When two people must sit together, they can still swap. Multiply by $2!$.
- **Using the wrong gaps.** If boxes may be empty, dividers may stand next to each other, $\binom{n+k-1}k$. If no box may be empty, use the gaps between the items, $\binom{k-1}{n-1}$.
- **Dividing by 2 when the groups have names.** A morning and an evening team are different, so swapping them gives a new split. Divide only if the groups have no names.
- **Halving to get the even numbers.** Even and odd last digits are rarely equally many. Fill the last place first.

## Check yourself

Each pair in a league meets once. How many players produce $55$ matches?

::: details Answer
Solve $\binom n2=n(n-1)/2=55$. The positive root is $n=(1+\sqrt{1+8\cdot55})/2=11$.
:::

A group of four is chosen from nine people. How many groups contain Jane?

::: details Answer
Jane takes one place. Choose the other three from the remaining eight people, in $\binom83=56$ ways.
:::

Six guides split into two unnamed groups of three. How many splits are possible?

::: details Answer
Choosing one group of three fixes the other one. The groups have no names, so every split is counted twice, once for each group. There are $\binom63/2=10$ splits.
:::

## Practise this

- [Colloquium 1 tasks: combinatorics](https://seishub.dev/selection.html?quiz=m3-colloquium1-combinatorics)
- [Combinatorics: the art of counting](https://seishub.dev/selection.html?quiz=m3-combinatorics)
