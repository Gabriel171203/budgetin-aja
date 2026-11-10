# PRD — Aplikasi Keuangan Mahasiswa

**Nama sementara:** MahasiswaKu  
**Platform:** Mobile App (Android & iOS)  
**Target utama:** Mahasiswa  
**Status:** Product Requirement Document  
**Versi:** 1.0  
**Tanggal:** 5 Oktober 2026

---

## 1. Product Overview

### 1.1 Latar Belakang

Mahasiswa biasanya memiliki kondisi keuangan yang cukup terbatas. Sumber uang bisa berasal dari uang bulanan orang tua, beasiswa, pekerjaan freelance, part-time, bisnis kecil, atau sumber lainnya.

Pengeluaran mahasiswa juga cukup beragam:

- Makan
- Transportasi
- Kos
- Pulsa dan internet
- Tugas kuliah
- Nongkrong
- Subscription
- Kebutuhan organisasi
- Kebutuhan akademik
- Keperluan mendadak

Banyak mahasiswa mengetahui jumlah uang yang tersisa di rekening atau e-wallet, tetapi tidak mengetahui kenapa uang tersebut bisa berkurang begitu cepat.

Aplikasi ini dibuat untuk membantu mahasiswa mengelola keuangan dengan cara yang sederhana, intuitif, visual, dan tidak serumit aplikasi finansial profesional.

---

## 2. Product Vision

> Membantu mahasiswa mengontrol uang mereka dengan cara yang sederhana, jelas, visual, dan realistis.

Aplikasi tidak bertujuan membuat mahasiswa menjadi ahli finansial. Fokus utamanya adalah:

**Catat → Pahami → Atur → Evaluasi**

---

## 3. Problem Statement

### Problem 1 — Tidak tahu uang habis ke mana

Mahasiswa hanya melihat saldo rekening:

> "Tadi masih Rp500 ribu, kok sekarang tinggal Rp200 ribu?"

Tetapi tidak mengetahui total pengeluaran berdasarkan kategori.

### Problem 2 — Sulit mengatur uang bulanan

Contoh mahasiswa mendapatkan Rp2.000.000/bulan, tetapi tidak mengetahui:

- Berapa untuk makan
- Berapa untuk transportasi
- Berapa untuk kebutuhan kuliah
- Berapa yang boleh digunakan untuk hiburan
- Berapa yang sebaiknya ditabung

### Problem 3 — Pengeluaran kecil tidak terasa

Contoh:

| Pengeluaran | Nominal |
|---|---:|
| Kopi | Rp20.000 |
| Snack | Rp15.000 |
| Ongkir | Rp15.000 |
| Pulsa | Rp25.000 |
| Nongkrong | Rp30.000 |

Masing-masing terlihat kecil, tetapi jika sering dilakukan dapat menjadi pengeluaran besar.

### Problem 4 — Tidak tahu apakah uang akan cukup

Mahasiswa ingin mengetahui:

> "Kalau saya terus menggunakan uang seperti sekarang, apakah uang saya cukup sampai akhir bulan?"

### Problem 5 — Aplikasi keuangan terlalu kompleks

Sebagian aplikasi memiliki terlalu banyak fitur seperti investasi, saham, cryptocurrency, insurance, dan loan.

Mahasiswa pada dasarnya membutuhkan jawaban sederhana:

> "Saya punya uang berapa, sudah dipakai berapa, dan masih boleh menghabiskan berapa?"

---

## 4. Target User

### 4.1 Primary User

Mahasiswa usia 17–25 tahun, terutama:

- Mahasiswa S1
- Mahasiswa rantau
- Mahasiswa yang menerima uang bulanan
- Mahasiswa yang menggunakan beberapa rekening/e-wallet
- Mahasiswa dengan pemasukan terbatas

### 4.2 Secondary User

Mahasiswa yang:

- Bekerja freelance
- Memiliki bisnis kecil
- Menerima beasiswa
- Memiliki pekerjaan part-time
- Tinggal sendiri/kos

---

## 5. User Persona

### Persona 1 — Mahasiswa Perantauan

**Nama:** Kevin  
**Usia:** 20  
**Status:** Mahasiswa semester 4  
**Pendapatan:** Rp2.500.000/bulan

**Masalah:** Sering kehabisan uang sebelum akhir bulan.

**Kebutuhan:**

- Budget makan
- Tracking pengeluaran
- Mengetahui sisa uang
- Reminder

### Persona 2 — Mahasiswa Organisasi

**Nama:** Daniel  
**Usia:** 21  
**Status:** Mahasiswa semester 6

Memiliki:

- Uang bulanan
- Uang kegiatan organisasi
- Pendapatan freelance

**Masalah:** Uang pribadi dan uang kegiatan sering tercampur.

**Kebutuhan:**

- Multiple wallet
- Kategori
- Laporan

### Persona 3 — Mahasiswa Freelance

