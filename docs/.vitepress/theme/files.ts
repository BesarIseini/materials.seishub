// The course files (/files). SeisHub's API gives the list and, to logged-in users, links that work for a few minutes; the
// files themselves come from Cloudflare R2. They're put there with tools/publish_materials.py.

const API: string = (import.meta as any).env?.VITE_API ?? "https://api.seishub.dev";

export interface CourseInfo {id: string; title: string; files: number; size: number; updated: string; universities?: string[]}
export interface University {id: string; name: Record<string, string>; allowOthers: boolean}
export interface CourseFiles {id: string; title: string; updated: string; files: [path: string, size: number][]; zips: {folder: string; size: number}[]}
export interface FileItem {path: string; name: string; size: number}
export interface FolderItem {path: string; name: string; files: number; size: number}

export interface Me {universities?: string[]; chosenUniversities?: string[] | null}
export interface Group {id: string; name: string; courses: CourseInfo[]}

export class ApiError extends Error {
    constructor(readonly code: string, readonly status: number) {
        super(code);
    }
}

async function call<T>(path: string, init?: RequestInit): Promise<T> {
    let response: Response;
    try {
        response = await fetch(API + path, {credentials: "include", ...init});
    } catch {
        throw new ApiError("offline", 0);
    }
    const body = await response.json().catch(() => ({}));
    if (!response.ok) throw new ApiError(response.status === 429 ? "too_many" : body.error ?? "failed", response.status);
    return body as T;
}

export const getCourses = () => call<{courses: CourseInfo[]; universities?: University[]}>("/materials");
export const getCourse = (id: string) => call<CourseFiles>(`/materials/${encodeURIComponent(id)}`);
/** The account: false when not logged in, null when that can't be told. */
export const getMe = () => call<{user: Me}>("/me").then(r => r.user, (e: ApiError) => (e.status === 401 ? false as const : null));
export const loginUrl = () => `${API}/auth/login?returnTo=${encodeURIComponent(location.href)}`;

export function getLink(course: string, what: {path: string; view?: boolean} | {zip: string}): Promise<string> {
    const query = "zip" in what ? {zip: what.zip} : {path: what.path, ...(what.view ? {view: "1"} : {})};
    // Spaces as %20: both work, but this is what the other parts of the address use.
    return call<{url: string}>(`/materials/${encodeURIComponent(course)}/link?${new URLSearchParams(query)}`).then(r => r.url);
}

export const report = (course: string, body: {path: string; reason: string; contact?: string}) => call(`/materials/${encodeURIComponent(course)}/report`, {
    method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(body),
});

export function explain(error: unknown): string {
    const code = error instanceof ApiError ? error.code : "";
    if (code === "offline") return "SeisHub can't be reached. Check your connection and try again.";
    if (code === "too_many") return "Too many requests at once. Wait a minute and try again.";
    if (code === "materials_unavailable") return "The files can't be reached right now. Try again in a few minutes.";
    if (code === "not_found") return "This file isn't here any more. Reload the page to see the current list.";
    return "Something went wrong. Try again.";
}

/** What SeisHub adds to the address after a login that didn't work. */
export const loginProblems: Record<string, string> = {
    cancelled: "You cancelled the login.",
    not_member: "Login is only for members of a Discord server connected to SeisHub. Join your faculty's server, then log in again.",
    not_verified: "Verify yourself in your faculty's Discord server first, then log in again.",
    unavailable: "Logging in isn't possible right now. Try again in a few minutes.",
    error: "The login didn't work. Try again.",
};

const FIRST = "finki";
/**
 * The courses by university: the ones the person sees on SeisHub first, then the others. A shared course is listed once,
 * under the first of its universities. One group without a name while only one university has files.
 */
export function groupCourses(courses: CourseInfo[], universities: University[], me: Me | null): Group[] {
    const own = me?.chosenUniversities ?? (me?.universities?.length ? me.universities : [FIRST]);
    const order = [...universities.filter(u => own.includes(u.id)), ...universities.filter(u => !own.includes(u.id))];
    const left = new Set(courses);
    const groups: Group[] = [];
    for (const u of order) {
        const mine = [...left].filter(c => (c.universities ?? [FIRST]).includes(u.id));
        for (const c of mine) left.delete(c);
        if (mine.length) groups.push({id: u.id, name: u.name.en ?? u.id, courses: mine});
    }
    if (left.size) groups.push({id: "", name: "Other", courses: [...left]});
    return groups.length > 1 ? groups : [{id: "", name: "", courses}];
}

