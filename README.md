# SeisHub Materials

The course notes of [SeisHub](https://seishub.dev), served at **https://materials.seishub.dev**: one page per topic, each ending with links to its quizzes and code problems. The course files (slides, past exams, books) are at [/files](https://materials.seishub.dev/files); they're in Cloudflare R2, not in this repo.

Built with [VitePress](https://vitepress.dev), like the [docs](https://github.com/BesarIseini/docs.seishub).

## Working on it

```bash
npm install
npm run dev          # http://localhost:5173, reloads on save
npm run check        # links, math and page parts
npm run check:java   # runs the Java code of the pages and compares its output (needs a JDK)
npm run build        # the check, then the site in docs/.vitepress/dist
npm run preview      # serve the built site
```

## Adding a page

Put the file in its course's folder: `docs/m3/samples-clt.md`, `docs/aps/hashing.md`. That's all if the topic is listed in `docs/.vitepress/courses.ts`; it appears in the sidebar, on the home page and on the course page (restart `npm run dev` to see it there). A topic that isn't listed goes under "More".

`cheat-sheet.md` in a course's folder is its cheat sheet. It prints in two columns on A4. Look at the print preview: it should be one page, two at most. With the headings `## First midterm` and `## Second midterm`, each midterm gets its own page.

**From ChatGPT:** copy the `m3` folder of its zip over `docs/m3`, then run `npm run check`. If it finds something, send ChatGPT the lines it prints. The `checks*.R` files stay in `docs/m3`; they aren't pages. The template and the checklist for notes from students are in `templates/`.

### Page parts

The front matter (`title`, `description`), a `#` heading with the title, and then these parts in this order:

`## The idea` · `## Formulas` (with a table) · `## Worked example 1` · `## Worked example 2` (then 3, 4, … if the topic needs them) · `## In R` or `## In Java` (code and its output) · `## Common mistakes` · `## Check yourself` (3 answers in `::: details Answer`) · `## Practise this`

### Markdown

- Math: `$…$` and `$$…$$` ([KaTeX](https://katex.org/docs/supported)). In a table use `\mid` instead of `|`. A dollar sign is `\$`.
- Code: ```` ```r ````, ```` ```java ````, and ```` ```text ```` for output.
- HTML doesn't work in the pages.
- `[PICTURE: what it shows]` marks a missing picture: a box in `npm run dev`, nothing on the site, a warning in the check.
- A link to a listed topic that isn't written yet is shown as plain text until the page is there.
- Small drawings, in the colours of the theme; `*` marks a node or an edge:

````
```tree A binary tree (caption)
8(3(1,6),10(,*14))
```

```ntree A general tree
Menu(Drinks(Tea),Food(Pizza,Soup))
```

```graph A graph: vertices with their place, then edges (- or >) with a weight
A: 0,0
B: 1,0
*A-B 4
```
````

## Course files

`/files` shows the list to everyone; opening and downloading needs a SeisHub login. The list and the links come from SeisHub's API (`/materials`), the files straight from the private R2 bucket `seishub-materials`.

To publish a folder, on a PC with Python and [rclone](https://rclone.org) (remote `r2`, with a key that may write):

```bash
python tools/publish_materials.py "C:\path\to\folder" m3 "Mathematics 3"
```

The title is only needed the first time, `--dry-run` only shows what would change. Run it again after every change: it uploads what's new, removes online what you removed from the folder (it asks first), and makes the zips of the changed folders again. Folders that start with `_` or end with `(other course)` stay private. A new course also needs `files: true` in `courses.ts`.

The folder name (`m3`) is the course's id on SeisHub in lowercase. That's how `/files` knows its universities, which are set in SeisHub's admin panel under **Courses**: once a second university has files, the courses are grouped by university, with the visitor's own first. A course another university teaches differently has its own id there (e.g. `UNTAPS`), so its files go to `untaps`.

To work on the page with another API: `VITE_API=http://localhost:8787 npm run dev`.

## What the check stops

`npm run build` and every pull request fail on: a dead link or `#heading`, a quiz or code problem that isn't on SeisHub, a formula KaTeX can't read, a `$` without its pair, TeX outside `$…$`, HTML, a broken drawing, a missing picture file, and page parts that are missing, empty, twice or in the wrong order. Before publishing, `npm run check:online` also asks other websites if the linked pages exist; only a clear "not found" stops it.

The quizzes and problems it knows are in `docs/.vitepress/seishub.json`. After adding or renaming some in the SeisHub repo:

```bash
npm run update-links -- ../Quizzes
```

## Settings in `docs/.vitepress/courses.ts`

- **`courses`**: the courses, their topics and the order in the sidebar. Computer Networks is prepared with `hidden: true`; remove that line when its pages come. `files: true` adds the link to the course's files.

## Publishing

Every push to `main` checks, builds and publishes the site (`.github/workflows/deploy.yml`).

One-time setup:

1. Repo → **Settings → Pages → Source: GitHub Actions**.
2. DNS (Cloudflare): `CNAME` record `materials` → `besariseini.github.io`, **DNS only** (grey cloud).
3. Settings → Pages → **Custom domain**: `materials.seishub.dev`; tick **Enforce HTTPS** once the certificate is ready.
