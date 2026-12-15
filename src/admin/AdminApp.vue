<script setup>
// หน้าจัดการข่าวประชาสัมพันธ์สำหรับเจ้าหน้าที่ (ไม่มี backend)
//  โหมด 1 : เชื่อมต่อโฟลเดอร์ public (Chrome / Edge) -> บันทึกข่าว/ความคืบหน้าลงเครื่องโดยตรง
//  โหมด 2 : เบราว์เซอร์อื่น -> ดาวน์โหลดไฟล์ .zip ไปแตกทับในโฟลเดอร์ public
import { ref, reactive, computed, onMounted } from "vue";
import JSZip from "jszip";
import { images, asset } from "../data/site";

const canPickFolder = typeof window.showDirectoryPicker === "function";
const dirHandle = ref(null); // โฟลเดอร์ public/news
const rootHandle = ref(null); // โฟลเดอร์ public
const tab = ref(location.hash === "#progress" ? "progress" : "news");
const folderName = ref("");
const list = ref([]);
const msg = ref({ type: "", text: "" });
const busy = ref(false);
const thumbs = reactive({}); // path -> objectURL (เมื่อเชื่อมต่อโฟลเดอร์)

const categories = ["ข่าวประชาสัมพันธ์", "กิจกรรม", "การประชุม", "การสัมมนา", "การรับฟังความคิดเห็น"];
const today = () => new Date().toISOString().slice(0, 10);
const blank = () => ({ id: "", title: "", date: today(), category: "ข่าวประชาสัมพันธ์", detail: "", photos: [] });
const form = reactive(blank());
const newFiles = ref([]); // { file, url }
const resize = ref(true);

const flash = (type, text) => (msg.value = { type, text });
const thDate = (d) => {
  const x = new Date(d);
  return isNaN(x) ? d : x.toLocaleDateString("th-TH", { day: "numeric", month: "short", year: "numeric" });
};
const sorted = computed(() => [...list.value].sort((a, b) => new Date(b.date) - new Date(a.date)));
const imgSrc = (p) => thumbs[p] || asset(p);

// ---------- โหลดข้อมูล ----------
async function loadFromSite() {
  try {
    const r = await fetch(asset("news/news.json") + "?t=" + Date.now());
    list.value = r.ok ? await r.json() : [];
  } catch {
    list.value = [];
  }
}

async function readJson(dir, name, fallback) {
  try {
    const f = await (await dir.getFileHandle(name)).getFile();
    return JSON.parse((await f.text()) || "null") ?? fallback;
  } catch {
    return fallback;
  }
}

async function pickFolder() {
  try {
    const h = await window.showDirectoryPicker({ id: "drr-public", mode: "readwrite" });
    let hasNews = true;
    try {
      await h.getDirectoryHandle("news");
    } catch {
      hasNews = false;
    }
    if (!hasNews) {
      let isNewsDir = false;
      try {
        await h.getFileHandle("news.json");
        isNewsDir = true;
      } catch {}
      if (isNewsDir) return flash("err", `คุณเลือกโฟลเดอร์ "${h.name}" — กรุณาเลือกโฟลเดอร์ public ที่อยู่ระดับบนของ news (DRR27-Web\\public)`);
      return flash("err", `โฟลเดอร์ "${h.name}" ไม่มีโฟลเดอร์ news — กรุณาเลือกโฟลเดอร์ DRR27-Web\\public (หรือ dist)`);
    }
    rootHandle.value = h;
    dirHandle.value = await h.getDirectoryHandle("news");
    folderName.value = h.name;
    list.value = await readJson(dirHandle.value, "news.json", []);
    try {
      const dataDir = await h.getDirectoryHandle("data");
      const pj = await readJson(dataDir, "progress.json", null);
      if (pj) setProgress(pj);
    } catch {}
    await loadThumbs();
    flash("ok", `เชื่อมต่อโฟลเดอร์ "${h.name}" แล้ว — ข่าว ${list.value.length} รายการ`);
  } catch (e) {
    if (e.name !== "AbortError") flash("err", "เชื่อมต่อโฟลเดอร์ไม่สำเร็จ: " + e.message);
  }
}

