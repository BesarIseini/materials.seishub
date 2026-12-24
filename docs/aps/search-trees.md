---
title: Search trees
description: How a binary search tree finds, inserts and removes keys, and how an AVL tree uses rotations to stay low.
---

# Search trees

## The idea

A **binary search tree** (BST) is a binary tree with one rule. Everything in a node's left subtree is smaller than the node, and everything in its right subtree is larger. To look for a key, start at the root and go left or right. Every step throws away a whole subtree.

How fast this is depends on the shape. If the keys arrive in sorted order, each one goes to the right of the last, and the tree is just a slow list. An **AVL tree** is a BST that repairs itself: after every change it checks whether some node leans too far to one side, and if so, it turns a few links around. The turn is called a **rotation**. It keeps the order of the keys and makes the tree lower.

This page is about these two trees. The other tree of this topic, the [heap](./heaps), has its own page.

## Formulas

For a node $t$ with key $x$, every key $a$ on its left and every key $b$ on its right:

$$a < x < b$$

An empty tree has height $-1$ and a single node has height 0. For the others

$$\text{height}(t) = 1 + \max(\text{height}(t.left),\ \text{height}(t.right))$$

The **balance** of a node, and the AVL rule for every node:

$$\text{balance}(t) = \text{height}(t.left) - \text{height}(t.right)$$

$$|\text{balance}(t)| \le 1$$

A BST with $n$ nodes has a height between $\lfloor \log_2 n \rfloor$ and $n - 1$. An AVL tree's height is always $O(\log n)$.

When a new key makes the balance of a node 2 or −2, look at where the key went. Fix the **lowest** node that is out of balance:

| The key went into | Method | What it does |
|---|---|---|
| the left subtree of the left child | `rotateWithLeftChild` | one rotation: the left child goes up |
| the right subtree of the left child | `doubleWithLeftChild` | two rotations: the left child's right child goes up twice |
| the right subtree of the right child | `rotateWithRightChild` | one rotation: the right child goes up |
| the left subtree of the right child | `doubleWithRightChild` | two rotations: the right child's left child goes up twice |

| Structure | `find`, `insert`, `remove` | Use it when |
|---|---|---|
| BST | $O(h)$, so $O(n)$ at worst | the keys come in random order, or the task asks for it |
| AVL tree | $O(\log n)$ always | the keys may come sorted |
| hash table | $O(1)$ on average | you never need an order, a minimum or a range |
| sorted array | find $O(\log n)$, insert $O(n)$ | the data doesn't change |

`remove` in the course's `BinarySearchTree` has three cases. A leaf is simply removed. A node with one child is replaced by that child. A node with two children gets the **smallest key of its right subtree**, and that key is then removed from the right subtree.

## Worked example 1

Insert 45, 22, 67, 10, 31, 58, 90, 28, 36 into an empty BST. Then remove 22, 45 and 67. Give the preorder at the end.

1. 45 is the root. Each next key walks down from it: 28, for example, goes left at 45, right at 22, left at 31.

```tree After the insertions
45(*22(10,31(*28,36)),67(58,90))
```

2. Remove 22. It has two children. The smallest key of its right subtree is 28: go right once, then left as far as possible. 28 takes the place of 22, and the old 28 is removed.
3. Remove 45. It has two children too. The smallest key on its right is 58, which becomes the root.
4. Remove 67. Its left child was 58, which is gone, so it has only one child. 90 takes its place.

```tree After removing 22, 45 and 67
58(28(10,31(,36)),90)
```

The preorder is 58 28 10 31 36 90. The inorder, 10 28 31 36 58 90, is sorted, as it has to be.

## Worked example 2

Insert 25, 40, 60, 10, 18, 70, 65, 50, 45 into an empty AVL tree. Show every rotation, and give the height and the preorder at the end.

1. 25, 40, 60 make a chain to the right. At 25 the heights are −1 and 1. The new key went right and right again: `rotateWithRightChild`, and 40 goes up.
2. 10, then 18. At 25 the left height is 1 and the right one −1. The key 18 went left, then right: `doubleWithLeftChild`, and 18 goes up to the place of 25.

```tree After 18
40(*18(10,25),60)
```

3. 70, then 65. At 60 the heights are −1 and 1. The key 65 went right, then left: `doubleWithRightChild`, and 65 goes up.
4. 50 goes left of 60. Every node still has a balance between −1 and 1, so nothing happens.
5. 45 goes left of 50. Now 60 has heights 1 and −1, and the key went left and left: `rotateWithLeftChild`, and 50 goes up.

