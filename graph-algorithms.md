---
title: Graph algorithms
description: Shortest paths with Dijkstra, and minimum spanning trees with Prim and Kruskal, traced step by step, and when to use Bellman–Ford or Floyd–Warshall instead.
---

# Graph algorithms

## The idea

In a **weighted** graph every edge has a number: a distance, a price, a time. Two questions come up all the time, and they are easy to mix up.

The first is about one trip: what is the cheapest way from here to there? **Dijkstra's** algorithm answers it for all destinations at once. It always goes on from the closest vertex that isn't finished yet.

The second is about a whole network: what is the cheapest set of edges that connects everything? The answer is a **minimum spanning tree** (MST). **Prim's** algorithm grows one tree from a starting vertex, always with the cheapest edge that leaves the tree. **Kruskal's** algorithm goes through all edges from the cheapest one, and keeps an edge if it connects two parts that weren't connected yet.

All three are greedy: they take the best next step and never undo it.

## Formulas

Let $d(v)$ be the best known distance from the start to $v$. It's 0 for the start and $\infty$ for the others. For an edge from $u$ to $v$ with weight $w$, the step in Dijkstra and Bellman–Ford is

$$d(v) \leftarrow \min\big(d(v),\ d(u) + w\big)$$

Floyd–Warshall does the same for all pairs. It tries every vertex $k$ as a stop on the way from $i$ to $j$, with $k$ in the **outer** loop:

$$d[i][j] \leftarrow \min\big(d[i][j],\ d[i][k] + d[k][j]\big)$$

A spanning tree of a connected graph with $n$ vertices has exactly $n - 1$ edges. If the graph has $c$ components, the result is a **forest** with $c$ trees and $n - c$ edges.

| You want | Use | Time | Watch out |
|---|---|---|---|
| shortest paths from one vertex, weights $\ge 0$ | Dijkstra with a priority queue | $O((n + m) \log n)$ | wrong with negative weights |
| the same, with negative weights | Bellman–Ford: all edges, $n - 1$ rounds | $O(n \cdot m)$ | if round $n$ still improves something, there is a negative cycle |
| shortest paths between all pairs, small $n$ | Floyd–Warshall | $O(n^3)$ | $d[i][i] = 0$ at the start |
| the fewest edges, no weights | [BFS](./graphs) | $O(n + m)$ | |
| an MST, growing from a vertex | Prim with a priority queue | $O(m \log n)$ | reaches only one component |
| an MST or a forest, from a list of edges | Kruskal with union-find | $O(m \log m)$ | skip edges inside one tree |

## Worked example 1

Find the shortest distances from 0 with Dijkstra, and the path from 0 to 5.

```graph The marked edges are the shortest path from 0 to 5
0: 0,0.6
1: 1,0
2: 1,1.2
3: 2,0
4: 2,1.2
5: 3,0.6
0-1 7
*0-2 3
*1-2 2
*1-3 4
2-3 8
2-4 10
*3-4 1
3-5 6
*4-5 2
```

In each row the closest unfinished vertex is finished, and its neighbours may improve:

| Finish | What improves | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|
| start | | **0** | $\infty$ | $\infty$ | $\infty$ | $\infty$ | $\infty$ |
| 0 | 1, 2 | **0** | 7 | 3 | $\infty$ | $\infty$ | $\infty$ |
| 2 | 1: $3 + 2$; 3: $3 + 8$; 4: $3 + 10$ | **0** | 5 | **3** | 11 | 13 | $\infty$ |
| 1 | 3: $5 + 4$ | **0** | **5** | **3** | 9 | 13 | $\infty$ |
| 3 | 4: $9 + 1$; 5: $9 + 6$ | **0** | **5** | **3** | **9** | 10 | 15 |
| 4 | 5: $10 + 2$ | **0** | **5** | **3** | **9** | **10** | 12 |
| 5 | nothing | **0** | **5** | **3** | **9** | **10** | **12** |

For the path, go back from 5 and ask who improved it last: 5 ← 4 ← 3 ← 1 ← 2 ← 0.

The distances are 0 5 3 9 10 12. The path is 0–2–1–3–4–5 with length 12, although 0–1–3–5 has fewer edges (it costs 17).

## Worked example 2

Find the minimum spanning tree with Prim from vertex 0, and again with Kruskal. Is the path from 0 to 2 inside the tree the shortest one?

```graph The marked edges are the minimum spanning tree
0: 0,0.6
1: 1,0
2: 1,1.2
3: 2,0
4: 2,1.2
*0-1 4
0-2 5
*1-2 3
1-3 9
2-3 7
*2-4 6
*3-4 2
```

**Prim.** In each step take the cheapest edge between the tree and a new vertex:

1. From 0: 0–1 (4) or 0–2 (5). Take 0–1.
2. From 0 and 1: 0–2 (5), 1–2 (3), 1–3 (9). Take 1–2.
3. From 0, 1 and 2: 1–3 (9), 2–3 (7), 2–4 (6). The edge 0–2 is out, because both ends are in the tree. Take 2–4.
4. The edge 3–4 (2) is now the cheapest one to 3. Take it.