**Nama:** Michael  
**Usia:** 22

Pendapatan tidak tetap.

Contoh:

- Januari: Rp1.500.000
- Februari: Rp3.000.000
- Maret: Rp800.000

**Kebutuhan:**

- Income tracking
- Budget fleksibel
- Financial projection

---

## 6. Product Goals

### Primary Goals

1. Membantu mahasiswa mencatat pemasukan dan pengeluaran.
2. Membantu mahasiswa mengetahui kondisi keuangannya.
3. Membantu mahasiswa membuat dan mengikuti budget.
4. Membantu mahasiswa mengontrol pengeluaran.
5. Membantu mahasiswa mengetahui apakah uang cukup sampai akhir bulan.
6. Membantu mahasiswa membangun kebiasaan finansial yang lebih baik.
7. Menyediakan dashboard visual yang mempermudah analisis keuangan.

---

## 7. Non-Goals

Pada MVP, aplikasi tidak menyediakan:

- Investasi
- Trading
- Cryptocurrency
- Pinjaman
- Paylater
- Transfer uang antarbank
- Pembayaran tagihan
- Rekening bank
- Kartu kredit
- Financial advisor manusia

Tujuannya supaya produk tetap fokus pada pengelolaan keuangan pribadi mahasiswa.

---

# 8. Core Value Proposition

Aplikasi harus menjawab tiga pertanyaan utama:

### 1. Berapa uang saya sekarang?

**Total Balance**

### 2. Uang saya digunakan untuk apa?

**Expense Breakdown**

### 3. Apakah uang saya cukup?

**Financial Forecast**

Tambahan:

### 4. Apakah kondisi keuangan saya membaik?

**Financial Analytics**

---

# 9. Product Design Principles

Aplikasi harus mengikuti prinsip:

**Simple → Understandable → Actionable**

Pengguna tidak perlu memahami istilah finansial yang rumit.

Contoh, jangan hanya menampilkan:

> Expense Ratio: 68.4%

Lebih baik:

> **Kamu sudah menggunakan 68% budget bulan ini.**  
> Sisa budget: **Rp640.000**

Informasi harus menjawab pertanyaan pengguna, bukan hanya menampilkan angka.

### Prinsip tambahan

- Input transaksi harus cepat.
- Informasi paling penting harus berada di bagian atas.
- Chart harus memiliki tujuan yang jelas.
- Setiap visualisasi harus menghasilkan insight yang bisa dipahami.
- Jangan membuat dashboard terlalu padat.
- Warna digunakan untuk membantu pemahaman, bukan dekorasi.
- Bahasa aplikasi harus natural dan mudah dimengerti mahasiswa.

---

# 10. Core Features

## 10.1 Authentication

User dapat:

- Register
- Login
- Logout
- Forgot password
- Login dengan Google

### User Data

```text
users
- id
- name
- email
- password_hash
- profile_photo
- created_at
- updated_at
```

---

# 11. Onboarding

Setelah register, user diarahkan ke onboarding.

### Step 1 — Status

**Apa status kamu?**

- Mahasiswa
- Mahasiswa + kerja
- Mahasiswa + freelance

### Step 2 — Pendapatan

**Berapa rata-rata pemasukan bulanan?**

Contoh:

> Rp2.000.000

### Step 3 — Sumber Uang

Multiple choice:

- Orang tua
- Beasiswa
- Freelance
- Part-time
- Bisnis
- Lainnya

### Step 4 — Tujuan Finansial

- Mengontrol pengeluaran
- Menabung
- Menghindari kehabisan uang
- Mengatur uang bulanan
- Membayar kebutuhan kuliah

---

# 12. Dashboard

Dashboard adalah halaman utama dan harus menjadi pusat informasi kondisi keuangan pengguna.

## 12.1 Struktur Dashboard

```text
HOME
│
├── Greeting
│
├── Total Balance
│
├── Income / Expense
│
├── Financial Forecast
│
├── Daily Spending Limit
│
├── Cash Flow Chart
│
├── Expense Category Chart
│
├── Budget Progress
│
├── Financial Insight
│
└── Recent Transactions
```

## 12.2 Contoh Dashboard

```text
┌──────────────────────────────┐
│ Selamat datang, Gabriel      │
│ Oktober 2026                 │
├──────────────────────────────┤
│                              │
│ Total Saldo                  │
│ Rp1.850.000                  │
│                              │
│ + Rp2.500.000    - Rp650.000│
│ Income             Expense   │
├──────────────────────────────┤
│                              │
│ Batas harian                 │
│ Rp61.600 / hari              │
│                              │
├──────────────────────────────┤
│                              │
│ Pengeluaran Bulan Ini        │
│                              │
│       [ LINE CHART ]         │
│                              │
├──────────────────────────────┤
│                              │
│ Pengeluaran berdasarkan      │
│ kategori                     │
│                              │
│       [ DONUT CHART ]        │
│                              │
├──────────────────────────────┤
│ Budget                       │
│ Food           Rp600k/800k   │
│ ███████████░                 │
│                              │
│ Transport      Rp180k/300k   │
│ ██████░░░░░                  │
├──────────────────────────────┤
│ Transaksi terakhir           │
│                              │
│ Makan            -Rp25.000   │
│ Transport        -Rp15.000   │
│ Freelance        +Rp500.000  │
└──────────────────────────────┘
```

