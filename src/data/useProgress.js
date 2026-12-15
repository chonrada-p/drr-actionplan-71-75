// ข้อมูลความคืบหน้า โหลดจาก public/data/progress.json ขณะเปิดเว็บ
// => แก้ผ่านหน้า admin.html (แท็บ "ความคืบหน้า") ได้โดยไม่ต้องแก้โค้ด
// ค่าใน progress.js ใช้เป็นค่าเริ่มต้น กรณีโหลดไฟล์ไม่ได้
import { reactive } from "vue";
import { asset } from "./site";
import * as defaults from "./progress";

export const progress = reactive({
  participation: defaults.participation,
  timelineItems: defaults.timelineItems,
  documents: defaults.documents,
  updatedAt: "",
  loaded: false,
});

let pending = null;
export function loadProgress() {
  if (!pending) {
    pending = fetch(asset("data/progress.json") + "?t=" + Date.now())
      .then((r) => (r.ok ? r.json() : null))
      .then((j) => {
        if (!j) return;
        for (const k of ["participation", "timelineItems", "documents", "updatedAt"])
          if (j[k] !== undefined) progress[k] = j[k];
      })
      .catch(() => {})
      .finally(() => (progress.loaded = true));
  }
  return progress;
}
