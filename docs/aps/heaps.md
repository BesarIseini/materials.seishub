---
title: Heaps
description: How a heap keeps the largest element on top inside a plain array, and how buildHeap and heapSort work step by step.
---

# Heaps

## The idea

Sometimes you don't need everything in order. You only need the largest element, again and again: the most urgent patient, the next task, the best offer. Keeping the whole list sorted would be more work than that needs.

A **heap** does only what's needed. It's a binary tree where every parent is at least as large as its children, so the largest element is at the top. Nothing is promised about left and right. The tree is filled level by level without holes, and that's why it can be stored in an array without any links.

When an element is in the wrong place, it's repaired along one path. It sinks down by changing places with its larger child, or climbs up past its parent.

## Formulas

The root is at index 0. For the element at index $i$ in the course's `Heap`:

$$\text{left} = 2i + 1 \qquad \text{right} = 2i + 2 \qquad \text{parent} = \left\lfloor \frac{i - 1}{2} \right\rfloor$$

The rule of a **max-heap**, for every $i > 0$:

$$a[\text{parent}(i)] \ge a[i]$$

With $n$ elements the last node that has a child is at index $n/2 - 1$ (whole-number division), and the height is $\lfloor \log_2 n \rfloor$.

| Method | What it does | Time |
|---|---|---|
| `adjust(i, n)` | sinks element $i$ among the first $n$ elements | $O(\log n)$ |
| `buildHeap()` | `adjust` for $i = n/2 - 1, \ldots, 1, 0$ | $O(n)$ |
| `insert(x)` | puts $x$ at the end and lets it climb | $O(\log n)$ |
| `removeMax()` | moves the last element to the root and sinks it | $O(\log n)$ |
| `heapSort()` | `buildHeap`, then moves the largest to the end $n - 1$ times | $O(n \log n)$ |

| You need | Use |
|---|---|
| the largest (or smallest) element many times, with new ones coming in | a heap; in Java `PriorityQueue` |
| any key, the next larger key, or a range | a [search tree](./search-trees) |
| to sort with no extra memory and $O(n \log n)$ always | `heapSort` |
| the $k$ largest of very many elements | a **min**-heap with $k$ elements |

::: warning Java's PriorityQueue is a min-heap
`java.util.PriorityQueue` has the **smallest** element on top. The course's `Heap` is a max-heap. For a max-heap in Java write `new PriorityQueue<>(Comparator.reverseOrder())`.
:::

## Worked example 1

The array 4 11 6 15 9 13 2 becomes a max-heap with `buildHeap`. Then 14 is inserted, and then the largest element is removed. Give the array after each of the three.

1. $n = 7$, so the first index is $7/2 - 1 = 2$. The element 6 has the children 13 and 2. It changes places with 13: 4 11 **13** 15 9 **6** 2.
2. $i = 1$: 11 has the children 15 and 9. It changes places with 15: 4 **15** 13 **11** 9 6 2.
3. $i = 0$: 4 has the children 15 and 13. It changes places with 15 and lands at index 1. There its children are 11 and 9, so it changes places with 11 too: 15 11 13 4 9 6 2.

```tree After buildHeap
15(11(4,9),13(6,2))
```

4. Insert 14 at index 7. Its parent is at index 3 and holds 4, which is smaller, so they change places. The next parent holds 11: again. The next holds 15, so stop: 15 14 13 11 9 6 2 4.
5. Remove the largest. The last element, 4, goes to the root. Then it sinks: first past 14, then past 11.

The arrays are 15 11 13 4 9 6 2, then 15 14 13 11 9 6 2 4, then 14 11 13 4 9 6 2.

## Worked example 2

Sort 7 12 3 20 9 16 with the course's `heapSort`. Give the array after `buildHeap` and after every step.

1. `buildHeap` starts at $6/2 - 1 = 2$. Index 2: 3 and 16 change places. Index 1: 12 and 20. Index 0: 7 sinks past 20, then past 12. The heap is 20 12 16 7 9 3.
2. In every step the first element changes places with the last one of the heap. The heap gets one shorter, and the new first element sinks. The sorted part grows from the right (bold):

| Step | The array after it |
|---|---|
| `buildHeap` | 20 12 16 7 9 3 |
| 20 to the end | 16 12 3 7 9 **20** |
| 16 to the end | 12 9 3 7 **16 20** |
| 12 to the end | 9 7 3 **12 16 20** |
| 9 to the end | 7 3 **9 12 16 20** |
| 7 to the end | 3 **7 9 12 16 20** |

Look at the first step closely. 3 comes to the root. Its children are 12 and 16, so it changes places with 16. At index 2 its left child would be at index 5, but that's already the sorted part, so it stops.

The sorted array is 3 7 9 12 16 20, after 5 steps.

## In Java

One program for both examples. `insert` and `removeMax` need the heap to know its size, because the array can have free places:

