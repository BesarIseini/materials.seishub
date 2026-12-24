---
title: Hashing
description: How a hash table finds a key in about one step, what happens when two keys want the same bucket, and how to trace CBHT and OBHT by hand.
---

# Hashing

## The idea

An array is fast when you know the index. A hash table uses that: it computes an index from the key itself, so it can go straight to the right place instead of searching. The places are called **buckets**, and the rule that turns a key into a bucket is the **hash function**.

There are more possible keys than buckets, so sooner or later two keys get the same bucket. This is a **collision**. It isn't an error, and every hash table needs a plan for it. The course has two plans. In a **closed-bucket hash table** (`CBHT`) each bucket holds a linked list, and colliding keys share it. In an **open-bucket hash table** (`OBHT`) each bucket holds one entry, and a colliding key looks for another bucket.

## Formulas

The first bucket of a key $k$ in a table with $m$ buckets:

$$h(k) = |\text{hashCode}(k)| \bmod m$$

For an `Integer` the hash code is the number itself, so $h(k) = |k| \bmod m$.

In an `OBHT`, when bucket $b$ is taken, the next one is

$$\begin{aligned}
\text{linear probing:} \quad & b \leftarrow (b + 1) \bmod m \\
\text{double hashing:} \quad & b \leftarrow (b + s(k)) \bmod m
\end{aligned}$$

with the step $s(k) = 1 + (k \bmod (m - 1))$. The buckets a key tries, in order, are its **probe path**. With double hashing $m$ should be prime, so that the path reaches every bucket.

The **load factor** says how full the table is. Here $n$ is the number of entries:

$$\alpha = \frac{n}{m}$$

| Table | A collision goes | Use it when |
|---|---|---|
| `CBHT` | to the front of the bucket's list | you don't know $n$ in advance, or you delete a lot; $\alpha$ may be above 1 |
| `OBHT`, linear probing | to the next free bucket | you know $n$ and the table stays well under full; $\alpha$ can't be above 1 |
| `OBHT`, double hashing | $s(k)$ buckets further | many keys have the same $h(k)$ and linear probing makes long runs |
| `HashMap`, `HashSet` | to the bucket's list or tree | any program where you don't have to write the table yourself |

`insert`, `search` and `delete` take $O(1)$ time on average while $\alpha$ is small, and $O(n)$ in the worst case, when every key lands on the same path. A search in a `CBHT` that finds nothing walks through $\alpha$ nodes on average.

::: tip Same words, opposite meaning
Some books say "open hashing" for the lists and "closed hashing" for probing. In this course it's the buckets that are open or closed: `CBHT` has lists, `OBHT` probes.
:::

## Worked example 1

A `CBHT` with $m = 5$ is empty. Insert $\langle 12, A\rangle$, $\langle 20, B\rangle$, $\langle 7, C\rangle$, $\langle 32, D\rangle$, $\langle 7, E\rangle$, then delete 12.

1. $12 \bmod 5 = 2$. Bucket 2 is empty, so 12 is its first node.
2. $20 \bmod 5 = 0$. It goes in bucket 0.
3. $7 \bmod 5 = 2$. Walk through the list of bucket 2: only 12, no 7. A new key goes to the **front**: 7, 12.
4. $32 \bmod 5 = 2$. No 32 in the list, so it goes to the front: 32, 7, 12.
5. The key 7 comes again. It's found in the list, so its entry is **replaced where it is**: 32, $\langle 7, E\rangle$, 12.
6. Delete 12: walk to it and unlink it from the node before.

| Bucket | Entries |
|---|---|
| 0 | $\langle 20, B\rangle$ |
| 1 | |
| 2 | $\langle 32, D\rangle$, $\langle 7, E\rangle$ |
| 3 | |
| 4 | |

Three entries are left, so the load factor is $\alpha = 3/5 = 0.6$.

## Worked example 2

An `OBHT` with $m = 7$ uses linear probing. Run: insert $\langle 13, A\rangle$, $\langle 20, B\rangle$, $\langle 6, C\rangle$; delete 20; search 6; insert $\langle 6, D\rangle$, $\langle 27, E\rangle$; search 34. Then place 13, 20, 6, 27 in an empty table with double hashing.

All these keys have $h(k) = 6$, so they all start at bucket 6.

1. 13 goes in bucket 6.
2. 20: bucket 6 is taken. The next is $(6 + 1) \bmod 7 = 0$, which is empty.
3. 6: buckets 6 and 0 are taken, so it goes in bucket 1.
4. Delete 20: bucket 0 gets the marker `former`. It doesn't become empty.
5. Search 6: bucket 6 has 13, bucket 0 is `former`, so keep going. Bucket 1 has it. The answer is 1.
6. Insert $\langle 6, D\rangle$: bucket 0 is `former`, remember it. But the key is found further on, in bucket 1, so its value is replaced **there**.
7. Insert $\langle 27, E\rangle$: 6 is taken, 0 is `former` (remember it), 1 is taken, 2 is empty. The key isn't in the table, so it goes in the remembered bucket 0.
8. Search 34: 6, 0 and 1 hold other keys and bucket 2 is empty. The answer is −1.