---

# 13. Dashboard Financial Summary

Bagian paling atas harus menunjukkan kondisi keuangan saat ini.

### Informasi utama

- Total balance
- Total income bulan berjalan
- Total expense bulan berjalan
- Total savings
- Daily spending limit
- Forecast akhir bulan

Contoh:

```text
Total Balance
Rp1.850.000

Income
Rp2.500.000

Expense
Rp650.000

Savings
Rp1.850.000

Daily Limit
Rp61.600/day
```

---

# 14. Financial Health Summary

Dashboard harus memiliki ringkasan kondisi keuangan yang mudah dipahami.

```text
Financial Status

        GOOD

Budget usage       64%
Savings rate       22%
Daily spending     Rp61.600
Forecast           Aman
```

Status:

### 🟢 Aman

Pengeluaran masih sesuai budget.

### 🟡 Perlu Perhatian

Pengeluaran mulai mendekati batas.

### 🔴 Berisiko

Pengeluaran berpotensi membuat uang habis sebelum akhir bulan.

Status tidak boleh hanya bergantung pada warna. Selalu sertakan teks.

---

# 15. Financial Forecast

Fitur ini merupakan salah satu pembeda utama aplikasi.

Sistem menghitung:

```text
Available Balance
÷
Remaining Days
=
Daily Spending Limit
```

Kemudian memproyeksikan kondisi sampai akhir bulan.

### Contoh Aman

```text
┌──────────────────────────────┐
│ Apakah uangmu cukup?         │
│                              │
│              🟢              │
│             AMAN             │
│                              │
│ Estimasi saldo akhir bulan   │
│                              │
│ Rp450.000                    │
│                              │
│ Berdasarkan pola pengeluaran │
│ kamu saat ini.               │
└──────────────────────────────┘
```

### Contoh Berisiko

```text
┌──────────────────────────────┐
│ Perlu diperhatikan           │
│                              │
│ Dengan pola pengeluaran      │
│ sekarang, uangmu diperkirakan│
│ habis sekitar 26 Oktober.    │
│                              │
│ Coba kurangi sekitar         │
│ Rp35.000/hari.               │
└──────────────────────────────┘
```

---

# 16. Financial Charts

Dashboard wajib memiliki visualisasi yang membantu analisis.

## 16.1 Cash Flow Chart

Menampilkan pemasukan dan pengeluaran berdasarkan waktu.

Periode:

- 7 hari
- 30 hari
- 3 bulan
- 6 bulan
- 1 tahun

Tujuan:

> Mengetahui kapan pengeluaran meningkat atau pemasukan masuk.

Contoh:

```text
Income
Expense

Rp
│        ╭──╮
│   ╭────╯  ╰──╮
│───╯           ╰──
│
└──────────────────
  1  5  10  15  20  25  30
```

---

## 16.2 Expense by Category

Gunakan donut chart untuk melihat komposisi pengeluaran.

Contoh:

```text
       ┌─────────┐
       │  FOOD   │
       │   35%   │
       └─────────┘

Food             35%
Transport        20%
Education        18%
Lifestyle        15%
Others           12%
```

Ketika user memilih kategori:

```text
Food
Rp650.000
35% dari total pengeluaran
```

---

## 16.3 Budget vs Actual

Visualisasi untuk membandingkan budget dengan pengeluaran aktual.

| Kategori | Budget | Actual |
|---|---:|---:|
| Food | Rp800.000 | Rp650.000 |
| Transport | Rp300.000 | Rp180.000 |
| Education | Rp300.000 | Rp320.000 |
| Entertainment | Rp200.000 | Rp150.000 |

Contoh:

```text
Food

Budget   ████████████████ Rp800k
Actual   █████████████░░░ Rp650k

Transport

Budget   ████████████████ Rp300k
Actual   █████████░░░░░░░ Rp180k
```

Tujuan:

> Mengetahui kategori mana yang masih aman dan mana yang sudah melewati budget.

---

## 16.4 Spending Trend

Menunjukkan perubahan pengeluaran antarperiode.

Contoh:

```text
July       Rp1.200.000
August     Rp1.350.000
September  Rp1.480.000
October    Rp1.650.000
```

Jika pengeluaran terus meningkat:

> Pengeluaran kamu meningkat dalam 3 bulan terakhir.

Kemudian sistem dapat menunjukkan kategori penyebab:

