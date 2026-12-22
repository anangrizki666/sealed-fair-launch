# Submit Package — Sealed Fair Launch (BNB Privacy Hackathon, Flap track)

Deadline: **16 Jan 2027 06:59 WIB**. Registrasi HackQuest: sanctuszum, track Flap.
Jangan posting apa pun sebelum Sanctus approve draft final di bawah.

---

## 1. Draft X post (utama, 250/280 karakter — akun non-Premium aman)

```
🔒 Sealed Fair Launch for Flap on BNB Chain

Flap's Agent ID gate + 2% cap already fight snipers. We add the missing layer: sealed bids, pro-rata allocation, private bid size — no bundle speed race.

Live on BSC testnet 👇
sealed-fair-launch.vercel.app
```

Catatan:
- URL di X dihitung 23 karakter (t.co), jadi hitungan riil lebih pendek lagi.
- Opsional sebelum posting: tag akun resmi Flap/BNB Chain + hashtag hackathon
  bila Sanctus mau (cek handle persisnya dulu, jangan tebak). Tambahan itu
  masih muat: sisa ruang ±30 karakter.
- Lampirkan screenshot frontend atau video pitch sebagai media post — post
  dengan media biasanya jauh lebih kelihatan daripada teks saja.

### Alternatif (243/280 karakter)

```
Flap already fights snipers. 🔒

Agent ID gate + 2% cap guard the curve. Sealed Fair Launch adds sealed bids, pro-rata allocation and private bid size — allocation without a bundle speed race.

Live on BSC testnet: sealed-fair-launch.vercel.app
```

## 2. Versi thread (5 post, tiap post ≤280 karakter)

**1/5**
```
🔒 Sealed Fair Launch — the privacy layer for Flap launches on BNB Chain.

Flap's Agent ID gate + 2% cap already fight snipers on gated launches. We complement them: bids stay sealed, allocation is pro-rata, bid size stays private. No bundle speed race. 🧵
```

**2/5**
```
What the gate doesn't hide: your bid size and intent are still public, and allocation still rewards whoever bundles fastest in block one. Speed is an edge; visibility is a leak.
```

**3/5**
```
The missing layer: commit–reveal.
1) Commit only a hash of your bid + deposit — amount stays sealed
2) Reveal after the window closes
3) Pro-rata allocation at one fixed price, per-wallet cap
4) Claim tokens + refund in one call
```

**4/5**
```
Live now on BSC testnet:
• Contract: testnet.bscscan.com/address/0x7dc385fbd87d4d0fc311e7113ae8f51bd1b1539e
• Demo: sealed-fair-launch.vercel.app
• Code: github.com/anangrizki666/sealed-fair-launch
Tests 5/5 passing.
```

**5/5**
```
Honest limits: deposit size is visible (over-depositing blurs it). Roadmap: fixed-denomination buckets → ZK bid validity → native "sealed launch" toggle for every Flap creator.

Built for the BNB Privacy Hackathon, Flap track. 🔒
```

---

## 3. Naskah video pitch 2 menit (~280 kata, tempo bicara normal)

Bahasa: Inggris (juri hackathon). Rekam voice-over di atas screen recording
frontend + BscScan. Tiap blok = satu scene storyboard di bawah.

**[0:00–0:20] Hook + masalah**
> "Flap already fights snipers: the Agent ID gate and 2% cap guard gated
> launches. But your bid size and intent are still public, and allocation
> still rewards whoever bundles fastest. I'm Anang, creator of FLAP
> SEMARANG — and this is Sealed Fair Launch, the missing privacy layer."

**[0:20–0:45] Solusi: commit**
> "Instead of bidding in the open, you commit a hash. On our demo page, I
> enter a bid, and the browser seals it: keccak256 of bidder, bid, and a
> secret salt. On-chain, all anyone sees is the hash and a deposit. Being
> speed gives zero edge — allocation no longer rewards the fastest bundle."

