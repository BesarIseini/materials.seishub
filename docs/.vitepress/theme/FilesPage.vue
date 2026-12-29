<script setup lang="ts">
// docs/files.md: the course files in folders, with search, previews and downloads.
import {computed, nextTick, onMounted, onUnmounted, ref, shallowRef, watch} from "vue";
import {useData, withBase} from "vitepress";
import {
    ApiError, countText, dateText, explain, findFiles, getCourse, getCourses, getLink, getMe, groupCourses, listFolder, loginProblems, loginUrl, nameOf, placeHash,
    previewKind, readHash, report, sizeText, typeOf, type CourseFiles, type CourseInfo, type FileItem, type Me, type University,
} from "./files";

const SHOWN = 200;
const {theme, frontmatter} = useData();

const courses = shallowRef<CourseInfo[] | null>(null);
const universities = shallowRef<University[]>([]);
const me = shallowRef<Me | null>(null);
const groups = computed(() => groupCourses(courses.value ?? [], universities.value, me.value));
// Shallow: the lists are long, and never changed in place.
const course = shallowRef<CourseFiles | null>(null);
const wanted = ref("");
const folder = ref("");
const query = ref("");
const loggedIn = ref<boolean | null>(null);
const problem = ref("");
const notice = ref("");
const loading = ref(true);
const top = ref<HTMLElement>();

const listing = computed(() => listFolder(course.value?.files ?? [], folder.value));
const found = computed(() => (query.value.trim() ? findFiles(course.value?.files ?? [], query.value) : null));
const files = computed(() => found.value?.slice(0, SHOWN) ?? listing.value.files);
const crumbs = computed(() => {
    const parts = folder.value ? folder.value.split("/") : [];
    return parts.map((name, i) => ({name, path: parts.slice(0, i + 1).join("/")}));
});
const total = computed(() => (course.value?.files ?? []).reduce((sum, [, size]) => sum + size, 0));
/** The zip of the main folder that's open; at the top, the one with everything. */
const zip = computed(() => course.value?.zips.find(z => z.folder === folder.value.split("/")[0]));
const missing = computed(() => !!course.value && !!folder.value && !listing.value.folders.length && !listing.value.files.length);
const href = (path = "") => withBase("/files") + placeHash(course.value?.id ?? wanted.value, path);
const placeOf = (path: string) => path.split("/").slice(0, -1).join(" / ") || course.value?.title;

// --- where we are ---
async function open(): Promise<void> {
    if (!courses.value) return;
    const place = readHash(location.hash);
    const id = place.course || (courses.value.length === 1 ? courses.value[0].id : "");
    query.value = "";
    folder.value = place.folder;
    wanted.value = id;
    problem.value = "";
    if (!id) {
        course.value = null;
    } else if (course.value?.id !== id) {
        course.value = null;
        loading.value = true;
        try {
            const next = await getCourse(id);
            if (wanted.value === id) course.value = next;
        } catch (e) {
            if (wanted.value === id && !(e instanceof ApiError && e.code === "not_found")) problem.value = explain(e);
        } finally {
            if (wanted.value === id) loading.value = false;
        }
    }
}
async function load(): Promise<void> {
    loading.value = true;
    problem.value = "";
    try {
        const all = await getCourses();
        universities.value = all.universities ?? [];
        courses.value = all.courses;
    } catch (e) {
        problem.value = explain(e);
    }
    loading.value = false;
    await open();
}
async function moved(): Promise<void> {
    closeAll();
    notice.value = "";
    await open();
    await nextTick();
    // From the bottom of a long folder, the next one should start at its first line.
    if (top.value && top.value.getBoundingClientRect().top < 0) top.value.scrollIntoView({block: "start"});
}
onMounted(() => {
    const address = new URL(location.href);
    const login = address.searchParams.get("login");
    if (login) {
        notice.value = loginProblems[login] ?? "";
        address.searchParams.delete("login");
        history.replaceState(history.state, "", address);
    }
    addEventListener("hashchange", moved);
    void load();
    void getMe().then(user => {
        loggedIn.value = user === null ? null : !!user;
        me.value = user || null;
    });
});
onUnmounted(() => removeEventListener("hashchange", moved));
const login = () => location.assign(loginUrl());

