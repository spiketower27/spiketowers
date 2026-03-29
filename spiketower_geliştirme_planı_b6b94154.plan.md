---
name: SPIKETOWER Geliştirme Planı
overview: Dökümandaki SPIKETOWER GDD’sine göre sıfırdan başlamak için motor seçimi (Godot önerilir), sahne/script mimarisi, mobil ve reklam için gerekli araçlar ve adım adım uygulama sırası.
todos:
  - id: setup-godot
    content: Godot 4 kur, 3D mobil proje + Main sahne + üstten kamera
    status: pending
  - id: milestone-player
    content: "Gün 1: Player sürekli yukarı hareket + sınır/duvar çarpışması"
    status: pending
  - id: milestone-spike
    content: "Gün 2: Tap ile spike fırlatma, saplanma ve engel ile yok olma"
    status: pending
  - id: milestone-tower
    content: "Gün 3: TowerGenerator procedural segment + temizlik"
    status: pending
  - id: milestone-obstacles
    content: "Gün 4: ObstacleManager + zorluk parametreleri"
    status: pending
  - id: milestone-ui-score
    content: "Gün 5: UI, skor ve combo mantığı"
    status: pending
  - id: milestone-audio-polish
    content: "Gün 6: Ses ve görsel polish"
    status: pending
  - id: milestone-ads-export
    content: "Gün 7: AdMob/plugin, Android/iOS export ve test"
    status: pending
isProject: false
---

# SPIKETOWER – Balangıç, Mimari ve Kütüphane Planı

Kaynak: [dokuman.md](c:\Users\erkan\OneDrive\Masaüstü\spiketowers\dokuman.md) (GDD). Projede henüz kod yok; ilk adım motor ve proje iskeleti.

---

## Motor seçimi (kütüphane yerine “motor + eklentiler”)

Hyper-casual mobil 3D için GDD **Godot** (veya Unity) öneriyor. Dökümandaki dosya adları (`Player.gd`, `GameManager.gd`) **Godot 4 + GDScript** ile uyumlu; bu yüzden **Godot 4.x** ana yol olarak mantıklı.


| Bileşen                         | Godot tarafında                                                                                                                                                            |
| ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Oyun motoru**                 | Godot 4 (3D sahne, input, ses, UI, export) — harici “oyun kütüphanesi” gerekmez; fizik için `CharacterBody3D` / `RigidBody3D`, çarpışma için `Area3D` / `StaticBody3D` vb. |
| **Dil**                         | **GDScript** (GDD ile aynı); isteğe bağlı C# (ek .NET kurulumu)                                                                                                            |
| **Mobil export**                | Godot **Android/iOS export templates** (resmi dokümantasyon)                                                                                                               |
| **Reklam (GDD 9)**              | Motorun içinde yok; **AdMob** (veya Mediation) için **topluluk eklentisi** veya **Godot Android/iOS plugin** entegrasyonu (sürüme göre seçilir)                            |
| **Skor / liderlik (opsiyonel)** | Yerel kayıt: `ConfigFile` veya basit JSON; bulut için ayrı SDK (Play Games, Game Center)                                                                                   |
| **Object pooling (GDD 17)**     | Kendi `Pool` sınıfın veya Asset Library’deki pooling eklentisi — zorunlu harici kütüphane değil                                                                            |


**Özet:** Çekirdek oyun için NPM/Pip benzeri büyük bir bağımlılık listesi yok; **Godot + export şablonları + (reklam için) bir plugin** yeterli. Unity seçilirse C# ve Unity Ads / AdMob SDK akışı farklı olur; GDD script yapısı Godot’a göre yazılmış.

---

## Mimari (GDD Bölüm 12 ile hizalı)

