---
title: Trees
description: The words for trees, the course's SLLTree and BTree, and how to walk through a tree in preorder, inorder, postorder and level order.
---

# Trees

## The idea

A list has one next element after each element. A tree lets an element have several. That fits everything with levels: folders in folders, a menu with submenus, the parts of a company.

One node, the **root**, is at the top. Every other node has exactly one **parent**, and may have **children** below it. A node without children is a **leaf**. A node together with everything below it is again a tree, called a **subtree**. This is why almost every method on trees is recursive: do something with the node, and call the method again for each child.

In a **binary tree** a node has at most two children, and it matters whether a child is the left one or the right one.

## Formulas

The **depth** (or level) of a node is the number of edges from the root to it, so the root has depth 0. The **height** of a tree is the number of edges on the longest path from the root to a leaf, so a tree with one node has height 0.

For any tree with $n$ nodes and $e$ edges:

$$e = n - 1$$

For a binary tree of height $h$, where level $d$ is the set of nodes at depth $d$:

$$\text{nodes on level } d \le 2^d$$

$$h + 1 \le n \le 2^{h+1} - 1$$

A **full node** has two children, and an **inside node** has at least one. In every non-empty binary tree

$$\text{leaves} = \text{full nodes} + 1$$

| Traversal | Order | Use it to |
|---|---|---|
| preorder | node, left, right | print or copy a tree: a parent comes before its children |
| inorder | left, node, right | get the keys of a search tree in sorted order |
| postorder | left, right, node | sum sizes or delete a tree: the children are done before the parent |
| level order | level by level, from left to right | find the levels, or the nearest node of some kind; needs a queue |

Each traversal visits every node once, so it takes $O(n)$ time. The recursive ones use memory for $h + 1$ calls, and level order for the widest level.

The course has two implementations:

- `SLLTree` is for any number of children. A node (`SLLNode`) keeps its `parent`, its `firstChild` and its next `sibling`. `addChild` puts the new child **first**, before its siblings.
- `BTree` is for binary trees. A node (`BNode`) keeps `info`, `left` and `right`.

## Worked example 1

An `SLLTree` is built in this order: root Menu; Food and Drinks under Menu; Soup and Pizza under Food; Tea under Drinks; Bread under Soup. What does `printTree` print, with two spaces per level? What is the depth of Bread and the size of Food's subtree?

1. Drinks was added after Food, so Drinks is now Menu's first child. For the same reason Pizza comes before Soup.
2. This gives the tree below.
3. `printTree` is a preorder: Menu, then all of Drinks, then all of Food.
4. Bread → Soup → Food → Menu is 3 edges, so its depth is 3.
5. Food's subtree is Food, Pizza, Soup and Bread.

```ntree The last child added is the first in the list
Menu(Drinks(Tea),Food(Pizza,Soup(*Bread)))
```

The output is Menu, Drinks, Tea, Food, Pizza, Soup, Bread, one per line and indented. Bread has depth 3, and Food's subtree has size 4.

## Worked example 2

A binary tree has these traversals. Draw it, then give its postorder, its height, and the number of leaves, inside nodes and full nodes.

```text
PREORDER: M K A T E B S R
INORDER:  A K T M B S E R
```

1. Preorder starts with the root: M.
2. Find M in the inorder. Left of it are A K T, the left subtree. Right of it are B S E R, the right subtree.
3. The left subtree has 3 nodes, so the next 3 letters of the preorder belong to it: K A T. Its root is K, with A on the left and T on the right.
4. The rest of the preorder is E B S R. The root is E. In the inorder, B S is left of E and R is right.
5. For B S the preorder says B is the root. In the inorder S comes after B, so S is the **right** child of B.

```tree The only tree with these two traversals
M(K(A,T),E(B(,S),R))
```

6. Postorder, children before parents: A T K S B R E M.
7. The longest path is M, E, B, S: 3 edges.
8. The leaves are A, T, S, R. The inside nodes are M, K, E, B. The full nodes are M, K, E.

