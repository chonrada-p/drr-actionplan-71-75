<script setup>
import { ref, onMounted, onBeforeUnmount } from "vue";
import Header from "./components/Section_Header.vue";
import Hero from "./components/Section_อธิบาย.vue";
import Trust from "./components/Section_ความน่าเชื่อถือ.vue";
import Outputs from "./components/Section_ผลผลิต.vue";
import Background from "./components/Section_ที่มา.vue";
import Objective from "./components/Section_วัตถุประสงค์.vue";
import Strategy from "./components/Section_ยุทธศาสตร์ชาติ.vue";
import Scope from "./components/Section_ขอบเขตงาน.vue";
import Dashboard from "./components/Section_ความคืบหน้า.vue";
import Status from "./components/Section_สถานะการดำเนินงาน.vue";
import File from "./components/Section_เอกสาร.vue";
import News from "./components/Section_ข่าว.vue";
import Footer from "./components/Section_Footer.vue";

const showButton = ref(false);

const handleScroll = () => {
  showButton.value = window.scrollY > 300;
};

const scrollToTop = () => {
  window.scrollTo({
    top: 0,
    behavior: "smooth",
  });
};

onMounted(() => {
  window.addEventListener("scroll", handleScroll);
});

onBeforeUnmount(() => {
  window.removeEventListener("scroll", handleScroll);
});
</script>

<template>
  <Header />
  <Hero />
  <Trust />
  <News heading="ล่าสุด" subHeading="ข่าวประชาสัมพันธ์" sectionId="latest-news-section" :limit="3" />
  <Background />
  <Objective />
  <Strategy />
  <Scope />
  <Outputs />
  <Dashboard />
  <Status />
  <File />
  <News heading="ทั้งหมด" subHeading="ข่าวประชาสัมพันธ์" sectionId="new-section" />
  <Footer />

  <Transition name="zoom-btn">
    <button
      v-if="showButton"
      @click="scrollToTop"
      class="fixed bottom-6 right-6 z-50 flex items-center justify-center w-12 h-12 bg-blue-600 text-white shadow-xl/20 shadow-blue-400 hover:bg-blue-700 transition"
      style="border-radius: 15px"
    >
      <svg
        xmlns="http://www.w3.org/2000/svg"
        width="20"
        height="20"
        fill="currentColor"
        viewBox="0 0 16 16"
      >
        <path
          fill-rule="evenodd"
          d="M1 8a7 7 0 1 0 14 0A7 7 0 0 0 1 8m15 0A8 8 0 1 1 0 8a8 8 0 0 1 16 0m-7.5 3.5a.5.5 0 0 1-1 0V5.707L5.354 7.854a.5.5 0 1 1-.708-.708l3-3a.5.5 0 0 1 .708 0l3 3a.5.5 0 0 1-.708.708L8.5 5.707z"
        />
      </svg>
    </button>
  </Transition>
</template>

<style>
.zoom-btn-enter-active,
.zoom-btn-leave-active {
  transition: all 0.35s ease;
}

.zoom-btn-enter-from,
.zoom-btn-leave-to {
  opacity: 0;
  transform: scale(0.4);
}

.zoom-btn-enter-to,
.zoom-btn-leave-from {
  opacity: 1;
  transform: scale(1);
}

button:focus,
button:focus-visible,
button:active {
  outline: none;
  box-shadow: none;
}

body {
  margin: 0;
  background: #ffffff;
}

/* เพิ่ม depth แบบบางมาก */
body::before {
  content: "";
  position: fixed;
  inset: 0;
  pointer-events: none;

  background:
    linear-gradient(to bottom, rgba(15, 23, 42, 0.03), transparent 120px),
    radial-gradient(
      800px 400px at 50% -100px,
      rgba(37, 99, 235, 0.06),
      transparent
    );

  z-index: -1;
}
</style>