| Bucket | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| Entry | $\langle 27, E\rangle$ | $\langle 6, D\rangle$ | | | | | $\langle 13, A\rangle$ |

With **double hashing** the steps differ, even though the first bucket is the same:

| Key | $s(k) = 1 + (k \bmod 6)$ | Path | Placed in |
|---|---|---|---|
| 13 | 2 | 6 | 6 |
| 20 | 3 | 6, 2 | 2 |
| 6 | 1 | 6, 0 | 0 |
| 27 | 4 | 6, 3 | 3 |

No key needs more than two probes. With linear probing the fourth key would need four.

## In Java

Example 1, with the course's `SLLNode` and `MapEntry`:

```java
class SLLNode<E> {
    E element;
    SLLNode<E> succ;
    SLLNode(E element, SLLNode<E> succ) { this.element = element; this.succ = succ; }
}

class MapEntry<K extends Comparable<K>, E> {
    K key;
    E value;
    MapEntry(K key, E value) { this.key = key; this.value = value; }
    public String toString() { return "<" + key + "," + value + ">"; }
}

class CBHT<K extends Comparable<K>, E> {
    private final SLLNode<MapEntry<K, E>>[] buckets;

    @SuppressWarnings("unchecked")
    CBHT(int m) { buckets = (SLLNode<MapEntry<K, E>>[]) new SLLNode[m]; }

    private int hash(K key) { return Math.abs(key.hashCode()) % buckets.length; }

    SLLNode<MapEntry<K, E>> search(K key) {
        SLLNode<MapEntry<K, E>> curr = buckets[hash(key)];
        while (curr != null && !curr.element.key.equals(key)) curr = curr.succ;
        return curr;
    }

    void insert(K key, E value) {
        SLLNode<MapEntry<K, E>> found = search(key);
        MapEntry<K, E> entry = new MapEntry<>(key, value);
        int b = hash(key);
        if (found != null) found.element = entry;           // same key: replace in place
        else buckets[b] = new SLLNode<>(entry, buckets[b]); // new key: front of the list
    }

    void delete(K key) {
        int b = hash(key);
        SLLNode<MapEntry<K, E>> pred = null, curr = buckets[b];
        while (curr != null && !curr.element.key.equals(key)) { pred = curr; curr = curr.succ; }
        if (curr == null) return;
        if (pred == null) buckets[b] = curr.succ; else pred.succ = curr.succ;
    }

    void print() {
        for (int b = 0; b < buckets.length; b++) {
            StringBuilder line = new StringBuilder(b + ":");
            for (SLLNode<MapEntry<K, E>> curr = buckets[b]; curr != null; curr = curr.succ) line.append(curr.element).append(" ");
            System.out.println(line);
        }
    }
}

public class Main {
    public static void main(String[] args) {
        CBHT<Integer, String> table = new CBHT<>(5);
        table.insert(12, "A");
        table.insert(20, "B");
        table.insert(7, "C");
        table.insert(32, "D");
        table.insert(7, "E");
        table.delete(12);
        table.print();
    }
}
```

```text
0:<20,B>
1:
2:<32,D> <7,E>
3:
4:
```

Example 2. For double hashing only the step changes, so the table takes it as a setting:

```java
class MapEntry<K extends Comparable<K>, E> {
    K key;
    E value;
    MapEntry(K key, E value) { this.key = key; this.value = value; }
    public String toString() { return "<" + key + "," + value + ">"; }
}

class OBHT<E> {
    static final int NONE = -1;
    private final MapEntry<Integer, E> former = new MapEntry<>(null, null); // marks a deleted entry
    private final MapEntry<Integer, E>[] buckets;
    private final boolean doubleHashing;

    @SuppressWarnings("unchecked")
    OBHT(int m, boolean doubleHashing) {
        buckets = (MapEntry<Integer, E>[]) new MapEntry[m];
        this.doubleHashing = doubleHashing;
    }

    private int hash(Integer key) { return Math.abs(key.hashCode()) % buckets.length; }

    private int step(Integer key) { return doubleHashing ? 1 + key % (buckets.length - 1) : 1; }

    int search(Integer key) {
        int b = hash(key);
        for (int probes = 0; probes < buckets.length && buckets[b] != null; probes++) {
            if (key.equals(buckets[b].key)) return b;
            b = (b + step(key)) % buckets.length;
        }
        return NONE;
    }

    void insert(Integer key, E value) {
        int b = search(key);
        if (b == NONE) { // a new key: the first former or empty bucket on its path
            b = hash(key);
            for (int probes = 0; buckets[b] != null && buckets[b] != former; probes++) {
                if (probes == buckets.length) return; // the table is full
                b = (b + step(key)) % buckets.length;
            }
        }
        buckets[b] = new MapEntry<>(key, value);
    }

    void delete(Integer key) {
        int b = search(key);
        if (b != NONE) buckets[b] = former;
    }

    void print() {
        for (int b = 0; b < buckets.length; b++)
            System.out.println(b + ":" + (buckets[b] == null ? "" : buckets[b] == former ? "former" : buckets[b]));
    }
}

public class Main {
    public static void main(String[] args) {
        OBHT<String> linear = new OBHT<>(7, false);
        linear.insert(13, "A");
        linear.insert(20, "B");
        linear.insert(6, "C");
        linear.delete(20);
        System.out.println("search 6: " + linear.search(6));
        linear.insert(6, "D");
        linear.insert(27, "E");
        System.out.println("search 34: " + linear.search(34));
        linear.print();

        OBHT<String> twice = new OBHT<>(7, true);
        for (int key : new int[]{13, 20, 6, 27}) twice.insert(key, "x");
        System.out.println("double hashing:");
        twice.print();
    }
}
```

