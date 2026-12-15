<script setup>
import { ref, computed, watch, onMounted, onBeforeUnmount, nextTick } from "vue";
import { useNews } from "../data/useNews";
import { images, asset } from "../data/site";

const { news: newsItems, loaded } = useNews();

const props = defineProps({
  heading: {
    type: String,
    default: "ล่าสุด",
  },
  subHeading: {
    type: String,
    default: "ข่าวประชาสัมพันธ์",
  },
  sectionId: {
    type: String,
    default: "news-section",
  },
  limit: {
    type: Number,
    default: null,
  },
});

const themeColor = "#2563eb";
// ปุ่มไปหน้าเพิ่มข่าว (ซ่อนในเวอร์ชันที่โฮสต์บน claude.ai)
const showAdmin = !["artifact", "public"].includes(import.meta.env.MODE);
const fallbackImg = asset(images.workflow);

const formatThaiDate = (dateString) => {
  if (!dateString) return "";

  const date = new Date(dateString);
  if (Number.isNaN(date.getTime())) return dateString;

  return date.toLocaleDateString("th-TH", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });
};

const blogItems = computed(() => {
  const sortedItems = [...newsItems.value]
    .sort((a, b) => new Date(b.date) - new Date(a.date))
    .map((item) => ({
      ...item,
      displayDate: formatThaiDate(item.date),
    }));

  return props.limit ? sortedItems.slice(0, props.limit) : sortedItems;
});

const showModal = ref(false);
const selectedItem = ref(null);
const selectedImage = ref(null);
const selectedImageIndex = ref(0);
const fullscreenImage = ref(null);
const slider = ref(null);

const currentIndex = ref(0);
const itemsPerPage = ref(3);

const updateItemsPerPage = () => {
  if (window.innerWidth <= 767) {
    itemsPerPage.value = 1;
  } else if (window.innerWidth <= 991) {
    itemsPerPage.value = 2;
  } else {
    itemsPerPage.value = 3;
  }

  const maxIndex = Math.max(totalPages.value - 1, 0);

  if (currentIndex.value > maxIndex) {
    currentIndex.value = maxIndex;
  }

  nextTick(() => {
    scrollToCurrent(false);
  });
};

const totalPages = computed(() =>
  Math.ceil(blogItems.value.length / itemsPerPage.value),
);

const isAtStart = computed(() => currentIndex.value === 0);
const isAtEnd = computed(() => currentIndex.value >= totalPages.value - 1);

const itemsCount = computed(() => blogItems.value.length);

const openModal = (item) => {
  selectedItem.value = item;
  selectedImageIndex.value = 0;
  selectedImage.value = item.photos?.[0] || null;
  showModal.value = true;
};

const closeModal = () => {
  showModal.value = false;
  selectedItem.value = null;
  selectedImage.value = null;
  selectedImageIndex.value = 0;
  fullscreenImage.value = null;
};

const openImageViewer = (img) => {
  fullscreenImage.value = img;
};

const closeImageViewer = () => {
  fullscreenImage.value = null;
};

const prevModalImage = () => {
  if (!selectedItem.value?.photos?.length) return;

  const total = selectedItem.value.photos.length;
  selectedImageIndex.value = (selectedImageIndex.value - 1 + total) % total;
  selectedImage.value = selectedItem.value.photos[selectedImageIndex.value];
};

const nextModalImage = () => {
  if (!selectedItem.value?.photos?.length) return;

  const total = selectedItem.value.photos.length;
  selectedImageIndex.value = (selectedImageIndex.value + 1) % total;
  selectedImage.value = selectedItem.value.photos[selectedImageIndex.value];
};

const selectModalImage = (img, index) => {
  selectedImage.value = img;
  selectedImageIndex.value = index;
};

const scrollToCurrent = (smooth = true) => {
  if (!slider.value) return;

  const slide = slider.value.querySelector(".news-slide");
  if (!slide) return;

  const gap = Number.parseFloat(getComputedStyle(slider.value).gap) || 0;
  const slideWidth = slide.offsetWidth + gap;

  slider.value.scrollTo({
    left: slideWidth * currentIndex.value * itemsPerPage.value,
    behavior: smooth ? "smooth" : "auto",
  });
};

