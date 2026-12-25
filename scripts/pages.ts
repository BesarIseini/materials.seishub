// The pages of the site, parsed with the site's own Markdown rules. Used by the checks.
import {readdirSync, readFileSync} from "node:fs";
import {join, relative, sep} from "node:path";
import {createMarkdownRenderer} from "vitepress";
import {courses, docsDir, type Course} from "../docs/.vitepress/courses";
import {markdown, quoteFrontmatter} from "../docs/.vitepress/markdown";

export interface Token {
    type: string;
    tag: string;
    content: string;
    info: string;
    markup: string;
    map: [number, number] | null;
    children: Token[] | null;
    attrGet(name: string): string | null;
}

export interface Page {
    /** Relative to docs/, with forward slashes. */
    path: string;
    kind: "home" | "files" | "course" | "cheat-sheet" | "topic";
    course?: Course;
    front: Record<string, unknown>;
    tokens: Token[];
    /** The line in the file of a token's first line (0-based map). */
    line(map: number): number;
    /** Set when the page could not be read at all. */
    failed?: string;
}

const skipped = /(^|\/)(note-template|review-checklist)\.md$/;

export async function readPages(): Promise<Page[]> {
    const md = await createMarkdownRenderer(docsDir, markdown, "/", {warn: () => {}});
    const files = (readdirSync(docsDir, {recursive: true}) as string[])
        .map(f => f.split(sep).join("/"))
        .filter(f => f.endsWith(".md") && !f.startsWith(".vitepress/") && !skipped.test(f)).sort();
    return files.map(path => {
        const source = quoteFrontmatter(readFileSync(join(docsDir, path), "utf8"));
        const [dir, name] = path.includes("/") ? [path.split("/")[0], path.split("/").at(-1)!] : ["", path];
        const course = courses.find(c => c.id === dir);
        const kind = path === "index.md" ? "home" : path === "files.md" ? "files" : name === "index.md" ? "course" : name === "cheat-sheet.md" ? "cheat-sheet" : "topic";
        const front = source.match(/^﻿?---\r?\n[\s\S]*?\r?\n---[ \t]*(\r?\n|$)/)?.[0] ?? "";
        const offset = front ? front.replace(/\n$/, "").split("\n").length : 0;
        const page: Page = {path, kind, course, front: {}, tokens: [], line: map => map + offset + 1};
        const env: any = {path: join(docsDir, path), relativePath: path, cleanUrls: true};
        try {
            md.render(source, env);
            page.front = env.frontmatter ?? {};
            // Without relativePath the links to planned pages stay in, so the check can report them.
            page.tokens = md.parse(source.slice(front.length), {}) as unknown as Token[];
        } catch (e) {
            page.failed = (e as Error).message.split("\n")[0];
        }
        return page;
    });
}

export const showPath = (page: Page) => relative(process.cwd(), join(docsDir, page.path)).split(sep).join("/");
