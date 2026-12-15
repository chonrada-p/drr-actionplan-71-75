<script setup>
const pillars = [
  { no: 1, name: "ด้านความมั่นคง", color: "#1e40af" },
  { no: 2, name: "ด้านการสร้างความสามารถในการแข่งขัน", color: "#2563eb" },
  { no: 3, name: "ด้านการพัฒนาและเสริมสร้างศักยภาพทรัพยากรมนุษย์", color: "#0891b2" },
  { no: 4, name: "ด้านการสร้างโอกาสและความเสมอภาคทางสังคม", color: "#16a34a" },
  { no: 5, name: "ด้านการสร้างการเติบโตบนคุณภาพชีวิตที่เป็นมิตรต่อสิ่งแวดล้อม", color: "#65a30d" },
  { no: 6, name: "ด้านการปรับสมดุลและพัฒนาระบบการบริหารจัดการภาครัฐ", color: "#d97706" },
];
const plans = [
  "แผนแม่บทภายใต้ยุทธศาสตร์ชาติ (พ.ศ. 2566–2580) (ฉบับแก้ไขเพิ่มเติม)",
  "แผนการปฏิรูปประเทศ (ฉบับปรับปรุง)",
  "แผนพัฒนาเศรษฐกิจและสังคมแห่งชาติ ฉบับที่ 13 และ (ร่าง) ฉบับที่ 14 (พ.ศ. 2571–2575)",
  "แผนปฏิบัติการด้านคมนาคม และด้านการพัฒนาระบบโลจิสติกส์ของประเทศไทย",
  "แผนปฏิบัติการด้านคมนาคมและระบบโลจิสติกส์ ระยะที่ 2 (พ.ศ. 2571–2580)",
  "แผนแม่บทระบบขนส่งและจราจรอัจฉริยะ (ITS) ของกรมทางหลวงชนบท",
  "แผนยุทธศาสตร์การพัฒนาระบบราชการไทย และราชการ 4.0",
  "เป้าหมายการพัฒนาที่ยั่งยืน (SDGs) และมาตรฐาน OECD",
];
const drrStrategies = [
  "การพัฒนาและเพิ่มคุณค่าโครงข่ายทางหลวงชนบท",
  "การบำรุงรักษาโครงข่ายทางหลวงชนบท",
  "การยกระดับมาตรฐานความปลอดภัย",
  "การส่งเสริมหน่วยงานท้องถิ่น",
  "การบริหารจัดการองค์กรและความยั่งยืน",
];
</script>

<template>
  <div class="untree_co-section" id="strategy-section">
    <div class="container">
      <div class="text-center mb-5" data-aos="fade-up">
        <span class="feature-label">National Strategy 2018–2037</span>
        <h3 class="heading mb-3">ยุทธศาสตร์ชาติ 20 ปี</h3>
        <p class="vision">
          “ประเทศไทยมีความมั่นคง มั่งคั่ง ยั่งยืน เป็นประเทศพัฒนาแล้ว
          ด้วยการพัฒนาตามหลักปรัชญาของเศรษฐกิจพอเพียง”
        </p>
      </div>

      <div class="pillars">
        <div v-for="(p, i) in pillars" :key="p.no" class="pillar" data-aos="fade-up" :data-aos-delay="i * 80">
          <div class="pno" :style="{ background: p.color }">{{ p.no }}</div>
          <div class="pname">{{ p.name }}</div>
        </div>
      </div>

      <div class="row mt-5">
        <div class="col-lg-7 mb-4" data-aos="fade-right">
          <div class="card-box h-100">
            <h4>แผนและนโยบายที่นำมาทบทวน</h4>
            <ul class="list-unstyled ul-check primary text-black mb-0">
              <li v-for="pl in plans" :key="pl">{{ pl }}</li>
            </ul>
          </div>
        </div>
        <div class="col-lg-5 mb-4" data-aos="fade-left">
          <div class="card-box h-100 drr">
            <h4>แผนยุทธศาสตร์กรมทางหลวงชนบท พ.ศ. 2567–2570</h4>
            <p class="small-desc">ฐานสำหรับการทบทวนและต่อยอดสู่แผนฉบับใหม่</p>
            <ol class="drr-list">
              <li v-for="(s, i) in drrStrategies" :key="s"><span>{{ i + 1 }}</span>{{ s }}</li>
            </ol>
            <div class="rural">
              <b>ค่านิยม R U R A L</b> — Responsibility · Uprightness · Reliability · Accountability · Leading-edge
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.feature-label {
  display: inline-block; margin-bottom: 12px; font-size: 13px; font-weight: 700; letter-spacing: 0.08em;
  text-transform: uppercase; color: #3b82f6; background: rgba(59, 130, 246, 0.08); padding: 8px 14px; border-radius: 999px;
}
.vision { max-width: 760px; margin: 0 auto; color: #475569; font-size: 17px; line-height: 1.8; }
.pillars { display: grid; grid-template-columns: repeat(6, 1fr); gap: 16px; }
.pillar {
  background: #fff; border: 1px solid #e2e8f0; border-radius: 20px; padding: 20px 16px; text-align: center;
  box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04); transition: transform 0.25s, border-color 0.25s, box-shadow 0.25s;
}
.pillar:hover { transform: translateY(-4px); border-color: #93c5fd; box-shadow: 0 14px 30px rgba(37, 99, 235, 0.1); }
.pno {
  width: 48px; height: 48px; margin: 0 auto 12px; border-radius: 14px; color: #fff; font-weight: 800; font-size: 22px;
  display: flex; align-items: center; justify-content: center;
}
.pname { font-size: 14px; font-weight: 600; color: #0f172a; line-height: 1.5; }
.card-box { background: #fff; border: 1px solid #e2e8f0; border-radius: 22px; padding: 26px; box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04); }
.card-box h4 { font-size: 20px; font-weight: 700; color: #0f172a; margin-bottom: 16px; }
.card-box.drr { background: linear-gradient(135deg, #eff6ff 0%, #ffffff 60%); border-color: #bfdbfe; }
.small-desc { font-size: 13px; color: #64748b; margin-top: -8px; }
.drr-list { list-style: none; padding: 0; margin: 0 0 16px; }
.drr-list li { display: flex; gap: 10px; align-items: center; padding: 7px 0; font-size: 15px; color: #334155; }
.drr-list span {
  flex: 0 0 26px; height: 26px; border-radius: 8px; background: #2563eb; color: #fff; font-size: 13px; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.rural { font-size: 13px; color: #475569; background: #fff; border-radius: 12px; padding: 10px 12px; border: 1px dashed #93c5fd; }
@media (max-width: 991px) { .pillars { grid-template-columns: repeat(3, 1fr); } }
@media (max-width: 575px) { .pillars { grid-template-columns: repeat(2, 1fr); } }
</style>