const next = async () => {
  if (isAtEnd.value) return;

  currentIndex.value++;
  await nextTick();
  scrollToCurrent();
};

const prev = async () => {
  if (isAtStart.value) return;

  currentIndex.value--;
  await nextTick();
  scrollToCurrent();
};

const goTo = async (index) => {
  currentIndex.value = index;
  await nextTick();
  scrollToCurrent();
};

watch(blogItems, () => {
  currentIndex.value = 0;

  nextTick(() => {
    scrollToCurrent(false);
  });
});

watch([showModal, fullscreenImage], ([modal, image]) => {
  if (modal || image) {
    const scrollBarWidth =
      window.innerWidth - document.documentElement.clientWidth;

    document.body.style.overflow = "hidden";
    document.body.style.paddingRight = scrollBarWidth + "px";
  } else {
    document.body.style.overflow = "";
    document.body.style.paddingRight = "";
  }
});

onMounted(() => {
  updateItemsPerPage();
  window.addEventListener("resize", updateItemsPerPage);
});

onBeforeUnmount(() => {
  window.removeEventListener("resize", updateItemsPerPage);

  document.body.style.overflow = "";
  document.body.style.paddingRight = "";
});
</script>

<template>
  <div class="untree_co-section news-section" :id="sectionId">
    <div class="container">
      <div class="row">
        <div class="col-12 mb-4" data-aos="fade-up" data-aos-delay="300">
          <div class="section-header">
            <div class="text-left">
              <span class="caption" :style="[{ color: themeColor }]">
                {{ heading }}
              </span>
              <h2 class="heading mb-0">{{ subHeading }}</h2>
            </div>

            <div class="d-flex align-items-center header-actions">
              <a v-if="showAdmin" href="admin.html" class="btn-add-news">
                <span class="plus">＋</span> เพิ่ม / แก้ไขข่าว
              </a>
              <template v-if="totalPages > 1">
              <a
                href="#"
                class="custom-prev"
                :class="{ disabled: isAtStart }"
                @click.prevent="prev"
              >
                <span>
                  <svg
                    class="bi bi-arrow-left"
                    width="1em"
                    height="1em"
                    viewBox="0 0 16 16"
                    fill="currentColor"
                    xmlns="http://www.w3.org/2000/svg"
                  >
                    <path
                      fill-rule="evenodd"
                      d="M5.854 4.646a.5.5 0 0 1 0 .708L3.207 8l2.647 2.646a.5.5 0 0 1-.708.708l-3-3a.5.5 0 0 1 0-.708l3-3a.5.5 0 0 1 .708 0z"
                    />
                    <path
                      fill-rule="evenodd"
                      d="M2.5 8a.5.5 0 0 1 .5-.5h10.5a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5z"
                    />
                  </svg>
                </span>
              </a>
              &nbsp;&nbsp;&nbsp;
              <a
                href="#"
                class="custom-next"
                :class="{ disabled: isAtEnd }"
                @click.prevent="next"
              >
                <span>
                  <svg
                    class="bi bi-arrow-right"
                    width="1em"
                    height="1em"
                    viewBox="0 0 16 16"
                    fill="currentColor"
                    xmlns="http://www.w3.org/2000/svg"
                  >
                    <path
                      fill-rule="evenodd"
                      d="M10.146 4.646a.5.5 0 0 1 .708 0l3 3a.5.5 0 0 1 0 .708l-3 3a.5.5 0 0 1-.708-.708L12.793 8l-2.647-2.646a.5.5 0 0 1 0-.708z"
                    />
                    <path
                      fill-rule="evenodd"
                      d="M2 8a.5.5 0 0 1 .5-.5H13a.5.5 0 0 1 0 1H2.5A.5.5 0 0 1 2 8z"
                    />
                  </svg>
                </span>
              </a>
              </template>
            </div>
          </div>
        </div>
      </div>

      <div class="row">
        <div class="col-12" data-aos="fade-up" data-aos-delay="500">
          <p v-if="loaded && !itemsCount" class="news-empty">ยังไม่มีข่าวประชาสัมพันธ์</p>
          <div
            ref="slider"
            class="news-slider"
            :class="{
              'one-item': itemsCount === 1,
              'two-items': itemsCount === 2,
            }"
          >
            <div
              v-for="(item, index) in blogItems"
              :key="item.id ?? index"
              class="news-slide"
            >
              <article class="news-card" @click="openModal(item)">
                <div class="news-card-media">
                  <img
                    :src="item.photos?.[0] || fallbackImg"
                    alt="Image"
                    class="news-card-image"
                  />
                </div>

                <div class="news-card-body">
                  <div class="news-meta">
                    <span class="news-badge">{{ item.category }}</span>
                    <span class="news-meta-dot">•</span>
                    <span class="news-date">{{ item.displayDate }}</span>
                  </div>

                  <h3 class="news-title">
                    {{ item.title }}
                  </h3>

                  <p class="news-detail">
                    {{ item.detail }}
                  </p>

                  <div class="news-footer">
                    <span class="news-link">อ่านเพิ่มเติม →</span>
                  </div>
                </div>
              </article>
            </div>
          </div>

          <div class="dots" v-if="totalPages > 1">
            <span
              v-for="(_, index) in totalPages"
              :key="index"
              class="dot"
              :class="{ active: index === currentIndex }"
              @click="goTo(index)"
            ></span>
          </div>
        </div>
      </div>

      <transition
        enter-active-class="transition duration-300 ease-out"
        enter-from-class="opacity-0"
        enter-to-class="opacity-100"
        leave-active-class="transition duration-200 ease-in"
        leave-from-class="opacity-100"
        leave-to-class="opacity-0"
      >
        <div
          v-if="showModal"
          class="news-modal-overlay"
          @click.self="closeModal"
        >
          <div class="news-modal">
            <button @click="closeModal" class="news-modal-close">✕</button>

            <div v-if="selectedItem" class="news-modal-content">
              <div class="news-modal-hero">
                <img
                  :src="
                    selectedImage ||
                    selectedItem.photos?.[0] ||
                    fallbackImg
                  "
                  alt="News image"
                  class="news-modal-hero-image clickable-image"
                  @click="
                    openImageViewer(
                      selectedImage ||
                        selectedItem.photos?.[0] ||
                        fallbackImg,
                    )
                  "
                />

                <template v-if="selectedItem?.photos?.length > 1">
                  <button
                    class="modal-image-nav modal-image-prev"
                    @click.stop="prevModalImage"
                  >
                    <svg viewBox="0 0 24 24">
                      <path d="M15 18L9 12L15 6" />
                    </svg>
                  </button>

                  <button
                    class="modal-image-nav modal-image-next"
                    @click.stop="nextModalImage"
                  >
                    <svg viewBox="0 0 24 24">
                      <path d="M9 6L15 12L9 18" />
                    </svg>
                  </button>
                </template>
              </div>

              <div class="news-modal-body">
                <div class="news-modal-gallery">
                  <img
                    v-for="(img, imgIndex) in selectedItem.photos"
                    :key="imgIndex"
                    :src="img"
                    alt="News image"
                    class="news-modal-thumb"
                    :class="{ active: selectedImageIndex === imgIndex }"
                    @click="selectModalImage(img, imgIndex)"
                  />
                </div>

                <div class="news-modal-divider"></div>
                <div class="news-modal-meta-top">
                  <span class="news-modal-badge">
                    {{ selectedItem.category }}
                  </span>
                  <span class="news-modal-date">
                    {{ selectedItem.displayDate }}
                  </span>
                </div>

                <h1 class="news-modal-title" style="margin-bottom: 18px">
                  {{ selectedItem.title }}
                </h1>

                <div class="news-modal-detail">
                  {{ selectedItem.detail }}
                </div>
              </div>
            </div>
          </div>
        </div>
      </transition>

      <transition
        enter-active-class="transition duration-300 ease-out"
        enter-from-class="opacity-0"
        enter-to-class="opacity-100"
        leave-active-class="transition duration-200 ease-in"
        leave-from-class="opacity-100"
        leave-to-class="opacity-0"
      >
        <div
          v-if="fullscreenImage"
          class="image-viewer-overlay"
          @click.self="closeImageViewer"
        >
          <button class="image-viewer-close" @click="closeImageViewer">
            ✕
          </button>

          <img
            :src="fullscreenImage"
            alt="Fullscreen image"
            class="image-viewer-image"
          />
        </div>
      </transition>
    </div>
  </div>
