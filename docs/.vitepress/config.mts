import {writeFile} from "node:fs/promises";
import {join} from "node:path";
import {defineConfig} from "vitepress";
import {fileArchive, overview, REPO, sidebar, visibleCourses} from "./courses";
import {markdown} from "./markdown";

const archive = fileArchive.link ? [{text: fileArchive.text, link: fileArchive.link}] : [];

// materials.seishub.dev. Served from the domain's root (public/CNAME), so no `base` is needed.
export default defineConfig({
    lang: "en",
    title: "SeisHub Materials",
    description: "Course notes for FINKI students: every topic explained, with worked examples, code and quizzes on SeisHub.",
    cleanUrls: true,
    lastUpdated: true,
    head: [
        ["link", {rel: "icon", type: "image/svg+xml", href: "/logo.svg"}],
        ["meta", {name: "theme-color", content: "#2563eb"}],
    ],
    // Come with the pages from ChatGPT; if they end up here, they aren't pages of the site.
    srcExclude: ["**/note-template.md", "**/review-checklist.md"],
    markdown,

    transformPageData(page) {
        if (/(^|\/)cheat-sheet\.md$/.test(page.relativePath)) {
            page.frontmatter = {aside: false, prev: false, next: false, ...page.frontmatter, pageClass: "cheat-sheet"};
        }
    },

    // VitePress' own sitemap stops at a page with an unquoted ": " in its title or description (see quoteFrontmatter).
    async buildEnd({outDir, pages}) {
        const urls = pages.map(p => `  <url><loc>https://materials.seishub.dev/${p.replace(/(^|\/)index\.md$/, "$1").replace(/\.md$/, "")}</loc></url>`);
        await writeFile(join(outDir, "sitemap.xml"), `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls.join("\n")}\n</urlset>\n`);
    },

    themeConfig: {
        logo: "/logo.svg",
        siteTitle: "SeisHub Materials",
        nav: [
            ...visibleCourses.map(c => ({text: c.short, link: `/${c.id}/`, activeMatch: `^/${c.id}/`})),
            ...archive,
            {text: "Docs", link: "https://docs.seishub.dev"},
            {text: "seishub.dev", link: "https://seishub.dev"},
        ],
        sidebar: sidebar(),
        // Read by the home page and the course pages (theme/).
        courses: overview(),
        fileArchive,
        repo: REPO,

        socialLinks: [{icon: "github", link: REPO}],
        editLink: {pattern: `${REPO}/edit/main/docs/:path`, text: "Suggest a fix"},
        search: {
            provider: "local",
            options: {
                // Formulas are indexed as plain text, not as KaTeX's markup.
                _render(src, env, md) {
                    return md.render(src, Object.assign(env, {search: true}));
                },
            },
        },
        outline: {level: [2, 3]},
        footer: {message: "SeisHub — made by FINKI students, for FINKI students."},
    } as any,
});
