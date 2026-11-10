# Anti-Slop Code & UI/UX Engineering Protocol

## 1. Philosophical Overview

**AI Code & Visual Slop** adalah keluaran AI yang secara teknis berfungsi atau terlihat sekadar "jadi", tetapi memiliki cacat kualitas berupa:
1. **Code Slop:** *Bloat*, abstraksi berlebihan, *boilerplate* repetitif, *over-engineering*, dan arsitektur yang buruk.
2. **Visual Slop:** Tampilan UI klise, skema warna *generic* (seperti efek *purple/cyan gradient* default AI), kurangnya hierarki visual, margin/padding acak, serta komponen UI tanpa micro-interactions.

Dokumen ini mendefinisikan aturan ketat (*unslop protocol*) agar AI Agent menghasilkan kode yang bersih, efisien, modern, serta antarmuka (UI/UX) yang estetik, intuitif, dan *polished*.

---

## 2. Tren Evolusi "Slop" Kode & UI AI dari Zaman ke Zaman

| Era LLM | Ciri Khas Code Slop | Ciri Khas Visual/UI Slop | Cara Anti-Slop (Solusi Modern) |
| :--- | :--- | :--- | :--- |
| **Generasi Awal (2022 - 2023)**<br>*(GPT-3.5 / Early Models)* | • Kode monolitik & spaghetti.<br>• Variable `data1`, `tmp`.<br>• Tidak ada error handling. | • CSS vanilla tanpa struktur.<br>• Teks polos tanpa margin.<br>• Elemen form tanpa styling. | • Refactoring ke komponen modular.<br>• Tipe data ketat (*TypeScript*).<br>• Penggunaan CSS Utility-First (Tailwind). |
| **Generasi Menengah (2023 - 2024)**<br>*(GPT-4 / Early Claude 3)* | • Over-commenting pada setiap baris.<br>• Try-catch kosong.<br>• Wrapper `div` bertumpuk (*div soup*). | • *Purple/Blue Gradient* generik.<br>• Card dengan shadow tebal & kaku.<br>• Penggunaan icon tak proporsional.<br>• Tidak ada state (Hover/Active/Focus). | • Hapus komentar tak esensial.<br>• Minimalisir pembungkusan DOM.<br>• Sistem warna berdasar token/semantic.<br>• Micro-interactions & state UI lengkap. |
| **Generasi Modern (2025 - 2026)**<br>*(Agentic AI Era)* | • Arsitektur *over-engineered*.<br>• Dependensi berlebihan.<br>• Mocking data manual yang berantakan. | • Komponen UI generik tanpa identitas merek.<br>• Tata letak tidak responsif.<br>• Tipografi tanpa hierarki yang jelas. | • *KISS (Keep It Simple, Stupid)*.<br>• Komponen UI kustom berbasis token & standar industri.<br>• Design System & Responsive-first. |

---

## 3. Anti-Slop Code Standard (Core Principles)

1. **No Redundant Abstractions:** Jangan buat fungsi/utility jika hanya dipakai sekali dan mempersulit keterbacaan.
2. **Strict Typing & Schema Validation:** Wajib menggunakan TypeScript (strict mode) atau Type Hints (Python) serta validasi skema (Zod, Pydantic).
3. **Clean Architecture:** Pisahkan UI (*View*), Business Logic (*Hooks/Services*), dan State (*Store/Context*).
4. **Zero Boilerplate Comments:** Hapus komentar seperti `// Import React`, `// Set state variable`, dsb. Dokumentasikan hanya logika bisnis yang kompleks (*Why*, bukan *What*).
5. **Modern Syntax First:** Gunakan fitur sintaksis modern (e.g., Optional Chaining, Nullish Coalescing, Async/Await, Array methods modern).

---

## 4. Visual & UI/UX Anti-Slop Protocol (UI Estetik & Modern)

Untuk mencegah tampilan UI buatan AI yang generik dan kaku, AI Agent wajib mematuhi panduan desain berikut:

### 4.1. Color Palette & Aesthetics (Hapus AI Generic Palette)
* **Dilarang:** Menggunakan kombinasi warna `indigo-600` ke `purple-600` gradient secara asal pada latar belakang utama.
* **Gunakan:** 
  * Palet warna berbasis **Semantic Tokens** (Primary, Secondary, Background, Surface, Muted, Accent).
  * Latar belakang modern: High-contrast Dark Mode (`zinc-950` / `slate-950`) atau Soft Warm Light Mode (`neutral-50` / `stone-50`).
  * Kontras warna yang memenuhi standar aksesibilitas WCAG AA (rasio kontras 4.5:1 untuk teks).

