---
name: oyunayarlari uygulama planı
overview: "[oyunayarlari.md](c:\\spiketowers\\oyunayarlari.md) içindeki SPIKETOWER tasarımını mevcut Godot projesiyle karşılaştırıp; akış, oyun içi durumlar, içerik ve meta özellikler için önceliklendirilmiş bir uygulama yol haritası."
todos:
  - id: faz1-ready-state
    content: GameManager’a READY durumu; player/obstacle/tower sadece RUNNING’de aktif; spike ilk dokunuş READY→RUNNING
    status: completed
  - id: faz1-tap-ui
    content: HUD’da Tap to Start etiketi (READY görünür, RUNNING gizli)
    status: completed
  - id: faz2-main-menu
    content: main_menu.tscn + project.godot main_scene; Play/placeholder menü öğeleri ve best score
    status: completed
  - id: faz3-game-over
    content: Ölüm anı slow-mo + Game Over paneli (New Best, Home, mevcut restart/reward)
    status: completed
  - id: faz4-content
    content: Tower segment varyantları + ek engel tipleri + milestone tabanlı zorluk export’ları
    status: completed
  - id: faz5-score-ux
    content: Combo/sk HUD animasyonu + isteğe bağlı risk bonusları
    status: completed
  - id: faz6-audio-visual
    content: Renk paleti, ortam, SFX katmanları, titreşim
    status: completed
  - id: faz7-meta-2p
    content: Coin, skin kayıtları; 2P prototip
    status: completed
isProject: false
---

# oyunayarlari.md’ye göre değişiklik planı

## Mevcut durum (kısa)


| Belge                                     | Kodda durum                                                                                                                                                                                                                                                                                                                                     |
| ----------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Sol çapraz kamera, yumuşak takip          | [camera_follow.gd](c:\spiketowers\scripts\camera_follow.gd) + [main.tscn](c:\spiketowers\scenes\main.tscn) kısmen uyumlu                                                                                                                                                                                                                        |
| Tap to Start, hareket öncesi bekleme      | **Eksik:** [game_manager.gd](c:\spiketowers\scripts\game_manager.gd) `MENU` iken ilk dokunuş [spike_spawner.gd](c:\spiketowers\scripts\spike_spawner.gd) ile `start_game()` → `RUNNING`; [player.gd](c:\spiketowers\scripts\player.gd) hemen yukarı hareket eder. Belge: dünya hazır, **ilk dokunuşa kadar hareket yok** + “Tap to Start” metni |
| Ana menü (Play, 2P, Skins, coin, ayarlar) | **Yok:** Tek ana sahne; [hud.tscn](c:\spiketowers\scenes\hud.tscn) debug tarzı (`STATE: MENU`)                                                                                                                                                                                                                                                  |
| Ölüm / Game Over deneyimi                 | Kısmen: [ui_hud.gd](c:\spiketowers\scripts\ui_hud.gd) Restart + rewarded; **slow-mo, vurgu, New Best, coin satırı, Home** yok                                                                                                                                                                                                                   |
| Kule çeşitliliği (dar/geniş/boşluk)       | [tower_generator.gd](c:\spiketowers\scripts\tower_generator.gd) tek [tower_segment.tscn](c:\spiketowers\scenes\tower_segment.tscn) ile tekrar                                                                                                                                                                                                   |
| Engel çeşitliliği                         | [rotating_obstacle.tscn](c:\spiketowers\scenes\rotating_obstacle.tscn) + [obstacle_manager.gd](c:\spiketowers\scripts\obstacle_manager.gd); **yatay hareket, duvarda sivri** yok                                                                                                                                                                |
| Zorluk eğrisi (~30s / ~1dk)               | [game_manager.gd](c:\spiketowers\scripts\game_manager.gd) `elapsed_time` + hız; [obstacle_manager.gd](c:\spiketowers\scripts\obstacle_manager.gd) aralık — belgedeki **aşamalı milestone’lar** ayrı ayar/export olarak netleştirilebilir                                                                                                        |
| Skor + combo UI                           | Skor/combo var; **combo görsel geri bildirimi** (parlama, büyüme) zayıf                                                                                                                                                                                                                                                                         |
| Coin / skin / 2P                          | **Yok** (reklam autoload [ads_manager.gd](c:\spiketowers\scripts\ads_manager.gd) var)                                                                                                                                                                                                                                                           |


```mermaid
stateDiagram-v2
  direction LR
  BelgeIdeal: Menu_Play_READY_RUN
  KodSimdi: MENU_RUN_veya_MENU_spike
  BelgeIdeal --> KodSimdi: READY_ve_TapToStart_eksik
```



---

## Faz 1 — Oyun akışı ve belgenin “çekirdek döngüsü” (öncelik yüksek)

1. `**READY` (veya eşdeğer) durumu**
  - [game_manager.gd](c:\spiketowers\scripts\game_manager.gd): `MENU` / `READY` / `RUNNING` / `GAME_OVER` ayrımı; sahne yüklendiğinde veya menüden “Play” sonrası **READY**: oyuncu hareketsiz, engel/kule üretimi ve skor zamanı durur.  
  - [player.gd](c:\spiketowers\scripts\player.gd): Sadece `RUNNING` iken otomatik yukarı hız (READY’de `velocity = 0`).  
  - [obstacle_manager.gd](c:\spiketowers\scripts\obstacle_manager.gd), [tower_generator.gd](c:\spiketowers\scripts\tower_generator.gd): `RUNNING` dışında `_process` erken çıkış (zaten engelde kısmen var; kule ve oyuncu için netleştir).  
  - [spike_spawner.gd](c:\spiketowers\scripts\spike_spawner.gd): İlk dokunuş READY → RUNNING; spike atışı sadece RUNNING (belgeyle uyum).