```tree After 45
40(18(10,25),65(*50(45,60),70))
```

The height is 3 and the preorder is 40 18 10 25 65 50 45 60 70. Each of the four cases happened once.

## In Java

Example 1. The helper `print` writes the preorder:

```java
class BNode<E> {
    E info;
    BNode<E> left, right;
    BNode(E info) { this.info = info; }
}

class BinarySearchTree<E extends Comparable<E>> {
    private BNode<E> root;

    void insert(E x) { root = insert(x, root); }
    void remove(E x) { root = remove(x, root); }

    private BNode<E> insert(E x, BNode<E> t) {
        if (t == null) return new BNode<>(x);
        int c = x.compareTo(t.info);
        if (c < 0) t.left = insert(x, t.left);
        else if (c > 0) t.right = insert(x, t.right);
        return t; // c == 0: already there, nothing to do
    }

    private BNode<E> remove(E x, BNode<E> t) {
        if (t == null) return null; // not in the tree
        int c = x.compareTo(t.info);
        if (c < 0) t.left = remove(x, t.left);
        else if (c > 0) t.right = remove(x, t.right);
        else if (t.left == null) return t.right; // a leaf, or only a right child
        else if (t.right == null) return t.left;
        else {
            t.info = findMin(t.right).info;
            t.right = remove(t.info, t.right);
        }
        return t;
    }

    private BNode<E> findMin(BNode<E> t) { return t.left == null ? t : findMin(t.left); }

    void print() { print(root); System.out.println(); }

    private void print(BNode<E> t) {
        if (t == null) return;
        System.out.print(t.info + " ");
        print(t.left);
        print(t.right);
    }
}

public class Main {
    public static void main(String[] args) {
        BinarySearchTree<Integer> tree = new BinarySearchTree<>();
        for (int x : new int[]{45, 22, 67, 10, 31, 58, 90, 28, 36}) tree.insert(x);
        tree.print();
        for (int x : new int[]{22, 45, 67}) {
            tree.remove(x);
            System.out.print("without " + x + ": ");
            tree.print();
        }
    }
}
```

```text
45 22 10 31 28 36 67 58 90
without 22: 45 28 10 31 36 67 58 90
without 45: 58 28 10 31 36 67 90
without 67: 58 28 10 31 36 90
```

Example 2. Only `insert` and the rotations are new:

```java
class AVLNode<E> {
    E info;
    AVLNode<E> left, right;
    int height; // 0 for a new node
    AVLNode(E info) { this.info = info; }
}

class AVLTree<E extends Comparable<E>> {
    AVLNode<E> root;

    void insert(E x) { root = insert(x, root); }

    int height(AVLNode<E> t) { return t == null ? -1 : t.height; }

    private void update(AVLNode<E> t) { t.height = Math.max(height(t.left), height(t.right)) + 1; }

    private AVLNode<E> insert(E x, AVLNode<E> t) {
        if (t == null) return new AVLNode<>(x);
        int c = x.compareTo(t.info);
        if (c < 0) {
            t.left = insert(x, t.left);
            if (height(t.left) - height(t.right) == 2)
                t = x.compareTo(t.left.info) < 0 ? rotateWithLeftChild(t) : doubleWithLeftChild(t);
        } else if (c > 0) {
            t.right = insert(x, t.right);
            if (height(t.right) - height(t.left) == 2)
                t = x.compareTo(t.right.info) > 0 ? rotateWithRightChild(t) : doubleWithRightChild(t);
        }
        update(t);
        return t;
    }

    private AVLNode<E> rotateWithLeftChild(AVLNode<E> k2) {
        System.out.println("  rotation: " + k2.left.info + " goes above " + k2.info);
        AVLNode<E> k1 = k2.left;
        k2.left = k1.right; // the keys between k1 and k2 change sides
        k1.right = k2;
        update(k2);         // k2 is lower now, so its height comes first
        update(k1);
        return k1;
    }

    private AVLNode<E> rotateWithRightChild(AVLNode<E> k1) {
        System.out.println("  rotation: " + k1.right.info + " goes above " + k1.info);
        AVLNode<E> k2 = k1.right;
        k1.right = k2.left;
        k2.left = k1;
        update(k1);
        update(k2);
        return k2;
    }

    private AVLNode<E> doubleWithLeftChild(AVLNode<E> k3) {
        k3.left = rotateWithRightChild(k3.left);
        return rotateWithLeftChild(k3);
    }

    private AVLNode<E> doubleWithRightChild(AVLNode<E> k1) {
        k1.right = rotateWithLeftChild(k1.right);
        return rotateWithRightChild(k1);
    }

    String preorder(AVLNode<E> t) { return t == null ? "" : t.info + " " + preorder(t.left) + preorder(t.right); }
}

public class Main {
    public static void main(String[] args) {
        AVLTree<Integer> tree = new AVLTree<>();
        for (int x : new int[]{25, 40, 60, 10, 18, 70, 65, 50, 45}) {
            System.out.println("insert " + x);
            tree.insert(x);
        }
        System.out.println("height " + tree.height(tree.root) + ", preorder " + tree.preorder(tree.root));
    }
}
```

