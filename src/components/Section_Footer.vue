<script setup>
import { contactInfo, images, project, asset } from "../data/site";
const year = new Date().getFullYear() + 543;
const consultantLogo = asset(images.logoConsultant);
// โหมด artifact (เว็บที่โฮสต์บน claude.ai) ฝังแผนที่และหน้า admin ไม่ได้
const isArtifact = import.meta.env.MODE === "artifact";
// เว็บสาธารณะ (artifact / public) ไม่แสดงลิงก์หน้า admin
const showAdmin = !["artifact", "public"].includes(import.meta.env.MODE);
const mapsUrl = "https://www.google.com/maps/search/?api=1&query=" + encodeURIComponent("กรมทางหลวงชนบท ถนนพหลโยธิน กรุงเทพ");
</script>

<template>
  <div class="site-footer" id="contact-section">
    <div class="footer-main-layout">
      <div class="footer-map-col">
        <div class="widget footer-map-widget">
          <a v-if="isArtifact" :href="mapsUrl" target="_blank" rel="noopener" class="footer-map-wrap map-card">
            <span class="pin">📍</span>
            <strong>กรมทางหลวงชนบท</strong>
            <span>{{ contactInfo.address }}</span>
            <span class="btn-map">เปิดแผนที่ใน Google Maps ↗</span>
          </a>
          <div v-else class="footer-map-wrap">
            <iframe :src="contactInfo.mapEmbedUrl" allowfullscreen="" loading="lazy" referrerpolicy="no-referrer-when-downgrade"></iframe>
          </div>
        </div>
      </div>

      <div class="footer-detail-col">
        <div class="widget">
          <h3>ติดต่อ</h3>
          <address class="footer-address">{{ contactInfo.address }}</address>
          <ul class="list-unstyled links mb-4 footer-contact-list">
            <li v-if="contactInfo.phone1">โทรศัพท์ : {{ contactInfo.phone1 }}</li>
            <li v-if="contactInfo.phone2">โทรสาร : {{ contactInfo.phone2 }}</li>
            <li v-if="contactInfo.email">อีเมล : {{ contactInfo.email }}</li>
            <li v-if="contactInfo.tel">สายด่วน : {{ contactInfo.tel }}</li>
            <li><a :href="mapsUrl" target="_blank" rel="noopener">ดูแผนที่ Google Maps ↗</a></li>
          </ul>
        </div>
        <div class="widget">
          <h3>ที่ปรึกษาโครงการ</h3>
          <img :src="consultantLogo" :alt="project.consultant" class="consultant-logo" />
        </div>
      </div>
    </div>

    <div class="footer-copyright">
      <p>© {{ year }} {{ project.fullName }}</p>
      <p v-if="showAdmin" class="staff"><a href="admin.html">สำหรับเจ้าหน้าที่ : เพิ่ม / แก้ไขข่าวประชาสัมพันธ์</a></p>
    </div>
  </div>
</template>

<style scoped>
.site-footer { padding-top: 60px; padding-bottom: 30px; }
.footer-main-layout { display: flex; align-items: stretch; margin: 0 20px; padding: 0 20px; }
.footer-map-col { flex: 7; display: flex; padding-right: 16px; }
.footer-detail-col { flex: 3; padding-left: 48px; display: flex; flex-direction: column; justify-content: center; }
.footer-map-widget { width: 100%; display: flex; margin-bottom: 20px; }
.footer-map-wrap { width: 100%; min-height: 420px; height: 100%; border-radius: 16px; overflow: hidden; display: flex; }
.footer-map-wrap iframe { width: 100%; height: 100%; border: 0; display: block; flex: 1; }
.footer-address { margin-bottom: 12px; line-height: 1.8; }
.footer-contact-list li { margin-bottom: 4px; line-height: 1.8; }
.map-card {
  flex-direction: column; align-items: center; justify-content: center; gap: 10px; text-align: center;
  padding: 32px; text-decoration: none; color: #334155;
  background: radial-gradient(circle at 30% 20%, rgba(96,165,250,.25), transparent 45%), linear-gradient(135deg, #eff6ff, #ffffff 60%, #ecfdf5);
  border: 1px solid #dbeafe;
}
.map-card:hover { text-decoration: none; color: #334155; }
.map-card .pin { font-size: 44px; line-height: 1; }
.map-card strong { font-size: 22px; color: #0f172a; }
.map-card span { max-width: 460px; line-height: 1.7; }
.btn-map { margin-top: 8px; background: #2563eb; color: #fff !important; padding: 10px 20px; border-radius: 999px; font-weight: 600; }
.consultant-logo { max-width: 220px; width: 100%; background: #fff; border-radius: 12px; padding: 8px; }
.footer-copyright { text-align: center; margin-top: 24px; }
.footer-copyright p { margin: 0; font-size: 13px; }
.footer-copyright .staff { margin-top: 8px; }
.footer-copyright .staff a { color: #94a3b8; text-decoration: underline; }
@media (max-width: 991px) {
  .footer-main-layout { flex-direction: column; }
  .footer-map-col, .footer-detail-col { width: 100%; padding: 0; }
  .footer-detail-col { padding-top: 24px; }
  .footer-map-wrap { min-height: 280px; }
  .footer-copyright { margin-top: 32px; padding: 0 20px; }
}
</style>
