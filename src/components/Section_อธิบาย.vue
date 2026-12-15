<script setup>
import { ref, computed, onMounted, onBeforeUnmount } from "vue";
import { images, project, asset } from "../data/site";
import { loadProgress } from "../data/useProgress";
const progress = loadProgress();

const heroImg = asset(images.hero);

// ---------- ข้อมูลสด (คำนวณจากวันที่ปัจจุบัน + src/data/progress.js) ----------
const DAY = 86400000;
const start = new Date(project.contractStart + "T00:00:00");
const now = ref(new Date());
let timer;
onMounted(() => {
  timer = setInterval(() => (now.value = new Date()), 1000);
  requestAnimationFrame(() => (ready.value = true));
});
onBeforeUnmount(() => clearInterval(timer));
const ready = ref(false);

const elapsed = computed(() =>
  Math.min(project.durationDays, Math.max(0, (now.value - start) / DAY)),
);
const pct = computed(() => (elapsed.value / project.durationDays) * 100);
const daysLeft = computed(() => Math.max(0, Math.ceil(project.durationDays - elapsed.value)));
const delivered = computed(() => progress.timelineItems.filter((t) => t.color === "green").length);
const clock = computed(() =>
  now.value.toLocaleTimeString("th-TH", { hour: "2-digit", minute: "2-digit", second: "2-digit" }),
);
const today = computed(() =>
  now.value.toLocaleDateString("th-TH", { day: "numeric", month: "short", year: "numeric" }),
);

// วงแหวนความคืบหน้า
const R = 46;
const C = 2 * Math.PI * R;
const dash = computed(() => (ready.value ? (pct.value / 100) * C : 0));

// กราฟกำหนดส่งงาน (วันที่ 30/90/150/240/270/300) — แกน X = วันของสัญญา
const milestones = [30, 90, 150, 240, 270, 300];
const W = 320, H = 110, P = 8;
const x = (d) => P + (d / project.durationDays) * (W - 2 * P);
const y = (n) => H - P - (n / milestones.length) * (H - 2 * P);
const stepPath = computed(() => {
  let d = `M ${x(0)} ${y(0)}`;
  milestones.forEach((m, i) => (d += ` H ${x(m)} V ${y(i + 1)}`));
  return d;
});
const areaPath = computed(() => stepPath.value + ` V ${y(0)} H ${x(0)} Z`);
const todayX = computed(() => x(elapsed.value));

const topParts = computed(() => progress.participation.slice(0, 4));
const pp = (p) => Math.min(100, (p.current / p.target) * 100);
const num = (n) => n.toLocaleString("th-TH");
</script>