### 4.2. Tipografi & Hierarki Visual
* **Variasi Ukuran & Bobot:** Gunakan minimal 3 tingkat hierarki yang jelas (Header `text-2xl font-bold`, Subheader `text-sm font-semibold text-muted`, Body `text-sm text-regular`).
* **Font Stacking:** Gunakan font modern (Inter, Geist, Plus Jakarta Sans, atau System Font Stack) dengan *letter-spacing* yang disesuaikan (`tracking-tight` untuk heading).

### 4.3. Layout, Spacing & Depth (Anti-Div Soup)
* **Aturan Kontainer:** Manfaatkan `grid` dan `flex` dengan `gap-*` yang konsisten (kelipatan 4: `gap-2`, `gap-4`, `gap-6`).
* **Kedalaman (Depth):** Ganti `shadow-2xl` yang tebal dengan *subtle borders* (`border border-white/10` atau `border-neutral-200`) digabung dengan `backdrop-blur` jika menggunakan gaya translucent/glassmorphism.
* **Rounded Corners:** Gunakan radius border yang proporsional (`rounded-xl` atau `rounded-2xl` untuk card, `rounded-lg` untuk button/input).

### 4.4. Interactive States & Micro-Interactions
Setiap elemen interaktif (tombol, input, card yang dapat diklik) wajib memiliki state berikut:
* **Hover:** Transisi halus (`transition-all duration-200 hover:bg-... hover:scale-[1.02]`).
* **Focus/Active:** Focus ring yang jelas untuk aksesibilitas keyboard (`focus-visible:ring-2 focus-visible:ring-offset-2`).
* **Loading State:** Skeleton loader atau spinner halus ketika memproses data, bukan halaman kosong.
* **Empty State:** Desain khusus untuk kondisi data kosong (dengan ilustrasi/ikon minimalis dan tombol Call-to-Action).

---

## 5. Adaptasi Berdasarkan Konteks Aplikasi (App-Specific Context)

AI Agent harus menyesuaikan kode dan antarmuka berdasarkan jenis aplikasi yang diinstruksikan dalam prompt:

### A. Dashboard / SaaS App
* **Fokus Kode:** Data fetching yang efisien (SWR/TanStack Query), caching, pagination, dan state management modular.
* **Fokus UI/UX:** High data density, sidebar navigasi collapsing, kartu ringkasan kinerjanya (*KPI Cards*) dengan indikator status (Badge hijau/merah), serta grafik data yang bersih (Recharts/Chart.js dengan warna disesuaikan).

### B. E-Commerce / Marketplace
* **Fokus Kode:** State keranjang belanja yang persisten, optimasi gambar/asset loading (*lazy loading*), serta validasi form checkout.
* **Fokus UI/UX:** Grid produk yang rapi, *sticky navigation*, badge status stok/diskon yang menonjol, gallery produk dengan preview thumbnail, serta CTA (Call To Action) yang jelas.

### C. Landing Page / Marketing Site
* **Fokus Kode:** Performance (SEO, Core Web Vitals), zero heavy JS-bundles.
* **Fokus UI/UX:** Hero section dengan proposisi nilai yang kuat, testimonial marquee/grid, tabel komparasi fitur, animasi scroll interaktif (Framer Motion / Tailwind Animate), serta kontras CTA yang tinggi.

### D. Real-Time / Chat / Utility App
* **Fokus Kode:** WebSocket/Event-listeners management, cleanup on unmount, pencatatan log error.
* **Fokus UI/UX:** Auto-scroll ke pesan terbaru, indikator *typing*, avatar pengguna, status koneksi (online/offline badge), dan layout fleksibel yang menyesuaikan ukuran layar (*responsive chat window*).

---

## 6. Execution Checklist untuk AI Agent

Sebelum menghasilkan kode akhir, AI Agent wajib memeriksa:
- [ ] Apakah ada variabel, impor, atau fungsi yang tidak terpakai? *(Jika ada, hapus)*.
- [ ] Apakah komponen UI memiliki state Hover, Focus, dan Active? *(Jika tidak, tambahkan)*.
- [ ] Apakah ada komentar berlebihan yang hanya menjelaskan sintaks standar? *(Jika ada, hapus)*.
- [ ] Apakah layout responsif di tampilan Mobile, Tablet, dan Desktop? *(Gunakan breakpoint `sm:`, `md:`, `lg:`, `xl:`)*.
- [ ] Apakah skema warna terasa generik/AI-slop? *(Gantikan dengan sistem warna berdedikasi)*.