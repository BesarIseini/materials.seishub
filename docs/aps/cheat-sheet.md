---
title: APS cheat sheet
description: Hashing, trees, search trees, heaps and graphs on one or two A4 pages, ready to print.
---

# APS cheat sheet

## Hashing

$h(k) = |\text{hashCode}(k)| \bmod m$, and for an `Integer` $|k| \bmod m$. Load factor $\alpha = n/m$, without the `former` buckets.

| | `CBHT` (lists) | `OBHT` (probing) |
|---|---|---|
| new key | **front** of the bucket's list | first `former` or empty bucket on the path |
| key exists | replace the entry in place | replace it where it is |
| delete | unlink the node | mark `former`, **not** empty |
| search stops | at the end of the list | at an empty bucket (goes past `former`) |
| $\alpha$ | may be above 1 | at most 1 |

Next bucket: linear $(b + 1) \bmod m$, double hashing $(b + s) \bmod m$ with $s(k) = 1 + (k \bmod (m - 1))$ and $m$ prime.

Time: $O(1)$ on average, $O(n)$ at worst.

## Trees

Depth: edges from the root (root: 0). Height: edges on the longest path down (one node: 0, empty: −1). Edges: $n - 1$.

Binary, height $h$: $h + 1 \le n \le 2^{h+1} - 1$. Level $d$ has at most $2^d$ nodes. Leaves = full nodes + 1.

Full node: 2 children. Inside node: at least 1. Leaf: 0.

| Traversal | Order | For |
|---|---|---|
| preorder | node, left, right | printing, copying |
| inorder | left, node, right | sorted keys of a BST |
| postorder | left, right, node | sizes, sums |
| level order | by levels, with a queue | levels |

**Rebuild** from pre- and inorder: the first of the preorder is the root. Split the inorder at it. The size of the left part says how many letters of the preorder belong to the left. From postorder: the root is the **last** one.

`SLLTree`: `parent`, `firstChild`, `sibling`. `addChild` puts the new child **first**.

## Binary search trees

Left subtree < node < right subtree. Duplicates are ignored.

`remove`: a leaf goes; one child takes the node's place; with two children take the **smallest of the right subtree** and remove it there.

Time $O(h)$, with $\lfloor \log_2 n \rfloor \le h \le n - 1$.

## AVL trees

$\text{balance} = \text{height(left)} - \text{height(right)}$, allowed: −1, 0, 1. Height $O(\log n)$. Go up from the new key and fix the **first** node with ±2:

| New key went | Rotation |
|---|---|
| left, left | `rotateWithLeftChild` |
| left, right | `doubleWithLeftChild` |
| right, right | `rotateWithRightChild` |
| right, left | `doubleWithRightChild` |

Single: the child goes up, its inner subtree changes sides. Double: the grandchild goes up twice.

## Heaps (max-heap, index 0)

Left $2i + 1$, right $2i + 2$, parent $\lfloor (i - 1)/2 \rfloor$. Parent ≥ children. Last node with a child: $n/2 - 1$.

| | How | Time |
|---|---|---|
| `adjust(i, n)` | swap with the **larger** child while it's larger | $O(\log n)$ |
| `buildHeap` | `adjust` from $n/2 - 1$ down to 0 | $O(n)$ |
| `insert` | to the end, then climb | $O(\log n)$ |
| `removeMax` | last to the root, then sink | $O(\log n)$ |
| `heapSort` | `buildHeap`; for $i = n \ldots 2$: `swap(0, i-1)`, `adjust(0, i-1)` | $O(n \log n)$ |

Java's `PriorityQueue` is a **min**-heap.

## Graphs

$\sum \deg(v) = 2m$. Undirected: at most $n(n-1)/2$ edges. Connected: at least $n - 1$.

| | Memory | Edge $u$–$v$? | Neighbours |
|---|---|---|---|
| matrix | $O(n^2)$ | $O(1)$ | $O(n)$ |
| lists | $O(n + m)$ | search the list | $O(\deg v)$ |

**BFS**: a queue; mark a vertex when it goes **in**. Gives the fewest edges.

**DFS**: recursion or a stack. For cycles and topological order.

Both $O(n + m)$ with lists. Neighbours in increasing order.

**Topological order** (directed, no cycle). Kahn: take a vertex without incoming edges, remove its edges, repeat; if some are left, there is a cycle. DFS: push a vertex when it's done, then read the stack from the top.

## Graph algorithms

| | For | Time |
|---|---|---|
| Dijkstra | one start, weights ≥ 0 | $O((n + m)\log n)$ |
| Bellman–Ford | one start, negative weights | $O(nm)$ |
| Floyd–Warshall | all pairs | $O(n^3)$ |
| Prim | MST from a vertex | $O(m \log n)$ |
| Kruskal | MST or forest | $O(m \log m)$ |

**Dijkstra**: finish the closest unfinished vertex $u$, then $d(v) \leftarrow \min(d(v), d(u) + w)$ for its neighbours.

**Bellman–Ford**: that step for all edges, $n - 1$ times. Better in round $n$: negative cycle.

**Floyd–Warshall**: $d[i][j] \leftarrow \min(d[i][j], d[i][k] + d[k][j])$, with $k$ outside.

**Prim**: the cheapest edge from the tree to a new vertex.

**Kruskal**: edges by weight, skip those inside one tree (union-find).

MST: $n - 1$ edges. Forest with $c$ trees: $n - c$. An MST doesn't give shortest paths.