const IMAGE = /\.(png|jpe?g|webp|gif)$/i;
const FRAME = /\.(pdf|txt|r|csv|md|java|c|cpp|h|py|sql|sh)$/i;
/** Has to match VIEW in the API (api/src/materials.ts). */
export const previewKind = (path: string): "image" | "frame" | null => (IMAGE.test(path) ? "image" : FRAME.test(path) ? "frame" : null);

export const nameOf = (path: string) => path.slice(path.lastIndexOf("/") + 1);
export const typeOf = (path: string) => {
    const name = nameOf(path);
    const at = name.lastIndexOf(".");
    return at > 0 && name.length - at <= 6 ? name.slice(at + 1).toUpperCase() : "FILE";
};
export const sizeText = (bytes: number) => bytes < 1024 ? `${bytes} B`
    : bytes < 1024 ** 2 ? `${Math.round(bytes / 1024)} KB`
    : bytes < 1024 ** 3 ? `${(bytes / 1024 ** 2).toFixed(bytes < 10 * 1024 ** 2 ? 1 : 0)} MB`
    : `${(bytes / 1024 ** 3).toFixed(1)} GB`;
export const countText = (n: number) => `${n.toLocaleString("en")} ${n === 1 ? "file" : "files"}`;
export const dateText = (iso: string) => {
    const d = new Date(iso);
    return isNaN(+d) ? "" : [d.getDate(), d.getMonth() + 1].map(n => String(n).padStart(2, "0")).join("/") + `/${d.getFullYear()}`;
};

/** #m3/Midterm 1/Tasks: a place in the files that can be linked, and that "back" returns to. */
export const placeHash = (course: string, folder = "") => `#${[course, ...(folder ? folder.split("/") : [])].map(encodeURIComponent).join("/")}`;
export function readHash(hash: string): {course: string; folder: string} {
    const [course = "", ...rest] = hash.replace(/^#/, "").split("/").map(part => {
        try {
            return decodeURIComponent(part);
        } catch {
            return part;
        }
    });
    return {course, folder: rest.filter(Boolean).join("/")};
}

const collator = new Intl.Collator("en", {numeric: true, sensitivity: "base"});
/** Without the type first, so "June.jpg" comes before "June, page 2.jpg". */
const stem = (name: string) => name.replace(/(?!^)\.\w{1,5}$/, "");
const byName = (a: {name: string}, b: {name: string}) => collator.compare(stem(a.name), stem(b.name)) || collator.compare(a.name, b.name);

export function listFolder(files: CourseFiles["files"], folder: string): {folders: FolderItem[]; files: FileItem[]} {
    const start = folder ? `${folder}/` : "";
    const folders = new Map<string, FolderItem>();
    const here: FileItem[] = [];
    for (const [path, size] of files) {
        if (!path.startsWith(start)) continue;
        const rest = path.slice(start.length);
        const slash = rest.indexOf("/");
        if (slash < 0) {
            here.push({path, name: rest, size});
            continue;
        }
        const name = rest.slice(0, slash);
        const item = folders.get(name) ?? {path: start + name, name, files: 0, size: 0};
        item.files++;
        item.size += size;
        folders.set(name, item);
    }
    return {folders: [...folders.values()].sort(byName), files: here.sort(byName)};
}

const plain = (text: string) => text.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase();

/** Every word has to be somewhere in the path; files with all of them in the name come first. */
export function findFiles(files: CourseFiles["files"], query: string): FileItem[] {
    const words = plain(query).split(/\s+/).filter(Boolean);
    if (!words.length) return [];
    return files.map(([path, size]) => ({path, size, name: nameOf(path)}))
        .filter(f => words.every(w => plain(f.path).includes(w)))
        .map(f => ({f, first: words.every(w => plain(f.name).includes(w)) ? 0 : 1}))
        .sort((a, b) => a.first - b.first || byName({name: a.f.path}, {name: b.f.path}))
        .map(x => x.f);
}
