import {h} from "vue";
import {type Theme, useData} from "vitepress";
import DefaultTheme from "vitepress/theme-without-fonts";
import "@fontsource-variable/geist";
import "@fontsource-variable/geist-mono";
import "katex/dist/katex.min.css";
import "./style.css";
import "./print.css";
import "./files.css";
import CourseTopics from "./CourseTopics.vue";
import FilesPage from "./FilesPage.vue";
import HomePage from "./HomePage.vue";
import PrintButton from "./PrintButton.vue";

export default {
    extends: DefaultTheme,
    Layout: () => h(DefaultTheme.Layout, null, {
        "page-top": () => (useData().frontmatter.value.files ? h(FilesPage) : null),
        "home-hero-before": () => h(HomePage),
        "doc-before": () => h(PrintButton),
        "doc-footer-before": () => h(CourseTopics),
    }),
} satisfies Theme;
