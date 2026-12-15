<script setup>
// ที่มาและความสำคัญ — ใช้แผนภาพ (ไม่ใช้รูปถ่าย) เพื่อไม่ซ้ำกับรูปในข่าว
const reasons = [
  {
    t: "แผนเดิมกำลังสิ้นสุด",
    d: "แผนยุทธศาสตร์กรมทางหลวงชนบท พ.ศ. 2567–2570 เข้าสู่ช่วงปลายแผน ต้องทบทวนผลสัมฤทธิ์และบทเรียน",
    i: "M8 3.5v4.5l3 2M8 15A7 7 0 108 1a7 7 0 000 14z",
  },
  {
    t: "ถ่ายทอดยุทธศาสตร์ชาติสู่การปฏิบัติ",
    d: "เชื่อมเป้าหมายระดับชาติกับภารกิจของกรมฯ ตามระบบแผน 3 ระดับ (มติ ครม. 4 ธ.ค. 2560)",
    i: "M2 4h12M4 8h8M6 12h4",
  },
  {
    t: "กรอบงบประมาณและการติดตามผล",
    d: "ใช้เป็นกรอบการจัดทำคำของบประมาณ และการติดตามประเมินผล ช่วง พ.ศ. 2571–2575",
    i: "M2 13l4-4 3 3 5-6M10 6h4v4",
  },
];

// เส้นเวลา พ.ศ. 2561 – 2580 (ยุทธศาสตร์ชาติ 20 ปี)
const Y0 = 2561, Y1 = 2581; // ขอบขวา = สิ้นปี 2580
const pos = (y) => ((y - Y0) / (Y1 - Y0)) * 100;
const now = new Date();
const todayBE = now.getFullYear() + 543 + now.getMonth() / 12;
const segs = [
  { from: 2567, to: 2571, label: "แผนยุทธศาสตร์กรมฯ 2567–2570", cls: "old" },
  { from: 2571, to: 2576, label: "แผนปฏิบัติราชการ 2571–2575", cls: "new" },
];
const ticks = [2561, 2566, 2571, 2576, 2580];
const annual = [2571, 2572, 2573, 2574, 2575];
</script>

<template>
  <div class="untree_co-section" id="features-section">
    <div class="container">
      <div class="row align-items-center">
        <!-- ข้อความ -->
        <div class="col-lg-5 mb-5 mb-lg-0">
          <span class="eyebrow" data-aos="fade-up">ที่มาและความสำคัญ</span>
          <h3 class="heading mb-4" data-aos="fade-up" data-aos-delay="50">
            ทำไมต้องมีแผนปฏิบัติราชการฉบับใหม่
          </h3>
          <p data-aos="fade-up" data-aos-delay="100">
            กรมทางหลวงชนบทมีภารกิจพัฒนาโครงสร้างพื้นฐานทางถนน เพื่อเชื่อมโยงและเติมเต็มโครงข่ายคมนาคมของประเทศ
            สนับสนุนการเดินทาง การขนส่งและโลจิสติกส์ การเข้าถึงพื้นที่เศรษฐกิจ แหล่งท่องเที่ยว และชุมชน
            รวมถึงบำรุงรักษา อำนวยความปลอดภัย และสนับสนุนองค์ความรู้ด้านงานทางแก่องค์กรปกครองส่วนท้องถิ่น
          </p>
          <div class="reasons">
            <div v-for="(r, i) in reasons" :key="r.t" class="reason" data-aos="fade-up" :data-aos-delay="150 + i * 70">
              <svg viewBox="0 0 16 16" class="ri"><path :d="r.i" /></svg>
              <div>
                <b>{{ r.t }}</b>
                <span>{{ r.d }}</span>
              </div>
            </div>
          </div>
        </div>

        <!-- แผนภาพ -->
        <div class="col-lg-7" data-aos="fade-left" data-aos-delay="150">
          <div class="diagram glass">
            <div class="dg-title">ความเชื่อมโยงตามระบบแผน 3 ระดับ</div>

            <div class="cascade">
              <div class="lv lv1">
                <span class="tag">ระดับที่ 1</span>
                <div><b>ยุทธศาสตร์ชาติ 20 ปี</b><small>พ.ศ. 2561 – 2580 · 6 ด้าน</small></div>
              </div>
              <div class="link"></div>
              <div class="lv lv2">
                <span class="tag">ระดับที่ 2</span>
                <div>
                  <b>แผนแม่บทฯ · แผนพัฒนาเศรษฐกิจและสังคมแห่งชาติ ฉบับที่ 14</b>
                  <small>นโยบายรัฐบาล · แผนด้านคมนาคมและโลจิสติกส์ · SDGs</small>
                </div>
              </div>
              <div class="link"></div>
              <div class="lv lv3">
                <span class="tag">ระดับที่ 3</span>
                <div>
                  <b>แผนปฏิบัติราชการ กรมทางหลวงชนบท พ.ศ. 2571 – 2575</b>
                  <small>วิสัยทัศน์ · ประเด็นยุทธศาสตร์ · ตัวชี้วัด · กลยุทธ์</small>
                </div>
                <span class="here">โครงการนี้</span>
              </div>
              <div class="link short"></div>
              <div class="annual">
                <span v-for="y in annual" :key="y">แผนรายปี {{ y }}</span>
              </div>
            </div>

            <!-- เส้นเวลา -->
            <div class="tl">
              <div class="tl-head">
                <span>เส้นเวลา ยุทธศาสตร์ชาติ 20 ปี</span>
                <span class="today-tag">● ปัจจุบัน</span>
              </div>
              <div class="track">
                <div class="span20"></div>
                <div
                  v-for="s in segs"
                  :key="s.label"
                  class="seg"
                  :class="s.cls"
                  :style="{ left: pos(s.from) + '%', width: pos(s.to) - pos(s.from) + '%' }"
                ></div>
                <div class="today" :style="{ left: pos(todayBE) + '%' }"></div>
              </div>
              <div class="seg-labels">
                <span v-for="s in segs" :key="s.label" :class="s.cls" :style="{ left: pos(s.from) + '%', width: pos(s.to) - pos(s.from) + '%' }">{{ s.label }}</span>
              </div>
              <div class="ticks">
                <span v-for="t in ticks" :key="t" :style="{ left: pos(t === 2580 ? 2581 : t) + '%' }">{{ t }}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.reasons { display: flex; flex-direction: column; gap: 12px; margin-top: 22px; }