```text
search 6: 1
search 34: -1
0:<27,E>
1:<6,D>
2:
3:
4:
5:
6:<13,A>
double hashing:
0:<6,x>
1:
2:<20,x>
3:<27,x>
4:
5:
6:<13,x>
```

::: tip Watch it on your own table
In the SeisHub Playground, `SeisViz.simulate(table, "insert", 27, "E")` shows every probe as a step. See [Simulate](https://docs.seishub.dev/seiscode/simulate) in the docs.
:::

## Common mistakes

- **Making a deleted `OBHT` bucket empty.** A search stops at an empty bucket, so keys further along the path would be lost. Mark the bucket as `former`.
- **Putting a key in the first `former` bucket right away.** The same key may be further along, and then it would be in the table twice. Follow the path until the key or an empty bucket.
- **Adding a new key at the end of a `CBHT` list.** The course's `insert` puts it at the front. The order matters when you draw or print the table.
- **Forgetting to wrap around.** After the last bucket comes bucket 0. That's what $\bmod\ m$ does.
- **Counting `former` buckets in the load factor.** They hold no entry, so $n$ doesn't include them. They do make searches longer.
- **Changing `equals` without `hashCode`.** Two equal keys must have the same hash code. Otherwise they land in different buckets and [a `HashSet` keeps both](https://docs.seishub.dev/tutorials/hashset-duplicates).

## Check yourself

**1.** A `CBHT` has 4 buckets. You insert 9, 14, 5, 21. What does bucket 1 hold, from front to back?

::: details Answer
$9 \bmod 4 = 1$, $14 \bmod 4 = 2$, $5 \bmod 4 = 1$, $21 \bmod 4 = 1$. New keys go to the front, so bucket 1 holds 21, 5, 9.
:::

**2.** An `OBHT` with 5 buckets and linear probing gets 8, 13, 4. Where is 4?

::: details Answer
8 goes in bucket 3. 13 also has $h = 3$, so it goes in bucket 4. $4 \bmod 5 = 4$ is now taken, and the next bucket is $(4 + 1) \bmod 5 = 0$. So 4 is in bucket 0.
:::

**3.** Can the load factor be 1.5?

::: details Answer
In a `CBHT` yes: the lists then hold 1.5 entries per bucket on average. In an `OBHT` no: each bucket holds at most one entry, so $\alpha \le 1$.
:::

## Practise this

As quizzes:

- [APS – Exercises: Hashing (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-hashing-a)
- [APS – Exercises: Hashing (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-hashing-b)

One code problem at a time (running code needs a SeisHub login):

- [Birthdays by month](https://seishub.dev/code.html#/p/p-aps-hash-birthdays) (easy)
- [Repeated indexes](https://seishub.dev/code.html#/p/p-aps-hash-repeated-indexes) (easy)
- [The best offer](https://seishub.dev/code.html#/p/p-aps-hash-best-offer) (easy)
- [Linear probing with deletions](https://seishub.dev/code.html#/p/p-aps-hash-obht-operations) (medium)
- [Groups of anagrams](https://seishub.dev/code.html#/p/p-aps-hash-anagram-groups) (medium)
- [Print the CBHT](https://seishub.dev/code.html#/p/p-aps-hash-cbht-table) (medium)
- [The first unique word](https://seishub.dev/code.html#/p/p-aps-hash-first-unique) (medium)
- [Longest balanced part](https://seishub.dev/code.html#/p/p-aps-hash-balanced-subarray) (hard)
- [Double hashing](https://seishub.dev/code.html#/p/p-aps-hash-double-hashing) (hard)
- [Different values in every window](https://seishub.dev/code.html#/p/p-aps-hash-window-distinct) (hard)
