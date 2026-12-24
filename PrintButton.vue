<script setup lang="ts">
import {useData} from "vitepress";

const {frontmatter} = useData();
const print = () => window.print();
</script>

<template>
    <button v-if="frontmatter.pageClass === 'cheat-sheet'" class="button print-button" type="button" @click="print">Print (A4)</button>
</template>
