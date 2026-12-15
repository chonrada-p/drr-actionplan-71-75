<script setup>
// ตารางเปรียบเทียบผลผลิตของโครงการ (ดัดแปลงจากรูปแบบ pricing table)
const plans = [
  {
    name: "แผนปฏิบัติราชการรายปี",
    tag: "ถ่ายทอดสู่การปฏิบัติ",
    big: "5",
    unit: "ปีงบประมาณ",
    sub: "พ.ศ. 2571 – 2575 · 20 ชุด",
    items: [
      "ผลผลิต กิจกรรม และผู้รับผิดชอบ จำแนกรายปี",
      "ตัวชี้วัดระดับผลผลิต กิจกรรม และกระบวนการ",
      "ประโยชน์ที่ได้รับจากแต่ละแผนงาน",
      "สนับสนุนการจัดทำคำของบประมาณ",
      "กรอบการติดตามและประเมินผล",
    ],
    cta: { label: "ดูสถานะการดำเนินงาน", href: "#status-section" },
  },
  {
    name: "แผนปฏิบัติราชการ 5 ปี",
    tag: "ผลผลิตหลัก",
    featured: true,
    big: "2571–75",
    unit: "",
    sub: "ฉบับสมบูรณ์ · 20 ชุด",
    items: [
      "กรอบแผนภาพความเชื่อมโยงกับแผน 3 ระดับ",
      "วิสัยทัศน์ พันธกิจ ค่านิยม",
      "ประเด็นยุทธศาสตร์และเป้าประสงค์",
      "ตัวชี้วัด ค่าเป้าหมาย พร้อม Baseline Data",
      "กลยุทธ์และแนวทางการนำไปสู่การปฏิบัติ",
      "ข้อเสนอการปรับบทบาทและการจัดการองค์กร",
    ],
    cta: { label: "ดูขั้นตอนการจัดทำ", href: "#scope-section" },
  },
  {
    name: "การมีส่วนร่วมและการสื่อสาร",
    tag: "รับฟังทุกภาคส่วน",
    big: "1,000+",
    unit: "ตัวอย่าง",
    sub: "สำรวจความคิดเห็นบุคลากร",
    items: [
      "สัมมนาปฐมนิเทศ ≥ 100 คน",
      "สัมภาษณ์ผู้บริหาร ≥ 25 ท่าน · อดีตผู้บริหาร ≥ 8 ท่าน",
      "กลุ่ม HiPPS ≥ 30 ท่าน · ผู้ทรงคุณวุฒิ ≥ 12 ท่าน",
      "รับฟังส่วนภูมิภาค 5 ครั้ง",
      "ถ่ายทอดแผน ≥ 150 คน",
      "แผ่นพับ · Booklet · ป้ายนิทรรศการ · วีดิทัศน์",
    ],
    cta: { label: "ดูความคืบหน้า", href: "#progress-section" },
  },
];
</script>

<template>
  <section class="untree_co-section outputs" id="outputs-section">
    <div class="container">
      <div class="text-center head" data-aos="fade-up">
        <span class="eyebrow">ผลผลิตของโครงการ</span>
        <h3 class="heading">สิ่งที่กรมทางหลวงชนบทจะได้รับ</h3>
        <p class="lead-p">ส่งมอบครบภายใน 300 วัน พร้อมรายงานสรุปสำหรับผู้บริหาร วีดิทัศน์ และฐานข้อมูลโครงการ</p>
      </div>
      <div class="plans">
        <div v-for="(p, i) in plans" :key="p.name" class="plan glass" :class="{ featured: p.featured }" data-aos="fade-up" :data-aos-delay="i * 100">
          <span v-if="p.featured" class="ribbon">ผลผลิตหลัก</span>
          <div class="plan-tag" v-else>{{ p.tag }}</div>
          <h4>{{ p.name }}</h4>
          <div class="price">
            <b>{{ p.big }}</b><span v-if="p.unit">{{ p.unit }}</span>
          </div>
          <div class="price-sub">{{ p.sub }}</div>
          <ul>
            <li v-for="it in p.items" :key="it">
              <svg viewBox="0 0 16 16"><path d="M3 8.5l3 3 7-7" /></svg>{{ it }}
            </li>
          </ul>
          <a :href="p.cta.href" class="plan-cta">{{ p.cta.label }} →</a>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.head { max-width: 720px; margin: 0 auto 48px; }
.lead-p { color: var(--muted); font-size: 16px; }
.plans { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 22px; align-items: stretch; }
.plan { position: relative; display: flex; flex-direction: column; padding: 30px 26px; border-radius: 26px; }
.plan.featured {
  background: linear-gradient(165deg, #0b1f4d, #1d4ed8) !important; color: #fff; border-color: rgba(255,255,255,.2) !important;
  transform: translateY(-12px); box-shadow: 0 30px 60px -20px rgba(29, 78, 216, 0.6) !important;
}
.ribbon { align-self: flex-start; font-size: 12px; font-weight: 700; padding: 5px 12px; border-radius: 999px; background: var(--amber); color: var(--navy); margin-bottom: 14px; }
.plan-tag { align-self: flex-start; font-size: 12px; font-weight: 600; padding: 5px 12px; border-radius: 999px; background: rgba(37,99,235,.08); color: var(--blue); margin-bottom: 14px; }
.plan h4 { font-size: 20px; font-weight: 700; margin-bottom: 14px; }
.featured h4 { color: #fff; }
.price { display: flex; align-items: baseline; gap: 8px; }
.price b { font-size: 42px; line-height: 1; font-weight: 800; color: var(--blue); letter-spacing: -0.02em; }
.featured .price b { color: #fff; }
.price span { font-size: 14px; color: var(--muted); }
.price-sub { font-size: 13px; color: var(--muted); margin: 6px 0 20px; padding-bottom: 18px; border-bottom: 1px solid rgba(15,35,95,.08); }
.featured .price-sub { color: rgba(207,224,255,.8); border-color: rgba(255,255,255,.15); }
ul { list-style: none; padding: 0; margin: 0 0 24px; flex: 1; }
li { display: flex; gap: 10px; font-size: 14.5px; line-height: 1.55; color: #334155; padding: 6px 0; }
.featured li { color: rgba(240,246,255,.92); }
li svg { flex: 0 0 18px; width: 18px; height: 18px; margin-top: 2px; padding: 2px; border-radius: 50%; background: rgba(34,197,94,.14); fill: none; stroke: #16a34a; stroke-width: 2.2; stroke-linecap: round; stroke-linejoin: round; }
.featured li svg { background: rgba(34,211,238,.18); stroke: #67e8f9; }
.plan-cta { display: block; text-align: center; padding: 12px; border-radius: 14px; font-weight: 600; text-decoration: none !important; background: rgba(37,99,235,.08); color: var(--blue) !important; transition: background .2s; }
.plan-cta:hover { background: rgba(37,99,235,.16); }
.featured .plan-cta { background: var(--amber); color: var(--navy) !important; }
@media (max-width: 991px) {
  .plans { grid-template-columns: 1fr; max-width: 520px; margin: 0 auto; }
  .plan.featured { transform: none; order: -1; }
}
</style>