// --- opening and downloading ---
const busy = ref("");
const loginBox = ref<HTMLDialogElement>();
const previewBox = ref<HTMLDialogElement>();
const reportBox = ref<HTMLDialogElement>();
const shown = shallowRef<FileItem | null>(null);
const shownUrl = ref("");
const shownProblem = ref("");
const zoomed = ref(false);
const previewable = computed(() => files.value.filter(f => previewKind(f.path)));
const position = computed(() => previewable.value.findIndex(f => f.path === shown.value?.path));

function closeAll(): void {
    for (const box of [loginBox, previewBox, reportBox]) box.value?.close();
}
/** True if the user has to log in first (and was asked to). */
function needsLogin(error?: unknown): boolean {
    if (error ? !(error instanceof ApiError && error.status === 401) : loggedIn.value !== false) return false;
    loggedIn.value = false;
    previewBox.value?.close();
    loginBox.value?.showModal();
    return true;
}
async function download(what: {path: string} | {zip: string}): Promise<void> {
    if (needsLogin() || busy.value) return;
    busy.value = "zip" in what ? "zip" : what.path;
    notice.value = "";
    try {
        location.assign(await getLink(course.value!.id, what));
    } catch (e) {
        if (!needsLogin(e)) notice.value = explain(e);
    } finally {
        busy.value = "";
    }
}
async function view(file: FileItem): Promise<void> {
    const kind = previewKind(file.path);
    if (!kind) return download({path: file.path});
    if (needsLogin()) return;
    // Phones and tablets show only the first page of a PDF inside a page, so there it gets a tab. The tab has to be
    // opened right in the click, before the link is known, or the browser blocks it.
    if (kind === "frame" && matchMedia("(pointer: coarse)").matches) {
        const tab = window.open("", "_blank");
        notice.value = "";
        try {
            const url = await getLink(course.value!.id, {path: file.path, view: true});
            if (tab) {
                tab.opener = null;
                tab.location.replace(url);
            } else location.assign(url);
        } catch (e) {
            tab?.close();
            if (!needsLogin(e)) notice.value = explain(e);
        }
        return;
    }
    shown.value = file;
    shownUrl.value = shownProblem.value = "";
    zoomed.value = false;
    if (!previewBox.value!.open) previewBox.value!.showModal();
    try {
        const url = await getLink(course.value!.id, {path: file.path, view: true});
        if (shown.value === file) shownUrl.value = url;
    } catch (e) {
        if (!needsLogin(e) && shown.value === file) shownProblem.value = explain(e);
    }
}
function step(by: number): void {
    const next = previewable.value[position.value + by];
    if (next) void view(next);
}
function previewKey(event: KeyboardEvent): void {
    if (event.key === "ArrowRight") step(1);
    if (event.key === "ArrowLeft") step(-1);
}
function previewClosed(): void {
    shown.value = null;
    shownUrl.value = "";
}
/** A click next to the box closes it. */
const outside = (event: MouseEvent) => event.target === event.currentTarget && (event.currentTarget as HTMLDialogElement).close();

// --- asking to remove a file ---
const reported = shallowRef<FileItem | null>(null);
const reason = ref("");
const contact = ref("");
const reportState = ref<"" | "sending" | "sent" | "failed" | "off">("");
const issueUrl = computed(() => `${theme.value.repo}/issues/new?title=${encodeURIComponent(`Remove a file: ${reported.value ? nameOf(reported.value.path) : ""}`)}`);
function askRemove(file: FileItem): void {
    reported.value = file;
    reason.value = contact.value = reportState.value = "";
    reportBox.value!.showModal();
}
async function sendReport(): Promise<void> {
    reportState.value = "sending";
    try {
        await report(course.value!.id, {path: reported.value!.path, reason: reason.value.trim(), ...(contact.value.trim() ? {contact: contact.value.trim()} : {})});
        reportState.value = "sent";
    } catch (e) {
        reportState.value = e instanceof ApiError && (e.code === "reports_off" || e.code === "not_sent") ? "off" : "failed";
    }
}
watch(loggedIn, yes => yes && loginBox.value?.close());
</script>

