<script setup>
import { computed } from "vue";
import { loadProgress } from "../data/useProgress";
const progress = loadProgress();

// ดึง "ภายใน xx วัน" จากฟิลด์ days หรือจากข้อความรายละเอียด (ข้อมูลรุ่นเก่า)
const DAYS_RE = /\s*\(?ภายใน\s*([\d,]+)\s*วัน[^)]*\)?/;
const timelineItems = computed(() =>
  progress.timelineItems.map((t) => {
    const m = (t.desc || "").match(DAYS_RE);
    const days = t.days || (m ? m[1] : "");
    return { ...t, days, cleanDesc: (t.desc || "").replace(DAYS_RE, "").trim() };
  }),
);
const tone = (c) => (c === "green" ? "green" : c === "blue" ? "blue" : "gray");
</script>

<template>
  <section class="status-wrap" id="status-section">
    <div class="max-w-6xl mx-auto px-6">
      <div class="text-center mb-16" data-aos="fade-up" data-aos-once="true">
        <span class="eyebrow">กำหนดส่งมอบงาน</span>
        <h2 class="section-title">สถานะการดำเนินงาน</h2>
        <p class="section-desc max-w-2xl mx-auto">
          การส่งมอบรายงานและเอกสารของโครงการ 6 งวด ภายในระยะเวลา 300 วันนับถัดจากวันลงนามในสัญญาจ้าง
        </p>
        <div class="legend">
          <span><i class="green"></i>สำเร็จ</span>
          <span><i class="blue"></i>กำลังดำเนินการ</span>
          <span><i class="gray"></i>รอดำเนินการ</span>
        </div>
      </div>

      <div class="timeline">
        <div class="tl-line" aria-hidden="true"></div>

        <div
          v-for="(item, index) in timelineItems"
          :key="item.id"
          class="tl-row"
          :class="[index % 2 === 0 ? 'right' : 'left', tone(item.color)]"
        >
          <!-- วันที่ข้างหมุด -->
          <div class="tl-date" data-aos="fade-up" data-aos-once="true">
            <span class="d-label">กำหนดส่ง</span>
            <span class="d-val">{{ item.date }}</span>
          </div>

          <!-- หมุด -->
          <div class="tl-dot" aria-hidden="true">
            <span class="n">{{ index + 1 }}</span>
          </div>

          <!-- การ์ด -->
          <div class="tl-card-wrap" :data-aos="index % 2 === 0 ? 'fade-left' : 'fade-right'" data-aos-once="true">
            <div class="status-card">
              <div class="card-top">
                <span class="status-badge">{{ item.status }}</span>
                <span class="m-date">📅 กำหนดส่ง {{ item.date }}</span>
              </div>
              <h3 class="card-title">{{ item.title }}</h3>
              <p class="card-desc">{{ item.cleanDesc }}</p>
              <div v-if="item.days" class="due-box">
                <span class="due-ico">⏱</span>
                <span class="due-txt">ส่งมอบภายใน</span>
                <b class="due-num">{{ item.days }}</b>
                <span class="due-txt">วัน</span>
                <span class="due-sub">นับถัดจากวันลงนามในสัญญา</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.status-wrap { padding: 90px 0 70px; }
