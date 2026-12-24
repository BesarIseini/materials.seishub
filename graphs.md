---
title: Graphs
description: How to store a graph, and how to walk through it with breadth-first search, depth-first search and a topological order.
---

# Graphs

## The idea

A graph is a set of points, the **vertices**, with connections between them, the **edges**. Cities and roads, people and friendships, courses and their prerequisites are all graphs. Unlike a tree, a graph has no root. It may have cycles, and it may fall apart into separate pieces.

Almost every task on a graph starts with visiting everything you can reach from one vertex. There are two ways. **Breadth-first search** (BFS) goes in circles: first the neighbours, then their neighbours. **Depth-first search** (DFS) follows one path as far as it goes, then comes back and tries the next one. Because of the cycles both must remember which vertices they have already visited.

In a **directed** graph each edge goes one way only. If it has no cycles, its vertices can be put in a line where every edge points forward. That's a **topological order**.

## Formulas

A graph has $n$ vertices and $m$ edges. The **degree** of a vertex is the number of edges at it. In an undirected graph each edge is counted at both ends:

$$\sum_v \deg(v) = 2m$$

An undirected graph without loops and double edges has at most $\frac{n(n-1)}{2}$ edges. If it's connected, it has at least $n - 1$.

| Stored as | Memory | Is there an edge $u$–$v$? | All neighbours of $v$ | Use it when |
|---|---|---|---|---|
| matrix (`AdjacencyMatrixGraph`) | $O(n^2)$ | $O(1)$ | $O(n)$ | the graph is small or has very many edges |
| lists (`AdjacencyListGraph`) | $O(n + m)$ | depends on the set | $O(\deg(v))$ | almost always: most graphs have few edges |

| You want | Use | Helper |
|---|---|---|
| the fewest edges between two vertices | BFS | a queue |
| connected components | BFS or DFS from every vertex not visited yet | `visited` |
| to find a cycle, or explore all of one branch first | DFS | recursion or a stack |
| an order in which every edge points forward | topological order | DFS and a stack, or Kahn's algorithm |
| the shortest path when edges have weights | [Dijkstra](./graph-algorithms), not BFS | a priority queue |

BFS, DFS and a topological order take $O(n + m)$ time with lists, and $O(n^2)$ with a matrix.

::: tip The order of the neighbours
The result depends on which neighbour comes first. The SeisHub problems take the neighbours in **increasing** order, so there's only one correct answer. This page does the same.
:::

## Worked example 1

An undirected graph has the vertices 0 to 7 and the edges 0–1, 0–3, 1–4, 3–4, 3–5, 4–6, 2–7. Give the BFS and the DFS order from 0, the number of edges on the shortest path from 0 to 6, and the number of connected components.

```graph Two components: 2–7 can't be reached from 0
0: 0,0.5
1: 1,0
3: 1,1
4: 2,0
5: 2,1
6: 3,0
2: 4,0
7: 4,1
0-1
0-3
1-4
3-4
3-5
4-6
2-7
```

**BFS.** A vertex is marked as visited when it goes **into** the queue.

| Take out | Goes in | Queue after |
|---|---|---|
| 0 | 1, 3 | 1 3 |
| 1 | 4 | 3 4 |
| 3 | 5 (4 is already marked) | 4 5 |
| 4 | 6 | 5 6 |
| 5 | | 6 |
| 6 | | empty |

**DFS.**

1. From 0 go to its smallest neighbour, 1.
2. From 1 the only new neighbour is 4.
3. From 4 the neighbours are 1, 3, 6. The smallest new one is 3.
4. From 3 the only new one is 5. It has no new neighbours, so go back to 3, then to 4.
5. From 4 the last one is 6.

The BFS order is 0 1 3 4 5 6 and the DFS order is 0 1 4 3 5 6. In the BFS, 1 and 3 are one edge away, 4 and 5 are two, and 6 is three, so the shortest path to 6 has **3 edges**. Neither search reaches 2 and 7, so there are **2 components**.

## Worked example 2

Six courses have these rules, where $a \to b$ means that $a$ comes before $b$: 3→0, 3→1, 0→4, 1→4, 4→2, 5→2. Find an order for taking them. If several courses are possible at the same moment, take the smallest number. What changes if the rule 2→3 is added?

```graph An arrow points to the course that comes later
3: 0,0.5
0: 1,0
1: 1,1
4: 2,0.5
2: 3,0.5
5: 3,1.4
3>0
3>1
0>4
1>4
4>2
5>2
```

This is **Kahn's algorithm**. Count the incoming edges of every vertex. Take a vertex with none, remove its edges, and repeat.