async function getFileByPath(path) {
  // path เช่น "news/2027-01-20_01/01.jpg"  -> อ่านจากโฟลเดอร์ news ที่เลือก
  const parts = path.split("/");
  let d = rootHandle.value;
  for (const p of parts.slice(0, -1)) d = await d.getDirectoryHandle(p);
  return (await d.getFileHandle(parts.at(-1))).getFile();
}

async function loadThumbs() {
  for (const n of list.value)
    for (const p of n.photos || [])
      if (!thumbs[p]) {
        try {
          thumbs[p] = URL.createObjectURL(await getFileByPath(p));
        } catch {}
      }
}

// ---------- ฟอร์ม ----------
function resetForm() {
  Object.assign(form, blank());
  newFiles.value.forEach((f) => URL.revokeObjectURL(f.url));
  newFiles.value = [];
}
function edit(n) {
  resetForm();
  Object.assign(form, JSON.parse(JSON.stringify(n)));
  window.scrollTo({ top: 0, behavior: "smooth" });
}
function addFiles(e) {
  for (const file of e.target.files) if (file.type.startsWith("image/")) newFiles.value.push({ file, url: URL.createObjectURL(file) });
  e.target.value = "";
}
const removeOld = (i) => form.photos.splice(i, 1);
const removeNew = (i) => newFiles.value.splice(i, 1);
function moveOld(i, d) {
  const j = i + d;
  if (j < 0 || j >= form.photos.length) return;
  [form.photos[i], form.photos[j]] = [form.photos[j], form.photos[i]];
}

const previewPhotos = computed(() => [...form.photos.map(imgSrc), ...newFiles.value.map((f) => f.url)]);
const valid = computed(() => form.title.trim() && form.date && form.detail.trim() && previewPhotos.value.length);

// ย่อรูปไม่เกิน 1920px (ไฟล์เล็กลง เว็บโหลดเร็วขึ้น)
async function prepareImage(file) {
  if (!resize.value || file.type === "image/gif") return { blob: file, ext: (file.name.split(".").pop() || "jpg").toLowerCase() };
  const bmp = await createImageBitmap(file);
  const s = Math.min(1, 1920 / Math.max(bmp.width, bmp.height));
  const c = document.createElement("canvas");
  c.width = Math.round(bmp.width * s);
  c.height = Math.round(bmp.height * s);
  const ctx = c.getContext("2d");
  ctx.fillStyle = "#fff";
  ctx.fillRect(0, 0, c.width, c.height);
  ctx.drawImage(bmp, 0, 0, c.width, c.height);
  const blob = await new Promise((r) => c.toBlob(r, "image/jpeg", 0.85));
  return { blob, ext: "jpg" };
}

function makeId() {
  if (form.id) return form.id;
  const used = new Set(list.value.map((n) => n.id));
  for (let i = 1; ; i++) {
    const id = `${form.date}_${String(i).padStart(2, "0")}`;
    if (!used.has(id)) return id;
  }
}

async function save() {
  if (!valid.value) return flash("err", "กรุณากรอก หัวข้อ วันที่ เนื้อหา และเพิ่มรูปอย่างน้อย 1 รูป");
  busy.value = true;
  try {
    const id = makeId();
    // ตั้งชื่อรูปใหม่ต่อจากเลขเดิม
    const maxNo = Math.max(0, ...form.photos.map((p) => parseInt(p.split("/").pop()) || 0));
    const outFiles = [];
    for (const [k, nf] of newFiles.value.entries()) {
      const { blob, ext } = await prepareImage(nf.file);
      outFiles.push({ name: `${String(maxNo + k + 1).padStart(2, "0")}.${ext}`, blob });
    }
    const entry = {
      id,
      title: form.title.trim(),
      date: form.date,
      category: form.category.trim() || "ข่าวประชาสัมพันธ์",
      photos: [...form.photos, ...outFiles.map((f) => `news/${id}/${f.name}`)],
      detail: form.detail.trim(),
    };
    const next = list.value.filter((n) => n.id !== id);
    next.push(entry);
    next.sort((a, b) => new Date(b.date) - new Date(a.date));
    const json = JSON.stringify(next, null, 2);

    if (dirHandle.value) {
      const sub = await dirHandle.value.getDirectoryHandle(id, { create: true });
      for (const f of outFiles) {
        const w = await (await sub.getFileHandle(f.name, { create: true })).createWritable();
        await w.write(f.blob);
        await w.close();
      }
      await writeJson(json);
      list.value = next;
      await loadThumbs();
      flash("ok", `บันทึกข่าว "${entry.title}" เรียบร้อย (โฟลเดอร์รูป: ${id})`);
    } else {
      const zip = new JSZip();
      zip.file("news/news.json", json);
      outFiles.forEach((f) => zip.file(`news/${id}/${f.name}`, f.blob));
      download(await zip.generateAsync({ type: "blob" }), `news_update_${id}.zip`);
      list.value = next;
      flash("ok", "ดาวน์โหลดไฟล์ .zip แล้ว — แตกไฟล์ไปวางทับในโฟลเดอร์ public (หรือ dist) แล้วเลือก Replace");
    }
    resetForm();
  } catch (e) {
    flash("err", "บันทึกไม่สำเร็จ: " + e.message);
  } finally {
    busy.value = false;
  }
}

