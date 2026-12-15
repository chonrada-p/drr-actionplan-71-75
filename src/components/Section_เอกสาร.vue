<script setup>
import { images, asset } from "../data/site";
import { computed } from "vue";
import { loadProgress } from "../data/useProgress";
const progress = loadProgress();
const mainPhoto = asset(images.documentCover);
const mainPhoto1 = asset(images.documentCover2);
const documents = computed(() => progress.documents.map((d) => ({ ...d, url: d.file ? asset(d.file) : "" })));
</script>

<template>
  <div class="untree_co-hero" id="file-section">
    <div class="container">
      <div class="col-12">
        <div class="row align-items-center doc-layout">
          <div class="col-lg-7" data-aos="fade-right" data-aos-delay="200">
            <div class="doc-visual-wrap">
              <div class="doc-visual-bg"></div>

              <div class="doc-image-main-card">
                <img :src="mainPhoto" alt="Main document preview" class="doc-image-main" />
              </div>

              <div class="doc-image-sub-card">
                <img :src="mainPhoto1" alt="Secondary document preview" class="doc-image-sub" />
              </div>
            </div>
          </div>

          <div class="col-lg-5">
            <div class="doc-header v1" data-aos="fade-up" data-aos-delay="0">
              <div>
                <h2 class="doc-main-title">เอกสารทั้งหมด</h2>
                <p class="doc-sub">คลิกเพื่อเปิดเอกสารในแท็บใหม่ (เผยแพร่เมื่อได้รับความเห็นชอบ)</p>
              </div>
            </div>

            <div class="doc-grid">
              <component
                :is="doc.url ? 'a' : 'div'"
                v-for="(doc, index) in documents"
                :key="index"
                :href="doc.url || undefined"
                :target="doc.url ? '_blank' : undefined"
                class="doc-card"
                :class="{ soon: !doc.url }"
                data-aos="fade-left"
              >
                <div class="doc-icon">📄</div>
                <div class="doc-content">
                  <h3 class="doc-title">{{ doc.title }}</h3>
                </div>
                <div class="doc-arrow" v-if="doc.url">↗</div>
                <div class="doc-soon" v-else>เร็ว ๆ นี้</div>
              </component>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.doc-layout {
  row-gap: 40px;
}

.doc-visual-wrap {
  position: relative;
  min-height: 520px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-left: 0
}

.doc-image-main-card {
  position: relative;
  z-index: 2;
  width: 100%;
  max-width: 360px;
  padding: 18px;
  border-radius: 28px;
  background: #ffffff;
  border: 1px solid rgba(148, 163, 184, 0.18);
  box-shadow: 0 2px 24px rgba(37, 99, 235, 0.12);
    transform: translateX(-30px);
}

.doc-image-main {
  width: 100%;
  display: block;
  border-radius: 18px;
}

.doc-image-sub-card {
  position: absolute;
  right: 0;
  bottom: 0;
  z-index: 3;
  width: 230px;
  padding: 12px;
  border-radius: 24px;
  background: #ffffff;
  border: 1px solid rgba(148, 163, 184, 0.18);
  box-shadow: 0 2px 24px rgba(37, 99, 235, 0.12);
  transform: translateX(-50px);
}

.doc-image-sub {
  width: 100%;
  display: block;
  border-radius: 14px;
}

.doc-section {
  padding: 50px 0;
}

.doc-grid {
  display: grid;
  gap: 14px;
}

.doc-card.soon {
  cursor: default;
  opacity: 0.75;
}

.doc-card.soon:hover {
  transform: none;
  border-color: #e5e7eb;
  box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04);
}

.doc-soon {
  font-size: 12px;
  color: #94a3b8;
  white-space: nowrap;
}

.doc-image-main { background: #fff; }


.doc-card {
  display: flex;
  align-items: center;
  gap: 24px;
  padding: 18px;
  border-radius: 16px;
  border: 1px solid #e5e7eb;
  background: #ffffff;
  text-decoration: none;
  transition:
    transform 0.25s ease,
    border-color 0.25s ease,
    box-shadow 0.25s ease,
    background-color 0.25s ease;
  box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04);
}

.doc-card:hover {
  transform: translateY(-4px);
  border-color: #93c5fd;
  box-shadow: 0 14px 30px rgba(37, 99, 235, 0.1);
}

.doc-card:hover .doc-icon {
  transform: scale(1.05);
}

.doc-card:hover .doc-arrow {
  transform: translateX(4px);
}

.doc-card:active {
  transform: translateY(-1px) scale(0.99);
}

.doc-icon {
  width: 50px;
  height: 50px;
  border-radius: 12px;
  background: #eff6ff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 22px;
  transition: transform 0.2s ease;
}

.doc-content {
  flex: 1;
}

.doc-title {
  font-size: 16px;
  font-weight: 600;
  color: #111827;
  margin-bottom: 0;
  transition: color 0.2s ease;
}

.doc-arrow {
  font-size: 18px;
  color: #2563eb;
  transition: transform 0.2s ease;
}

.doc-header.v1 {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 28px;
}

.doc-main-title {
  color: #0f172a;
  margin-bottom: 5px;
}

.doc-sub {
  margin: 0;
  color: #64748b;
  font-size: 14px;
}

@media (max-width: 991px) {
  .doc-visual-wrap {
    min-height: auto;
    padding: 12px 0 24px;
  }

  .doc-visual-bg {
    inset: 20px 0 40px 0;
    border-radius: 24px;
  }

  .doc-image-main-card {
    max-width: 100%;
  }

  .doc-image-sub-card {
    width: 42%;
    right: 8px;
    bottom: -8px;
  }
}

@media (max-width: 767px) {
  .doc-visual-wrap {
    display: flex;
    justify-content: center;
    align-items: center;
  }

  .doc-image-main-card {
    max-width: 90%;
    transform: translateX(-20px); /* ลดระยะ */
  }

  .doc-image-sub-card {
    position: absolute; /* ✅ กลับมา absolute */
    width: 50%;
    right: 10px;
    bottom: -10px;
    transform: none; /* ล้างของเดิม */
  }
}

</style>