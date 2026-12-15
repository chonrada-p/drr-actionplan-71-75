<script setup>
import { ref, computed, onMounted, onBeforeUnmount } from "vue";
import { images, asset } from "../data/site";

const workflow = asset(images.workflow);
const steps = [
  { no: "01", name: "ทบทวนและวิเคราะห์", des: "ทบทวนยุทธศาสตร์ชาติ แผนระดับชาติ กรอบสากล (SDGs, OECD) และแผนยุทธศาสตร์กรมฯ 2567–2570 วิเคราะห์สภาพแวดล้อมด้วย SWOT, PESTEL และ TOWS Matrix รวมถึง Digital Transformation" },
  { no: "02", name: "จัดทำแผน 5 ปี", des: "จัดทำกรอบแผนภาพความเชื่อมโยง กำหนดวิสัยทัศน์ พันธกิจ ค่านิยม ประเด็นยุทธศาสตร์ เป้าประสงค์ ตัวชี้วัด ค่าเป้าหมาย (พร้อม Baseline) และกลยุทธ์" },
  { no: "03", name: "จัดทำแผนรายปี", des: "แผนปฏิบัติราชการรายปี พ.ศ. 2571–2575 ระบุผลผลิต กิจกรรม ผู้รับผิดชอบ และตัวชี้วัดผลสัมฤทธิ์ในระดับผลผลิต กิจกรรม และกระบวนการ" },
  { no: "04", name: "สร้างการมีส่วนร่วม", des: "สัมมนาปฐมนิเทศ สัมภาษณ์ผู้บริหาร รับฟังอดีตผู้บริหาร กลุ่ม HiPPS ผู้ทรงคุณวุฒิ ส่วนภูมิภาค 5 ครั้ง และสำรวจออนไลน์ไม่น้อยกว่า 1,000 ตัวอย่าง" },
  { no: "05", name: "ถ่ายทอดแผน", des: "ถ่ายทอดแผนแก่ผู้บริหารและเจ้าหน้าที่ไม่น้อยกว่า 150 คน พร้อมสื่อประชาสัมพันธ์ แผ่นพับ Booklet ป้ายนิทรรศการ และวีดิทัศน์" },
];
const colors = ["#2563eb", "#0891b2", "#16a34a", "#d97706", "#db2777"];

const showModal = ref(false);
const scale = ref(1), tx = ref(0), ty = ref(0), dragging = ref(false);
let sx = 0, sy = 0, ox = 0, oy = 0;
const transform = computed(() => `translate(${tx.value}px, ${ty.value}px) scale(${scale.value})`);
const reset = () => { scale.value = 1; tx.value = 0; ty.value = 0; };
const open = () => { reset(); showModal.value = true; document.body.style.overflow = "hidden"; };
const close = () => { showModal.value = false; document.body.style.overflow = ""; };
const zoom = (d) => { scale.value = Math.min(5, Math.max(1, +(scale.value + d).toFixed(2))); if (scale.value === 1) reset(); };
const down = (e) => { if (scale.value <= 1) return; e.preventDefault(); dragging.value = true; sx = e.clientX; sy = e.clientY; ox = tx.value; oy = ty.value; };
const move = (e) => { if (!dragging.value) return; tx.value = ox + e.clientX - sx; ty.value = oy + e.clientY - sy; };
const up = () => (dragging.value = false);
const key = (e) => { if (showModal.value && e.key === "Escape") close(); };
onMounted(() => { window.addEventListener("mousemove", move); window.addEventListener("mouseup", up); window.addEventListener("keydown", key); });
onBeforeUnmount(() => { window.removeEventListener("mousemove", move); window.removeEventListener("mouseup", up); window.removeEventListener("keydown", key); document.body.style.overflow = ""; });
</script>

