// Runs the Java code of the pages: every ```java block with a main method is compiled and run, and what it prints has
// to be the ```text block that follows it. Needs a JDK (javac, java).
//     npm run check:java              all pages
//     npm run check:java -- hashing   only the pages with "hashing" in their name
import {execFileSync} from "node:child_process";
import {mkdtempSync, rmSync, writeFileSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fenceInfo} from "../docs/.vitepress/markdown";
import {readPages, showPath} from "./pages";

const only = process.argv[2] ?? "";
const clean = (s: string) => s.replace(/\r/g, "").split("\n").map(l => l.trimEnd()).join("\n").trimEnd();
let ran = 0;
let failed = 0;

for (const page of await readPages()) {
    if (!page.path.includes(only)) continue;
    const fences = page.tokens.filter(t => t.type === "fence");
    for (const [i, fence] of fences.entries()) {
        if (fenceInfo(fence.info)[0] !== "java" || !/static\s+void\s+main\s*\(/.test(fence.content)) continue;
        const place = `${showPath(page)}:${page.line(fence.map![0])}`;
        const fail = (text: string) => (failed++, console.log(`ERROR  ${place}  ${text}`));
        ran++;
        const next = fences[i + 1];
        if (!next || fenceInfo(next.info)[0] !== "text") {
            fail("no ```text block with the output after the program");
            continue;
        }
        const dir = mkdtempSync(join(tmpdir(), "materials-"));
        const name = fence.content.match(/public\s+class\s+(\w+)/)?.[1] ?? "Main";
        const {JAVA_TOOL_OPTIONS: _, ...env} = process.env;
        const run = (command: string, args: string[]) => execFileSync(command, args, {cwd: dir, env, encoding: "utf8", stdio: "pipe", timeout: 30000});
        try {
            writeFileSync(join(dir, `${name}.java`), fence.content);
            run("javac", ["-encoding", "UTF-8", "-d", "out", `${name}.java`]);
            const output = clean(run("java", ["-Dfile.encoding=UTF-8", "-Dstdout.encoding=UTF-8", "-cp", "out", name]));
            if (output !== clean(next.content)) fail(`the program prints something else than the page says:\n${output}`);
        } catch (e) {
            fail(String((e as any).stderr || (e as Error).message));
        } finally {
            rmSync(dir, {recursive: true, force: true});
        }
    }
}
console.log(`${ran} Java programs run, ${failed} wrong`);
if (failed) process.exit(1);