> Kenaikan terbesar berasal dari Food dan Entertainment.

---

## 16.5 Monthly Comparison

Membandingkan bulan berjalan dengan bulan sebelumnya.

```text
October vs September

September
Rp1.450.000

October
Rp1.650.000

↑ Rp200.000 / 13,8%
```

Insight:

> Pengeluaran bulan ini naik Rp200.000 dibanding bulan sebelumnya.

> Kenaikan terbesar berasal dari Food (+Rp120.000).

---

# 17. Chart Interaction

Chart harus bersifat interaktif.

Contoh user menekan tanggal:

```text
15 October

Income
+ Rp500.000

Expense
- Rp85.000

Net
+ Rp415.000
```

User juga dapat melakukan:

```text
Donut Chart
     ↓
Food
     ↓
Rp650.000
     ↓
View Transactions
     ↓
12 transactions
```

Chart bukan hanya dekorasi. Setiap visualisasi harus memungkinkan user melihat detail data di baliknya.

---

# 18. Analytics Page

Selain dashboard, aplikasi menyediakan halaman khusus:

**Reports / Analytics**

Struktur:

```text
Analytics

[ October 2026 ▼ ]

Overview
────────────────

Income
Rp2.500.000

Expense
Rp1.650.000

Savings
Rp850.000

Spending Trend
[ LINE CHART ]

Category Breakdown
[ DONUT CHART ]

Budget Performance
[ BAR CHART ]

Monthly Comparison
[ BAR CHART ]
```

---

# 19. Insight Engine

Setiap chart dapat menghasilkan insight sederhana.

Contoh:

> Pengeluaran Food bulan ini mencapai Rp650.000 atau 35% dari total pengeluaran.

> Pengeluaran transportasi turun 12% dibanding bulan lalu.

> Budget Education sudah melewati batas sebesar Rp20.000.

> Kamu menghabiskan lebih banyak uang pada akhir pekan dibanding hari biasa.

Format insight:

**Data → Perubahan → Makna → Saran**

Contoh:

> Pengeluaran Food naik Rp120.000 dibanding bulan lalu. Sebagian besar kenaikan berasal dari transaksi makan di luar. Coba perhatikan pengeluaran makan di luar selama minggu berikutnya.

---

# 20. Account / Wallet Management

User dapat memiliki beberapa sumber uang.

Contoh:

```text
Cash
Rp200.000

BCA
Rp1.200.000

DANA
Rp300.000

GoPay
Rp150.000
```

### Account Types

- Cash
- Bank
- E-wallet
- Other

---

# 21. Transaction Management

Fitur inti aplikasi.

## Expense

```text
Amount
Rp25.000

Category
Food

Account
Cash

Date
5 October 2026

Note
Lunch
```

## Income

```text
Amount
Rp500.000

Category
Freelance

Account
BCA

Date
5 October 2026

Note
Website project
```

---

# 22. Transaction Categories

### Food

- Makan
- Minuman
- Snack
- Nongkrong

### Transportation

- Bus
- Motor
- Ojek online
- Bensin

### Education

- Buku
- Fotocopy
- Printing
- Course
- Software

### Bills

- Internet
- Pulsa
- Subscription

### Lifestyle

- Entertainment
- Shopping
- Hobby

### Housing

- Kos
- Listrik
- Air

### Others

- Gift
- Emergency
- Other

User dapat membuat kategori sendiri.

---

# 23. Quick Add Transaction

Target:

> User dapat mencatat pengeluaran dalam sekitar 5–10 detik.

Flow:

```text
        +
        ↓
Add Transaction
        ↓
Expense / Income
        ↓
Amount
        ↓
Category
        ↓
Save
```

Form utama:

```text
┌──────────────────────────┐
│ Tambah transaksi         │
│                          │
│ [ Pengeluaran ] [Income] │
│                          │
│ Rp 25.000                │
│                          │
│ Makan                    │
│                          │
│ BCA                      │
│                          │
│        SIMPAN            │
└──────────────────────────┘
```

Optional:

- Note
- Attachment
- Location

Shortcut kategori:

```text
Makan
Transport
Minum
Kuliah
Belanja
```

---

# 24. Transfer

User dapat memindahkan uang antar akun.

Contoh:

```text
BCA
Rp1.000.000

        ↓ Transfer

DANA
Rp200.000
```

Transfer tidak dihitung sebagai expense.

---

# 25. Budget Management

User dapat menentukan budget bulanan.

Contoh:

```text
Food
Rp800.000

Transportation
Rp300.000

Education
Rp300.000

Entertainment
Rp200.000
```

### Budget Status

Jika budget:

Rp800.000

Actual:

Rp600.000

Maka:

```text
Food

Rp600.000 / Rp800.000

75%

Remaining
Rp200.000
```

---

# 26. Smart Budget Recommendation