```mermaid
flowchart TB
  subgraph main [Main sahne]
    GM[GameManager]
    Player[Player]
    SpikeSpawner[SpikeSpawner]
    TowerGen[TowerGenerator]
    ObsMgr[ObstacleManager]
    UI[UI]
  end
  GM --> Player
  GM --> SpikeSpawner
  GM --> TowerGen
  GM --> ObsMgr
  GM --> UI
  TowerGen --> ObsMgr
```



- **GameManager:** Oyun durumu (menü / oynanıyor / bitti), skor, zorluk eğrisi, restart, (ileride) reklam callback’leri.
- **Player:** Sürekli yukarı hareket, spike üstünde ilerleme, ölüm tetikleyici çarpışmalar.
- **SpikeSpawner:** Tap ile spike fırlatma, başlangıç spike sayısı (1), havuzdan `Spike` örneği.
- **TowerGenerator:** Procedural kule segmentleri, iki duvar arası sonsuz yükseklik; eski segmentleri devre dışı bırakma / pooling.
- **ObstacleManager:** Dönen bıçaklar, yan engeller, dar geçitler; zorluk ve spawn kuralları.
- **UI:** Skor, combo, game over, “reklam ile devam” (placeholder → gerçek plugin).

**Script eşlemesi (GDD):** `Player.gd`, `Spike.gd`, `GameManager.gd` — ek olarak `tower_segment.gd`, `obstacle_*.gd`, `ui_hud.gd` gibi küçük modüller okunabilirliği artırır.

---

## Nasıl başlanır (pratik sıra)

1. **Godot 4 indir ve yeni proje:** 3D, mobil hedef çözünürlük (ör. 1080x1920 portrait veya GDD’ye göre landscape — karar verin).
2. **Tek sahne “Main”:** Boş düzlem + sabit üstten kamera (`Camera3D` yukarı bakış veya hafif açı).
3. **GDD Gün 1:** Sadece **Player** — küre mesh, sürekli `+Y` hızı, duvarlara çarpışma.
4. **Gün 2:** **Spike** sahne örneği: tap yönü, saplanınca `StaticBody3D` veya joint ile sabitleme; engelle çarpışınca queue_free veya pool’a dönüş.
5. **Gün 3:** **TowerGenerator** — segment prefab’ları, oyuncu ilerledikçe üstte yeni segment, altta temizlik.
6. **Gün 4:** **ObstacleManager** — basit bir engel türüyle başla, sonra çeşitlendir; zorluk `GameManager`’dan parametre alsın.
7. **Gün 5:** **UI + skor** (GDD tablosu: ilerleme, combo, zor geçiş — multiplier basit formülle).
8. **Gün 6:** Ses (AudioStreamPlayer), görsel polish (minimal gri tonlar).
9. **Gün 7:** Reklam plugin kurulumu, test cihazları, performans (60 FPS, pooling).

**İlk “çalışan” milestone:** Player yukarı gidiyor + bir spike atıp kuleye saplanıyor + tek tip engel — bundan sonra içerik genişletilir.

---

## Riskler ve netleştirme

- **3D karmaşıklığı:** GDD 3D diyor; MVP’de basit `MeshInstance3D` + primitive şekiller yeterli; düşük poly GDD ile uyumlu.
- **Reklam:** Godot sürümüne göre plugin seçimi değişebilir; kodda `Ads.show_rewarded()` gibi ince bir arayüz bırakmak sonradan değişimi kolaylaştırır.
- **Challenge mode / viral isim:** GDD opsiyonel; Endless + skor tamamlandıktan sonra eklenir.

---

## Sonuç

Başlangıç için **Godot 4 + GDScript**, mimari olarak GDD’deki **Main altında GameManager, Player, SpikeSpawner, TowerGenerator, ObstacleManager, UI** yeterli. Harici “kütüphane” listesi minimal: **export templates**, **reklam plugin’i**, isteğe bağlı **pooling addon** veya kendi pooling kodun. Bir sonraki somut adım: Godot’ta proje oluşturup `Main.tscn` + `GameManager.gd` + hareket eden `Player` ile Gün 1’i tamamlamak.