async function writeJson(json) {
  const w = await (await dirHandle.value.getFileHandle("news.json", { create: true })).createWritable();
  await w.write(json);
  await w.close();
}

async function remove(n) {
  if (!confirm(`ลบข่าว "${n.title}" ?`)) return;
  const next = list.value.filter((x) => x.id !== n.id);
  const json = JSON.stringify(next, null, 2);
  try {
    if (dirHandle.value) {
      await writeJson(json);
      try {
        await dirHandle.value.removeEntry(n.id, { recursive: true });
      } catch {}
      flash("ok", "ลบข่าวเรียบร้อย");
    } else {
      download(new Blob([json], { type: "application/json" }), "news.json");
      flash("ok", "ดาวน์โหลด news.json ใหม่แล้ว — นำไปวางทับไฟล์เดิมในโฟลเดอร์ news");
    }
    list.value = next;
    if (form.id === n.id) resetForm();
  } catch (e) {
    flash("err", "ลบไม่สำเร็จ: " + e.message);
  }
}

function download(blob, name) {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(blob);
  a.download = name;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 2000);
}


// ===================== ความคืบหน้า =====================
const STATUS = [
  { label: "สำเร็จ", color: "green" },
  { label: "กำลังดำเนินการ", color: "blue" },
  { label: "รอดำเนินการ", color: "gray" },
];
const prog = reactive({ participation: [], timelineItems: [], documents: [], updatedAt: "" });
const progDirty = ref(false);
const pdfFiles = reactive({}); // index -> File (อัปโหลดเอกสาร)
const localToday = () => {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
};
function setProgress(j) {
  prog.participation = JSON.parse(JSON.stringify(j.participation || []));
  prog.timelineItems = JSON.parse(JSON.stringify(j.timelineItems || []));
  prog.documents = JSON.parse(JSON.stringify(j.documents || []));
  prog.updatedAt = j.updatedAt || "";
  progDirty.value = false;
}
async function loadProgressFromSite() {
  try {
    const r = await fetch(asset("data/progress.json") + "?t=" + Date.now());
    if (r.ok) setProgress(await r.json());
  } catch {}
}
const markDirty = () => (progDirty.value = true);
const setStatus = (t, label) => {
  t.status = label;
  t.color = STATUS.find((x) => x.label === label)?.color || "gray";
  markDirty();
};
const partPct = (p) => (p.target ? Math.min(100, Math.round((p.current / p.target) * 100)) : 0);
const addPart = () => { prog.participation.push({ label: "", unit: "คน", target: 0, current: 0 }); markDirty(); };
const delPart = (i) => { prog.participation.splice(i, 1); markDirty(); };
const addDoc = () => { prog.documents.push({ title: "", file: "" }); markDirty(); };
const delDoc = (i) => { prog.documents.splice(i, 1); markDirty(); };
function pickPdf(i, e) {
  const f = e.target.files[0];
  if (!f) return;
  const safe = f.name.replace(/[^\w.\-ก-๙ ]/g, "_");
  pdfFiles[i] = { file: f, name: safe };
  prog.documents[i].file = "docs/" + safe;
  markDirty();
}