2. **“Tap to Start” UI**
  - [hud.tscn](c:\spiketowers\scenes\hud.tscn) + [ui_hud.gd](c:\spiketowers\scripts\ui_hud.gd): READY’de görünen etiket; RUNNING’de gizle.
3. **Kamera geçişi (hafif)**
  - İsteğe bağlı: READY’den RUNNING’e geçerken [camera_follow.gd](c:\spiketowers\scripts\camera_follow.gd) üzerinde kısa `Tween` veya başlangıç offset animasyonu (belgedeki “kamera kuleye yaklaşır” hissi).

---

## Faz 2 — Ana menü ve ayarlar iskeleti

- Yeni sahne örn. `scenes/main_menu.tscn` + script: Play → `main.tscn` yükle veya `READY` ile başlat; placeholder **2 Player**, **Skins**, **Best Score** ([game_manager.gd](c:\spiketowers\scripts\game_manager.gd) `best_score` zaten var), **Ayarlar** alt menüsü.  
- [project.godot](c:\spiketowers\project.godot): `run/main_scene` menü sahnesi olacak şekilde güncelleme (oyun `main.tscn` kalır).  
- Ayarlar: `user://` [ConfigFile](https://docs.godotengine.org/en/stable/classes/class_configfile.html) ile ses / müzik / titreşim / dil anahtarları (UI placeholder yeterli).

---

## Faz 3 — Ölüm ve yeniden başlama (belge 19–21)

- [player.gd](c:\spiketowers\scripts\player.gd) / [game_manager.gd](c:\spiketowers\scripts\game_manager.gd): `end_game()` öncesi kısa **Engine.time_scale** slow-mo + [Camera3D](c:\spiketowers\scenes\main.tscn) hafif zoom (Timer ile geri al).  
- Game Over paneli: skor, best, **New Best** bayrağı, Restart, (mevcut) rewarded continue, **Home** → menü sahnesi.  
- [sfx_manager.gd](c:\spiketowers\scripts\sfx_manager.gd) / Audio: ölümde müzik kısma (bus veya `AudioServer`).

---

## Faz 4 — Oynanış içeriği ve zorluk

- **Kule segment varyantları:** [tower_segment.tscn](c:\spiketowers\scenes\tower_segment.tscn) türevleri veya export parametreleri (duvar aralığı, segment yüksekliği); [tower_generator.gd](c:\spiketowers\scripts\tower_generator.gd) içinde ağırlıklı rastgele seçim.  
- **Yeni engel tipleri:** yatay hareket eden bıçak, duvarda “tehlikeli sivri” (ayrı sahne + grup `obstacle` / `tower` kuralları).  
- **Zorluk:** [game_manager.gd](c:\spiketowers\scripts\game_manager.gd) `elapsed_time` eşikleri (~30s, ~60s) ile hız ve [obstacle_manager.gd](c:\spiketowers\scripts\obstacle_manager.gd) parametrelerini `@export` ile ayarlanabilir milestone’lara bağlama.

---

## Faz 5 — Skor, combo geri bildirimi, risk bonusu

- [game_manager.gd](c:\spiketowers\scripts\game_manager.gd): İsteğe bağlı “hayatta kalma” veya “dar boşluk” bonusu (raycast / segment etiketi ile tetikleme tasarımı gerekir).  
- HUD: combo için animasyon ([AnimationPlayer](https://docs.godotengine.org/en/stable/classes/class_animationplayer.html) veya `modulate` tween).

---

## Faz 6 — Görsel dil ve ses

- Ortam rengi, sis, arka plan: [main.tscn](c:\spiketowers\scenes\main.tscn) WorldEnvironment + [tower_segment](c:\spiketowers\scenes\tower_segment.tscn) materyaller; spike / engel renk ayrımı ([spike.tscn](c:\spiketowers\scenes\spike.tscn), engel mesh).  
- Ses katmanları: [sfx_manager.gd](c:\spiketowers\scripts\sfx_manager.gd) genişletme; mobil titreşim (`Input.vibrate_handheld`).

---

## Faz 7 — Meta: coin, skin, 2 oyuncu

- Coin: koşu sonu [game_manager.gd](c:\spiketowers\scripts\game_manager.gd) `end_game` içinde skor formülü; `user://` kayıt.  
- Skin: top/spike/trail için kaynak yolları veya `MeshInstance` materyal değiştirme; menüden seçim.  
- **2 Player:** İki `SubViewport` veya sıra tabanlı iki koşu — ayrı tasarım; en düşük riskli prototip: aynı seed ile sırayla skor yarışı.

---

## Önerilen sıra

Önce **Faz 1** (READY + Tap to Start + dondurma) belgenin “Play → Tap to Start → top yükselir” cümlesini doğrudan karşılar. Ardından **Faz 2** menü, **Faz 3** ölüm hissi; içerik ve meta paralel veya sonra.

**Risk:** Kapsam çok geniş; tek PR’da hepsini almak yerine faz bazlı commit’ler önerilir.