</template>

<style scoped>
.news-section {
  background: transparent;
}

.news-empty {
  text-align: center;
  color: #94a3b8;
  padding: 40px 0;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
  margin-bottom: 12px;
}

.header-actions {
  gap: 12px;
  flex-wrap: wrap;
}

.btn-add-news {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 42px;
  padding: 0 18px;
  border-radius: 999px;
  background: #2563eb;
  color: #fff !important;
  font-size: 14px;
  font-weight: 600;
  text-decoration: none !important;
  box-shadow: 0 8px 18px rgba(37, 99, 235, 0.18);
  transition: background 0.2s ease, transform 0.2s ease;
  margin-right: 6px;
}

.btn-add-news:hover {
  background: #1d4ed8;
  transform: translateY(-1px);
}

.btn-add-news .plus {
  font-size: 16px;
  line-height: 1;
}

.news-slider {
  display: flex;
  gap: 28px;
  overflow-x: auto;
  scroll-behavior: smooth;
  scrollbar-width: none;
  -ms-overflow-style: none;
  padding: 4px 4px 14px;
}

.news-slider::-webkit-scrollbar {
  display: none;
}

.news-slide {
  flex: 0 0 calc((100% - 56px) / 3);
  display: flex;
}

/* 1 ข่าว */
.news-slider.one-item {
  justify-content: center;
}