async function saveProgress() {
  busy.value = true;
  try {
    prog.updatedAt = localToday();
    const json = JSON.stringify(
      { updatedAt: prog.updatedAt, participation: prog.participation, timelineItems: prog.timelineItems, documents: prog.documents },
      null,
      2,
    );
    const uploads = Object.values(pdfFiles);
    if (rootHandle.value) {
      const dataDir = await rootHandle.value.getDirectoryHandle("data", { create: true });
      const w = await (await dataDir.getFileHandle("progress.json", { create: true })).createWritable();
      await w.write(json);
      await w.close();
      if (uploads.length) {
        const docsDir = await rootHandle.value.getDirectoryHandle("docs", { create: true });
        for (const u of uploads) {
          const dw = await (await docsDir.getFileHandle(u.name, { create: true })).createWritable();
          await dw.write(u.file);
          await dw.close();
        }
      }
      flash("ok", "บันทึกความคืบหน้าเรียบร้อย — เปิดหน้าเว็บแล้วกด F5 เพื่อดูผล");
    } else {
      const zip = new JSZip();
      zip.file("data/progress.json", json);
      uploads.forEach((u) => zip.file("docs/" + u.name, u.file));
      download(await zip.generateAsync({ type: "blob" }), `progress_update_${prog.updatedAt}.zip`);
      flash("ok", "ดาวน์โหลดไฟล์ .zip แล้ว — แตกไฟล์ไปวางทับในโฟลเดอร์ public (หรือ dist) แล้วเลือก Replace");
    }
    Object.keys(pdfFiles).forEach((k) => delete pdfFiles[k]);
    progDirty.value = false;
  } catch (e) {
    flash("err", "บันทึกไม่สำเร็จ: " + e.message);
  } finally {
    busy.value = false;
  }
}

onMounted(loadProgressFromSite);
onMounted(loadFromSite);
</script>

