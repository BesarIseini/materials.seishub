// What the site holds. The sidebar, the course pages, the home page and the check all come from here.
import {existsSync, readdirSync, readFileSync} from "node:fs";
import {fileURLToPath} from "node:url";
import {quizUrl, seishub} from "./links";

export const REPO = "https://github.com/BesarIseini/materials.seishub";
export const docsDir = fileURLToPath(new URL("..", import.meta.url));

export interface Topic {
    /** The page: docs/<course>/<file>.md */
    file: string;
    title: string;
    /** The topic's id on SeisHub, when it isn't the same as `file`. */
    seishub?: string;
}

export interface Course {
    /** The folder in docs/. */
    id: string;
    title: string;
    short: string;
    /** The course id on SeisHub. */
    seishub: string;
    /** The course colour on SeisHub (public/courses/<ID>.json). */
    color: string;
    /** The heading of the code part, and the languages of its code and output blocks. */
    code: {heading: string; lang: string};
    /** It has files on /files (put there with tools/publish_materials.py), so the course page links them. */
    files?: boolean;
    /** Not on the site yet. */
    hidden?: boolean;
    groups: {title: string; topics: Topic[]}[];
}

// To add a page: put the file in the course's folder. If its topic isn't listed below, add it here for its place in
// the sidebar. Topics without a file yet are listed on the course page with their quizzes, but not in the sidebar.
export const courses: Course[] = [
    {
        id: "m3",
        title: "Mathematics 3",
        short: "Math 3",
        seishub: "M3",
        color: "#9333ea",
        code: {heading: "In R", lang: "r"},
        files: true,
        groups: [
            {
                title: "First midterm",
                topics: [
                    {file: "combinatorics", title: "Combinatorics"},
                    {file: "probability", title: "Events and probability"},
                    {file: "conditional-probability", title: "Conditional probability and Bayes"},
                    {file: "bernoulli", title: "Bernoulli trials"},
                    {file: "discrete-rv", title: "Discrete random variables"},
                    {file: "continuous-rv", title: "Continuous random variables"},
                    {file: "random-vectors", title: "Random vectors"},
                ],
            },
            {
                title: "Second midterm",
                topics: [
                    {file: "functions-of-rv", title: "Functions of random variables"},
                    {file: "expectation-variance", title: "Expectation, variance and covariance"},
                    {file: "working-with-r", title: "Working with R"},
                    {file: "chi-t-f", title: "χ², t and F distributions"},
                    {file: "samples-clt", title: "Samples and the central limit theorem"},
                    {file: "estimators", title: "Estimators"},
                    {file: "confidence-intervals", title: "Confidence intervals"},
                    {file: "parametric-tests", title: "Parametric tests"},
                    {file: "chi-square-tests", title: "χ² tests"},
                    {file: "regression", title: "Correlation and regression"},
                ],
            },
        ],
    },
    {
        id: "aps",
        title: "Algorithms and Data Structures",
        short: "APS",
        seishub: "APS",
        color: "#2563eb",
        code: {heading: "In Java", lang: "java"},
        groups: [
            {
                title: "Data structures",
                topics: [
                    {file: "hashing", title: "Hashing"},
                    {file: "trees", title: "Trees"},
                    {file: "search-trees", title: "Search trees"},
                    {file: "heaps", title: "Heaps", seishub: "search-trees"},
                ],
            },
            {
                title: "Graphs",
                topics: [
                    {file: "graphs", title: "Graphs"},
                    {file: "graph-algorithms", title: "Graph algorithms"},
                ],
            },
        ],
    },
    {
        id: "networks",
        title: "Computer Networks and Security",
        short: "Networks",
        seishub: "KMiB",
        color: "#0d9488",
        code: {heading: "In code", lang: "text"},
        hidden: true,
        groups: [
            {
                title: "Topics",
                topics: [
                    {file: "introduction", title: "Introduction: networks, layers, delay"},
                    {file: "application-layer", title: "Application layer"},
                    {file: "transport-layer", title: "Transport layer"},
                ],
            },
        ],
    },
];

export const visibleCourses = courses.filter(c => !c.hidden);

const pageFile = (course: Course, file: string) => `${docsDir}/${course.id}/${file}.md`;
export const isWritten = (course: Course, file: string) => existsSync(pageFile(course, file));

/** The title in the page's front matter wins over the one in the list. */
function titleOf(course: Course, topic: Topic): string {
    const line = readFileSync(pageFile(course, topic.file), "utf8").match(/^﻿?---\r?\n[\s\S]*?^title:[ \t]*(.+?)[ \t]*\r?$/m);
    return line ? line[1].replace(/^(["'])(.*)\1$/, "$2") : topic.title;
}

/** Files in the course's folder that are neither in the list, nor the course page, nor the cheat sheet. */
export function unlisted(course: Course): string[] {
    const dir = `${docsDir}/${course.id}`;
    if (!existsSync(dir)) return [];
    const known = new Set(["index", "cheat-sheet", ...course.groups.flatMap(g => g.topics.map(t => t.file))]);
    return readdirSync(dir).filter(f => f.endsWith(".md")).map(f => f.slice(0, -3)).filter(f => !known.has(f)).sort();
}

export function sidebar() {
    return Object.fromEntries(visibleCourses.map(course => {
        const item = (t: Topic) => ({text: titleOf(course, t), link: `/${course.id}/${t.file}`});
        const groups = course.groups
            .map(g => ({text: g.title, items: g.topics.filter(t => isWritten(course, t.file)).map(item)}))
            .filter(g => g.items.length);
        const more = unlisted(course).map(file => item({file, title: file}));
        return [`/${course.id}/`, [
            {
                text: course.title,
                items: [
                    {text: "Overview", link: `/${course.id}/`},
                    ...(isWritten(course, "cheat-sheet") ? [{text: "Cheat sheet (A4)", link: `/${course.id}/cheat-sheet`}] : []),
                    ...(course.files ? [{text: "Files", link: `/files#${course.id}`}] : []),
                ],
            },
            ...groups,
            ...(more.length ? [{text: "More", items: more}] : []),
        ]];
    }));
}

/** What the home page and the course pages show. */
export function overview() {
    return visibleCourses.map(course => ({
        id: course.id,
        title: course.title,
        short: course.short,
        color: course.color,
        cheatSheet: isWritten(course, "cheat-sheet"),
        files: !!course.files,
        groups: course.groups.map(g => ({
            title: g.title,
            topics: g.topics.map(t => {
                const written = isWritten(course, t.file);
                return {
                    title: written ? titleOf(course, t) : t.title,
                    link: written ? `/${course.id}/${t.file}` : null,
                    quizzes: Object.entries(seishub.quizzes)
                        .filter(([, q]) => q.course === course.seishub && q.topic === (t.seishub ?? t.file))
                        .map(([key, q]) => ({title: q.title, url: quizUrl(key)})),
                };
            }),
        })),
    }));
}

export type CourseOverview = ReturnType<typeof overview>[number];
