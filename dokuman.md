# 🎮 SPIKETOWER – GAME DESIGN DOCUMENT (GDD)

---

## 📌 1. GENEL BİLGİLER

- **Oyun Adı:** SPIKETOWER
- **Tür:** Hyper Casual / Arcade
- **Platform:** iOS / Android
- **Motor:** Godot (önerilir) / Unity
- **Kamera:** 3D – Sabit yukarı perspektif

---

## 🎯 2. OYUNUN AMACI

Oyuncu, yukarı doğru ilerleyen bir topu kontrol eder.

Amaç:
- Engellerden kaçmak
- Spike (bıçak) fırlatmak
- Kuleye saplanarak ilerlemek
- En yüksek skoru yapmak

---

## 🧠 3. CORE GAMEPLAY

### Oyun Döngüsü

1. Oyun başlar
2. Top yukarı hareket eder
3. Oyuncu ekrana dokunur
4. Spike fırlatılır
5. Spike kuleye saplanır
6. Engellerden kaçılır
7. Hata → oyun biter

---

## 🎮 4. KONTROLLER

| Aksiyon | Kontrol |
|--------|--------|
| Spike atma | Tap |
| Başlat | Tap |
| Restart | Tap |

---

## ⚙️ 5. OYUN MEKANİKLERİ

### 🔪 Spike Sistemi

- Başlangıç: 1 spike
- Spike:
  - Kuleye saplanır → platform olur
  - Engelle çarpışır → yok olur

---

### 🟠 Player (Top)

- Sürekli yukarı hareket eder
- Fizik basitleştirilmiş (arcade)
- Spike'lar üzerinde ilerler

---

### 🧱 Kule Sistemi

- Sonsuz yükseklik
- Procedural generation
- İki duvar arasında ilerleme

---

### ⚠️ Engeller

- Dönen bıçaklar
- Yan engeller
- Dar geçitler
- Sabit spike tuzakları

---

## 📈 6. ZORLUK SİSTEMİ

Zamanla:
- Hız artar
- Engeller sıklaşır
- Tepki süresi azalır

---

## 🧩 7. OYUN MODLARI

### Endless Mode
- Sonsuz ilerleme
- Skor tabanlı

### Challenge Mode (Opsiyonel)
- Görevler
- Ödül sistemi

---

## 🧮 8. SKOR SİSTEMİ

| Aksiyon | Puan |
|--------|------|
| İlerleme | +1 |
| Combo | +3 |
| Zor geçiş | +5 |
| Süre bonusu | multiplier |

---

## 💰 9. MONETİZASYON

### Reklam Sistemi

- Ölünce:
  - Reklam izle → devam et
- +3 spike için reklam
- Skin açmak için reklam

---

### Kozmetik Sistem

- Top skinleri
- Spike skinleri
- Trail efektleri

---

## 🎨 10. GRAFİK TASARIM

- Minimal stil
- Açık gri tonlar
- Soft gölgeler
- Temiz UI

---

## 🔊 11. SES TASARIMI

- Spike saplanma sesi
- Combo sesi
- Ölüm sesi
- Menü sesleri

---

## 🧱 12. TEKNİK MİMARİ

### Sahne Yapısı

Main
- Player
- SpikeSpawner
- TowerGenerator
- ObstacleManager
- UI
- GameManager

---

### Script Yapısı

#### Player.gd
- Yukarı hareket
- Collision kontrol

#### Spike.gd
- Fırlatma
- Çarpma → sabitlenme

#### GameManager.gd
- Skor
- Restart
- Zorluk yönetimi

---

## 🔁 13. OYUN AKIŞI

1. Başlat
2. İlerle
3. Spike at
4. Engellerden kaç
5. Öl
6. Reklam / Restart

---

## 🚀 14. GELİŞTİRME PLANI

### Gün 1
- Player hareketi

### Gün 2
- Spike sistemi

### Gün 3
- Kule üretimi

### Gün 4
- Engeller

### Gün 5
- UI ve skor

### Gün 6
- Sesler ve polish

### Gün 7
- Reklam ve test

---

## 🧠 15. BAĞIMLILIK FAKTÖRLERİ

- Hızlı restart
- Kısa oyun süresi
- Yüksek skor hedefi
- Tekrar oynama isteği

---

## 🔥 16. VİRAL ÖZELLİK

- Oyuncu adı kulede görünür
- Sosyal paylaşım yapılabilir
- Rekabet sistemi oluşur

---

## ⚡ 17. OPTİMİZASYON

- Düşük poly modeller
- Object pooling kullan
- 60 FPS hedef

---

## 🎯 SONUÇ

SPIKETOWER:

- Basit öğrenilir
- Zor ustalaşılır
- Bağımlılık yapar
- Reklam geliri uygundur

---

## 🚀 SONRAKİ ADIM

- Godot proje kurulumu
- Script kodları
- UI tasarımı
- Reklam entegrasyonu