.news-slider.one-item .news-slide {
  flex: 0 0 100%;
}

/* ข่าวเดียว = การ์ดแนวนอนเต็มความกว้าง (รูปซ้าย ข้อความขวา) */
.news-slider.one-item .news-card {
  flex-direction: row;
}

.news-slider.one-item .news-card-media {
  flex: 0 0 52%;
  padding: 18px 0 18px 18px;
}

.news-slider.one-item .news-card-image {
  height: 100%;
  min-height: 320px;
  max-height: 380px;
}

.news-slider.one-item .news-card-body {
  padding: 34px 36px;
  justify-content: center;
}

.news-slider.one-item .news-title {
  font-size: 26px;
  -webkit-line-clamp: 3;
  line-clamp: 3;
}

.news-slider.one-item .news-detail {
  font-size: 16px;
  -webkit-line-clamp: 5;
  line-clamp: 5;
}

.news-slider.one-item .news-footer {
  margin-top: 8px;
  justify-content: flex-start;
}

.news-slider.one-item .news-link {
  display: inline-flex;
  padding: 10px 18px;
  border-radius: 12px;
  background: rgba(37, 99, 235, 0.08);
}

/* 2 ข่าว */
.news-slider.two-items {
  justify-content: center;
}

.news-slider.two-items .news-slide {
  flex: 0 0 calc((100% - 28px) / 2);
}

.news-card {
  width: 100%;
  display: flex;
  flex-direction: column;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 22px;
  overflow: hidden;
  cursor: pointer;
  transition:
    transform 0.25s ease,
    border-color 0.25s ease,
    box-shadow 0.25s ease,
    background-color 0.25s ease;
  box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04);
}

.news-card:hover {
  transform: translateY(-4px);
  border-color: #93c5fd;
  box-shadow: 0 14px 30px rgba(37, 99, 235, 0.1);
}

.news-card-media {
  padding: 16px 16px 0;
  flex-shrink: 0;
}

.news-card-image {
  width: 100%;
  height: 210px;
  object-fit: cover;
  display: block;
  border-radius: 16px;
}

.news-card-body {
  display: flex;
  flex-direction: column;
  flex: 1;
  padding: 18px 20px 20px;
}

.news-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 14px;
  font-size: 14px;
  color: #64748b;
  flex-wrap: wrap;
}

.news-badge {
  display: inline-flex;
  align-items: center;
  padding: 7px 12px;
  border-radius: 999px;
  background: #eff6ff;
  color: #2563eb;
  font-weight: 600;
  line-height: 1;
}

.news-meta-dot {
  color: #94a3b8;
}

.news-date {
  color: #64748b;
}

.news-title {
  margin: 0 0 12px;
  font-size: 21px;
  line-height: 1.35;
  font-weight: 800;
  color: #0f172a;
  display: -webkit-box;
  line-clamp: 2;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  min-height: 40px;
}