```java
import java.util.Arrays;

class Heap<E extends Comparable<E>> {
    private final E[] elements;
    private int size;

    Heap(E[] values, int capacity) {
        elements = Arrays.copyOf(values, capacity);
        size = values.length;
    }

    private void swap(int i, int j) { E tmp = elements[i]; elements[i] = elements[j]; elements[j] = tmp; }

    private boolean larger(int i, int j) { return elements[i].compareTo(elements[j]) > 0; }

    void adjust(int i, int n) {
        while (true) {
            int left = 2 * i + 1, right = 2 * i + 2, largest = i;
            if (left < n && larger(left, largest)) largest = left;
            if (right < n && larger(right, largest)) largest = right;
            if (largest == i) return;
            swap(i, largest);
            i = largest;
        }
    }

    void buildHeap() {
        for (int i = size / 2 - 1; i >= 0; i--) adjust(i, size);
    }

    void insert(E x) {
        int i = size++;
        elements[i] = x;
        while (i > 0 && larger(i, (i - 1) / 2)) {
            swap(i, (i - 1) / 2);
            i = (i - 1) / 2;
        }
    }

    E removeMax() {
        E max = elements[0];
        elements[0] = elements[--size];
        elements[size] = null;
        adjust(0, size);
        return max;
    }

    void heapSort() {
        buildHeap();
        print("buildHeap");
        for (int i = size; i > 1; i--) {
            swap(0, i - 1);
            adjust(0, i - 1);
            print(elements[i - 1] + " to the end");
        }
    }

    void print(String label) {
        StringBuilder line = new StringBuilder(label + ":");
        for (int i = 0; i < size; i++) line.append(" ").append(elements[i]);
        System.out.println(line);
    }
}

public class Main {
    public static void main(String[] args) {
        Heap<Integer> heap = new Heap<>(new Integer[]{4, 11, 6, 15, 9, 13, 2}, 10);
        heap.buildHeap();
        heap.print("buildHeap");
        heap.insert(14);
        heap.print("insert 14");
        int max = heap.removeMax();
        heap.print("without " + max);

        System.out.println();
        new Heap<>(new Integer[]{7, 12, 3, 20, 9, 16}, 6).heapSort();
    }
}
```

```text
buildHeap: 15 11 13 4 9 6 2
insert 14: 15 14 13 11 9 6 2 4
without 15: 14 11 13 4 9 6 2

buildHeap: 20 12 16 7 9 3
20 to the end: 16 12 3 7 9 20
16 to the end: 12 9 3 7 16 20
12 to the end: 9 7 3 12 16 20
9 to the end: 7 3 9 12 16 20
7 to the end: 3 7 9 12 16 20
```

::: tip See the array and the tree together
`SeisViz.simulate(heap, "heap-sort")` in the SeisHub Playground draws both and marks the sorted part. See [Simulate](https://docs.seishub.dev/seiscode/simulate) in the docs.
:::

## Common mistakes

- **Reading a heap as a sorted array.** Only the first element has a fixed place. 15 11 13 is a correct heap.
- **Starting `buildHeap` at index 0.** The subtrees below must be heaps first, so it goes from $n/2 - 1$ **down** to 0.
- **Changing places with a child that is larger, but not the largest.** Then the smaller child ends up above the larger one, and the rule is broken.
- **Sinking into the sorted part in `heapSort`.** After each step the heap is one shorter: `adjust(0, i - 1)`, not `adjust(0, n)`.
- **Building a heap with $n$ insertions when the task says `buildHeap`.** Both give a heap, but often not the same one, and the insertions take $O(n \log n)$ in the worst case.
- **Mixing up indexes that start at 0 and at 1.** With 1-based indexes the children of $i$ are at $2i$ and $2i + 1$. The course's array starts at 0.

## Check yourself

**1.** A heap has 12 elements. Which indexes are leaves?

::: details Answer
The last node with a child is at index $12/2 - 1 = 5$. So the leaves are at the indexes 6 to 11.
:::

**2.** Is 20 15 18 9 16 a max-heap?

::: details Answer
No. The element at index 4 is 16, and its parent at index 1 is 15.
:::

**3.** What's in the array after `buildHeap` on 1 2 3 4 5?

::: details Answer
$i = 1$: 2 changes places with 5: 1 5 3 4 2. $i = 0$: 1 changes places with 5, then with 4: 5 4 3 1 2.
:::

## Practise this

As quizzes:

- [APS – Exercises: Search trees and heaps (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-a)
- [APS – Exercises: Search trees and heaps (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-b)
- [APS – Exercises: Search trees and heaps (set C)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-c)

One code problem at a time (running code needs a SeisHub login):

- [Build a max-heap](https://seishub.dev/code.html#/p/p-aps-heap-build) (easy)
- [Heap sort, step by step](https://seishub.dev/code.html#/p/p-aps-heap-sort-trace) (medium)
- [Emergency room](https://seishub.dev/code.html#/p/p-aps-heap-emergency) (medium)
- [Merging sorted lists](https://seishub.dev/code.html#/p/p-aps-heap-merge-lists) (medium)
- [The most frequent words](https://seishub.dev/code.html#/p/p-aps-heap-top-k-words) (medium)
- [Running median](https://seishub.dev/code.html#/p/p-aps-heap-running-median) (hard)
- [Assigning meeting rooms](https://seishub.dev/code.html#/p/p-aps-heap-meeting-rooms) (hard)