Aplikasi dapat memberikan rekomendasi budget awal berdasarkan pemasukan.

Contoh income:

**Rp2.500.000**

Rekomendasi:

| Category | Budget |
|---|---:|
| Food | Rp800.000 |
| Transportation | Rp300.000 |
| Education | Rp250.000 |
| Bills | Rp300.000 |
| Entertainment | Rp200.000 |
| Savings | Rp400.000 |
| Emergency | Rp250.000 |

User tetap dapat mengubah seluruh nilai.

---

# 27. Daily Spending Limit

Formula:

```text
Available Balance
÷
Remaining Days
=
Safe Daily Spending
```

Contoh:

```text
Balance
Rp1.200.000

Remaining Days
20

Safe Daily Spending
Rp60.000/day
```

Jika user menghabiskan Rp100.000 pada hari tersebut:

> Pengeluaran hari ini cukup tinggi dibanding batas harian kamu.

Bahasa harus informatif, bukan menghakimi.

---

# 28. Savings Goal

User dapat membuat target tabungan.

Contoh:

```text
Beli Laptop

Target
Rp8.000.000

Current
Rp3.500.000

Progress
43,75%

Target Date
June 2027
```

Jenis target:

- HP
- Laptop
- Liburan
- Uang kuliah
- Dana darurat
- Motor
- Lainnya

---

# 29. Recurring Transactions

User dapat membuat transaksi rutin.

Contoh:

```text
Kos
Rp800.000
Every month
Tanggal 1
```

atau:

```text
Subscription
Rp65.000
Every month
Tanggal 15
```

Sistem otomatis membuat transaksi sesuai jadwal.

---

# 30. Subscription Tracking

User dapat mencatat subscription seperti:

- Spotify
- Netflix
- Google One
- Canva
- GitHub
- ChatGPT
- Hosting
- Domain

Contoh:

```text
GitHub
Rp0

ChatGPT
Rp300.000

Google One
Rp26.900
```

Total:

> Monthly subscriptions: Rp326.900

---

# 31. Debt Tracking

User dapat mencatat hutang sederhana.

Contoh:

```text
Debt

Pinjam dari Daniel
Rp100.000

Due:
10 October

Status:
Unpaid
```

Status:

- Unpaid
- Partially Paid
- Paid

---

# 32. Shared Expense

Fitur untuk membagi pengeluaran bersama.

Contoh 4 mahasiswa makan bersama:

Total:

**Rp120.000**

Split:

```text
Gabriel      Rp30.000
Daniel       Rp30.000
Kevin        Rp30.000
Michael      Rp30.000
```

Sistem dapat mencatat siapa yang masih memiliki utang.

---

# 33. Notifications

### Daily Reminder

> Jangan lupa mencatat pengeluaran hari ini.

### Budget Warning

> Budget makanan kamu sudah mencapai 85%.

### Recurring Payment

> Pembayaran kos akan datang dalam 2 hari.

### Financial Warning

> Dengan pola pengeluaran saat ini, uang kamu berpotensi habis 4 hari sebelum akhir bulan.

Notifikasi harus dapat dimatikan dari Settings.

---

# 34. AI Financial Assistant

Fitur Phase 2/3.

User dapat bertanya:

> "Kenapa pengeluaran saya bulan ini lebih besar?"

Contoh:

> Pengeluaran kamu bulan ini meningkat sekitar 18% dibanding bulan lalu. Kenaikan terbesar berasal dari kategori Food dan Entertainment.

User juga dapat bertanya:

> "Saya punya Rp1 juta, cukup sampai akhir bulan nggak?"

AI menggunakan data transaksi, budget, saldo, dan forecast.

AI tidak boleh membuat klaim finansial yang tidak didukung data.

---

# 35. AI Financial Insights

Contoh:

> Pengeluaran transportasi kamu naik 30% minggu ini.

> Kamu menghabiskan lebih banyak uang pada akhir pekan dibanding hari biasa.

> Subscription menyumbang 12% dari total pengeluaran bulanan kamu.

> Budget Education kamu sudah melewati batas sebesar Rp20.000.

---

# 36. Gamification

Fitur opsional.

Achievement:

### First Transaction

Mencatat transaksi pertama.

### 7 Days Consistent

Mencatat transaksi selama 7 hari berturut-turut.

### Budget Master

Tidak melebihi budget selama satu bulan.

### First Saving

Mencapai target tabungan pertama.

Gamification tidak boleh mengganggu fungsi utama aplikasi.

---

# 37. Navigation Structure

Untuk MVP:

```text
Home
Transactions
Budget
Analytics
Profile
```

### Home

- Dashboard
- Balance
- Forecast
- Charts
- Insight
- Recent Transactions

### Transactions

- All Transactions
- Income
- Expense
- Search
- Filter

### Budget

- Monthly Budget
- Savings Goals
- Spending Limit

### Analytics