.news-detail {
  margin: 0 0 18px;
  font-size: 15px;
  line-height: 1.7;
  color: #64748b;
  display: -webkit-box;
  line-clamp: 3;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
  min-height: 76px;
}

.news-footer {
  margin-top: auto;
  display: flex;
  justify-content: flex-end;
  gap: 12px;
  padding-top: 6px;
}

.news-author {
  font-size: 14px;
  color: #94a3b8;
}

.news-link {
  color: #2563eb;
  font-weight: 700;
  font-size: 14px;
  white-space: nowrap;
}

.custom-prev,
.custom-next {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 42px;
  height: 42px;
  border-radius: 999px;
  border: 1px solid #d1d5db;
  background: #fff;
  color: #111827;
  transition: all 0.2s ease;
  text-decoration: none;
}

.custom-prev:hover,
.custom-next:hover {
  background: #f8fafc;
  border-color: #93c5fd;
  color: #111827;
  box-shadow: 0 10px 20px rgba(37, 99, 235, 0.08);
}

.dots {
  display: flex;
  justify-content: center;
  margin-top: 20px;
  gap: 8px;
}

.dot {
  width: 10px;
  height: 10px;
  background: #d1d5db;
  border-radius: 50%;
  cursor: pointer;
  transition: 0.3s;
}

.dot.active {
  background: #2563eb;
  width: 22px;
  border-radius: 999px;
}

.custom-prev.disabled,
.custom-next.disabled {
  opacity: 0.4;
  pointer-events: none;
  cursor: not-allowed;
}

button:focus,
button:focus-visible,
button:active {
  outline: none;
  box-shadow: none;
}

.news-modal-overlay {
  position: fixed;
  inset: 0;
  z-index: 9999;
  background: rgba(15, 23, 42, 0.58);
  backdrop-filter: blur(8px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
}

.news-modal {
  width: 100%;
  max-width: 920px;
  max-height: 92vh;
  overflow: hidden;
  background: #ffffff;
  border-radius: 28px;
  box-shadow: 0 30px 80px rgba(15, 23, 42, 0.24);
  position: relative;
}

.news-modal-content {
  max-height: 92vh;
  overflow-y: auto;
}

.news-modal-close {
  position: absolute;
  top: 18px;
  right: 18px;
  z-index: 3;
  width: 44px;
  height: 44px;
  border: 0;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.92);
  color: #0f172a;
  font-size: 18px;
  line-height: 1;
  box-shadow: 0 10px 25px rgba(15, 23, 42, 0.12);
  transition: all 0.2s ease;
  cursor: pointer;
}

.news-modal-close:hover {
  transform: translateY(-1px);
  background: #ffffff;
}

.news-modal-hero {
  width: 100%;
  height: 380px;
  background: #e2e8f0;
  position: relative;
  overflow: hidden;
}

.news-modal-hero-image {
  max-width: 100%;
  max-height: 100%;
  width: auto;
  height: auto;
  object-fit: contain;
  margin: auto;
  display: block;
}

.modal-image-nav {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  z-index: 2;
  width: 44px;
  height: 44px;
  border: 0;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.88);
  color: #0f172a;
  font-size: 28px;
  line-height: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 10px 25px rgba(15, 23, 42, 0.16);
  transition: all 0.2s ease;
}

.modal-image-nav:hover {
  background: #ffffff;
  transform: translateY(-50%) scale(1.05);
}

.modal-image-prev {
  left: 16px;
}

.modal-image-next {
  right: 16px;
}

.news-modal-body {
  padding: 28px 32px 32px;
}

.news-modal-meta-top {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
  margin-bottom: 14px;
}

.news-modal-badge {
  display: inline-flex;
  align-items: center;
  padding: 7px 14px;
  border-radius: 999px;
  background: #eff6ff;
  color: #2563eb;
  font-size: 13px;
  font-weight: 700;
}

.news-modal-date {
  font-size: 14px;
  color: #64748b;
  font-weight: 500;
}

.news-modal-title {
  margin: 0 0 0px;
  font-size: 34px;
  line-height: 1.28;
  font-weight: 800;
  color: #0f172a;
  letter-spacing: -0.02em;
}

.news-modal-author-row {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 22px;
}