The postorder is A T K S B R E M, the height is 3, and there are 4 leaves, 4 inside nodes and 3 full nodes. The check works: $4 = 3 + 1$.

## In Java

Example 1, with a short version of the course's `SLLTree`:

```java
class SLLTree<E> {
    static class SLLNode<P> {
        P element;
        SLLNode<P> parent, sibling, firstChild;
        SLLNode(P element) { this.element = element; }
    }

    SLLNode<E> root;

    SLLNode<E> makeRoot(E element) { return root = new SLLNode<>(element); }

    SLLNode<E> addChild(SLLNode<E> node, E element) {
        SLLNode<E> child = new SLLNode<>(element);
        child.parent = node;
        child.sibling = node.firstChild; // the old children come after the new one
        node.firstChild = child;
        return child;
    }

    void printTree(SLLNode<E> node, int level) {
        System.out.println("  ".repeat(level) + node.element);
        for (SLLNode<E> c = node.firstChild; c != null; c = c.sibling) printTree(c, level + 1);
    }

    int depth(SLLNode<E> node) { return node.parent == null ? 0 : 1 + depth(node.parent); }

    int subtreeSize(SLLNode<E> node) {
        int size = 1;
        for (SLLNode<E> c = node.firstChild; c != null; c = c.sibling) size += subtreeSize(c);
        return size;
    }
}

public class Main {
    public static void main(String[] args) {
        SLLTree<String> tree = new SLLTree<>();
        var menu = tree.makeRoot("Menu");
        var food = tree.addChild(menu, "Food");
        var drinks = tree.addChild(menu, "Drinks");
        var soup = tree.addChild(food, "Soup");
        tree.addChild(food, "Pizza");
        tree.addChild(drinks, "Tea");
        var bread = tree.addChild(soup, "Bread");
        tree.printTree(tree.root, 0);
        System.out.println("depth of Bread: " + tree.depth(bread));
        System.out.println("size of Food: " + tree.subtreeSize(food));
    }
}
```

```text
Menu
  Drinks
    Tea
  Food
    Pizza
    Soup
      Bread
depth of Bread: 3
size of Food: 4
```

Example 2 builds the tree from the two traversals and counts:

```java
class BNode<E> {
    E info;
    BNode<E> left, right;
    BNode(E info) { this.info = info; }
}

public class Main {
    static int next = 0; // the next letter of the preorder

    static BNode<Character> build(String pre, String in) {
        if (in.isEmpty()) return null;
        BNode<Character> node = new BNode<>(pre.charAt(next++));
        int i = in.indexOf(node.info);
        node.left = build(pre, in.substring(0, i));
        node.right = build(pre, in.substring(i + 1));
        return node;
    }

    static void postorder(BNode<Character> node) {
        if (node == null) return;
        postorder(node.left);
        postorder(node.right);
        System.out.print(node.info + " ");
    }

    static int height(BNode<Character> node) {
        return node == null ? -1 : 1 + Math.max(height(node.left), height(node.right));
    }

    static int leaves(BNode<Character> node) {
        if (node == null) return 0;
        if (node.left == null && node.right == null) return 1;
        return leaves(node.left) + leaves(node.right);
    }

    static int insideNodes(BNode<Character> node) {
        if (node == null || node.left == null && node.right == null) return 0;
        return 1 + insideNodes(node.left) + insideNodes(node.right);
    }

    static int fullNodes(BNode<Character> node) {
        if (node == null) return 0;
        int here = node.left != null && node.right != null ? 1 : 0;
        return here + fullNodes(node.left) + fullNodes(node.right);
    }

    public static void main(String[] args) {
        BNode<Character> root = build("MKATEBSR", "AKTMBSER");
        System.out.print("POSTORDER: ");
        postorder(root);
        System.out.println("\nheight " + height(root) + ", leaves " + leaves(root)
                + ", inside " + insideNodes(root) + ", full " + fullNodes(root));
    }
}
```