.reason { display: flex; gap: 14px; align-items: flex-start; }
.ri {
  flex: 0 0 40px; width: 40px; height: 40px; padding: 10px; border-radius: 12px;
  background: linear-gradient(135deg, #2563eb, #1d4ed8); box-shadow: 0 8px 18px -8px rgba(37, 99, 235, 0.7);
  fill: none; stroke: #fff; stroke-width: 1.6; stroke-linecap: round; stroke-linejoin: round;
}
.reason b { display: block; font-size: 16px; color: var(--ink); margin-bottom: 2px; }
.reason span { font-size: 14px; color: var(--muted); line-height: 1.65; }

.diagram { border-radius: 28px; padding: 26px; }
.dg-title { font-size: 13px; font-weight: 600; color: var(--muted); margin-bottom: 16px; }
.cascade { display: flex; flex-direction: column; align-items: stretch; }
.lv {
  position: relative; display: flex; align-items: center; gap: 14px; padding: 14px 16px; border-radius: 16px;
  border: 1px solid rgba(15, 35, 95, 0.08); background: rgba(255, 255, 255, 0.75);
}
.lv b { display: block; font-size: 15px; color: var(--ink); line-height: 1.4; }
.lv small { font-size: 12.5px; color: var(--muted); }
.tag { flex: 0 0 auto; font-size: 11.5px; font-weight: 700; color: #fff; padding: 5px 10px; border-radius: 999px; }
.lv1 { margin: 0 12%; } .lv1 .tag { background: #0b1f4d; }
.lv2 { margin: 0 6%; } .lv2 .tag { background: #1d4ed8; }
.lv3 {
  background: linear-gradient(135deg, #0b1f4d, #1d4ed8) !important; border: 0;
  box-shadow: 0 16px 36px -14px rgba(29, 78, 216, 0.7);
}
.lv3 .tag { background: var(--amber); color: var(--navy); }
.lv3 b { color: #fff; } .lv3 small { color: rgba(207, 224, 255, 0.8); }
.here {
  position: absolute; top: -10px; right: 14px; font-size: 11px; font-weight: 700; padding: 3px 10px; border-radius: 999px;
  background: var(--amber); color: var(--navy); box-shadow: 0 6px 14px -6px rgba(245, 179, 1, 0.8);
}
.link { align-self: center; width: 2px; height: 18px; background: linear-gradient(#93c5fd, #2563eb); }
.link.short { height: 12px; }
.annual { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 8px; }
.annual span {
  text-align: center; font-size: 12px; font-weight: 600; color: #1d4ed8; padding: 8px 4px; border-radius: 10px;
  background: rgba(37, 99, 235, 0.08); border: 1px dashed rgba(37, 99, 235, 0.35);
}

.tl { margin-top: 26px; padding-top: 20px; border-top: 1px solid rgba(15, 35, 95, 0.08); }
.tl-head { display: flex; justify-content: space-between; font-size: 12.5px; color: var(--muted); margin-bottom: 12px; }
.today-tag { color: #d97706; font-weight: 600; }
.track { position: relative; height: 14px; }
.span20 { position: absolute; inset: 4px 0; border-radius: 99px; background: rgba(15, 35, 95, 0.08); }
.seg { position: absolute; top: 0; height: 14px; border-radius: 99px; }
.seg.old { background: #94a3b8; }
.seg.new { background: linear-gradient(90deg, #2563eb, #22d3ee); box-shadow: 0 6px 14px -6px rgba(37, 99, 235, 0.8); }
.today { position: absolute; top: -6px; width: 2px; height: 26px; background: #f59e0b; border-radius: 2px; }
.today::after { content: ""; position: absolute; top: -5px; left: -4px; width: 10px; height: 10px; border-radius: 50%; background: #f59e0b; box-shadow: 0 0 0 4px rgba(245, 158, 11, 0.2); }
.seg-labels { position: relative; height: 34px; margin-top: 6px; }
.seg-labels span { position: absolute; top: 0; font-size: 11.5px; line-height: 1.3; text-align: center; font-weight: 600; }
.seg-labels .old { color: #64748b; } .seg-labels .new { color: #1d4ed8; }
.ticks { position: relative; height: 16px; }
.ticks span { position: absolute; transform: translateX(-50%); font-size: 11px; color: #94a3b8; }
.ticks span:first-child { transform: none; } .ticks span:last-child { transform: translateX(-100%); }

@media (max-width: 575px) {
  .diagram { padding: 18px; }
  .lv1, .lv2 { margin: 0; }
  .annual { grid-template-columns: repeat(3, minmax(0, 1fr)); }
  .seg-labels { height: 46px; }
}
</style>