.section-title { margin-bottom: 14px; color: #0f172a; }
.section-desc { font-size: 16px; line-height: 1.85; color: #64748b; }
.legend { display: inline-flex; gap: 18px; flex-wrap: wrap; justify-content: center; margin-top: 14px; font-size: 13px; color: #64748b; }
.legend i { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 6px; vertical-align: middle; }
.legend i.green { background: #16a34a; } .legend i.blue { background: #2563eb; } .legend i.gray { background: #94a3b8; }

/* ---------- โครงเส้นเวลา ---------- */
.timeline { position: relative; display: flex; flex-direction: column; gap: 34px; }
.tl-line {
  position: absolute; left: 50%; top: 10px; bottom: 10px; width: 3px; transform: translateX(-50%); border-radius: 3px;
  background: linear-gradient(to bottom, #bfdbfe, #93c5fd 40%, #e2e8f0);
}
.tl-row { position: relative; display: grid; grid-template-columns: 1fr 64px 1fr; align-items: center; }
.tl-dot { grid-column: 2; grid-row: 1; justify-self: center; z-index: 1; }
.tl-row.right .tl-card-wrap { grid-column: 3; grid-row: 1; padding-left: 18px; }
.tl-row.right .tl-date { grid-column: 1; grid-row: 1; justify-self: end; text-align: right; padding-right: 18px; }
.tl-row.left .tl-card-wrap { grid-column: 1; grid-row: 1; padding-right: 18px; }
.tl-row.left .tl-date { grid-column: 3; grid-row: 1; justify-self: start; text-align: left; padding-left: 18px; }

/* ---------- หมุด ---------- */
.tl-dot {
  width: 50px; height: 50px; border-radius: 50%; display: flex; align-items: center; justify-content: center;
  background: #fff; border: 3px solid #cbd5e1; box-shadow: 0 8px 20px -8px rgba(15, 35, 95, 0.35);
}
.tl-dot .n { font-weight: 800; font-size: 18px; color: #64748b; }
.green .tl-dot { border-color: #16a34a; background: #16a34a; } .green .tl-dot .n { color: #fff; }
.blue .tl-dot { border-color: #2563eb; background: #2563eb; box-shadow: 0 0 0 7px rgba(37, 99, 235, 0.15); } .blue .tl-dot .n { color: #fff; }

/* ---------- วันที่ข้างหมุด ---------- */
.tl-date { display: flex; flex-direction: column; line-height: 1.2; }
.d-label { font-size: 12px; font-weight: 600; color: #94a3b8; letter-spacing: 0.02em; }
.d-val { font-size: 22px; font-weight: 800; color: #0f172a; white-space: nowrap; }
.blue .d-val { color: #2563eb; } .green .d-val { color: #16a34a; }

/* ---------- การ์ด ---------- */
.status-card { position: relative; padding: 22px 24px; }
.card-top { display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 10px; }
.status-badge { border-radius: 999px; padding: 5px 12px; font-size: 12px; font-weight: 700; line-height: 1; background: #e2e8f0; color: #475569; }
.green .status-badge { background: #dcfce7; color: #15803d; } .blue .status-badge { background: #dbeafe; color: #1d4ed8; }
.m-date { display: none; font-size: 13px; font-weight: 600; color: #334155; }
.card-title { font-size: 19px; font-weight: 800; color: #0f172a; line-height: 1.4; margin-bottom: 6px; }
.card-desc { font-size: 14px; line-height: 1.7; color: #64748b; margin-bottom: 14px; }

/* กล่อง "ภายใน xx วัน" */
.due-box {
  display: flex; align-items: baseline; flex-wrap: wrap; gap: 6px; padding: 10px 14px; border-radius: 14px;
  background: linear-gradient(135deg, #f1f5f9, #e2e8f0); border: 1px solid #cbd5e1; color: #334155;
}
.due-ico { font-size: 15px; }
.due-txt { font-size: 14px; font-weight: 600; }
.due-num { font-size: 26px; font-weight: 800; line-height: 1; color: #0f172a; }
.due-sub { flex-basis: 100%; font-size: 12px; color: #64748b; margin-left: 24px; }
.blue .due-box { background: linear-gradient(135deg, #1d4ed8, #2563eb); border-color: #1d4ed8; color: #fff; box-shadow: 0 10px 24px -10px rgba(37, 99, 235, 0.8); }
.blue .due-num { color: #fde68a; } .blue .due-sub { color: rgba(219, 234, 254, 0.85); }
.green .due-box { background: linear-gradient(135deg, #f0fdf4, #dcfce7); border-color: #86efac; color: #166534; }
.green .due-num { color: #15803d; }

/* ---------- มือถือ: เส้นเวลาชิดซ้าย ---------- */
@media (max-width: 767px) {
  .tl-line { left: 24px; }
  .tl-row { grid-template-columns: 48px 1fr; }
  .tl-row .tl-dot { grid-column: 1; width: 40px; height: 40px; align-self: start; margin-top: 18px; }
  .tl-row .tl-dot .n { font-size: 15px; }
  .tl-row.right .tl-card-wrap, .tl-row.left .tl-card-wrap { grid-column: 2; padding: 0 0 0 10px; }
  .tl-date { display: none !important; }
  .m-date { display: inline; }
  .card-top { flex-wrap: wrap; }
  .card-title { font-size: 17px; }
}
</style>