```text
POSTORDER: A T K S B R E M
height 3, leaves 4, inside 4, full 3
```

## Common mistakes

- **Expecting `SLLTree` children in the order they were added.** `addChild` puts the newest first, so they come out in reverse.
- **Counting nodes instead of edges for the height.** A single node has height 0 here. Some books say 1, so read the task.
- **Drawing an only child straight down.** In a binary tree it's either left or right, and that changes the inorder.
- **Rebuilding a tree from preorder and postorder.** That isn't always possible: a root with one child gives the same two orders for a left and a right child. One of the two orders has to be the inorder.
- **Forgetting `null` in the recursion.** Every method starts with what happens for an empty tree. Without it you get a `NullPointerException` at the first missing child.

## Check yourself

**1.** A binary tree has height 4. What's the smallest and the largest number of nodes it can have?

::: details Answer
The smallest is one node on each of the 5 levels: $h + 1 = 5$. The largest is $2^{5} - 1 = 31$.
:::

**2.** A binary tree has 10 leaves. How many nodes have two children?

::: details Answer
$\text{leaves} = \text{full nodes} + 1$, so there are 9. The number of nodes with one child can be anything.
:::

**3.** You want to print the size of every folder, and a folder's size includes its subfolders. Which traversal do you use?

::: details Answer
Postorder. The sizes of the subfolders have to be known before the folder's own size can be summed.
:::

## Practise this

As quizzes:

- [APS – Exercises: Trees (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-trees-a)
- [APS – Exercises: Trees (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-trees-b)
- [APS – Exercises: Trees (set C)](https://seishub.dev/selection.html?quiz=aps-exercises-trees-c)
- [APS – Exercises: Trees (set D)](https://seishub.dev/selection.html?quiz=aps-exercises-trees-d)

One code problem at a time (running code needs a SeisHub login):

- [Print a tree](https://seishub.dev/code.html#/p/p-aps-tree-print) (easy)
- [Three traversals](https://seishub.dev/code.html#/p/p-aps-tree-traversals) (easy)
- [Leaves and the busiest node](https://seishub.dev/code.html#/p/p-aps-tree-leaves-children) (easy)
- [Height, sum and maximum](https://seishub.dev/code.html#/p/p-aps-tree-height-sum) (easy)
- [Mirror image](https://seishub.dev/code.html#/p/p-aps-tree-mirror) (easy)
- [Folder sizes](https://seishub.dev/code.html#/p/p-aps-tree-folder-sizes) (medium)
- [Path from the root](https://seishub.dev/code.html#/p/p-aps-tree-path-to-root) (medium)
- [Nodes on each level](https://seishub.dev/code.html#/p/p-aps-tree-levels) (medium)
- [Leaves, inside nodes and full nodes](https://seishub.dev/code.html#/p/p-aps-tree-node-kinds) (medium)
- [Diameter of a binary tree](https://seishub.dev/code.html#/p/p-aps-tree-diameter) (medium)
- [Symmetric trees](https://seishub.dev/code.html#/p/p-aps-tree-symmetric) (medium)
- [Root-to-leaf sums](https://seishub.dev/code.html#/p/p-aps-tree-path-sums) (medium)
- [Depth and subtree size](https://seishub.dev/code.html#/p/p-aps-tree-depth-size) (medium)
- [Zigzag levels](https://seishub.dev/code.html#/p/p-aps-tree-zigzag) (hard)
- [Nearest common ancestor](https://seishub.dev/code.html#/p/p-aps-tree-lca) (hard)
- [Rebuild from two traversals](https://seishub.dev/code.html#/p/p-aps-tree-rebuild) (hard)
- [Views of a tree](https://seishub.dev/code.html#/p/p-aps-tree-views) (hard)
- [Maximum path sum](https://seishub.dev/code.html#/p/p-aps-tree-max-path) (hard)