**Kruskal.** Go through the edges by weight:

| Edge | Weight | |
|---|---|---|
| 3–4 | 2 | taken |
| 1–2 | 3 | taken |
| 0–1 | 4 | taken |
| 0–2 | 5 | skipped: 0 and 2 are already connected through 1 |
| 2–4 | 6 | taken, and now everything is connected |

Both find the edges 0–1, 1–2, 2–4, 3–4 with the total weight $4 + 3 + 6 + 2 = 15$. In the tree the path from 0 to 2 costs $4 + 3 = 7$, but the edge 0–2 costs only 5. A minimum spanning tree is the cheapest **network**. It doesn't promise the shortest **paths**.

## In Java

One program for both examples. `WeightedGraph` and `Edge` are written like in the SeisHub problems. The distances are `long`, because a sum of many weights may not fit in an `int`:

```java
import java.util.*;

class Edge {
    final int from, to;
    final long weight;
    Edge(int from, int to, long weight) { this.from = from; this.to = to; this.weight = weight; }
    public String toString() { return from + "-" + to + " (" + weight + ")"; }
}

class WeightedGraph {
    final int n;
    final List<List<Edge>> adj = new ArrayList<>();
    final List<Edge> edges = new ArrayList<>();

    WeightedGraph(int n) {
        this.n = n;
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
    }

    void addEdge(int u, int v, long w) {
        Edge e = new Edge(u, v, w);
        edges.add(e);
        adj.get(u).add(e);
        adj.get(v).add(new Edge(v, u, w));
    }

    long[] dijkstra(int start, int[] previous) {
        long[] dist = new long[n];
        Arrays.fill(dist, Long.MAX_VALUE);
        Arrays.fill(previous, -1);
        dist[start] = 0;
        PriorityQueue<long[]> queue = new PriorityQueue<>(Comparator.comparingLong((long[] p) -> p[0]));
        queue.add(new long[]{0, start}); // {distance, vertex}
        while (!queue.isEmpty()) {
            long[] p = queue.poll();
            int u = (int) p[1];
            if (p[0] > dist[u]) continue; // an old entry: u was reached cheaper in the meantime
            for (Edge e : adj.get(u)) {
                if (dist[u] + e.weight < dist[e.to]) {
                    dist[e.to] = dist[u] + e.weight;
                    previous[e.to] = u;
                    queue.add(new long[]{dist[e.to], e.to});
                }
            }
        }
        return dist;
    }

    List<Edge> prim(int start) {
        List<Edge> tree = new ArrayList<>();
        boolean[] included = new boolean[n];
        included[start] = true;
        PriorityQueue<Edge> queue = new PriorityQueue<>(Comparator.comparingLong((Edge e) -> e.weight));
        queue.addAll(adj.get(start));
        while (!queue.isEmpty()) {
            Edge e = queue.poll();
            if (included[e.to]) continue;
            included[e.to] = true;
            tree.add(e);
            queue.addAll(adj.get(e.to));
        }
        return tree;
    }

    List<Edge> kruskal() {
        List<Edge> tree = new ArrayList<>(), sorted = new ArrayList<>(edges);
        sorted.sort(Comparator.comparingLong(e -> e.weight));
        int[] trees = new int[n]; // union-find: trees[v] leads to the root of v's tree
        for (int v = 0; v < n; v++) trees[v] = v;
        for (Edge e : sorted) {
            int a = find(trees, e.from), b = find(trees, e.to);
            if (a == b) continue; // both ends are in the same tree
            trees[a] = b;
            tree.add(e);
        }
        return tree;
    }

    private int find(int[] trees, int v) {
        while (trees[v] != v) v = trees[v] = trees[trees[v]];
        return v;
    }
}

public class Main {
    public static void main(String[] args) {
        WeightedGraph g = new WeightedGraph(6);
        int[][] roads = {{0, 1, 7}, {0, 2, 3}, {1, 2, 2}, {1, 3, 4}, {2, 3, 8}, {2, 4, 10}, {3, 4, 1}, {3, 5, 6}, {4, 5, 2}};
        for (int[] r : roads) g.addEdge(r[0], r[1], r[2]);
        int[] previous = new int[6];
        System.out.println("distances: " + Arrays.toString(g.dijkstra(0, previous)));
        StringBuilder path = new StringBuilder("5");
        for (int v = previous[5]; v != -1; v = previous[v]) path.insert(0, v + "-");
        System.out.println("path: " + path);

        WeightedGraph h = new WeightedGraph(5);
        int[][] cables = {{0, 1, 4}, {0, 2, 5}, {1, 2, 3}, {1, 3, 9}, {2, 3, 7}, {2, 4, 6}, {3, 4, 2}};
        for (int[] c : cables) h.addEdge(c[0], c[1], c[2]);
        System.out.println("Prim: " + h.prim(0));
        System.out.println("Kruskal: " + h.kruskal());
        System.out.println("weight: " + h.kruskal().stream().mapToLong(e -> e.weight).sum());
        System.out.println("0 to 2: " + h.dijkstra(0, new int[5])[2]);
    }
}
```