<template>
  <div class="untree_co-section bg-light scope-section" id="scope-section">
    <div class="container">
      <div class="text-center scope-header">
        <span class="caption" style="color: #2563eb">ขอบเขตการดำเนินงาน</span>
        <h3 class="heading mb-3">5 ขั้นตอนสู่แผนปฏิบัติราชการ</h3>
        <p class="scope-desc">
          ระยะเวลาดำเนินงาน 300 วัน ตั้งแต่การทบทวนนโยบายและแผนที่เกี่ยวข้อง
          จนถึงการถ่ายทอดแผนปฏิบัติราชการสู่ผู้บริหารและเจ้าหน้าที่ทั้งส่วนกลางและส่วนภูมิภาค
        </p>
      </div>
      <div class="row align-items-start" style="row-gap: 24px">
        <div class="col-lg-7" data-aos="fade-right">
          <div class="img-shadow">
            <img :src="workflow" alt="ภาพรวมการดำเนินงาน" class="img-fluid clickable" @click="open" />
            <span class="zoom-hint">คลิกเพื่อขยายภาพ</span>
          </div>
        </div>
        <div class="col-lg-5">
          <div class="step-list">
            <div v-for="(s, i) in steps" :key="s.no" class="step" data-aos="fade-left" :data-aos-delay="i * 80">
              <div class="step-no" :style="{ background: colors[i] }">{{ s.no }}</div>
              <div>
                <h3>{{ s.name }}</h3>
                <p>{{ s.des }}</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <teleport to="body">
      <transition name="modal-fade">
        <div v-if="showModal" class="wf-modal" @click.self="close">
          <div class="wf-modal-content">
            <button class="wf-close" @click="close" aria-label="ปิด">×</button>
            <div class="wf-header">
              <strong>ภาพรวมการดำเนินงาน</strong>
              <div class="wf-zoom">
                <button @click="zoom(-0.25)">−</button>
                <span>{{ Math.round(scale * 100) }}%</span>
                <button @click="zoom(0.25)">+</button>
                <button class="r" :disabled="scale <= 1" @click="reset">รีเซ็ต</button>
              </div>
            </div>
            <div class="wf-stage" :class="{ grab: scale > 1, dragging }" @wheel.prevent="zoom($event.deltaY < 0 ? 0.25 : -0.25)" @mousedown="down" @dblclick="reset">
              <img :src="workflow" alt="" :style="{ transform }" draggable="false" />
            </div>
          </div>
        </div>
      </transition>
    </teleport>
  </div>
</template>

<style scoped>
.scope-section { padding: 80px 0; }
.scope-header { max-width: 860px; margin: 0 auto 40px; }
.scope-desc { color: #64748b; font-size: 15px; line-height: 1.85; }
.img-shadow {
  position: relative; background: #fff; border: 1px solid #e5e7eb; border-radius: 22px; padding: 18px;
  box-shadow: 0 12px 30px rgba(15, 23, 42, 0.06);
}
.clickable { cursor: zoom-in; border-radius: 12px; }
.zoom-hint {
  position: absolute; right: 26px; bottom: 26px; font-size: 12px; color: #fff; background: rgba(15, 23, 42, 0.7);
  padding: 5px 10px; border-radius: 999px; pointer-events: none;
}
.step-list { display: flex; flex-direction: column; gap: 14px; }
.step {
  display: flex; gap: 16px; align-items: flex-start; padding: 16px 18px; background: #fff; border: 1px solid #e5e7eb;
  border-radius: 18px; box-shadow: 0 6px 18px rgba(15, 23, 42, 0.04); transition: transform 0.25s, border-color 0.25s, box-shadow 0.25s;
}
.step:hover { transform: translateY(-4px); border-color: #93c5fd; box-shadow: 0 14px 30px rgba(37, 99, 235, 0.1); }
.step-no {
  flex: 0 0 52px; height: 52px; border-radius: 16px; color: #fff; font-weight: 800; font-size: 20px;
  display: flex; align-items: center; justify-content: center;
}
.step h3 { margin: 0 0 4px; font-size: 18px; font-weight: 700; color: #0f172a; }
.step p { margin: 0; font-size: 14px; line-height: 1.65; color: #64748b; }
.wf-modal { position: fixed; inset: 0; z-index: 9999; background: rgba(15, 23, 42, 0.72); display: flex; align-items: center; justify-content: center; padding: 24px; }
.wf-modal-content {
  position: relative; width: min(1300px, 96vw); height: min(90vh, 900px); background: #fff; border-radius: 20px;
  padding: 20px; display: flex; flex-direction: column; gap: 14px;
}
.wf-close { position: absolute; top: 14px; right: 14px; width: 36px; height: 36px; border: 0; border-radius: 999px; background: #eff6ff; color: #2563eb; font-size: 24px; }
.wf-header { display: flex; justify-content: space-between; align-items: center; padding-right: 44px; flex-wrap: wrap; gap: 10px; }
.wf-zoom { display: flex; gap: 8px; align-items: center; }
.wf-zoom button { min-width: 38px; height: 38px; border: 1px solid #dbe3ef; background: #fff; border-radius: 10px; font-weight: 700; }
.wf-zoom .r { padding: 0 12px; font-size: 14px; }
.wf-zoom .r:disabled { opacity: 0.4; }
.wf-zoom span { min-width: 54px; text-align: center; color: #2563eb; font-weight: 700; font-size: 14px; }
.wf-stage { flex: 1; min-height: 0; overflow: hidden; display: flex; align-items: center; justify-content: center; }
.wf-stage.grab { cursor: grab; } .wf-stage.dragging { cursor: grabbing; }
.wf-stage img { max-width: 100%; max-height: 100%; object-fit: contain; user-select: none; pointer-events: none; }
.modal-fade-enter-active, .modal-fade-leave-active { transition: opacity 0.25s ease; }
.modal-fade-enter-from, .modal-fade-leave-to { opacity: 0; }
</style>
