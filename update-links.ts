// Rebuilds docs/.vitepress/seishub.json: every quiz and code problem that a page may link to.
// Run it after quizzes were added or renamed in the SeisHub repo:
//     npm run update-links -- ../Quizzes
import {readFileSync, writeFileSync} from "node:fs";
import {join} from "node:path";
import type {SeisHubLinks} from "../docs/.vitepress/links";

const repo = process.argv[2];
if (!repo) {
    console.error("Give the folder of the SeisHub repo: npm run update-links -- ../Quizzes");
    process.exit(1);
}
const read = (path: string) => JSON.parse(readFileSync(join(repo, "public", path), "utf8"));
const en = (text: string | Record<string, string>) => (typeof text === "string" ? text : text.en ?? Object.values(text)[0]);

const links: SeisHubLinks = {quizzes: {}, problems: {}};
for (const q of read("quizzes/index.json").quizzes) {
    links.quizzes[q.key] = {title: en(q.title), course: q.courseId, topic: q.topicId ?? ""};
    // Titles and difficulties of code problems are only in the quiz's description: "…: Dijkstra (easy); Islands (medium)."
    const quiz = read(q.path);
    const keys: string[] = quiz.questions.filter((x: any) => x.type === "code").map((x: any) => x.problem);
    const names = [...en(quiz.description ?? "").replace(/^[^:]*: /, "").matchAll(/(.+?) \((easy|medium|hard)\)(?:; |\.|$)/g)];
    keys.forEach((key, i) => {
        const name = names.length === keys.length ? names[i] : undefined;
        links.problems[key] ??= {title: name?.[1] ?? key, difficulty: name?.[2] ?? "", course: q.courseId, topic: q.topicId ?? ""};
    });
}
const out = new URL("../docs/.vitepress/seishub.json", import.meta.url);
writeFileSync(out, JSON.stringify(links, null, 1) + "\n");
console.log(`${Object.keys(links.quizzes).length} quizzes, ${Object.keys(links.problems).length} code problems`);