<template>
  <div class="min-h-screen pb-16">
    <header class="bg-white border-b border-slate-200 sticky top-0 z-10">
      <div class="max-w-6xl mx-auto px-5 py-3 flex items-center gap-4">
        <img :src="asset(images.logoDRR)" class="h-10" alt="" />
        <div class="flex-1">
          <div class="font-bold text-slate-900">ระบบจัดการเนื้อหาเว็บไซต์</div>
          <div class="text-xs text-slate-500">โครงการจัดทำแผนปฏิบัติราชการของกรมทางหลวงชนบท พ.ศ. 2571 – 2575</div>
        </div>
        <a href="./index.html#new-section" target="_blank" class="text-sm text-blue-600 hover:underline">ดูหน้าเว็บ ↗</a>
      </div>
    </header>

    <main class="max-w-6xl mx-auto px-5 mt-6 space-y-6">
      <!-- ขั้นที่ 1 เชื่อมต่อโฟลเดอร์ -->
      <section class="card">
        <h2 class="h2"><span class="num">1</span> เลือกโฟลเดอร์ข้อมูลเว็บ</h2>
        <div v-if="canPickFolder" class="flex flex-wrap items-center gap-3">
          <button class="btn-primary" @click="pickFolder">📂 เลือกโฟลเดอร์ public</button>
          <span v-if="rootHandle" class="text-green-700 text-sm">✔ เชื่อมต่อ “{{ folderName }}” แล้ว</span>
          <span v-else class="text-sm text-slate-500">
            เลือกโฟลเดอร์ <code>DRR27-Web\public</code> (หรือ <code>dist</code> ของเว็บที่ build แล้ว)
          </span>
        </div>
        <p v-else class="text-sm text-amber-700 bg-amber-50 rounded-lg p-3">
          เบราว์เซอร์นี้บันทึกลงโฟลเดอร์โดยตรงไม่ได้ (แนะนำ Chrome หรือ Edge) — เมื่อกดบันทึก ระบบจะดาวน์โหลดไฟล์ .zip
          ให้นำไปแตกไฟล์วางทับในโฟลเดอร์ public
        </p>
      </section>

      <div v-if="msg.text" class="rounded-xl px-4 py-3 text-sm" :class="msg.type === 'ok' ? 'bg-green-50 text-green-800 border border-green-200' : 'bg-red-50 text-red-700 border border-red-200'">
        {{ msg.text }}
      </div>

      <div class="tabs">
        <button :class="{ on: tab === 'news' }" @click="tab = 'news'">📰 ข่าวประชาสัมพันธ์</button>
        <button :class="{ on: tab === 'progress' }" @click="tab = 'progress'">📊 ความคืบหน้า<span v-if="progDirty" class="dot"></span></button>
      </div>

      <template v-if="tab === 'news'">
      <!-- ขั้นที่ 2 ฟอร์ม -->
      <section class="card">
        <h2 class="h2"><span class="num">2</span> {{ form.id ? "แก้ไขข่าว" : "เพิ่มข่าวใหม่" }}</h2>
        <div class="grid lg:grid-cols-5 gap-6">
          <div class="lg:col-span-3 space-y-4">
            <label class="block">
              <span class="lbl">หัวข้อข่าว *</span>
              <input v-model="form.title" class="inp" placeholder="เช่น จัดงานสัมมนาปฐมนิเทศโครงการ" />
            </label>
            <div class="grid sm:grid-cols-2 gap-4">
              <label class="block">
                <span class="lbl">วันที่ *</span>
                <input v-model="form.date" type="date" class="inp" />
                <span class="text-xs text-slate-500">แสดงบนเว็บเป็น {{ thDate(form.date) }}</span>
              </label>
              <label class="block">
                <span class="lbl">หมวดหมู่</span>
                <input v-model="form.category" list="cats" class="inp" />
                <datalist id="cats"><option v-for="c in categories" :key="c" :value="c" /></datalist>
              </label>
            </div>
            <label class="block">
              <span class="lbl">เนื้อหาข่าว *</span>
              <textarea v-model="form.detail" rows="9" class="inp" placeholder="รายละเอียดข่าว (กด Enter เพื่อขึ้นย่อหน้าใหม่)"></textarea>
            </label>

            <div>
              <span class="lbl">รูปภาพ * (รูปแรกใช้เป็นภาพปกข่าว)</span>
              <div class="flex flex-wrap gap-3 mt-1">
                <div v-for="(p, i) in form.photos" :key="p" class="thumb">
                  <img :src="imgSrc(p)" />
                  <span v-if="i === 0" class="cover">ปก</span>
                  <div class="tools">
                    <button @click="moveOld(i, -1)" title="เลื่อนซ้าย">◀</button>
                    <button @click="moveOld(i, 1)" title="เลื่อนขวา">▶</button>
                    <button @click="removeOld(i)" title="ลบ">✕</button>
                  </div>
                </div>
                <div v-for="(f, i) in newFiles" :key="f.url" class="thumb new">
                  <img :src="f.url" />
                  <span v-if="!form.photos.length && i === 0" class="cover">ปก</span>
                  <div class="tools"><button @click="removeNew(i)" title="ลบ">✕</button></div>
                </div>
                <label class="thumb add">
                  <input type="file" accept="image/*" multiple class="hidden" @change="addFiles" />
                  <span>＋<br /><small>เพิ่มรูป</small></span>
                </label>
              </div>
              <label class="flex items-center gap-2 mt-3 text-sm text-slate-600">
                <input type="checkbox" v-model="resize" /> ย่อรูปให้ไม่เกิน 1920px อัตโนมัติ (แนะนำ)
              </label>
            </div>

            <div class="flex gap-3 pt-2">
              <button class="btn-primary" :disabled="busy || !valid" @click="save">
                {{ busy ? "กำลังบันทึก..." : dirHandle ? "💾 บันทึกข่าว" : "⬇ บันทึก (ดาวน์โหลด .zip)" }}
              </button>
              <button class="btn" @click="resetForm">ล้างฟอร์ม</button>
            </div>
          </div>

          <!-- ตัวอย่าง -->
          <div class="lg:col-span-2">
            <span class="lbl">ตัวอย่างการแสดงผล</span>
            <article class="preview">
              <img v-if="previewPhotos[0]" :src="previewPhotos[0]" class="w-full h-48 object-cover rounded-xl" />
              <div v-else class="w-full h-48 rounded-xl bg-slate-100 flex items-center justify-center text-slate-400 text-sm">ภาพปก</div>
              <div class="flex items-center gap-2 mt-4 text-sm text-slate-500">
                <span class="badge">{{ form.category || "ข่าวประชาสัมพันธ์" }}</span>• {{ thDate(form.date) }}
              </div>
              <h3 class="mt-3 text-lg font-extrabold text-slate-900 leading-snug line-clamp-2">{{ form.title || "หัวข้อข่าว" }}</h3>
              <p class="mt-2 text-sm text-slate-500 line-clamp-3 whitespace-pre-line">{{ form.detail || "เนื้อหาข่าว..." }}</p>
              <div class="text-right text-sm font-bold text-blue-600 mt-3">อ่านเพิ่มเติม →</div>
            </article>
          </div>
        </div>
      </section>

      <!-- ขั้นที่ 3 รายการข่าว -->
      <section class="card">
        <h2 class="h2"><span class="num">3</span> ข่าวทั้งหมด ({{ list.length }})</h2>
        <p v-if="!list.length" class="text-slate-400 text-sm">ยังไม่มีข่าว</p>
        <div class="divide-y divide-slate-100">
          <div v-for="n in sorted" :key="n.id" class="flex items-center gap-4 py-3">
            <img :src="imgSrc(n.photos?.[0])" class="w-24 h-16 object-cover rounded-lg bg-slate-100 shrink-0" />
            <div class="flex-1 min-w-0">
              <div class="font-semibold text-slate-900 truncate">{{ n.title }}</div>
              <div class="text-xs text-slate-500">{{ thDate(n.date) }} · {{ n.category }} · {{ n.photos?.length || 0 }} รูป · {{ n.id }}</div>
            </div>
            <button class="btn" @click="edit(n)">แก้ไข</button>
            <button class="btn text-red-600" @click="remove(n)">ลบ</button>
          </div>
        </div>
      </section>
      </template>

      <!-- ===================== แท็บความคืบหน้า ===================== -->
      <template v-else>
        <section class="card">
          <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <h2 class="h2 !mb-0"><span class="num">2</span> การสร้างการมีส่วนร่วม</h2>
            <span class="text-xs text-slate-500" v-if="prog.updatedAt">ข้อมูล ณ {{ thDate(prog.updatedAt) }}</span>
          </div>
          <div class="overflow-x-auto">
            <table class="tbl">
              <thead><tr><th>กิจกรรม</th><th class="w-28">ดำเนินการแล้ว</th><th class="w-28">เป้าหมาย</th><th class="w-24">หน่วย</th><th class="w-40">ความคืบหน้า</th><th class="w-10"></th></tr></thead>
              <tbody>
                <tr v-for="(p, i) in prog.participation" :key="i">
                  <td><input v-model="p.label" class="inp" @input="markDirty" /></td>
                  <td><input v-model.number="p.current" type="number" min="0" class="inp num-in hl" @input="markDirty" /></td>
                  <td><input v-model.number="p.target" type="number" min="0" class="inp num-in" @input="markDirty" /></td>
                  <td><input v-model="p.unit" class="inp" @input="markDirty" /></td>
                  <td>
                    <div class="pbar"><i :class="{ done: partPct(p) >= 100 }" :style="{ width: partPct(p) + '%' }"></i></div>
                    <span class="text-xs text-slate-500">{{ partPct(p) }}%</span>
                  </td>
                  <td><button class="x" title="ลบแถว" @click="delPart(i)">✕</button></td>
                </tr>
              </tbody>
            </table>
          </div>
          <button class="btn mt-3" @click="addPart">＋ เพิ่มกิจกรรม</button>
        </section>

        <section class="card">
          <h2 class="h2"><span class="num">3</span> สถานะการส่งมอบงานรายงวด</h2>
          <div class="space-y-4">
            <div v-for="t in prog.timelineItems" :key="t.id" class="tl-row" :class="t.color">
              <div class="grid md:grid-cols-6 gap-3">
                <label class="md:col-span-2"><span class="lbl">ชื่องวด</span><input v-model="t.title" class="inp" @input="markDirty" /></label>
                <label><span class="lbl">กำหนดส่ง</span><input v-model="t.date" class="inp" placeholder="เช่น 9 ก.พ. 2570" @input="markDirty" /></label>
                <label><span class="lbl">ภายใน (วัน)</span><input v-model="t.days" class="inp num-in" placeholder="เช่น 90" @input="markDirty" /></label>
                <label class="md:col-span-2"><span class="lbl">สถานะ</span>
                  <div class="seg">
                    <button v-for="st in STATUS" :key="st.label" :class="[st.color, { on: t.status === st.label }]" @click="setStatus(t, st.label)">{{ st.label }}</button>
                  </div>
                </label>
                <label class="md:col-span-6"><span class="lbl">รายละเอียด</span><input v-model="t.desc" class="inp" @input="markDirty" /></label>
              </div>
            </div>
          </div>
        </section>

        <section class="card">
          <h2 class="h2"><span class="num">4</span> เอกสารดาวน์โหลด</h2>
          <p class="text-sm text-slate-500 mb-3">วางลิงก์ (SharePoint / Google Drive) หรือกด “อัปโหลด PDF” เพื่อเก็บไฟล์ไว้ในเว็บ · เว้นว่าง = แสดง “เร็ว ๆ นี้”</p>
          <div class="space-y-3">
            <div v-for="(d, i) in prog.documents" :key="i" class="grid md:grid-cols-12 gap-3 items-end">
              <label class="md:col-span-5"><span class="lbl">ชื่อเอกสาร</span><input v-model="d.title" class="inp" @input="markDirty" /></label>
              <label class="md:col-span-5"><span class="lbl">ลิงก์ / ไฟล์</span><input v-model="d.file" class="inp" placeholder="https://... หรือ docs/ชื่อไฟล์.pdf" @input="markDirty" /></label>
              <div class="md:col-span-2 flex gap-2">
                <label class="btn cursor-pointer whitespace-nowrap">อัปโหลด PDF<input type="file" accept=".pdf,application/pdf" class="hidden" @change="pickPdf(i, $event)" /></label>
                <button class="x" title="ลบ" @click="delDoc(i)">✕</button>
              </div>
            </div>
          </div>
          <button class="btn mt-3" @click="addDoc">＋ เพิ่มเอกสาร</button>
        </section>

        <div class="savebar">
          <span class="text-sm" :class="progDirty ? 'text-amber-700' : 'text-slate-500'">{{ progDirty ? "มีการแก้ไขที่ยังไม่บันทึก" : "ไม่มีการเปลี่ยนแปลง" }}</span>
          <button class="btn-primary" :disabled="busy" @click="saveProgress">
            {{ busy ? "กำลังบันทึก..." : rootHandle ? "💾 บันทึกความคืบหน้า" : "⬇ บันทึก (ดาวน์โหลด .zip)" }}
          </button>
        </div>
      </template>
    </main>
  </div>