**[0:45–1:10] Reveal + alokasi**
> "After the window closes, bidders reveal. Over-deposits are refunded, so
> the visible deposit blurs your true bid size. Everyone pays one fixed
> price. Oversubscribed? Allocation is pro-rata and unfilled BNB comes
> back. A per-wallet cap stops whales from taking everything."

**[1:10–1:35] Bukti live**
> "This is live on BSC testnet today. Here's the contract on BscScan, the
> demo token, and our Foundry test suite — pro-rata allocation, anti-whale
> cap, bad-reveal and non-reveal penalty — five out of five passing.
> Claim is one call: tokens plus refund together."

**[1:35–2:00] Roadmap + penutup**
> "Honest limits: deposit size is visible, mitigated by over-depositing.
> Next: fixed-denomination buckets, ZK bid validity, and a native sealed
> launch toggle for every Flap creator. Sealed Fair Launch — fair launches,
> sealed bids. Try the demo, link below."

## 4. Storyboard demo (screen recording, total 2:00)

| Waktu | Visual | Aksi di layar |
|---|---|---|
| 0:00–0:20 | Frontend hero (sealed-fair-launch.vercel.app) | Scroll pelan dari judul ke bagian problem; zoom judul "Sealed Fair Launch" |
| 0:20–0:45 | Demo seal-a-bid di frontend | Ketik nominal bid → klik seal → tunjuk hash yang muncul; highlight "only the hash goes on-chain" |
| 0:45–1:10 | Frontend bagian how-it-works / alokasi | Scroll commit → reveal → allocate → claim; tunjuk cap per-wallet + refund pro-rata |
| 1:10–1:35 | BscScan testnet kontrak `0x7dc3…539e` + terminal `forge test` | Tunjuk alamat kontrak + tx deploy; cut ke hasil tes 5/5 hijau |
| 1:35–2:00 | Balik ke frontend hero + URL besar | Tahan frame URL demo + GitHub 3 detik terakhir buat screenshot-ability |

Tips rekam:
- Resolusi 1080p, zoom browser 125% biar teks kebaca di HP juri.
- Voice-over direkam terpisah, tempel di atas video (lebih bersih daripada
  ngomong sambil klik).
- Jangan tampilkan private key/seed/passphrase di layar mana pun; wallet
  yang dipakai demo = wallet testnet saja.
- Export MP4, upload YouTube (unlisted boleh) atau Loom — link-nya yang
  disubmit ke HackQuest.

---

## 5. Checklist submit HackQuest (4 link)

- [x] **1. Codebase** — https://github.com/anangrizki666/sealed-fair-launch
      (public, kontrak + tes 5/5 + frontend + script deploy)
- [x] **2. App website** — https://sealed-fair-launch.vercel.app
      (frontend live, alamat kontrak testnet sudah tampil)
- [x] **3. X post** — https://x.com/mrCreb404/status/2135516603769073758
      (terposting 23 Des 2026; tempel link ini ke form HackQuest)
- [ ] **4. Video pitch** — naskah + storyboard bagian 3–4; rekam, upload,
      tempel link videonya ke form HackQuest

Pendukung (sudah beres, buat isian form bila diminta):
- Kontrak BSC testnet (chain 97): `0x7dc385fbd87d4d0fc311e7113ae8f51bd1b1539e`
  — https://testnet.bscscan.com/address/0x7dc385fbd87d4d0fc311e7113ae8f51bd1b1539e
- Demo token: `0x5d34c38eb741eac88184f0d292b9bc633719fa27`
- Track: Flap — Privacy-Powered Token Launches
- Deskripsi proyek: pakai "The problem — and what Flap already solved" + "The fix" dari README.md

Urutan eksekusi yang disarankan:
1. Rekam video pitch (bagian 3–4) → upload → simpan link.
2. Posting X post (bagian 1) dengan video/screenshot terlampir → simpan link.
3. Isi form submit HackQuest dengan 4 link di atas → screenshot bukti submit.
4. Semua sebelum **16 Jan 2027 06:59 WIB** — target aman: submit ≥1 hari
   sebelum deadline.