- Cash Flow
- Category Breakdown
- Budget Performance
- Monthly Comparison
- Spending Trends

### Profile

- Accounts
- Categories
- Subscriptions
- Settings
- Notification Settings

---

# 38. Transaction Search & Filter

User dapat mencari transaksi.

Filter:

- Date
- Category
- Account
- Income
- Expense
- Amount

Contoh:

> Cari semua transaksi makanan bulan September.

---

# 39. Empty State

Jangan menampilkan halaman kosong seperti:

> No transactions.

Gunakan:

> **Belum ada transaksi.**  
> Mulai catat pengeluaran pertama kamu supaya kita bisa membantu melihat pola keuanganmu.

CTA:

**+ Tambah transaksi**

---

# 40. Database Design

Struktur awal:

```text
users
│
├── accounts
│
├── transactions
│
├── categories
│
├── budgets
│
├── savings_goals
│
├── recurring_transactions
│
├── subscriptions
│
├── debts
│
└── notifications
```

## users

```text
id
name
email
password_hash
avatar_url
created_at
updated_at
```

## accounts

```text
id
user_id
name
type
balance
currency
created_at
updated_at
```

## categories

```text
id
user_id
name
type
icon
created_at
```

`type`:

```text
INCOME
EXPENSE
```

## transactions

```text
id
user_id
account_id
category_id
type
amount
description
transaction_date
created_at
updated_at
```

## budgets

```text
id
user_id
category_id
amount
period
start_date
end_date
created_at
updated_at
```

## savings_goals

```text
id
user_id
name
target_amount
current_amount
target_date
created_at
updated_at
```

---

# 41. API Architecture

Jika menggunakan backend Node.js:

```text
Mobile App
     │
     ▼
REST API
     │
     ▼
Node.js / NestJS / Express
     │
     ├── Auth
     ├── Transactions
     ├── Accounts
     ├── Budgets
     ├── Reports
     ├── Goals
     └── Notifications
          │
          ▼
      PostgreSQL
```

Redis dapat digunakan untuk:

- Cache dashboard
- Session
- Rate limiting
- Notification queue
- Background jobs

---

# 42. API Endpoint

## Authentication

```http
POST /auth/register
POST /auth/login
POST /auth/logout
POST /auth/refresh
```

## Users

```http
GET /users/me
PATCH /users/me
```

## Accounts

```http
GET /accounts
POST /accounts
PATCH /accounts/:id
DELETE /accounts/:id
```

## Transactions

```http
GET /transactions
POST /transactions
GET /transactions/:id
PATCH /transactions/:id
DELETE /transactions/:id
```

## Budget

```http
GET /budgets
POST /budgets
PATCH /budgets/:id
DELETE /budgets/:id
```

## Reports

```http
GET /reports/monthly
GET /reports/weekly
GET /reports/categories
GET /reports/cash-flow
GET /reports/budget-performance
GET /reports/monthly-comparison
```

## Savings

```http
GET /goals
POST /goals
PATCH /goals/:id
DELETE /goals/:id
```

---

# 43. MVP Scope

## Must Have — P0

- Authentication
- Onboarding
- Account/Wallet
- Income
- Expense
- Categories
- Transaction History
- Dashboard
- Monthly Budget
- Daily Spending Limit
- Basic Reports
- Dashboard Charts
- Financial Forecast
- Notifications

## Should Have — P1

- Savings Goal
- Recurring Transaction
- Search/filter
- Transfer antar account
- Monthly Comparison
- Budget vs Actual Chart

## Could Have — P2

- Subscription
- Debt Tracking
- Shared Expense
- Gamification
- Advanced analytics

## Later — P3

- AI Assistant
- AI Insights
- OCR Receipt
- Bank Integration
- Automatic Transaction Import

---

# 44. MVP User Flow

```text
Register
   ↓
Onboarding
   ↓
Create Account
   ↓
Set Monthly Income
   ↓
Set Budget
   ↓
Dashboard
   ↓
Add Expense
   ↓
Transaction History
   ↓
Budget Tracking
   ↓
Analytics
   ↓
Monthly Report
```

---

# 45. Example User Journey

Misalnya user mendapatkan:

**Rp2.500.000**

Membuat account:

```text
BCA
Rp2.000.000

Cash
Rp300.000

DANA
Rp200.000
```

Budget:

```text
Food             Rp800.000
Transportation   Rp300.000
Education        Rp300.000
Lifestyle        Rp200.000
Savings          Rp500.000
Other            Rp400.000
```

Hari pertama:

```text
Makan
Rp25.000
```

Sistem otomatis menghitung:

```text
Balance
Rp2.475.000

Food Budget

Rp25.000 / Rp800.000

3,1%
```

Kemudian sistem menghitung daily spending limit.

---

# 46. Non-Functional Requirements

## Performance

Dashboard harus dapat ditampilkan dalam:

**< 2 detik** pada koneksi normal.

## Security

- Password menggunakan hashing.
- JWT/access token.
- HTTPS.
- Input validation.
- Rate limiting.
- Authorization berdasarkan user.
- User tidak boleh mengakses transaksi user lain.
- Sensitive financial data tidak boleh bocor melalui logging.

## Privacy

Data keuangan merupakan data sensitif.

Maka:

- Jangan menyimpan password plaintext.
- Jangan menampilkan data finansial kepada user lain.
- Gunakan encryption untuk data sensitif jika diperlukan.
- Logging harus diminimalkan untuk data finansial.
- Sediakan penghapusan akun dan data.

---

# 47. Accessibility Requirements

- Touch target minimal sekitar 44–48 px.
- Font mudah dibaca.
- Kontras teks cukup tinggi.
- Jangan menggunakan warna sebagai satu-satunya indikator.
- Chart memiliki label/value.
- Angka menggunakan format Rupiah yang konsisten.
- Support dynamic text size jika memungkinkan.
- Interaksi penting dapat digunakan tanpa bergantung pada gesture yang kompleks.

---

# 48. Design Direction

## Visual Style

**Modern + Clean + Friendly**

Bukan seperti aplikasi bank yang terlalu formal.

### UI

- Card sederhana
- Rounded corners
- Whitespace cukup
- Typography jelas
- Icon hanya jika membantu
- Chart sederhana
- Tidak terlalu banyak gradient
- Tidak terlalu banyak warna
- Angka menjadi fokus

### Prinsip

> Angka harus menjadi fokus, bukan dekorasi UI.

---

# 49. Information Hierarchy

Dashboard mengikuti prioritas:

### Level 1 — Kondisi Sekarang

**Saldo**

### Level 2 — Kondisi Bulan Ini

**Income / Expense / Savings**

### Level 3 — Risiko

**Daily Limit / Forecast**

### Level 4 — Analisis

**Charts**

### Level 5 — Detail

**Transactions**

Dengan struktur ini, user tidak perlu membaca semua informasi untuk memahami kondisi keuangan mereka.

---

# 50. Chart Requirement Matrix

| Chart | Pertanyaan yang Dijawab | Priority |
|---|---|---|
| Cash Flow | Uang saya bergerak bagaimana? | P0 |
| Category Breakdown | Uang paling banyak dipakai untuk apa? | P0 |
| Budget vs Actual | Saya sudah melewati budget atau belum? | P0 |
| Spending Trend | Pengeluaran saya naik atau turun? | P1 |
| Monthly Comparison | Bulan ini lebih boros atau lebih hemat? | P1 |
| Forecast | Uang saya cukup sampai akhir bulan atau tidak? | P0 |

### Prinsip

> Setiap chart harus menjawab satu pertanyaan pengguna.

Chart tidak boleh dibuat hanya untuk membuat dashboard terlihat ramai.

---

# 51. Business Model

Karena targetnya mahasiswa, fitur dasar sebaiknya tetap gratis.

## Free

- Transaction
- Budget
- Basic reports
- 3 accounts
- 3 savings goals
- Basic charts
- Basic forecast

## Premium

Estimasi Rp10.000–20.000/bulan:

- Unlimited accounts
- Advanced reports
- AI Financial Assistant
- AI insights
- Export PDF/Excel
- Receipt OCR
- Cloud backup
- Advanced financial forecast

---

# 52. Success Metrics

## Activation

Target:

**70% user baru membuat transaksi pertama.**

## Retention

Target:

**30% user kembali menggunakan aplikasi setelah 7 hari.**

## Transaction Tracking

Target:

> User aktif mencatat minimal 3 transaksi/minggu.

## Budget Usage

Target:

> 50% user aktif memiliki minimal satu budget.

## Analytics Engagement

Target:

> User aktif membuka halaman Analytics minimal 1 kali per minggu.

## Forecast Engagement

Target:

> User aktif melihat forecast minimal 1 kali per minggu.

---

# 53. Recommended Tech Stack

## Mobile

Flutter

```text
Flutter
Dart
BLoC / Riverpod
Dio
GoRouter
```

## Backend

Node.js

```text
Node.js
NestJS
TypeScript
Prisma
PostgreSQL
Redis
```

## Infrastructure

```text
Docker
GitHub Actions
Vercel / Cloudflare
Railway / Render / VPS
```

Untuk production, backend sebaiknya ditempatkan di cloud/VPS terpisah dari frontend atau mobile client.

---

# 54. Recommended Architecture

```text
                 ┌───────────────┐
                 │ Flutter App   │
                 └───────┬───────┘
                         │
                       HTTPS
                         │
                         ▼
                 ┌───────────────┐
                 │ API Gateway   │
                 └───────┬───────┘
                         │
                         ▼
                ┌─────────────────┐
                │ NestJS Backend  │
                └───────┬─────────┘
                        │
          ┌─────────────┼─────────────┐
          │             │             │
          ▼             ▼             ▼
    PostgreSQL       Redis          AI Service
          │                           │
          │                           ▼
          │                    LLM / AI Model
          │
          ▼
      User Data
```