<template>
  <section class="hero" id="home-section">
    <div class="hero-bg" aria-hidden="true">
      <div class="photo" :style="{ backgroundImage: `url(${heroImg})` }"></div>
      <span class="blob b1"></span><span class="blob b2"></span><span class="blob b3"></span>
      <div class="grid"></div>
    </div>

    <div class="container hero-inner">
      <div class="row align-items-center">
        <div class="col-lg-6 hero-copy">
          <span class="hero-chip" data-aos="fade-up">
            <span class="dot"></span> แผนระดับที่ 3 · ตามบริบทของยุทธศาสตร์ชาติ 20 ปี
          </span>
          <h1 class="hero-title" data-aos="fade-up" data-aos-delay="50">
            แผนปฏิบัติราชการ<br />
            <span class="grad">กรมทางหลวงชนบท</span><br />
            พ.ศ. 2571 – 2575
          </h1>
          <p class="hero-sub" data-aos="fade-up" data-aos-delay="100">
            กำหนดทิศทางการพัฒนาโครงข่ายทางหลวงชนบทในระยะ 5 ปี เชื่อมโยงยุทธศาสตร์ชาติ แผนแม่บท
            และแผนพัฒนาเศรษฐกิจและสังคมแห่งชาติ ฉบับที่ 14 สู่แผนรายปีที่ปฏิบัติได้จริง
          </p>
          <div class="hero-cta" data-aos="fade-up" data-aos-delay="150">
            <a href="#scope-section" class="btn-glow">ดูขั้นตอนการดำเนินงาน →</a>
            <a href="#new-section" class="btn-ghost">ข่าวประชาสัมพันธ์</a>
          </div>
          <div class="hero-mini" data-aos="fade-up" data-aos-delay="200">
            <div><b>5</b><span>ปีของแผน</span></div>
            <div><b>300</b><span>วันดำเนินงาน</span></div>
            <div><b>1,000+</b><span>ตัวอย่างความคิดเห็น</span></div>
          </div>
        </div>

        <!-- Live dashboard -->
        <div class="col-lg-6" data-aos="fade-left" data-aos-delay="150">
          <div class="dash">
            <div class="dash-head">
              <div>
                <div class="dash-title">Project Dashboard</div>
                <div class="dash-date">{{ today }}</div>
              </div>
              <span class="live"><span class="pulse"></span>LIVE · {{ clock }}</span>
            </div>

            <div class="dash-kpis">
              <div class="kpi ring-kpi">
                <svg viewBox="0 0 110 110" class="gauge">
                  <circle cx="55" cy="55" :r="R" class="gauge-bg" />
                  <circle cx="55" cy="55" :r="R" class="gauge-fg" :stroke-dasharray="`${dash} ${C}`" />
                </svg>
                <div class="ring-val"><b>{{ pct.toFixed(1) }}</b><span>%</span></div>
                <div class="kpi-label">ระยะเวลาดำเนินงาน</div>
              </div>
              <div class="kpi-col">
                <div class="kpi">
                  <div class="kpi-label">วันคงเหลือ</div>
                  <div class="kpi-val">{{ daysLeft }} <small>วัน</small></div>
                </div>
                <div class="kpi">
                  <div class="kpi-label">ส่งมอบงานแล้ว</div>
                  <div class="kpi-val">{{ delivered }}/{{ progress.timelineItems.length }} <small>งวด</small></div>
                </div>
              </div>
            </div>

            <div class="chart">
              <div class="chart-head">
                <span>กำหนดส่งมอบงาน 6 งวด</span><span class="today-tag">● วันนี้</span>
              </div>
              <svg :viewBox="`0 0 ${W} ${H}`" preserveAspectRatio="none" class="chart-svg">
                <defs>
                  <linearGradient id="ga" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0" stop-color="#22d3ee" stop-opacity=".45" />
                    <stop offset="1" stop-color="#22d3ee" stop-opacity="0" />
                  </linearGradient>
                </defs>
                <line v-for="i in 3" :key="i" :x1="P" :x2="W - P" :y1="y(i * 2)" :y2="y(i * 2)" class="gl" />
                <path :d="areaPath" fill="url(#ga)" />
                <path :d="stepPath" class="step-line" />
                <circle v-for="(m, i) in milestones" :key="m" :cx="x(m)" :cy="y(i + 1)" r="3.2" class="ms" />
                <line :x1="todayX" :x2="todayX" :y1="P" :y2="H - P" class="today" />
              </svg>
              <div class="chart-x"><span>วันที่ 0</span><span>150</span><span>300</span></div>
            </div>

            <div class="parts">
              <div v-for="p in topParts" :key="p.label" class="part">
                <div class="part-top">
                  <span>{{ p.label }}</span><span>{{ num(p.current) }}/{{ num(p.target) }}</span>
                </div>
                <div class="bar"><i :style="{ width: (ready ? pp(p) : 0) + '%' }"></i></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.hero {
  position: relative; overflow: hidden; color: #fff;
  padding: 140px 0 110px;
  background: linear-gradient(160deg, #071636 0%, #0b1f4d 45%, #12306e 100%);
}
.hero-bg { position: absolute; inset: 0; pointer-events: none; }
/* รูป hero.png ใช้เป็นภาพพื้นหลังจาง ๆ (แนะนำภาพถ่ายถนน/โครงข่ายแนวนอน) */
.photo { position: absolute; inset: 0; background-size: cover; background-position: center; opacity: .09; mix-blend-mode: luminosity; filter: grayscale(1) contrast(1.1); }
.blob { position: absolute; border-radius: 50%; filter: blur(70px); opacity: 0.55; animation: float 14s ease-in-out infinite; }
.b1 { width: 520px; height: 520px; left: -140px; top: -120px; background: #2563eb; }
.b2 { width: 420px; height: 420px; right: -100px; top: 120px; background: #06b6d4; animation-delay: -5s; }
.b3 { width: 360px; height: 360px; left: 40%; bottom: -220px; background: #f5b301; opacity: 0.25; animation-delay: -9s; }
@keyframes float { 0%, 100% { transform: translate(0, 0); } 50% { transform: translate(30px, -24px); } }
.grid {
  position: absolute; inset: 0; opacity: 0.18;
  background-image: linear-gradient(rgba(255,255,255,.12) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.12) 1px, transparent 1px);
  background-size: 44px 44px;
  mask-image: radial-gradient(ellipse at 60% 40%, #000 30%, transparent 75%);
}
.hero-inner { position: relative; z-index: 1; }
.hero-copy { text-align: left; }
.hero-chip {
  display: inline-flex; align-items: center; gap: 8px; padding: 7px 14px; border-radius: 999px; font-size: 13px; font-weight: 600;
  background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.18); color: #cfe0ff;
  -webkit-backdrop-filter: blur(10px); backdrop-filter: blur(10px);
}
.hero-chip .dot { width: 8px; height: 8px; border-radius: 50%; background: var(--amber); box-shadow: 0 0 0 4px rgba(245,179,1,.2); }
.hero-title { color: #fff !important; font-size: clamp(34px, 4.4vw, 54px); line-height: 1.18; font-weight: 700; margin: 22px 0 18px; }
.grad { background: linear-gradient(90deg, #7dd3fc, #22d3ee 40%, #fde68a); -webkit-background-clip: text; background-clip: text; color: transparent; }
.hero-sub { color: rgba(226, 236, 255, .82); font-size: 17px; line-height: 1.8; max-width: 540px; }
.hero-cta { display: flex; gap: 12px; flex-wrap: wrap; margin: 28px 0 34px; }
.hero-mini { display: flex; gap: 28px; flex-wrap: wrap; }
.hero-mini div { display: flex; flex-direction: column; }
.hero-mini b { font-size: 28px; color: #fff; line-height: 1.1; }
.hero-mini span { font-size: 13px; color: rgba(207, 224, 255, .75); }

/* dashboard glass panel */
.dash {
  position: relative; margin-top: 10px; padding: 22px; border-radius: 26px; color: #fff;
  background: rgba(255,255,255,.08); border: 1px solid rgba(255,255,255,.18);
  -webkit-backdrop-filter: blur(22px) saturate(150%); backdrop-filter: blur(22px) saturate(150%);
  box-shadow: 0 30px 80px -20px rgba(0,0,0,.55), inset 0 1px 0 rgba(255,255,255,.15);
}
.dash-deco { position: absolute; width: 190px; right: -40px; bottom: -60px; opacity: .9; filter: drop-shadow(0 20px 30px rgba(0,0,0,.45)); pointer-events: none; }
.dash-head { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 18px; }
.dash-title { font-weight: 700; font-size: 16px; }
.dash-date { font-size: 12px; color: rgba(207,224,255,.7); }
.live { display: inline-flex; align-items: center; gap: 8px; font-size: 12px; font-weight: 600; padding: 6px 12px; border-radius: 999px; background: rgba(34,197,94,.12); color: #86efac; border: 1px solid rgba(34,197,94,.3); font-variant-numeric: tabular-nums; }
.pulse { width: 8px; height: 8px; border-radius: 50%; background: #22c55e; animation: pulse 1.6s infinite; }
@keyframes pulse { 0% { box-shadow: 0 0 0 0 rgba(34,197,94,.7); } 70% { box-shadow: 0 0 0 9px rgba(34,197,94,0); } 100% { box-shadow: 0 0 0 0 rgba(34,197,94,0); } }

.dash-kpis { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; margin-bottom: 14px; }
.kpi { background: rgba(255,255,255,.07); border: 1px solid rgba(255,255,255,.12); border-radius: 18px; padding: 14px 16px; }
.kpi-col { display: grid; gap: 14px; }
.kpi-label { font-size: 12px; color: rgba(207,224,255,.75); }
.kpi-val { font-size: 26px; font-weight: 700; line-height: 1.2; font-variant-numeric: tabular-nums; }
.kpi-val small { font-size: 13px; font-weight: 500; color: rgba(207,224,255,.7); }
.ring-kpi { position: relative; display: flex; flex-direction: column; align-items: center; justify-content: center; }
.gauge { width: 118px; height: 118px; transform: rotate(-90deg); }
.gauge-bg { fill: none; stroke: rgba(255,255,255,.1); stroke-width: 10; }
.gauge-fg { fill: none; stroke: #22d3ee; stroke-width: 10; stroke-linecap: round; transition: stroke-dasharray 1.4s cubic-bezier(.2,.8,.2,1); filter: drop-shadow(0 0 6px rgba(34,211,238,.6)); }
.ring-val { position: absolute; top: 50px; left: 0; right: 0; text-align: center; }
.ring-val b { font-size: 24px; font-variant-numeric: tabular-nums; }
.ring-val span { font-size: 13px; color: rgba(207,224,255,.8); }

.chart { background: rgba(255,255,255,.06); border: 1px solid rgba(255,255,255,.12); border-radius: 18px; padding: 14px 16px 10px; margin-bottom: 14px; }
.chart-head { display: flex; justify-content: space-between; font-size: 12px; color: rgba(207,224,255,.8); margin-bottom: 6px; }
.today-tag { color: var(--amber); }
.chart-svg { width: 100%; height: 110px; display: block; }
.gl { stroke: rgba(255,255,255,.08); stroke-width: 1; }
.step-line { fill: none; stroke: #22d3ee; stroke-width: 2.2; vector-effect: non-scaling-stroke; }
.ms { fill: #0b1f4d; stroke: #67e8f9; stroke-width: 2; vector-effect: non-scaling-stroke; }
.today { stroke: var(--amber); stroke-width: 2; stroke-dasharray: 4 4; vector-effect: non-scaling-stroke; }
.chart-x { display: flex; justify-content: space-between; font-size: 11px; color: rgba(207,224,255,.55); }

.parts { display: grid; grid-template-columns: 1fr 1fr; gap: 12px 16px; position: relative; z-index: 1; }
.part-top { display: flex; justify-content: space-between; gap: 8px; font-size: 11.5px; color: rgba(226,236,255,.82); margin-bottom: 5px; }
.part-top span:first-child { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.part-top span:last-child { font-variant-numeric: tabular-nums; color: #fff; }
.bar { height: 6px; border-radius: 99px; background: rgba(255,255,255,.1); overflow: hidden; }
.bar i { display: block; height: 100%; min-width: 4px; border-radius: 99px; background: linear-gradient(90deg, #38bdf8, #22d3ee); transition: width 1.2s ease; }

@media (max-width: 991px) {
  .hero { padding: 120px 0 80px; }
  .hero-copy { margin-bottom: 36px; }
}
@media (max-width: 575px) {
  .dash { padding: 16px; }
  .parts { grid-template-columns: 1fr; }
  .gauge { width: 100px; height: 100px; }
  .ring-val { top: 42px; }
  .dash-deco { display: none; }
}
</style>
