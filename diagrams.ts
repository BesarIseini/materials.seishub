// Small drawings from text, coloured by the theme (style.css). A * in front of a name or an edge marks it.
//
//   ```tree The caption            ```ntree A general tree       ```graph A caption
//   8(3(1,6),10(,*14))            A(B(E,F),C,D)                 A: 0,0      a vertex at x,y
//   ```                           ```                           B: 1,0
//   an empty place before or after                              A-B 4       an edge, with its weight
//   the comma: no such child                                    *A>B        a directed, marked edge
//                                                               ```

interface TreeNode {
    label: string;
    marked: boolean;
    children: (TreeNode | null)[];
    x: number;
    depth: number;
}

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const R = 17;

function parseTree(source: string, binary: boolean): TreeNode {
    const text = source.replace(/\s*\n\s*/g, "").trim();
    let i = 0;
    const node = (): TreeNode | null => {
        let label = "";
        while (i < text.length && !"(),".includes(text[i])) label += text[i++];
        label = label.trim();
        const children: (TreeNode | null)[] = [];
        if (text[i] === "(") {
            if (!label) throw new Error("a node with children has no name");
            do {
                i++;
                children.push(node());
            } while (text[i] === ",");
            if (text[i++] !== ")") throw new Error("a ) is missing");
        }
        if (!label) return null;
        if (binary && children.length > 2) throw new Error(`${label} has more than two children (for general trees use ntree)`);
        const marked = label.startsWith("*");
        return {label: marked ? label.slice(1) : label, marked, children, x: 0, depth: 0};
    };
    const root = node();
    if (!root || i < text.length) throw new Error(root ? `"${text.slice(i)}" is left over` : "the tree is empty");
    return root;
}

function svg(width: number, height: number, label: string, body: string): string {
    return `<svg viewBox="0 0 ${width} ${height}" width="${width}" height="${height}" role="img"${label ? ` aria-label="${label}"` : ""}>${body}</svg>`;
}

function circle(x: number, y: number, label: string, marked: boolean): string {
    const half = Math.max(R, label.length * 4.6 + 8);
    return `<g class="node${marked ? " marked" : ""}"><rect x="${x - half}" y="${y - R}" width="${2 * half}" height="${2 * R}" rx="${R}"/><text x="${x}" y="${y}">${esc(label)}</text></g>`;
}

export function drawTree(source: string, binary: boolean, label = ""): string {
    const root = parseTree(source, binary);
    const nodes: TreeNode[] = [];
    let column = 0;
    let deepest = 0;
    let longest = 0;
    const place = (n: TreeNode, depth: number): void => {
        n.depth = depth;
        deepest = Math.max(deepest, depth);
        longest = Math.max(longest, n.label.length);
        nodes.push(n);
        if (binary) {
            // Columns in inorder: every node stands right of its left subtree.
            if (n.children[0]) place(n.children[0], depth + 1);
            n.x = column++;
            if (n.children[1]) place(n.children[1], depth + 1);
        } else {
            const kids = n.children.filter(c => c !== null);
            kids.forEach(c => place(c, depth + 1));
            n.x = kids.length ? (kids[0].x + kids[kids.length - 1].x) / 2 : column++;
        }
    };
    place(root, 0);
    const wide = Math.max(R, longest * 4.6 + 8);
    const gapX = binary ? Math.max(32, wide * 1.25) : 2 * wide + 14;
    const gapY = 56;
    const X = (n: TreeNode) => Math.round(n.x * gapX + wide + 4);
    const Y = (n: TreeNode) => n.depth * gapY + R + 4;
    const lines = nodes.flatMap(n => n.children.filter(c => c !== null).map(c => `<line x1="${X(n)}" y1="${Y(n)}" x2="${X(c)}" y2="${Y(c)}"/>`));
    return svg(Math.round((column - 1) * gapX + 2 * wide + 8), deepest * gapY + 2 * R + 8, label, lines.join("") + nodes.map(n => circle(X(n), Y(n), n.label, n.marked)).join(""));
}

export function drawGraph(source: string, label = ""): string {
    const at = new Map<string, {x: number; y: number; marked: boolean}>();
    const edges: {a: string; b: string; directed: boolean; weight: string; marked: boolean}[] = [];
    for (const raw of source.split("\n")) {
        const line = raw.trim();
        if (!line) continue;
        const vertex = line.match(/^(\*?)([^\s:>-]+):\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)$/);
        const edge = line.match(/^(\*?)([^\s:>-]+)([->])([^\s:>-]+)(?:\s+(\S+))?$/);
        if (vertex) at.set(vertex[2], {x: Number(vertex[3]), y: Number(vertex[4]), marked: !!vertex[1]});
        else if (edge) edges.push({a: edge[2], b: edge[4], directed: edge[3] === ">", weight: edge[5] ?? "", marked: !!edge[1]});
        else throw new Error(`"${line}" is neither a vertex (A: 0,0) nor an edge (A-B 4)`);
    }
    if (!at.size) throw new Error("the graph has no vertices");
    const xs = [...at.values()].map(p => p.x), ys = [...at.values()].map(p => p.y);
    const [minX, minY] = [Math.min(...xs), Math.min(...ys)];
    const G = 92;
    const wide = Math.max(R, ...[...at.keys()].map(k => k.length * 4.6 + 8));
    const X = (x: number) => Math.round((x - minX) * G + wide + 6);
    const Y = (y: number) => Math.round((y - minY) * G + R + 6);
    let body = "";
    let weights = "";
    for (const e of edges) {
        const p = at.get(e.a), q = at.get(e.b);
        if (!p || !q) throw new Error(`the edge ${e.a}${e.directed ? ">" : "-"}${e.b} uses a vertex without a place`);
        const [x1, y1, x2, y2] = [X(p.x), Y(p.y), X(q.x), Y(q.y)];
        const length = Math.hypot(x2 - x1, y2 - y1) || 1;
        const [ux, uy] = [(x2 - x1) / length, (y2 - y1) / length];
        const cls = e.marked ? ` class="marked"` : "";
        if (e.directed) {
            const [tx, ty] = [x2 - ux * (R + 2), y2 - uy * (R + 2)];
            const p1 = `${(tx - ux * 9 - uy * 5).toFixed(1)},${(ty - uy * 9 + ux * 5).toFixed(1)}`;
            const p2 = `${(tx - ux * 9 + uy * 5).toFixed(1)},${(ty - uy * 9 - ux * 5).toFixed(1)}`;
            body += `<line${cls} x1="${x1}" y1="${y1}" x2="${(tx - ux * 6).toFixed(1)}" y2="${(ty - uy * 6).toFixed(1)}"/><polygon${cls} points="${tx.toFixed(1)},${ty.toFixed(1)} ${p1} ${p2}"/>`;
        } else body += `<line${cls} x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}"/>`;
        // Off the middle, so the weights of two crossing edges don't cover each other.
        if (e.weight) weights += `<text class="weight${e.marked ? " marked" : ""}" x="${(x1 + (x2 - x1) * 0.42).toFixed(1)}" y="${(y1 + (y2 - y1) * 0.42).toFixed(1)}">${esc(e.weight)}</text>`;
    }
    const vertices = [...at].map(([name, p]) => circle(X(p.x), Y(p.y), name, p.marked)).join("");
    return svg(Math.round((Math.max(...xs) - minX) * G + 2 * wide + 12), Math.round((Math.max(...ys) - minY) * G + 2 * R + 12), label, body + weights + vertices);
}
