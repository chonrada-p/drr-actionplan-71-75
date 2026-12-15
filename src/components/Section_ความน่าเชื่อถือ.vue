<script setup>
import { images, asset } from "../data/site";
const logos = [
  { src: asset(images.logoDRR), name: "กรมทางหลวงชนบท", role: "เจ้าของโครงการ" },
  { src: asset(images.logoConsultant), name: "สถาบันการขนส่ง จุฬาฯ", role: "ที่ปรึกษาโครงการ", wide: true },
];
// กรอบที่แผนต้องสอดคล้อง (ตาม TOR / บทที่ 2) — ไม่ใช่การรับรอง
const frameworks = [
  { t: "ยุทธศาสตร์ชาติ 20 ปี", s: "พ.ศ. 2561–2580", i: "M8 1l2.2 4.6 5 .7-3.6 3.5.9 5L8 12.4 3.5 14.8l.9-5L.8 6.3l5-.7z" },
  { t: "แผนแม่บทฯ", s: "ภายใต้ยุทธศาสตร์ชาติ", i: "M2 2h12v12H2zM5 5h6M5 8h6M5 11h4" },
  { t: "แผนพัฒนาฯ ฉบับที่ 14", s: "พ.ศ. 2571–2575", i: "M2 13l4-5 3 3 5-7" },
  { t: "SDGs", s: "เป้าหมายการพัฒนาที่ยั่งยืน", i: "M8 1a7 7 0 100 14A7 7 0 008 1zm0 0v14M1 8h14" },
  { t: "OECD", s: "แนวปฏิบัติที่ดีระดับสากล", i: "M8 1l6 3v4c0 3.5-2.6 6.2-6 7-3.4-.8-6-3.5-6-7V4z" },
  { t: "ราชการ 4.0", s: "Digital Transformation", i: "M3 3h10v7H3zM6 13h4M8 10v3" },
];
</script>

<template>
  <section class="trust">
    <div class="container">
      <div class="trust-wrap glass" data-aos="fade-up">
        <div class="owners">
          <div v-for="l in logos" :key="l.name" class="owner">
            <img :src="l.src" :alt="l.name" :class="{ wide: l.wide }" />
            <div><b>{{ l.name }}</b><span>{{ l.role }}</span></div>
          </div>
        </div>
        <div class="divider"></div>
        <div class="fw">
          <div class="fw-label">สอดคล้องกับกรอบการพัฒนา</div>
          <div class="badges">
            <div v-for="f in frameworks" :key="f.t" class="badge-item">
              <svg viewBox="0 0 16 16" class="bi"><path :d="f.i" /></svg>
              <div><b>{{ f.t }}</b><span>{{ f.s }}</span></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.trust { position: relative; z-index: 2; margin-top: -56px; }
.trust-wrap { border-radius: 24px; padding: 22px 26px; display: flex; align-items: center; gap: 24px; }
.owners { display: flex; flex-direction: column; gap: 14px; flex: 0 0 auto; }
.owner { display: flex; align-items: center; gap: 12px; }
.owner img { height: 44px; width: 44px; object-fit: contain; }
.owner img.wide { width: 80px; background: #fff; border-radius: 8px; padding: 2px; }
.owner b { display: block; font-size: 14px; color: var(--ink); }
.owner span { font-size: 12px; color: var(--muted); }
.divider { width: 1px; align-self: stretch; background: rgba(15, 35, 95, 0.1); }
.fw { flex: 1; }
.fw-label { font-size: 12px; font-weight: 600; color: var(--muted); margin-bottom: 10px; }
.badges { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 10px; }
.badge-item {
  display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-radius: 14px;
  background: rgba(255, 255, 255, 0.7); border: 1px solid rgba(15, 35, 95, 0.06);
}
.bi { flex: 0 0 30px; width: 30px; height: 30px; padding: 6px; border-radius: 9px; background: linear-gradient(135deg, #eff6ff, #dbeafe); fill: none; stroke: var(--blue); stroke-width: 1.4; stroke-linejoin: round; stroke-linecap: round; }
.badge-item b { display: block; font-size: 13.5px; color: var(--ink); line-height: 1.3; }
.badge-item span { font-size: 11.5px; color: var(--muted); }
@media (max-width: 991px) {
  .trust-wrap { flex-direction: column; align-items: stretch; }
  .owners { flex-direction: row; flex-wrap: wrap; }
  .divider { width: auto; height: 1px; }
  .badges { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
</style>