<template>
    <div ref="top" class="files-page">
        <h1>{{ course ? `${course.title}: files` : frontmatter.title }}</h1>
        <p v-if="course" class="muted">{{ countText(course.files.length) }}, {{ sizeText(total) }}. Last change {{ dateText(course.updated) }}.
            <a v-if="courses && courses.length > 1" :href="withBase('/files')">Other courses</a></p>
        <p v-else class="muted">{{ frontmatter.description }}</p>

        <p v-if="notice" class="files-notice" role="alert">{{ notice }}</p>
        <div v-if="loggedIn === false && course" class="files-login">
            <span>Everyone can see what's here. To open or download files, log in with Discord.</span>
            <button class="button primary" type="button" @click="login">Log in</button>
        </div>

        <p v-if="problem" class="files-notice" role="alert">{{ problem }} <button type="button" class="link" @click="load">Try again</button></p>
        <p v-else-if="loading" class="muted" role="status">Loading…</p>
        <p v-else-if="courses && !courses.length" class="muted">There are no files yet.</p>

        <template v-else-if="!course">
            <p v-if="wanted" class="muted">There are no files for this course yet. These have some:</p>
            <template v-for="g in groups" :key="g.id">
            <h2 v-if="g.name" class="files-group">{{ g.name }}</h2>
            <ul class="files-list">
                <li v-for="c in g.courses" :key="c.id">
                    <a class="open" :href="withBase('/files') + placeHash(c.id)">
                        <svg class="folder" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6.5A1.5 1.5 0 0 1 4.5 5h4.6l2 2.5h8.4A1.5 1.5 0 0 1 21 9v8.5a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 17.500z"/></svg>
                        <span class="text"><strong>{{ c.title }}</strong><small>{{ countText(c.files) }}, {{ sizeText(c.size) }}</small></span>
                    </a>
                </li>
            </ul>
            </template>
        </template>

        <template v-else>
            <div class="files-tools">
                <input v-model="query" type="search" class="files-search" placeholder="Search all files" aria-label="Search all files" autocomplete="off" spellcheck="false">
                <button v-if="zip && !found" class="button" type="button" :disabled="!!busy" @click="download({zip: zip.folder})">
                    {{ busy === "zip" ? "Starting…" : zip.folder ? `Download “${zip.folder}”` : "Download everything" }} ({{ sizeText(zip.size) }})
                </button>
            </div>

            <nav v-if="!found && folder" class="files-crumbs" aria-label="Folder">
                <a :href="href()">{{ course.title }}</a>
                <template v-for="(c, i) in crumbs" :key="c.path">
                    <span aria-hidden="true">/</span>
                    <span v-if="i === crumbs.length - 1" aria-current="page">{{ c.name }}</span>
                    <a v-else :href="href(c.path)">{{ c.name }}</a>
                </template>
            </nav>
            <p v-if="found" class="muted" role="status">{{ found.length ? `${countText(found.length)} found` : `No file has “${query.trim()}” in its name or folder.` }}<template v-if="found.length > SHOWN">, the first {{ SHOWN }} are shown. Add a word to narrow it down.</template></p>
            <p v-if="missing && !found" class="muted">This folder isn't here any more. <a :href="href()">See all folders</a></p>

            <ul class="files-list">
                <template v-if="!found">
                    <li v-for="f in listing.folders" :key="f.path">
                        <a class="open" :href="href(f.path)">
                            <svg class="folder" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6.5A1.5 1.5 0 0 1 4.5 5h4.6l2 2.5h8.4A1.5 1.5 0 0 1 21 9v8.5a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 17.500z"/></svg>
                            <span class="text"><strong>{{ f.name }}</strong><small>{{ countText(f.files) }}, {{ sizeText(f.size) }}</small></span>
                        </a>
                    </li>
                </template>
                <li v-for="f in files" :key="f.path">
                    <button class="open" type="button" @click="view(f)">
                        <span class="type" :data-type="typeOf(f.path)" aria-hidden="true">{{ typeOf(f.path) }}</span>
                        <span class="text"><span class="name">{{ f.name }}</span><small>{{ found ? `${placeOf(f.path)}, ` : "" }}{{ sizeText(f.size) }}</small></span>
                    </button>
                    <button class="icon" type="button" :disabled="!!busy" :aria-label="`Download ${f.name}`" title="Download" @click="download({path: f.path})">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 4v11m-4.5-4.500L12 15l4.5-4.500M5 19.500h14"/></svg>
                    </button>
                    <button class="icon quiet" type="button" :aria-label="`Ask to remove ${f.name}`" title="Ask to remove this file" @click="askRemove(f)">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 21V4.500m0 0h11l-2.5 4 2.5 4H6"/></svg>
                    </button>
                </li>
            </ul>
            <p class="muted files-foot">These files were collected by students. If one is yours or has your name in it and shouldn't be here, use the flag next to it and we'll take it down.</p>
        </template>

        <dialog ref="loginBox" class="files-box" aria-labelledby="files-login-title" @click="outside">
            <div class="inside">
                <h2 id="files-login-title">Log in to open files</h2>
                <p class="muted">You log in with Discord, with the same account as on seishub.dev, and come back to this folder.</p>
                <div class="actions">
                    <button class="button" type="button" @click="loginBox!.close()">Not now</button>
                    <button class="button primary" type="button" @click="login">Log in</button>
                </div>
            </div>
        </dialog>

        <dialog ref="previewBox" class="files-box preview" aria-labelledby="files-preview-title" @click="outside" @close="previewClosed" @keydown="previewKey">
            <div v-if="shown" class="inside">
                <header>
                    <h2 id="files-preview-title">{{ shown.name }}</h2>
                    <button v-if="previewKind(shown.path) === 'image'" class="button" type="button" :aria-pressed="zoomed" @click="zoomed = !zoomed">Zoom</button>
                    <button v-if="previewable.length > 1" class="button" type="button" :disabled="position <= 0" @click="step(-1)">Previous</button>
                    <button v-if="previewable.length > 1" class="button" type="button" :disabled="position >= previewable.length - 1" @click="step(1)">Next</button>
                    <button class="button" type="button" :disabled="!!busy" @click="download({path: shown.path})">Download</button>
                    <button class="button" type="button" autofocus @click="previewBox!.close()">Close</button>
                </header>
                <div class="stage" :class="{zoomed}">
                    <p v-if="shownProblem" class="muted" role="alert">{{ shownProblem }}</p>
                    <p v-else-if="!shownUrl" class="muted" role="status">Loading…</p>
                    <img v-else-if="previewKind(shown.path) === 'image'" :key="shownUrl" :src="shownUrl" :alt="shown.name" :title="zoomed ? 'Click to see the whole picture' : 'Click to make it bigger'" @click="zoomed = !zoomed" @error="shownProblem = 'This picture can\'t be shown here. Download it instead.'">
                    <iframe v-else :key="shownUrl + '#'" :src="shownUrl" :title="shown.name"></iframe>
                </div>
            </div>
        </dialog>

        <dialog ref="reportBox" class="files-box" aria-labelledby="files-report-title" @click="outside">
            <form v-if="reported" class="inside" @submit.prevent="sendReport">
                <h2 id="files-report-title">Ask to remove a file</h2>
                <p class="path">{{ reported.path }}</p>
                <template v-if="reportState === 'sent'">
                    <p role="status">Thank you, your message was sent. We'll look at it and take the file down if it shouldn't be here.</p>
                    <div class="actions"><button class="button" type="button" @click="reportBox!.close()">Close</button></div>
                </template>
                <template v-else>
                    <label>Why should it be removed?
                        <textarea v-model="reason" rows="3" required minlength="3" maxlength="1000"></textarea>
                    </label>
                    <label>How can we reach you? (optional)
                        <input v-model="contact" type="text" maxlength="200" placeholder="Email or Discord name" autocomplete="off">
                    </label>
                    <p v-if="reportState === 'failed'" class="wrong" role="alert">The message wasn't sent. Try again in a minute.</p>
                    <p v-if="reportState === 'off'" class="wrong" role="alert">Messages can't be sent right now. You can <a :href="issueUrl" target="_blank" rel="noopener">write to us on GitHub</a> instead; that's public, so leave out anything personal.</p>
                    <div class="actions">
                        <button class="button" type="button" @click="reportBox!.close()">Cancel</button>
                        <button class="button primary" type="submit" :disabled="reportState === 'sending'">{{ reportState === "sending" ? "Sending…" : "Send" }}</button>
                    </div>
                </template>
            </form>
        </dialog>
    </div>
</template>