```text
distances: [0, 5, 3, 9, 10, 12]
path: 0-2-1-3-4-5
Prim: [0-1 (4), 1-2 (3), 2-4 (6), 4-3 (2)]
Kruskal: [3-4 (2), 1-2 (3), 0-1 (4), 2-4 (6)]
weight: 15
0 to 2: 5
```

::: tip Your own graph, step by step
[BFS, Dijkstra and Prim on your graph](https://docs.seishub.dev/tutorials/dijkstra) in the SeisHub docs shows how to watch the distances change in the Playground.
:::

## Common mistakes

- **Using Dijkstra with negative weights.** A finished vertex could still get cheaper later, and Dijkstra doesn't look back. Use Bellman–Ford.
- **Confusing Prim and Dijkstra.** Both take "the closest next". Dijkstra compares the distance from the **start**, and Prim compares the weight of **one edge**.
- **Finishing a vertex the first time it gets a distance.** In example 1 vertex 1 first gets 7 and later 5. It's final only when it's the closest in the queue.
- **Adding to `Integer.MAX_VALUE`.** Infinity plus a weight overflows and becomes negative, and that then looks like a great distance. Skip vertices you haven't reached.
- **Taking a Kruskal edge that closes a cycle.** Being cheap isn't enough. Check that the two ends are in different trees.
- **Putting $k$ in the inner loop of Floyd–Warshall.** Then a pair is finished before the paths through all stops are known. The order is $k$, $i$, $j$.

## Check yourself

**1.** In example 1 the weight of 1–2 changes from 2 to 5. What are the distances to 1 and 3 now?

::: details Answer
Vertex 1: the direct edge costs 7, and through 2 it's $3 + 5 = 8$, so the answer is 7. Vertex 3: $7 + 4 = 11$ through 1 and $3 + 8 = 11$ through 2, so the answer is 11.
:::

**2.** A graph has 20 vertices and 3 components. How many edges does its minimum spanning forest have?

::: details Answer
$n - c = 20 - 3 = 17$.
:::

**3.** You add 10 to the weight of every edge. Does the minimum spanning tree change? Do the shortest paths?

::: details Answer
The tree stays the same: every spanning tree has $n - 1$ edges, so all of them get heavier by the same amount. The shortest paths can change, because a path with many edges gets more expensive than a path with few.
:::

## Practise this

As quizzes:

- [APS – Exercises: Graph algorithms (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-graph-algorithms-a)
- [APS – Exercises: Graph algorithms (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-graph-algorithms-b)
- [APS – Exercises: Graph algorithms (set C)](https://seishub.dev/selection.html?quiz=aps-exercises-graph-algorithms-c)
- [APS – Exercises: Graph algorithms (set D)](https://seishub.dev/selection.html?quiz=aps-exercises-graph-algorithms-d)

One code problem at a time (running code needs a SeisHub login):

- [Dijkstra](https://seishub.dev/code.html#/p/p-aps-galg-dijkstra) (easy)
- [Prim's minimum spanning tree](https://seishub.dev/code.html#/p/p-aps-galg-prim) (easy)
- [Groups of friends](https://seishub.dev/code.html#/p/p-aps-galg-union-find) (easy)
- [The nearest hospital](https://seishub.dev/code.html#/p/p-aps-galg-nearest-hospital) (easy)
- [Kruskal's spanning forest](https://seishub.dev/code.html#/p/p-aps-galg-kruskal-forest) (medium)
- [All pairs: Floyd–Warshall](https://seishub.dev/code.html#/p/p-aps-galg-floyd) (medium)
- [Islands](https://seishub.dev/code.html#/p/p-aps-galg-islands) (medium)
- [How many shortest routes](https://seishub.dev/code.html#/p/p-aps-galg-count-shortest) (medium)
- [Spreading the news](https://seishub.dev/code.html#/p/p-aps-galg-network-delay) (medium)
- [Shortest, then fewest roads](https://seishub.dev/code.html#/p/p-aps-galg-fewest-edges) (medium)
- [Spanning tree with a required road](https://seishub.dev/code.html#/p/p-aps-galg-mst-mandatory) (medium)
- [Cheapest flight with few stops](https://seishub.dev/code.html#/p/p-aps-galg-k-stops) (medium)
- [A detour through a town](https://seishub.dev/code.html#/p/p-aps-galg-via-vertex) (medium)
- [Negative weights: Bellman–Ford](https://seishub.dev/code.html#/p/p-aps-galg-bellman-ford) (hard)
- [Cheapest way across the field](https://seishub.dev/code.html#/p/p-aps-galg-grid-cost) (hard)
- [The widest route](https://seishub.dev/code.html#/p/p-aps-galg-bottleneck) (hard)
- [One free road](https://seishub.dev/code.html#/p/p-aps-galg-coupon) (hard)
- [Catching buses](https://seishub.dev/code.html#/p/p-aps-galg-buses) (hard)
- [The second shortest route](https://seishub.dev/code.html#/p/p-aps-galg-second-shortest) (hard)