.news-modal-author-image {
  width: 54px;
  height: 54px;
  border-radius: 50%;
  object-fit: cover;
  border: 2px solid #e2e8f0;
  flex-shrink: 0;
}

.news-modal-author-label {
  font-size: 12px;
  color: #94a3b8;
  margin-bottom: 2px;
}

.news-modal-author-name {
  font-size: 15px;
  color: #0f172a;
  font-weight: 700;
}

.news-modal-gallery {
  display: flex;
  gap: 10px;
  overflow-x: auto;
  padding-bottom: 4px;
  margin-bottom: 22px;
}

.news-modal-thumb {
  width: 110px;
  height: 86px;
  object-fit: cover;
  border-radius: 14px;
  flex-shrink: 0;
  border: 2px solid transparent;
  cursor: pointer;
}

.news-modal-thumb:hover {
  opacity: 0.5;
}

.news-modal-thumb.active {
  border: 2px solid #2563eb;
}

.news-modal-divider {
  height: 1px;
  background-color: #e2e8f0;
  margin-bottom: 24px;
}

.news-modal-detail {
  font-size: 17px;
  line-height: 2;
  color: #334155;
  white-space: pre-line;
  margin-bottom: 20px;
}

.clickable-image {
  cursor: zoom-in;
}

.image-viewer-overlay {
  position: fixed;
  inset: 0;
  z-index: 10050;
  background: rgba(15, 23, 42, 0.88);
  backdrop-filter: blur(6px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
}

.image-viewer-image {
  max-width: 92vw;
  max-height: 88vh;
  object-fit: contain;
  border-radius: 18px;
  box-shadow: 0 24px 60px rgba(0, 0, 0, 0.35);
}

.image-viewer-close {
  position: absolute;
  top: 18px;
  right: 18px;
  width: 46px;
  height: 46px;
  border: 0;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.14);
  color: #ffffff;
  font-size: 20px;
  line-height: 1;
  cursor: pointer;
  transition: all 0.2s ease;
}

.image-viewer-close:hover {
  background: rgba(255, 255, 255, 0.24);
  transform: translateY(-1px);
}

.modal-image-nav svg {
  width: 20px;
  height: 20px;
  stroke: currentColor;
  stroke-width: 2;
  fill: none;
  display: block;
}

@media (max-width: 991px) {
  .news-slide,
  .news-slider.two-items .news-slide {
    flex: 0 0 calc((100% - 28px) / 2);
    max-width: none;
  }

  .news-slider.one-item .news-slide {
    flex: 0 0 100%;
  }

  .news-slider.one-item .news-card-image {
    min-height: 260px;
  }

  .news-card-image {
    height: 220px;
  }
}

@media (max-width: 767px) {
  .news-slider.one-item .news-card {
    flex-direction: column;
  }

  .news-slider.one-item .news-card-media {
    flex: none;
    padding: 16px 16px 0;
  }

  .news-slider.one-item .news-card-image {
    min-height: 0;
    height: 220px;
  }

  .news-slider.one-item .news-card-body {
    padding: 18px 20px 20px;
  }

  .news-slider.one-item .news-title {
    font-size: 20px;
  }

  .section-header {
    align-items: flex-start;
    flex-direction: column;
  }

  .news-slide,
  .news-slider.one-item .news-slide,
  .news-slider.two-items .news-slide {
    flex: 0 0 100%;
    max-width: none;
  }

  .news-card-image {
    height: 200px;
  }

  .news-title {
    font-size: 20px;
    min-height: auto;
  }

  .news-detail {
    min-height: auto;
  }

  .news-modal-overlay {
    padding: 14px;
  }

  .news-modal {
    max-height: 95vh;
    border-radius: 22px;
  }

  .news-modal-hero {
    height: 240px;
  }

  .news-modal-body {
    padding: 22px 18px 24px;
  }

  .news-modal-title {
    font-size: 26px;
    line-height: 1.35;
  }

  .news-modal-detail {
    font-size: 15px;
    line-height: 1.9;
  }

  .news-modal-thumb {
    width: 90px;
    height: 72px;
  }

  .modal-image-nav {
    width: 40px;
    height: 40px;
    font-size: 24px;
  }

  .modal-image-prev {
    left: 10px;
  }

  .modal-image-next {
    right: 10px;
  }
}
</style>