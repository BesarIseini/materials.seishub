// Checks every page and fails the build on broken links, broken math or missing page parts.
//     npm run check             all pages
//     npm run check:online      also asks other websites whether the linked pages exist (used when publishing)
import {existsSync} from "node:fs";
import {join, posix} from "node:path";
import {docsDir, unlisted, visibleCourses} from "../docs/.vitepress/courses";
import {seishub} from "../docs/.vitepress/links";
import {draw, fenceInfo, isDrawing, plannedPage, renderMath} from "../docs/.vitepress/markdown";
import {type Page, readPages, showPath, type Token} from "./pages";

const problems: {level: "error" | "warning"; page: Page; line: number; text: string}[] = [];
const report = (level: "error" | "warning", page: Page, line: number, text: string) => problems.push({level, page, line, text});

const pages = await readPages();
const byPath = new Map(pages.map(p => [p.path, p]));
const external = new Map<string, {page: Page; line: number}[]>();

for (const page of pages) {
    if (page.failed) {
        report("error", page, 1, `the page can't be read: ${page.failed}`);
        continue;
    }
    if (page.kind !== "home" && page.kind !== "files") checkParts(page);
    checkText(page);
}
for (const course of visibleCourses) {
    for (const file of unlisted(course)) {
        report("warning", byPath.get(`${course.id}/${file}.md`)!, 1, `not in the list of ${course.short} topics (docs/.vitepress/courses.ts), so it's under "More" in the sidebar`);
    }
}
if (process.argv.includes("--online")) await checkOnline();

const order = (p: (typeof problems)[number]) => `${p.level} ${p.page.path} ${String(p.line).padStart(6, "0")}`;
problems.sort((a, b) => order(a).localeCompare(order(b)));
for (const p of problems) {
    console.log(`${p.level === "error" ? "ERROR  " : "warning"}  ${showPath(p.page)}:${p.line}  ${p.text}`);
    // Shown next to the line in a pull request.
    if (process.env.GITHUB_ACTIONS) console.log(`::${p.level} file=${showPath(p.page)},line=${p.line}::${p.text.replace(/%/g, "%25").replace(/\n/g, "%0A")}`);
}
const errors = problems.filter(p => p.level === "error").length;
console.log(`${pages.length} pages checked: ${errors} errors, ${problems.length - errors} warnings`);
if (errors) process.exit(1);

// --- page parts ------------------------------------------------------------------------------------------------------

function checkParts(page: Page): void {
    const {tokens} = page;
    for (const field of ["title", "description"]) {
        if (typeof page.front[field] !== "string" || !page.front[field].trim()) report("error", page, 1, `no ${field} at the top of the page (between the --- lines)`);
    }
    const headings = tokens.flatMap((t, i) => (t.type === "heading_open" ? [{level: Number(t.tag[1]), text: plain(tokens[i + 1]), at: i, line: page.line(t.map![0])}] : []));
    const h1 = headings.filter(h => h.level === 1);
    if (h1.length !== 1) report("error", page, h1[1]?.line ?? 1, h1.length ? "more than one # heading" : "the # heading with the title is missing");
    else if (h1[0].text !== String(page.front.title ?? "").trim()) report("warning", page, h1[0].line, `the # heading isn't the same as the title at the top ("${page.front.title}")`);
    if (page.kind !== "topic" || !page.course) return;

    const {code} = page.course;
    // Two worked examples, or more if the topic has more kinds of tasks: 3, 4, … right after the second.
    const more = headings.filter(h => h.level === 2).map(h => Number(h.text.match(/^Worked example (\d+)(:|$)/)?.[1] ?? 0));
    const examples = Array.from({length: Math.max(2, ...more)}, (_, i) => `Worked example ${i + 1}`);
    const parts = ["The idea", "Formulas", ...examples, code.heading, "Common mistakes", "Check yourself", "Practise this"];
    const h2 = headings.filter(h => h.level === 2);
    const found = parts.map(part => h2.filter(h => h.text === part || h.text.startsWith(`${part}:`)));
    parts.forEach((part, i) => {
        if (!found[i].length) report("error", page, 1, `the part "## ${part}" is missing`);
        if (found[i].length > 1) report("error", page, found[i][1].line, `the part "## ${part}" is there twice`);
    });
    for (const h of h2) if (!found.flat().includes(h)) report("error", page, h.line, `"## ${h.text}" isn't one of the page parts (use ### inside a part)`);
    const present = found.flatMap(f => f.slice(0, 1));
    const late = present.findIndex((h, i) => i > 0 && h.at < present[i - 1].at);
    if (late > 0) report("error", page, present[late].line, `the parts are in the wrong order: "${present[late].text}" comes before "${present[late - 1].text}"`);

    const section = (part: string) => {
        const h = found[parts.indexOf(part)][0];
        if (!h) return null;
        const end = h2.find(x => x.at > h.at)?.at ?? tokens.length;
        return {line: h.line, tokens: tokens.slice(h.at + 3, end)};
    };
    for (const part of parts) {
        const s = section(part);
        if (s && !s.tokens.some(t => t.type !== "inline" || t.content.trim())) report("error", page, s.line, `the part "${part}" is empty`);
    }
    const need = (part: string, ok: (t: Token[]) => boolean, text: string, level: "error" | "warning" = "error") => {
        const s = section(part);
        if (s?.tokens.length && !ok(s.tokens)) report(level, page, s.line, `"${part}": ${text}`);
    };
    const count = (list: Token[], type: string) => list.filter(t => t.type === type).length;
    const fences = (list: Token[], lang: string) => list.filter(t => t.type === "fence" && fenceInfo(t.info)[0] === lang).length;
    const answers = (list: Token[]) => list.filter(t => t.type === "container_details_open").length;
    need("Formulas", t => count(t, "table_open") > 0, `the "when to use which" table is missing`);
    need(code.heading, t => fences(t, code.lang) > 0, `no \`\`\`${code.lang} block`);
    need(code.heading, t => fences(t, "text") > 0, "the output (a ```text block) is missing");
    need("Common mistakes", t => count(t, "list_item_open") >= 4, "fewer than 4 mistakes in the list", "warning");
    need("Check yourself", t => answers(t) >= 3, "needs 3 questions, each with its answer in a ::: details Answer block");
    need("Practise this", t => t.some(x => links(x).some(l => /^https:\/\/seishub\.dev\/(selection|code)\.html/.test(l))), "no link to a SeisHub quiz or code problem");
}