</template>

<style scoped>
.card { background: #fff; border-radius: 1rem; border: 1px solid #e2e8f0; padding: 1.5rem; box-shadow: 0 1px 2px rgba(0,0,0,.05); }
</style>
<style>
#admin { font-size: 15px; color: #0f172a; }
#admin .h2 { display: flex; align-items: center; gap: 10px; font-size: 18px; font-weight: 700; margin-bottom: 16px; }
#admin .num { width: 28px; height: 28px; border-radius: 999px; background: #2563eb; color: #fff; display: inline-flex; align-items: center; justify-content: center; font-size: 14px; }
#admin .lbl { display: block; font-size: 14px; font-weight: 600; color: #334155; margin-bottom: 6px; }
#admin .inp { width: 100%; border: 1px solid #cbd5e1; border-radius: 10px; padding: 9px 12px; background: #fff; outline: none; }
#admin .inp:focus { border-color: #60a5fa; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12); }
#admin .btn-primary { background: #2563eb; color: #fff; border-radius: 10px; padding: 9px 18px; font-weight: 600; }
#admin .btn-primary:hover { background: #1d4ed8; }
#admin .btn-primary:disabled { opacity: 0.45; cursor: not-allowed; }
#admin .btn { border: 1px solid #cbd5e1; background: #fff; border-radius: 10px; padding: 7px 14px; font-size: 14px; }
#admin .btn:hover { background: #f8fafc; }
#admin code { background: #f1f5f9; padding: 1px 6px; border-radius: 6px; font-size: 13px; }
#admin .thumb { position: relative; width: 120px; height: 90px; border-radius: 12px; overflow: hidden; border: 1px solid #e2e8f0; background: #f8fafc; }
#admin .thumb img { width: 100%; height: 100%; object-fit: cover; }
#admin .thumb.new { outline: 2px solid #93c5fd; }
#admin .thumb .cover { position: absolute; left: 6px; top: 6px; background: #2563eb; color: #fff; font-size: 11px; padding: 1px 7px; border-radius: 999px; }
#admin .thumb .tools { position: absolute; inset: auto 0 0 0; display: flex; justify-content: center; gap: 4px; padding: 4px; background: rgba(15, 23, 42, 0.55); opacity: 0; transition: opacity 0.2s; }
#admin .thumb:hover .tools { opacity: 1; }
#admin .thumb .tools button { color: #fff; font-size: 12px; width: 26px; height: 22px; border-radius: 6px; background: rgba(255, 255, 255, 0.15); }
#admin .thumb.add { display: flex; align-items: center; justify-content: center; text-align: center; cursor: pointer; border-style: dashed; color: #2563eb; font-size: 24px; line-height: 1.1; }
#admin .preview { border: 1px solid #e2e8f0; border-radius: 22px; padding: 16px; background: #fff; box-shadow: 0 6px 18px rgba(0, 76, 255, 0.04); }
#admin .badge { background: #eff6ff; color: #2563eb; font-weight: 600; padding: 5px 10px; border-radius: 999px; font-size: 12px; }
#admin .tabs { display: flex; gap: 8px; }
#admin .tabs button { position: relative; padding: 10px 18px; border-radius: 12px; font-weight: 600; background: #fff; border: 1px solid #e2e8f0; color: #475569; }
#admin .tabs button.on { background: #2563eb; border-color: #2563eb; color: #fff; }
#admin .tabs .dot { position: absolute; top: 6px; right: 6px; width: 8px; height: 8px; border-radius: 50%; background: #f59e0b; }
#admin .tbl { width: 100%; border-collapse: separate; border-spacing: 0 6px; }
#admin .tbl th { text-align: left; font-size: 13px; color: #64748b; font-weight: 600; padding: 0 6px; }
#admin .tbl td { padding: 0 6px; vertical-align: middle; }
#admin .num-in { text-align: right; }
#admin .num-in.hl { border-color: #93c5fd; background: #eff6ff; font-weight: 700; color: #1d4ed8; }
#admin .pbar { height: 8px; background: #e2e8f0; border-radius: 99px; overflow: hidden; }
#admin .pbar i { display: block; height: 100%; background: #3b82f6; border-radius: 99px; }
#admin .pbar i.done { background: #16a34a; }
#admin .x { width: 34px; height: 34px; border-radius: 10px; border: 1px solid #fecaca; color: #dc2626; background: #fff; }
#admin .tl-row { border: 1px solid #e2e8f0; border-left: 5px solid #cbd5e1; border-radius: 14px; padding: 14px; }
#admin .tl-row.green { border-left-color: #16a34a; } #admin .tl-row.blue { border-left-color: #2563eb; }
#admin .seg { display: flex; gap: 6px; flex-wrap: wrap; }
#admin .seg button { padding: 8px 12px; border-radius: 10px; font-size: 13px; border: 1px solid #e2e8f0; background: #fff; color: #475569; }
#admin .seg button.on.green { background: #16a34a; border-color: #16a34a; color: #fff; }
#admin .seg button.on.blue { background: #2563eb; border-color: #2563eb; color: #fff; }
#admin .seg button.on.gray { background: #64748b; border-color: #64748b; color: #fff; }
#admin .savebar { position: sticky; bottom: 16px; display: flex; justify-content: space-between; align-items: center; gap: 12px; padding: 14px 18px; border-radius: 16px; background: rgba(255,255,255,.92); border: 1px solid #e2e8f0; box-shadow: 0 10px 30px -10px rgba(15,35,95,.25); }
</style>
