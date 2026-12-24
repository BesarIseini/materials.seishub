// What the pages can use on top of VitePress' Markdown: math ($…$, $$…$$), small drawings (```tree, ```ntree, ```graph)
// and [PICTURE: …] placeholders. The site and the check (scripts/check.ts) use the same rules, so what passes the
// check is what the site shows.
import {existsSync} from "node:fs";
import {posix} from "node:path";
import katex from "katex";
import type MarkdownIt from "markdown-it";
import type {MarkdownOptions} from "vitepress";
import {courses, docsDir} from "./courses";
import {drawGraph, drawTree} from "./diagrams";

export const PICTURE = /^\[PICTURE:\s*(.+?)\]$/s;

/** strict: throw on every mistake (the check). Otherwise a wrong formula is shown in red. */
export function renderMath(tex: string, display: boolean, strict = false, output: "html" | "htmlAndMathml" = "htmlAndMathml"): string {
    return katex.renderToString(tex, {
        displayMode: display, output, throwOnError: strict, trust: false, maxExpand: 200, maxSize: 20,
        // Letters like χ or ₀ typed straight into a formula are fine; everything else KaTeX warns about is too.
        strict: "ignore",
    });
}

/** The end of an inline formula that starts at `from` ("$" is at from - 1), or -1. The rules are SeisHub's. */
function inlineEnd(text: string, from: number): number {
    if (text[from] === undefined || /[\s$]/.test(text[from])) return -1;
    for (let i = from; i < text.length; i++) {
        if (text[i] === "\\") i++;
        else if (text[i] === "$") return /\s/.test(text[i - 1]) || /\d/.test(text[i + 1] ?? "") ? -1 : i;
    }
    return -1;
}

function mathPlugin(md: MarkdownIt) {
    md.inline.ruler.before("escape", "math", (state, silent) => {
        const {src, pos} = state;
        if (src[pos] !== "$") return false;
        const display = src[pos + 1] === "$";
        const start = pos + (display ? 2 : 1);
        const end = display ? src.indexOf("$$", start) : inlineEnd(src, start);
        if (end < 0 || !src.slice(start, end).trim()) return false;
        if (!silent) {
            const token = state.push(display ? "math_block" : "math_inline", "", 0);
            token.content = src.slice(start, end).trim();
            token.meta = {inText: true};
        }
        state.pos = end + (display ? 2 : 1);
        return true;
    });

    // $$ … $$ on lines of its own. Unlike in a paragraph, blank lines and lines starting with = or - are allowed in it.
    md.block.ruler.before("fence", "math_block", (state, startLine, endLine, silent) => {
        const line = (n: number) => state.src.slice(state.bMarks[n] + state.tShift[n], state.eMarks[n]);
        if (state.sCount[startLine] - state.blkIndent >= 4 || !line(startLine).startsWith("$$")) return false;
        const first = line(startLine).slice(2);
        const body: string[] = [];
        let next = startLine;
        let text = first;
        for (;;) {
            const close = text.indexOf("$$");
            if (close >= 0) {
                if (text.slice(close + 2).trim()) return false; // more text after the formula: a paragraph
                body.push(text.slice(0, close));
                break;
            }
            body.push(text);
            if (++next >= endLine || (state.sCount[next] < state.blkIndent && line(next).trim())) return false;
            text = line(next);
        }
        if (silent) return true;
        const token = state.push("math_block", "", 0);
        token.block = true;
        token.content = body.join("\n").trim();
        token.map = [startLine, next + 1];
        state.line = next + 1;
        return true;
    }, {alt: ["paragraph", "blockquote", "list"]});

    // In a heading only the visible form is kept, because the page's outline copies the heading's text.
    md.core.ruler.push("math_in_headings", state => {
        state.tokens.forEach((t, i) => {
            if (t.type === "inline" && state.tokens[i - 1]?.type === "heading_open") t.children?.forEach(c => { if (c.type.startsWith("math")) c.meta = {...c.meta, heading: true}; });
        });
    });

    // The full stop or comma after a short formula stays on its line, instead of starting the next one alone.
    md.core.ruler.push("math_punctuation", state => {
        for (const t of state.tokens) t.children?.forEach((c, i, all) => {
            const next = all[i + 1];
            const tail = next?.type === "text" ? next.content.match(/^[.,;:!?)]+/)?.[0] : undefined;
            if (c.type !== "math_inline" || !tail || c.content.length > 24) return;
            c.meta = {...c.meta, tail};
            next.content = next.content.slice(tail.length);
        });
    });

    // v-pre: Vue leaves the formula alone, so {{ and }} in it do no harm.
    const render = (display: boolean): NonNullable<MarkdownIt["renderer"]["rules"][string]> => (tokens, i, _options, env) => {
        const {content, meta} = tokens[i];
        if (env?.search) return md.utils.escapeHtml(content.replace(/\\(?:mathrm|text|operatorname)|[\\{}]/g, " "));
        const html = renderMath(content, display, false, meta?.heading ? "html" : "htmlAndMathml");
        const text = `<span v-pre>${html}</span>`;
        if (!display) return meta?.tail ? `<span class="keep">${text}${meta.tail}</span>` : text;
        return meta?.inText ? `<span class="math-display" v-pre>${html}</span>` : `<div class="math-display" v-pre>${html}</div>\n`;
    };
    md.renderer.rules.math_inline = render(false);
    md.renderer.rules.math_block = render(true);
}