// --- math, links and leftovers ---------------------------------------------------------------------------------------

function checkText(page: Page): void {
    let line = 1;
    const visit = (t: Token, inline: string | null): void => {
        if (t.map) line = page.line(t.map[0]);
        const error = (text: string) => report("error", page, line, text);
        if (t.type === "math_inline" || t.type === "math_block") {
            try {
                renderMath(t.content, t.type === "math_block", true);
            } catch (e) {
                error(`broken math in $${short(t.content)}$: ${(e as Error).message.replace(/^KaTeX parse error: /, "").replace(/\s+/g, " ")}`);
            }
        } else if (t.type === "fence") {
            const [lang, caption] = fenceInfo(t.info);
            if (isDrawing(lang)) {
                try {
                    draw(lang, t.content, caption);
                } catch (e) {
                    error(`the \`\`\`${lang} drawing is broken: ${(e as Error).message}`);
                }
            }
        } else if (t.type === "text") {
            const text = t.content;
            if (/(?<!\\)\$/.test(text) && inline !== null && strayDollar(inline)) error(`a $ without its pair (or with a space right inside it), so the formula isn't drawn: "${short(text)}". For a dollar sign write \\$; in a table write \\mid instead of |`);
            const tex = text.match(/\\[a-zA-Z]{2,}/);
            if (tex) error(`${tex[0]} is outside of $…$: "${short(text)}"`);
            const html = text.match(/<\/?[a-zA-Z][a-zA-Z0-9]*(\s[^<>]*)?\/?>/);
            if (html) error(`HTML doesn't work in the pages, ${html[0]} is shown as text`);
            if (/^\s*:::/.test(text)) error("a ::: line that doesn't open or close a box: ::: must be on a line of its own");
            if (/\]\s*\(\s*(https?:|\.{0,2}\/)/.test(text)) error(`a broken link: "${short(text)}". Write [text](address) without spaces between the brackets`);
        } else if (t.type === "inline") {
            const old = withoutCodeAndMath(t.content).match(/(?<!\\)\\([([])/);
            if (old) error(`math in \\${old[1]} … \\${old[1] === "(" ? ")" : "]"} isn't drawn, use $…$ or $$…$$`);
        } else if (t.type === "picture") {
            report("warning", page, line, `a picture is still missing (nothing is shown in its place): ${t.content}`);
        }
        if (t.type === "link_open" && t.attrGet("class") !== "header-anchor") checkLink(page, line, t.attrGet("href") ?? "");
        if (t.type === "image") checkImage(page, line, t.attrGet("src") ?? "");
        t.children?.forEach(c => visit(c, t.content));
    };
    page.tokens.forEach(t => visit(t, null));
}

function withoutCodeAndMath(source: string): string {
    return source.replace(/(`+)[^`][\s\S]*?\1/g, "").replace(/\$\$[\s\S]+?\$\$|(?<!\\)\$(?![\s$])(?:\\.|[^$\\])*?(?<!\s)\$(?!\d)/g, "");
}

/** An escaped dollar (\$) is text too, so look at the source: is there one that is neither escaped, in code nor in math? */
function strayDollar(source: string): boolean {
    return /(?<!\\)\$/.test(withoutCodeAndMath(source));
}

function links(t: Token): string[] {
    return [...(t.type === "link_open" ? [t.attrGet("href") ?? ""] : []), ...(t.children ?? []).flatMap(links)];
}

function anchorsOf(page: Page): Set<string | null> {
    return new Set(page.tokens.filter(t => t.type === "heading_open").map(t => t.attrGet("id")));
}

function checkLink(page: Page, line: number, href: string): void {
    const error = (text: string) => report("error", page, line, text);
    if (!href.trim()) return error("a link without an address");
    if (/^mailto:/i.test(href)) return;
    if (/^(https?:)?\/\//i.test(href)) {
        let url: URL;
        try {
            url = new URL(href, "https://seishub.dev");
        } catch {
            return error(`not a valid address: ${href}`);
        }
        if (url.host === "materials.seishub.dev") return error(`link to another page of this site without the domain: ${url.pathname}`);
        if (url.host !== "seishub.dev") {
            external.set(url.href.replace(/#.*/, ""), [...(external.get(url.href.replace(/#.*/, "")) ?? []), {page, line}]);
            return;
        }
        if (url.protocol !== "https:") return error(`use https: ${href}`);
        const quiz = url.searchParams.get("quiz");
        const problem = url.hash.match(/^#\/p\/(.*)$/)?.[1];
        if (url.pathname === "/selection.html" && quiz !== null) {
            if (!Object.hasOwn(seishub.quizzes, quiz)) error(`there is no quiz "${quiz}" on SeisHub (new quiz? npm run update-links)`);
        } else if (url.pathname === "/code.html" && problem !== undefined) {
            if (!Object.hasOwn(seishub.problems, problem)) error(`there is no code problem "${problem}" on SeisHub (new problem? npm run update-links)`);
        } else if (!["/", "/index.html", "/selection.html", "/code.html"].includes(url.pathname)) error(`there is no page ${url.pathname} on SeisHub`);
        return;
    }
    if (/^[a-z][a-z0-9+.-]*:/i.test(href)) return error(`this kind of link isn't allowed: ${href}`);
    if (plannedPage(href, page.path)) return report("warning", page, line, `${href} isn't written yet; it's shown as text until it is`);
    const [path, hash] = href.split("#");
    let target: Page | undefined = page;
    if (path) {
        const full = decodeURI(posix.normalize(posix.join(path.startsWith("/") ? "" : posix.dirname(page.path), path)).replace(/^\//, ""));
        const base = full.replace(/\.(md|html)$/, "").replace(/(^|\/)$/, "$1index");
        target = byPath.get(`${base}.md`) ?? byPath.get(`${base}/index.md`);
        if (!target) {
            if (!existsSync(join(docsDir, "public", full))) error(`dead link: there is no page ${href}`);
            return;
        }
    }
    if (hash && !anchorsOf(target).has(decodeURIComponent(hash))) error(`dead link: ${target.path} has no heading #${decodeURIComponent(hash)}`);
}

function checkImage(page: Page, line: number, src: string): void {
    if (/^(https?:)?\/\//i.test(src)) return report("error", page, line, `keep pictures in the repo (docs/public/) instead of linking ${src}`);
    const file = src.startsWith("/") ? join(docsDir, "public", decodeURI(src)) : join(docsDir, posix.dirname(page.path), decodeURI(src));
    if (!existsSync(file)) report("error", page, line, `the picture ${src} doesn't exist`);
}

/** Only an answer that says "no such page" is an error: a site that's down or slow shouldn't stop a publish. */
async function checkOnline(): Promise<void> {
    await Promise.all([...external].map(async ([url, places]) => {
        let status = "";
        try {
            const response = await fetch(url, {redirect: "follow", signal: AbortSignal.timeout(15000), headers: {"user-agent": "materials.seishub.dev link check"}});
            if (response.ok) return;
            status = String(response.status);
        } catch (e) {
            status = (e as Error).name === "TimeoutError" ? "no answer" : "can't connect";
        }
        const dead = status === "404" || status === "410";
        for (const {page, line} of places) report(dead ? "error" : "warning", page, line, `${url}: ${dead ? `there is no such page (${status})` : `couldn't be checked (${status})`}`);
    }));
}

function plain(inline: Token): string {
    return (inline.children ?? []).filter(c => ["text", "code_inline", "math_inline", "text_special"].includes(c.type)).map(c => c.content).join("").trim();
}

function short(text: string): string {
    const one = text.replace(/\s+/g, " ").trim();
    return one.length > 70 ? `${one.slice(0, 67)}…` : one;
}