| Possible now | Take | New ones without incoming edges |
|---|---|---|
| 3, 5 | 3 | 0, 1 |
| 0, 1, 5 | 0 | none: 4 still waits for 1 |
| 1, 5 | 1 | 4 |
| 4, 5 | 4 | none: 2 still waits for 5 |
| 5 | 5 | 2 |
| 2 | 2 | |

The order is 3 0 1 4 5 2. With 2→3 there is a cycle 3→0→4→2→3. Only 5 has no incoming edges, and after it nothing can be taken: there is **no** topological order.

The course's `topologicalSort` works with DFS instead. It puts a vertex on a stack when all vertices after it are done, and takes the stack out at the end. For this graph it gives 5 3 1 0 4 2, which is also correct. A graph can have many topological orders, so read which one the task wants.

## In Java

One program for both examples. The maps and sets are sorted, so the neighbours come in increasing order:

```java
import java.util.*;

class AdjacencyListGraph<T extends Comparable<T>> {
    private final Map<T, Set<T>> adjacencyList = new TreeMap<>();

    void addVertex(T v) { adjacencyList.putIfAbsent(v, new TreeSet<>()); }

    void addDirectedEdge(T from, T to) {
        addVertex(from);
        addVertex(to);
        adjacencyList.get(from).add(to);
    }

    void addEdge(T a, T b) { addDirectedEdge(a, b); addDirectedEdge(b, a); }

    List<T> bfs(T start, Set<T> visited) {
        List<T> order = new ArrayList<>();
        Queue<T> queue = new LinkedList<>();
        visited.add(start);
        queue.add(start);
        while (!queue.isEmpty()) {
            T vertex = queue.poll();
            order.add(vertex);
            for (T neighbor : adjacencyList.get(vertex))
                if (visited.add(neighbor)) queue.add(neighbor); // add says false if it was there
        }
        return order;
    }

    void dfs(T vertex, Set<T> visited, List<T> order) {
        visited.add(vertex);
        order.add(vertex);
        for (T neighbor : adjacencyList.get(vertex))
            if (!visited.contains(neighbor)) dfs(neighbor, visited, order);
    }

    int components() {
        int count = 0;
        Set<T> visited = new HashSet<>();
        for (T v : adjacencyList.keySet())
            if (!visited.contains(v)) { bfs(v, visited); count++; }
        return count;
    }

    /** Kahn's algorithm, smallest first; null if there is a cycle. */
    List<T> kahn() {
        Map<T, Integer> incoming = new TreeMap<>();
        for (T v : adjacencyList.keySet()) incoming.put(v, 0);
        for (Set<T> targets : adjacencyList.values()) for (T t : targets) incoming.merge(t, 1, Integer::sum);
        PriorityQueue<T> ready = new PriorityQueue<>();
        for (T v : incoming.keySet()) if (incoming.get(v) == 0) ready.add(v);
        List<T> order = new ArrayList<>();
        while (!ready.isEmpty()) {
            T v = ready.poll();
            order.add(v);
            for (T t : adjacencyList.get(v)) if (incoming.merge(t, -1, Integer::sum) == 0) ready.add(t);
        }
        return order.size() == incoming.size() ? order : null;
    }

    /** The course's way: DFS, with a vertex on the stack after everything behind it. */
    List<T> topologicalSort() {
        Deque<T> stack = new ArrayDeque<>();
        Set<T> visited = new HashSet<>();
        for (T v : adjacencyList.keySet()) if (!visited.contains(v)) finish(v, visited, stack);
        return new ArrayList<>(stack);
    }

    private void finish(T v, Set<T> visited, Deque<T> stack) {
        visited.add(v);
        for (T t : adjacencyList.get(v)) if (!visited.contains(t)) finish(t, visited, stack);
        stack.push(v);
    }
}

public class Main {
    public static void main(String[] args) {
        AdjacencyListGraph<Integer> g = new AdjacencyListGraph<>();
        int[][] edges = {{0, 1}, {0, 3}, {1, 4}, {3, 4}, {3, 5}, {4, 6}, {2, 7}};
        for (int[] e : edges) g.addEdge(e[0], e[1]);
        System.out.println("BFS: " + g.bfs(0, new HashSet<>()));
        List<Integer> order = new ArrayList<>();
        g.dfs(0, new HashSet<>(), order);
        System.out.println("DFS: " + order);
        System.out.println("components: " + g.components());

        AdjacencyListGraph<Integer> courses = new AdjacencyListGraph<>();
        int[][] rules = {{3, 0}, {3, 1}, {0, 4}, {1, 4}, {4, 2}, {5, 2}};
        for (int[] r : rules) courses.addDirectedEdge(r[0], r[1]);
        System.out.println("Kahn: " + courses.kahn());
        System.out.println("topologicalSort: " + courses.topologicalSort());
        courses.addDirectedEdge(2, 3);
        System.out.println("with 2->3: " + courses.kahn());
    }
}
```