---

# 55. Feature Priority

| Priority | Feature |
|---|---|
| P0 | Authentication |
| P0 | Account |
| P0 | Income |
| P0 | Expense |
| P0 | Transaction History |
| P0 | Dashboard |
| P0 | Budget |
| P0 | Daily Spending Limit |
| P0 | Financial Forecast |
| P0 | Dashboard Charts |
| P0 | Basic Analytics |
| P1 | Savings Goal |
| P1 | Recurring Transaction |
| P1 | Notification |
| P1 | Monthly Comparison |
| P1 | Budget vs Actual |
| P2 | Subscription |
| P2 | Debt |
| P2 | Shared Expense |
| P2 | Gamification |
| P3 | AI Assistant |
| P3 | OCR |
| P3 | Bank Integration |

---

# 56. Product Success Definition

Aplikasi dianggap berhasil jika mahasiswa dapat membuka aplikasi dan dalam beberapa detik menjawab:

1. **Berapa uang saya sekarang?**
2. **Bulan ini saya sudah menghabiskan berapa?**
3. **Uang saya paling banyak digunakan untuk apa?**
4. **Apakah saya sudah melewati budget?**
5. **Berapa batas pengeluaran saya per hari?**
6. **Apakah uang saya cukup sampai akhir bulan?**
7. **Apakah kondisi keuangan saya membaik dibanding bulan lalu?**

Jika pengguna harus membuka banyak menu untuk mendapatkan jawaban tersebut, UX perlu diperbaiki.

---

# 57. Core Product Principle

> **Aplikasi ini bukan hanya mencatat pengeluaran, tetapi membantu mahasiswa memahami kondisi uang mereka saat ini dan mengambil keputusan berdasarkan data tersebut.**

Fokus utama produk:

**Balance + Transaction + Budget + Daily Limit + Forecast + Analytics**

AI, OCR, bank integration, dan fitur lanjutan ditambahkan setelah fondasi tersebut stabil.

---

# 58. Final Product Structure

```text
MahasiswaKu
│
├── Authentication
│
├── Onboarding
│
├── Home
│   ├── Balance
│   ├── Income
│   ├── Expense
│   ├── Savings
│   ├── Daily Limit
│   ├── Forecast
│   ├── Cash Flow Chart
│   ├── Category Chart
│   ├── Budget Progress
│   ├── Financial Insight
│   └── Recent Transactions
│
├── Transactions
│   ├── All
│   ├── Income
│   ├── Expense
│   ├── Search
│   └── Filter
│
├── Budget
│   ├── Monthly Budget
│   ├── Spending Limit
│   └── Savings Goals
│
├── Analytics
│   ├── Cash Flow
│   ├── Category Breakdown
│   ├── Budget vs Actual
│   ├── Spending Trend
│   └── Monthly Comparison
│
└── Profile
    ├── Accounts
    ├── Categories
    ├── Subscriptions
    ├── Notifications
    └── Settings
```

---

# 59. MVP Definition

MVP yang direkomendasikan:

```text
Authentication
       ↓
Onboarding
       ↓
Account
       ↓
Transaction
       ↓
Dashboard
       ↓
Budget
       ↓
Daily Limit
       ↓
Forecast
       ↓
Charts
       ↓
Analytics
```

MVP **tidak perlu langsung memasukkan AI, OCR, bank integration, atau fitur sosial**.

Fondasi yang kuat adalah:

> **Catat transaksi dengan cepat → sistem mengolah data → dashboard menjelaskan kondisi keuangan → user dapat mengambil keputusan.**

---

# 60. Kesimpulan

Produk ini dirancang sebagai aplikasi pengelolaan keuangan yang memang dibuat untuk konteks mahasiswa.

Nilai utamanya bukan banyaknya fitur, tetapi kemampuan aplikasi untuk mengubah transaksi sederhana menjadi informasi yang mudah dipahami.

Contoh:

```text
User mencatat:

Makan
Rp25.000
```

↓

Sistem mengolah:

```text
Food
+ Rp25.000
```

↓

Dashboard menunjukkan:

```text
Food Budget
Rp650k / Rp800k
```

↓

Analytics menunjukkan:

```text
Food = 35% total expense
```

↓

Forecast menghitung:

```text
Daily limit
Rp61.600/day
```

↓

Insight memberikan:

```text
Pengeluaran Food meningkat
Rp120.000 dibanding bulan lalu.
```

Dengan alur tersebut, aplikasi tidak berhenti sebagai **expense tracker**, tetapi menjadi **personal financial dashboard untuk mahasiswa**.
