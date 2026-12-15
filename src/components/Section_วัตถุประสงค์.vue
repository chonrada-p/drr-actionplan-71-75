<script setup>
const items = [
  {
    color: "#6fe7dd",
    title: "ทบทวนและประเมินผล",
    description:
      "ศึกษา วิเคราะห์ ทบทวน และประเมินผลการดำเนินงานตามแผนยุทธศาสตร์กรมทางหลวงชนบท พ.ศ. 2567–2570 รวมทั้งสถานการณ์ แนวโน้ม และปัจจัยการเปลี่ยนแปลง เพื่อใช้กำหนดทิศทางการพัฒนา",
    icon: "M8 3.5a.5.5 0 0 0-1 0V9a.5.5 0 0 0 .252.434l3.5 2a.5.5 0 0 0 .496-.868L8 8.71V3.5zM8 16A8 8 0 1 0 8 0a8 8 0 0 0 0 16zm7-8A7 7 0 1 1 1 8a7 7 0 0 1 14 0z",
  },
  {
    color: "#ffc93c",
    title: "จัดทำแผนปฏิบัติราชการ 5 ปี",
    description:
      "จัดทำแผนปฏิบัติราชการ พ.ศ. 2571–2575 ให้สอดคล้องกับยุทธศาสตร์ชาติ แผนแม่บท นโยบายรัฐบาล แผนพัฒนาเศรษฐกิจและสังคมแห่งชาติ และนโยบายด้านคมนาคมและโลจิสติกส์",
    icon: "M14.5 3a.5.5 0 0 1 .5.5v9a.5.5 0 0 1-.5.5h-13a.5.5 0 0 1-.5-.5v-9a.5.5 0 0 1 .5-.5h13zm-13-1A1.5 1.5 0 0 0 0 3.5v9A1.5 1.5 0 0 0 1.5 14h13a1.5 1.5 0 0 0 1.5-1.5v-9A1.5 1.5 0 0 0 14.5 2h-13zM3 5.5a.5.5 0 0 1 .5-.5h9a.5.5 0 0 1 0 1h-9a.5.5 0 0 1-.5-.5zM3 8a.5.5 0 0 1 .5-.5h9a.5.5 0 0 1 0 1h-9A.5.5 0 0 1 3 8zm0 2.5a.5.5 0 0 1 .5-.5h6a.5.5 0 0 1 0 1h-6a.5.5 0 0 1-.5-.5z",
  },
  {
    color: "#f73859",
    title: "จัดทำแผนรายปีสู่การปฏิบัติ",
    description:
      "ถ่ายทอดแผนสู่แผนปฏิบัติราชการรายปี สนับสนุนการจัดสรรทรัพยากรและงบประมาณ การติดตามประเมินผล และการบูรณาการร่วมกับหน่วยงานทั้งภายในและภายนอก",
    icon: "M8 15A7 7 0 1 1 8 1a7 7 0 0 1 0 14zm0 1A8 8 0 1 0 8 0a8 8 0 0 0 0 16zm0-3a5 5 0 1 1 0-10 5 5 0 0 1 0 10zm0 1A6 6 0 1 0 8 2a6 6 0 0 0 0 12zm0-3a2 2 0 1 1 0-4 2 2 0 0 1 0 4zm0 1a3 3 0 1 0 0-6 3 3 0 0 0 0 6z",
  },
];
</script>
<template>
  <div class="untree_co-section" id="objective-section" style="padding-bottom: 0">
    <div class="container">
      <h3 class="heading text-center" data-aos="fade-up" data-aos-delay="100" style="margin-bottom: 60px">
        วัตถุประสงค์
      </h3>
      <div class="row">
        <div v-for="(it, i) in items" :key="it.title" class="col-md-6 mb-4 col-lg-4" data-aos="fade-up" :data-aos-delay="i * 100">
          <div class="service h-100">
            <div class="service-icon mb-4" :style="{ backgroundColor: it.color }">
              <svg width="1em" height="1em" viewBox="0 0 16 16" fill="currentColor" xmlns="http://www.w3.org/2000/svg">
                <path fill-rule="evenodd" :d="it.icon" />
              </svg>
            </div>
            <div class="service-contents">
              <h3>{{ it.title }}</h3>
              <p>{{ it.description }}</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