```text
BFS: [0, 1, 3, 4, 5, 6]
DFS: [0, 1, 4, 3, 5, 6]
components: 2
Kahn: [3, 0, 1, 4, 5, 2]
topologicalSort: [5, 3, 1, 0, 4, 2]
with 2->3: null
```

## Common mistakes

- **Marking a vertex when it leaves the BFS queue.** Then it can go in the queue several times, once for each neighbour that sees it. Mark it when it goes in.
- **Forgetting `visited`.** On a tree it works without it, but on a graph with a cycle the search never ends.
- **Storing an undirected edge only once.** With lists it has to be in the lists of both vertices, and in a matrix at $[u][v]$ and $[v][u]$.
- **Starting only at one vertex.** In a graph with several components that misses the rest. For components and for a topological order loop over all vertices.
- **Expecting DFS with a stack to give the recursive order.** The last neighbour pushed is the first one out. In example 1 pushing in increasing order gives 0 3 5 4 6 1. Push the neighbours in decreasing order to match the recursion.
- **Using BFS for the shortest path with weights.** BFS counts edges and ignores what they cost.

## Check yourself

**1.** A graph has 9 vertices, and every vertex has degree 4. How many edges does it have?

::: details Answer
$2m = 9 \cdot 4 = 36$, so $m = 18$.
:::

**2.** An undirected graph is a square: 0–1, 1–2, 2–3, 3–0. What are the BFS and the DFS order from 0?

::: details Answer
BFS: 0 1 3 2, because 1 and 3 are both neighbours of 0. DFS: 0 1 2 3, because it goes on from 1 to 2 and from 2 to 3.
:::

**3.** How many topological orders does a graph with the single edge $a \to b$ and a third vertex $c$ have?

::: details Answer
Three. The vertex $c$ can be before, between or after the other two: $c\,a\,b$, $a\,c\,b$, $a\,b\,c$.
:::

## Practise this

As quizzes:

- [APS – Exercises: Graphs (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-graphs-a)
- [APS – Exercises: Graphs (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-graphs-b)
- [APS – Exercises: Graphs (set C)](https://seishub.dev/selection.html?quiz=aps-exercises-graphs-c)
- [APS – Exercises: Graphs (set D)](https://seishub.dev/selection.html?quiz=aps-exercises-graphs-d)

One code problem at a time (running code needs a SeisHub login):

- [Degrees](https://seishub.dev/code.html#/p/p-aps-graph-degrees) (easy)
- [Breadth-first order](https://seishub.dev/code.html#/p/p-aps-graph-bfs) (easy)
- [From a matrix to lists](https://seishub.dev/code.html#/p/p-aps-graph-matrix-to-lists) (easy)
- [Tree, forest or cycle?](https://seishub.dev/code.html#/p/p-aps-graph-tree-or-forest) (easy)
- [Knight moves](https://seishub.dev/code.html#/p/p-aps-graph-knight) (easy)
- [Sources and sinks](https://seishub.dev/code.html#/p/p-aps-graph-sources-sinks) (easy)
- [Connected components](https://seishub.dev/code.html#/p/p-aps-graph-components) (medium)
- [Out of the maze](https://seishub.dev/code.html#/p/p-aps-graph-maze) (medium)
- [Depth-first order](https://seishub.dev/code.html#/p/p-aps-graph-dfs) (medium)
- [Fewest edges](https://seishub.dev/code.html#/p/p-aps-graph-unweighted-paths) (medium)
- [Spreading mould](https://seishub.dev/code.html#/p/p-aps-graph-rotting) (medium)
- [Tasks that can't be finished](https://seishub.dev/code.html#/p/p-aps-graph-deadlock) (medium)
- [Word ladder](https://seishub.dev/code.html#/p/p-aps-graph-word-ladder) (medium)
- [Two teams](https://seishub.dev/code.html#/p/p-aps-graph-bipartite) (hard)
- [Paths of a given length](https://seishub.dev/code.html#/p/p-aps-graph-paths-of-length) (hard)
- [Course prerequisites](https://seishub.dev/code.html#/p/p-aps-graph-topological) (hard)
- [Strongly connected components](https://seishub.dev/code.html#/p/p-aps-graph-scc) (hard)
- [Paths in a DAG](https://seishub.dev/code.html#/p/p-aps-graph-dag-paths) (hard)
- [Cut vertices and bridges](https://seishub.dev/code.html#/p/p-aps-graph-articulation) (hard)
