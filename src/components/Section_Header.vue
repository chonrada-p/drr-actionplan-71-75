<script setup>
import { images, asset } from "../data/site";
const logo = asset(images.logoDRR);
const menus = [
  { href: "#features-section", label: "ที่มาและวัตถุประสงค์" },
  { href: "#strategy-section", label: "ยุทธศาสตร์ชาติ" },
  { href: "#scope-section", label: "ขอบเขตงาน" },
  { href: "#outputs-section", label: "ผลผลิต" },
  { href: "#progress-section", label: "ความคืบหน้า" },
  { href: "#file-section", label: "เอกสาร" },
  { href: "#contact-section", label: "ติดต่อ" },
  { href: "#new-section", label: "ข่าวประชาสัมพันธ์", cta: true },
];
</script>
<template>
  <nav class="site-nav js-site-navbar mb-5 site-navbar-target">
    <div class="container">
      <div class="site-navigation">
        <a href="#home-section" class="logo m-0 float-left">
          <img :src="logo" alt="กรมทางหลวงชนบท" class="h-10 w-auto" />
        </a>
        <ul class="js-clone-nav d-none d-lg-inline-block site-menu float-right">
          <li v-for="m in menus" :key="m.href">
            <a :href="m.href" class="nav-link" :class="{ 'nav-cta': m.cta }">{{ m.label }}</a>
          </li>
        </ul>
        <a
          href="#"
          class="burger ml-auto float-right site-menu-toggle js-menu-toggle d-inline-block d-lg-none"
          data-toggle="collapse"
          data-target="#main-navbar"
        >
          <span></span>
        </a>
      </div>
    </div>
  </nav>
</template>
<style scoped>
.site-menu > li > a { font-size: 14px; }
@media (min-width: 992px) and (max-width: 1280px) {
  .site-menu > li > a { font-size: 13px; padding-left: 6px !important; padding-right: 6px !important; }
}
</style>
