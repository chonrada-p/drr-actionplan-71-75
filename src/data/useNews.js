// โหลดข่าวจาก public/news/news.json ขณะเปิดเว็บ
// => เพิ่มข่าวได้โดยไม่ต้องแก้โค้ด (ใช้หน้า admin.html หรือแก้ news.json ตรง ๆ)
import { ref } from "vue";
import { asset } from "./site";

const news = ref([]);
const loaded = ref(false);
let pending = null;

export function useNews() {
  if (!pending) {
    pending = fetch(asset("news/news.json") + "?t=" + Date.now())
      .then((r) => (r.ok ? r.json() : []))
      .then((list) => {
        news.value = (Array.isArray(list) ? list : []).map((n) => ({
          ...n,
          photos: (n.photos || []).map(asset),
        }));
      })
      .catch(() => (news.value = []))
      .finally(() => (loaded.value = true));
  }
  return { news, loaded };
}
