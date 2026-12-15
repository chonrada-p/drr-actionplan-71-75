import { defineConfig } from "vite";
import vue from "@vitejs/plugin-vue";
import { resolve } from "path";

// base "./" = ไฟล์ใน dist/ นำไปวางที่ server/โฟลเดอร์ใดก็ได้
// npm run build          -> dist/           (เว็บปกติ + หน้า admin.html)
// npm run build:artifact -> dist-artifact/  (สำหรับโฮสต์บน claude.ai: ไม่มีหน้า admin / ไม่ฝัง Google Maps)
// npm run build:public   -> dist-public/    (เว็บสาธารณะ เช่น Netlify: ไม่มีหน้า admin และปุ่มแก้ไข)
export default defineConfig(({ mode, command }) => {
  const noAdmin = mode === "artifact" || mode === "public";
  return {
  // ตอนรันบนเครื่อง (npm run dev): http://localhost:8185/drr-actionplan/
  // ตอน build: "./" = วางที่ server/GitHub Pages path ใดก็ได้
  base: command === "serve" ? "/drr-actionplan/" : "./",
  plugins: [vue()],
  // พอร์ตของเว็บนี้ (แยกจาก Link3 ที่ใช้ 5173)
  server: { port: 8185, strictPort: true },
  preview: { port: 4180 },
  build: {
    outDir: mode === "artifact" ? "dist-artifact" : mode === "public" ? "dist-public" : "dist",
    rollupOptions: {
      input:
        noAdmin
          ? { main: resolve(__dirname, "index.html") }
          : {
              main: resolve(__dirname, "index.html"),
              admin: resolve(__dirname, "admin.html"), // หน้าเพิ่มข่าวสำหรับเจ้าหน้าที่
            },
    },
  },
};
});
