<script setup lang="ts">
import {computed} from "vue";
import {useData, withBase} from "vitepress";
import type {CourseOverview} from "../courses";

const {theme, frontmatter} = useData();
const courses = computed<(CourseOverview & {written: number; planned: number})[]>(() => theme.value.courses.map((c: CourseOverview) => {
    const topics = c.groups.flatMap(g => g.topics);
    return {...c, written: topics.filter(t => t.link).length, planned: topics.length};
}));
</script>

<template>
    <div class="home-page">
        <h1>{{ frontmatter.heading }}</h1>
        <p class="lead">{{ frontmatter.description }}</p>
        <section v-for="c in courses" :key="c.id" class="course" :style="{'--course': c.color}">
            <header>
                <div>
                    <p class="course-id">{{ c.short }}</p>
                    <h2><a :href="withBase(`/${c.id}/`)">{{ c.title }}</a></h2>
                </div>
                <div class="course-buttons">
                    <a v-if="c.cheatSheet" class="button" :href="withBase(`/${c.id}/cheat-sheet`)">Cheat sheet</a>
                    <a v-if="c.files" class="button" :href="withBase(`/files#${c.id}`)">Files</a>
                </div>
            </header>
            <ul v-if="c.written" class="topic-links">
                <template v-for="g in c.groups" :key="g.title">
                    <template v-for="t in g.topics" :key="t.title">
                        <li v-if="t.link"><a :href="withBase(t.link)">{{ t.title }}</a></li>
                    </template>
                </template>
            </ul>
            <p v-if="!c.written" class="muted">The notes are being written. <a :href="withBase(`/${c.id}/`)">See the topics and their quizzes</a></p>
            <p v-else-if="c.written < c.planned" class="muted">{{ c.written }} of {{ c.planned }} topics written. <a :href="withBase(`/${c.id}/`)">See all topics</a></p>
        </section>
        <p class="muted">Looking for slides or past exams? They're in <a :href="withBase('/files')">Files</a>.</p>
        <p class="muted">Found a mistake? Every page has a “Suggest a fix” link at the bottom. For anything else, <a :href="`${theme.repo}/issues/new`">write to us on GitHub</a>.</p>
    </div>
</template>
