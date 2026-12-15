<script setup>
import { computed } from "vue";
import { project } from "../data/site";
import { loadProgress } from "../data/useProgress";
const progress = loadProgress();

const DAY = 86400000;
const showAdmin = !["artifact", "public"].includes(import.meta.env.MODE);
const start = new Date(project.contractStart + "T00:00:00");
const end = new Date(start.getTime() + project.durationDays * DAY);
const fmt = (d) => d.toLocaleDateString("th-TH", { day: "numeric", month: "short", year: "numeric" });

const elapsed = computed(() => {
  const d = Math.floor((Date.now() - start.getTime()) / DAY);
  return Math.min(Math.max(d, 0), project.durationDays);
});
const timePercent = computed(() => ((elapsed.value / project.durationDays) * 100).toFixed(1));
const delivered = computed(() => progress.timelineItems.filter((t) => t.color === "green").length);
const nextItem = computed(() => progress.timelineItems.find((t) => t.color !== "green"));

const pct = (p) => (p.target ? Math.min(100, Math.round((p.current / p.target) * 100)) : 0);
const num = (n) => n.toLocaleString("th-TH");
</script>

<template>
  <div class="untree_co-section" id="progress-section">
    <h3 class="heading text-center" data-aos="fade-up" style="margin-bottom: 12px">ความคืบหน้าโครงการ</h3>
    <div class="text-center" style="margin-bottom: 30px" v-if="showAdmin">
      <a href="admin.html#progress" class="btn-update">✎ อัปเดตความคืบหน้า</a>
    </div>
    <div class="container">
      <div class="overview-section" data-aos="fade-up">
        <div class="overview-content">
          <div>
            <h3 class="ov-title">ระยะเวลาดำเนินงาน</h3>
            <p class="overview-desc">
              {{ fmt(start) }} – {{ fmt(end) }} · ผ่านไปแล้ว {{ elapsed }} จาก {{ project.durationDays }} วัน
            </p>
            <div class="progress-bar mt-3">
              <div class="progress-fill" :style="{ width: timePercent + '%' }"></div>
            </div>
          </div>
          <div class="overview-percent-wrap">
            <span class="overview-percent">{{ timePercent }}</span><span class="overview-unit">%</span>
          </div>
        </div>
      </div>

      <div class="top-row">
        <div class="box" data-aos="fade-right">
          <h3>ส่งมอบงานแล้ว</h3>
          <p class="stat-value">{{ delivered }} / {{ progress.timelineItems.length }} <span class="stat-label">งวด</span></p>
        </div>
        <div class="box" data-aos="fade-left">
          <h3>งานงวดถัดไป</h3>
          <p class="next" v-if="nextItem">{{ nextItem.title }}<br /><small>กำหนดส่ง {{ nextItem.date }}</small></p>
          <p class="next" v-else>ส่งมอบครบทุกงวดแล้ว</p>
        </div>
      </div>

      <div class="box" style="width: 100%" data-aos="fade-up">
        <div class="progress-header">
          <h3>การสร้างการมีส่วนร่วม</h3>
          <span class="hint">ผลดำเนินการ / เป้าหมายตาม TOR<template v-if="progress.updatedAt"> · ข้อมูล ณ {{ fmt(new Date(progress.updatedAt)) }}</template></span>
        </div>
        <div class="part-grid">
          <div v-for="p in progress.participation" :key="p.label" class="part">
            <div class="part-top">
              <span class="part-label">{{ p.label }}</span>
              <span class="part-val"><b>{{ num(p.current) }}</b> / {{ num(p.target) }} {{ p.unit }}</span>
            </div>
            <div class="progress-bar sm">
              <div class="progress-fill" :class="{ done: pct(p) >= 100 }" :style="{ width: pct(p) + '%' }"></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.btn-update {
  display: inline-flex; align-items: center; gap: 6px; padding: 9px 18px; border-radius: 999px; font-size: 14px; font-weight: 600;
  background: rgba(37, 99, 235, 0.08); color: #2563eb !important; border: 1px solid rgba(37, 99, 235, 0.2); text-decoration: none !important;
}
.btn-update:hover { background: rgba(37, 99, 235, 0.15); }
.box {
  background: #fff; padding: 24px; border: 1px solid #dbe3ef; border-radius: 18px; color: #0f172a;
  box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04); margin-bottom: 20px;
}
.box h3, .ov-title { margin: 0; font-size: 22px; font-weight: 700; color: #1e293b; }
.top-row { display: flex; gap: 20px; }
.top-row .box { flex: 1; }
.stat-value { margin: 10px 0 0; font-size: 40px; font-weight: 800; color: #2563eb; line-height: 1.1; display: flex; align-items: baseline; }
.stat-label { margin-left: auto; color: #64748b; font-size: 15px; font-weight: 500; }
.next { margin: 10px 0 0; font-size: 17px; font-weight: 600; color: #2563eb; line-height: 1.5; }
.next small { color: #64748b; font-weight: 500; font-size: 14px; }
.progress-header { display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-bottom: 18px; flex-wrap: wrap; }
.hint { font-size: 13px; color: #94a3b8; }
.part-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px 32px; }
.part-top { display: flex; justify-content: space-between; gap: 10px; margin-bottom: 8px; font-size: 14px; }
.part-label { color: #334155; font-weight: 600; }
.part-val { color: #64748b; white-space: nowrap; }
.part-val b { color: #2563eb; }
.progress-bar { width: 100%; height: 14px; background: #e2e8f0; border-radius: 999px; overflow: hidden; }
.progress-bar.sm { height: 10px; }
.progress-fill { height: 100%; border-radius: 999px; background: linear-gradient(90deg, #93c5fd 0%, #60a5fa 45%, #2563eb 100%); transition: width 0.4s ease; }
.progress-fill.done { background: linear-gradient(90deg, #86efac 0%, #4ade80 45%, #16a34a 100%); }
.overview-section {
  margin-bottom: 24px; padding: 24px; border-radius: 26px; position: relative; overflow: hidden;
  border: 1px solid rgba(64, 123, 255, 0.18);
  background: radial-gradient(circle at top right, rgba(96, 165, 250, 0.32), transparent 34%), linear-gradient(135deg, #eff6ff 0%, #ffffff 48%, #eef2ff 100%);
}
.overview-content { position: relative; z-index: 1; display: flex; justify-content: space-between; align-items: center; gap: 24px; }
.overview-content > div:first-child { flex: 1; }
.overview-desc { margin: 10px 0 0; font-size: 15px; color: #64748b; }
.overview-percent-wrap {
  display: flex; align-items: baseline; justify-content: center; min-width: 180px; padding: 18px 24px; border-radius: 22px;
  background: rgba(255, 255, 255, 0.76); border: 1px solid rgba(219, 227, 239, 0.9); box-shadow: 0 12px 28px rgba(37, 99, 235, 0.12);
}
.overview-percent { font-size: 58px; font-weight: 900; line-height: 1; color: #1d4ed8; }
.overview-unit { margin-left: 6px; font-size: 24px; font-weight: 800; color: #2563eb; }
@media (max-width: 768px) {
  .top-row, .overview-content { flex-direction: column; align-items: stretch; }
  .part-grid { grid-template-columns: 1fr; }
  .stat-value { font-size: 32px; }
}
</style>
