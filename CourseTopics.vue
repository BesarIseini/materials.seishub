<script setup lang="ts">
// The list of topics on a course page (docs/<course>/index.md).
import {computed} from "vue";
import {useData, withBase} from "vitepress";
import type {CourseOverview} from "../courses";

const {theme, page} = useData();
const course = computed<CourseOverview | undefined>(() => theme.value.courses.find((c: CourseOverview) => page.value.relativePath === `${c.id}/index.md`));
const archive = computed(() => theme.value.fileArchive);
</script>

<template>
    <div v-if="course" class="vp-doc course-topics" :style="{'--course': course.color}">
        <a v-if="course.cheatSheet" class="topic" :href="withBase(`/${course.id}/cheat-sheet`)">
            <strong>Cheat sheet</strong><span>The formulas and rules on paper: A4, ready to print</span>
        </a>
        <section v-for="g in course.groups" :key="g.title">
            <h2>{{ g.title }}</h2>
            <template v-for="t in g.topics" :key="t.title">
                <a v-if="t.link" class="topic" :href="withBase(t.link)"><strong>{{ t.title }}</strong></a>
                <div v-else class="topic planned">
                    <strong>{{ t.title }}</strong>
                    <span>Not written yet<template v-if="t.quizzes.length">. Practise it on SeisHub:</template></span>
                    <ul v-if="t.quizzes.length">
                        <li v-for="q in t.quizzes" :key="q.url"><a :href="q.url">{{ q.title }}</a></li>
                    </ul>
                </div>
            </template>
        </section>
        <p v-if="archive.link" class="muted">Looking for slides or past exams? They're on <a :href="archive.link">{{ archive.text }}</a>.</p>
    </div>
</template>
