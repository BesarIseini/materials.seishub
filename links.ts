import {readFileSync} from "node:fs";

/** What can be linked on seishub.dev. The file is written by `npm run update-links`. */
export interface SeisHubLinks {
    quizzes: Record<string, {title: string; course: string; topic: string}>;
    problems: Record<string, {title: string; difficulty: string; course: string; topic: string}>;
}

export const seishub: SeisHubLinks = JSON.parse(readFileSync(new URL("./seishub.json", import.meta.url), "utf8"));

export const quizUrl = (key: string) => `https://seishub.dev/selection.html?quiz=${key}`;
export const problemUrl = (key: string) => `https://seishub.dev/code.html#/p/${key}`;