/** Link to a page that's planned (in courses.ts) but not written yet: shown as plain text, not a dead link. */
export function plannedPage(href: string, relativePath: string): boolean {
    if (/^[a-z][a-z0-9+.-]*:|^#|^\/\//i.test(href)) return false;
    const path = posix.normalize(posix.join("/", href.startsWith("/") ? "" : posix.dirname(relativePath), href.replace(/[?#].*$/, ""))).replace(/\.(md|html)$/, "");
    const [, id, file, ...rest] = path.split("/");
    const course = courses.find(c => c.id === id);
    if (!course || !file || rest.length) return false;
    return (file === "cheat-sheet" || course.groups.some(g => g.topics.some(t => t.file === file))) && !existsSync(`${docsDir}/${id}/${file}.md`);
}

/** A title or description with ": " in it isn't valid YAML without quotes; writers forget that, so they're added. */
export function quoteFrontmatter(src: string): string {
    const block = src.match(/^﻿?---\r?\n[\s\S]*?\r?\n---/)?.[0];
    if (!block) return src;
    const fixed = block.replace(/^(title|description):[ \t]*(?![ \t"'>|])(.+?)[ \t]*(?=\r?$)/gm, (_, name, value) => `${name}: ${JSON.stringify(value)}`);
    return fixed + src.slice(block.length);
}

function configure(md: MarkdownIt) {
    md.use(mathPlugin);

    const renderAll = md.render.bind(md);
    md.render = (src, env) => renderAll(quoteFrontmatter(src), env);

    // {{ in ordinary text is text, not a Vue expression.
    md.renderer.rules.text = (tokens, i) => md.utils.escapeHtml(tokens[i].content).replace(/\{\{/g, "&#123;&#123;");

    md.core.ruler.push("planned_links", state => {
        const relativePath: string | undefined = state.env?.relativePath;
        if (!relativePath) return;
        for (const token of state.tokens) {
            if (!token.children) continue;
            let open = false;
            token.children = token.children.filter(c => {
                if (c.type === "link_open") return !(open = plannedPage(c.attrGet("href") ?? "", relativePath));
                if (c.type === "link_close" && open) return open = false;
                return true;
            });
        }
    });

    // [PICTURE: what it shows]: a box while writing (npm run dev), nothing on the published site.
    md.core.ruler.push("pictures", state => {
        state.tokens.forEach((t, i) => {
            const text = t.type === "inline" ? t.content.trim().replace(/^`(.*)`$/s, "$1").match(PICTURE)?.[1] : undefined;
            if (!text || state.tokens[i - 1].type !== "paragraph_open") return;
            const box = new state.Token("picture", "", 0);
            box.content = text;
            t.children = [box];
            if (process.env.NODE_ENV === "production") state.tokens[i - 1].hidden = state.tokens[i + 1].hidden = true;
        });
    });
    md.renderer.rules.picture = (tokens, i) => process.env.NODE_ENV === "production" ? "" : `<span class="picture-todo">Picture to draw: ${md.utils.escapeHtml(tokens[i].content)}</span>`;

    const fence = md.renderer.rules.fence!;
    md.renderer.rules.fence = (tokens, i, options, env, self) => {
        const [lang, caption] = fenceInfo(tokens[i].info);
        if (!isDrawing(lang)) return fence(tokens, i, options, env, self);
        if (env?.search) return "";
        const label = md.utils.escapeHtml(caption);
        return `<figure class="drawing" v-pre>${draw(lang, tokens[i].content, label)}${label ? `<figcaption>${label}</figcaption>` : ""}</figure>\n`;
    };
}

export const fenceInfo = (info: string): [string, string] => {
    const [, lang, rest] = info.trim().match(/^(\S*)\s*(.*)$/s)!;
    return [lang.toLowerCase(), rest];
};
export const isDrawing = (lang: string) => ["tree", "ntree", "graph"].includes(lang);
export const draw = (lang: string, source: string, label = "") => lang === "graph" ? drawGraph(source, label) : drawTree(source, lang === "tree", label);

export const markdown: MarkdownOptions = {
    // Pages are plain Markdown. Without HTML, a "<" typed in a text can't break the page either.
    html: false,
    theme: {light: "github-light", dark: "github-dark"},
    config: configure as MarkdownOptions["config"],
};
