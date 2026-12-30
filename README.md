<p align="center">
  <img src="assets/banner.svg" alt="WISHUB — Roblox script hub" width="100%">
</p>

<p align="center">
  <img src="assets/icons/xmas/01-santa-hat-animated.svg" alt="WISHUB logo" width="96">
</p>

<h1 align="center">WISHUB</h1>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-3b82f6?style=flat-square" alt="MIT License"></a>
  <a href="#game-yang-didukung"><img src="https://img.shields.io/badge/games-16%20%2B%20universal-3b82f6?style=flat-square" alt="16 game modules plus universal"></a>
  <a href="https://luau.org/"><img src="https://img.shields.io/badge/Luau-3b82f6?style=flat-square" alt="Luau"></a>
  <a href="https://github.com/whiskyyyyys/wishubxd"><img src="https://img.shields.io/badge/GitHub-wishubxd-111827?style=flat-square&logo=github&logoColor=white" alt="GitHub repository"></a>
</p>

<p align="center">
  <sub><b>WISHUB</b> — hub script Roblox dengan window modern bertema Christmas (salju, lampu, Santa), layout adaptif PC & mobile, 16 modul game, dan fallback Universal.</sub>
</p>

---

## Quick Start

**Butuh:** `getgenv`, `loadstring`, dan `game:HttpGet`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/whiskyyyyys/wishubxd/main/loader.luau?cb=" .. os.time()))()
```

Loader memilih modul berdasarkan universe ID (`game.GameId`), jadi semua place dalam satu experience memakai modul yang sama. Place yang punya `PlaceId` khusus (The Bunker, Cidro Janji) dipetakan lewat tabel override sebelum fallback ke universe ID. Experience yang belum terdaftar otomatis membuka `universal`.

> [!TIP]
> Jalankan ulang loader untuk mengganti sesi lama. Window lama di-unload dulu lewat handle `__WIS[slug]`.

## Game yang didukung

| Game | Fitur | Modul |
| --- | --- | --- |
| [Blade Ball](https://www.roblox.com/games/15234596844) | Auto parry adaptif, clash engine, abilities, ESP, visual cosmetics, Unlock All | [bladeball](games/bladeball.enc) |
| [Build an AI](https://www.roblox.com/games/125668991074299) | Training HUD, auto buy, order queue, power protection, upgrade planner | [buildanai](games/buildanai.enc) |
| [Cidro Janji](https://www.roblox.com/games/112171352246014) | Board message + spam, sign hijack/bulk, carry tools, AFK badge, glowstick RGB, dance/mirror, remote update 2026-12-23 | [cidro](games/cidro.enc) |
| [Cursed Blade](https://www.roblox.com/games/76864623342260) | Farm, loot, gear, quest, combat, progression | [cursed](games/cursed.enc) |
| [Dance Now!](https://www.roblox.com/games/101348054552567) | Auto play, grade control, timing untuk semua mode | [dance](games/dance.enc) |
| [Death Ball](https://www.roblox.com/games/15002061926) | Auto parry, target highlight, live ball stats | [deathball](games/deathball.enc) |
| [Demonology](https://www.roblox.com/games/18199615050) | Ghost telemetry, evidence tracking, wiki, detector HUD | [demonology](games/demonology.enc) |
| [Evade](https://www.roblox.com/games/9872472334) | Emote loadout, carry preview, cosmetics, unlock-all, ESP, automation & traversal | [evade](games/evade.enc) |
| Fisch (`5750914919`) | Visual unlock & equip spoof rod/skin/bobber/halo/lantern + Auto Fishing macro | [fisch](games/fisch.enc) |
| Fish It (`6701277882`) | Visual rod, cosmetic, aura, pet & inventory unlocker | [fishit](games/fishit.enc) |
| [My Anime Mine](https://www.roblox.com/games/79389059854988) | Mining, crew, collection, alerts, webhook | [anime](games/anime.enc) |
| [RPG Incremental [ALPHA]](https://www.roblox.com/games/96028240754059) | Status HUD, auto train/farm, auto XP zone, claims, inventory, database, ESP, rewards | [rpgincremental](games/rpgincremental.enc) |
| [Snipe For Animals](https://www.roblox.com/games/134649509355224) | Auto snipe, tier/stage target, AFK train, upgrades, pets, ESP, teleports | [snipeanimals](games/snipeanimals.enc) |
| [Tale of Cultivation](https://www.roblox.com/games/132149821832641) | Cultivation HUD, auto train, breakthrough, quests, chests, merchant, AFK, combat, ESP | [taleofcultivation](games/taleofcultivation.enc) |
| [The Bunker](https://www.roblox.com/games/133943904733338) | Movement (speed/jump/fly), teleport, billiard solver auto-play, sign tools, signal spoof & log | [bunker](games/bunker.enc) |
| [Violence District](https://www.roblox.com/games/93978595733734) | Tagged ESP, radar, generator tracker, survivor/killer tools, emotes | [violencedistrict](games/violencedistrict.enc) |
| Universal | Avatar, Korblox R/L, Headless, 13 expensive cosmetics, persona, animasi, kamera, lighting | [universal](games/universal.enc) |

Modul tambahan di repo: [gakuran](games/gakuran.enc) dan [memedash](games/memedash.enc) (belum dipetakan ke universe ID di loader — panggil manual kalau place-nya sudah terdeteksi).

<details>
<summary>API tambahan dan place ID</summary>

| Game | API tambahan |
| --- | --- |
| Blade Ball | `VirtualInputManager` |
| Dance Now! | `filtergc`, `debug.getupvalues` |
| Evade | `debug.getupvalue` |

Loader juga mengenali sub-place lewat universe ID, termasuk [Evade `10324347967`](https://www.roblox.com/games/10324347967) dan [Death Ball `71000936793663`](https://www.roblox.com/games/71000936793663).

</details>

<details>
<summary>Catatan Build an AI: training, power, dan upgrade</summary>

- **AI Training** mencatat sampai 50 run per sesi. Grade hanya muncul saat game menampilkannya.
- **Dashboard → Training HUD** mengatur visibilitas, hotkey, mode Minimal/Compact/Detailed, skala, opacity, accent, dan position lock.
- **Dashboard → Power** dan **Automation → Power Protection** memakai atribut power site; teks power HUD dipakai sebagai fallback. `Unknown` artinya data power/breaker tidak tersedia.
- **Automation → Auto buy** memasang order nyata untuk komponen terpilih selama kas masih di atas reserve. Item terkunci menghentikan automation.
- **Automation → Order queue** membeli sampai 8 komponen urut prioritas, menunggu kas untuk item teratas, dan menyimpan progres. Selesai atau kena item terkunci → berhenti otomatis.
- **Upgrades** dan **Shopping list** memakai harga/wattage/compute yang kamu masukkan dan membandingkan dua komponen sekaligus.

</details>

<details>
<summary>Catatan game: Evade, My Anime Mine, Death Ball</summary>

- **Evade:** pilih slot loadout lalu pilih emote untuk di-assign. Pilih slot yang sama untuk batal; tanpa slot terpilih, emote langsung dimainkan.
- **My Anime Mine:** tab Mine, Crew, dan Alerts berbagi meter ore-per-minute (tetap jalan walau auto mine mati). Collection meranking 10 stack karakter teratas.
- **Death Ball:** auto parry memakai posisi bola, highlight target, dan cooldown deflect untuk memperkirakan waktu trigger Deflect.

</details>

<details>
<summary>Catatan game: The Bunker &amp; Cidro Janji</summary>

- **The Bunker** (`133943904733338`): tab Gerak, Teleport, Billiard, Sign, Signal, Log, Info. Speed/Jump/Fly/Teleport bereplikasi ke server; Billiard Auto Play default OFF dengan jeda berpikir acak (default 2.0–4.5 dtk) lalu pot terbaik atau safety shot. Sign server memakai RemoteFunction milik sendiri (cooldown 60 dtk, 45 char); override lokal, EffectRemote/Toast/Notification palsu, dan access spoof hanya terlihat di layar sendiri. API: `getgenv().__BunkerAllInOne` / `__BunkerAllInOneCleanup`.
- **Cidro Janji** (`112171352246014`): tab Donasi, Carry, Visual, Tools, Remote, Info. Board memakai `Remotes.SubmitDonorMessage` (maks 120 char/baris, cooldown 60 dtk); spam rotasi berjalan setelah tombol Spam dinyalakan. Heading papan hanya bisa diubah lokal. Sign hijack/bulk memakai RemoteFunction Sign tiap pemain; carry memakai `CarryRemote` (jarak server ~20 studs). Remote update 2026-12-23 (dance speed, carry permission, AFK system, refresh avatar, DJ, title, clothing, settings, gift/role) berstatus statis dari decompile client dan belum diuji live. API: `getgenv().__CidroTrollCleanup`, `__CidroTrollAFK`, `__CidroTrollSign`.

</details>

## Controls

| Shortcut default | Aksi |
| --- | --- |
| `RightShift` atau `Ctrl+U` | Tampilkan / sembunyikan window utama |
| `Ctrl+K` | Cari saat window terbuka |
| `H` | Tampilkan / sembunyikan HUD Build an AI |

Di layar sentuh, tap tombol floating untuk membuka window. Layar sempit memakai navigation drawer. Untuk HUD: drag header untuk memindahkan, `−` untuk collapse, `+` untuk expand.

| Game | Setting visibilitas HUD |
| --- | --- |
| Build an AI | Dashboard → Training HUD → Show training HUD |
| Cursed Blade, Dance Now! | Show Mini HUD |
| Demonology | Show Top Detector HUD |
| RPG Incremental [ALPHA] | Home → HUD & Live Stats → Show Mini HUD |
| Tale of Cultivation | Cultivation → HUD & Live Stats → Show Mini HUD |

## Konfigurasi

- **Density** mengatur jarak antar kontrol dan group.
- **Settings → Interface → Reset Position** mengembalikan posisi window dan HUD.
- **Autosave** butuh akses file lokal. Preferensi bersama disimpan di `WIS_UI/preferences.json`, tiap game punya file sendiri seperti `WIS_UI/buildanai.json` atau `wis_deathball.luau`.

## Development

```text
loader.luau     Deteksi game, ambil ciphertext, decrypt, lalu muat modul
ui/lib.enc      Library window, kontrol, notifikasi, HUD, sprite icon (WXD1)
ui/avatar.enc   Builder avatar untuk Evade / Universal (WXD1)
ui/larp.enc     Engine Korblox R/L, Headless, dan expensive cosmetics untuk Universal (WXD1)
games/*.enc     Modul game terenkripsi WXD1 + fallback Universal
tools/          Helper OS input (PowerShell) + template webhook Discord
.github/        Workflow announce ke Discord webhook
```

Semua modul game dan library UI disimpan sebagai ciphertext `.enc` (format `WXD1`: magic 4 byte, nonce 12 byte, ChaCha20 counter mulai 1). Loader mendekripsi di memori lalu menjalankan lewat `loadstring`; source `.luau` tidak disertakan di repo.

### Webhook announce (opsional)

`tools/discord_webhook_template.json` berisi template Components V2 untuk pengumuman update. Workflow `.github/workflows/announce.yml` mengirimnya saat template di-push ke `main` atau lewat `workflow_dispatch`. Set `DISCORD_WEBHOOK_URL` di **Settings → Secrets and variables → Actions** repo `wishubxd`.

### Helper OS input (opsional)

`tools/os_input_helper.ps1` adalah helper `SendInput` Windows untuk fitur yang butuh input OS-level (dipakai modul Blade Ball):

```powershell
powershell -ExecutionPolicy Bypass -File tools\os_input_helper.ps1 -Port 28465
```

## Catatan

- Menjalankan loader lagi akan mengganti window saat ini; sebagian hook bisa tetap aktif sampai reconnect.
- Loader mengambil `ui/lib.enc` dan `games/<slug>.enc` dari repo ini, mendekripsi WXD1 di memori, lalu memuatnya lewat `loadstring`.
- `games/buildanai.enc` gagal dikompilasi oleh `luau-compile` lama (batas 200 local register di baris 3947); error ini sudah ada di upstream dan tidak diubah.

## Credits & License

- **WISHUB** (`whiskyyyyys/wishubxd`) — hub script Roblox, lisensi [MIT](LICENSE).
- Icons: [Font Awesome Free 7.3.1](https://fontawesome.com/) by Fonticons, Inc., lisensi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