```text
insert 25
insert 40
insert 60
  rotation: 40 goes above 25
insert 10
insert 18
  rotation: 18 goes above 10
  rotation: 18 goes above 25
insert 70
insert 65
  rotation: 65 goes above 70
  rotation: 65 goes above 60
insert 50
insert 45
  rotation: 50 goes above 60
height 3, preorder 40 18 10 25 65 50 45 60 70
```

::: tip See the rotations
Two tutorials in the SeisHub docs go through this step by step with drawings: [Follow a search down a BST](https://docs.seishub.dev/tutorials/bst-insert) and [Fix an AVL tree that never rotates](https://docs.seishub.dev/tutorials/avl-rotation).
:::

## Common mistakes

- **Taking the largest key of the left subtree in `remove`.** The tree would still be correct, but the course takes the smallest key of the **right** subtree. Another choice gives another preorder.
- **Fixing the highest node that is out of balance.** Start at the new key and go up. The first node with balance 2 or −2 is the one to rotate.
- **Using one rotation when the key went left and then right.** One rotation then only moves the problem to the other side. A zigzag needs a double rotation.
- **Losing the middle subtree.** When 40 goes above 25, everything between 25 and 40 moves from 40's left to 25's right.
- **Checking only the children to test for a BST.** In `50(20(,60),70)` every child is on the correct side of its parent, but 60 is in the left subtree of 50. The whole subtree has to be smaller.
- **Forgetting `root =`.** `insert` returns the new top of the subtree. Without `root = insert(x, root)` a rotation at the root is lost.

## Check yourself

**1.** You insert 1, 2, 3, 4, 5, 6, 7 in this order. How high is the BST, and how high is the AVL tree?

::: details Answer
In the BST every key goes to the right of the one before: height 6. The AVL tree becomes the full tree with root 4: height 2.
:::

**2.** An AVL tree has 30 at the root with the children 20 and 40. You insert 50, then 45. Which rotation happens, and at which node?

::: details Answer
50 goes right of 40 and 45 goes left of 50. At 40 the heights are −1 and 1, and the key went right, then left: `doubleWithRightChild` at 40. 45 goes up, with 40 on its left and 50 on its right.
:::

**3.** Which traversal of a BST do you use to check that it's correct?

::: details Answer
The inorder. It's sorted, without equal neighbours, exactly when the tree is a binary search tree.
:::

## Practise this

As quizzes:

- [APS – Exercises: Search trees and heaps (set A)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-a)
- [APS – Exercises: Search trees and heaps (set B)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-b)
- [APS – Exercises: Search trees and heaps (set C)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-c)
- [APS – Exercises: Search trees and heaps (set D)](https://seishub.dev/selection.html?quiz=aps-exercises-search-trees-d)

One code problem at a time (running code needs a SeisHub login):

- [Build a binary search tree](https://seishub.dev/code.html#/p/p-aps-bst-build) (easy)
- [Height, minimum and maximum](https://seishub.dev/code.html#/p/p-aps-bst-height) (easy)
- [Keys in a range](https://seishub.dev/code.html#/p/p-aps-bst-range) (easy)
- [The k-th smallest key](https://seishub.dev/code.html#/p/p-aps-bst-kth) (easy)
- [Deleting from a binary search tree](https://seishub.dev/code.html#/p/p-aps-bst-delete) (medium)
- [Floor and ceiling](https://seishub.dev/code.html#/p/p-aps-bst-floor-ceiling) (medium)
- [Search tree from its preorder](https://seishub.dev/code.html#/p/p-aps-bst-from-preorder) (medium)
- [Is it a search tree?](https://seishub.dev/code.html#/p/p-aps-bst-check) (hard)
- [AVL insertions](https://seishub.dev/code.html#/p/p-aps-bst-avl) (hard)
- [The largest search subtree](https://seishub.dev/code.html#/p/p-aps-bst-largest-subtree) (hard)
