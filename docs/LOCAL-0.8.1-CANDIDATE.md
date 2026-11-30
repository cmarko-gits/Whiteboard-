# Lokalni kandidat 0.8.1

Aktuelni presek: 30. novembar 2026. Aplikacioni izvor je **b34fc7da2bf6c484aab5cb6d0b3182d7873b6820**, verzija **0.8.1/code 18**. Prva od tri završne softverske celine je završena; dodatna kvalifikacija i završni distribucioni paketi su otvoreni. Poslednja kompletno pripremljena distribucija ostaje [0.8.0](LOCAL-0.8.0-CANDIDATE.md).

## Završena glavna matrica

[CI 46336107291](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46336107291) prolazi **6/6 poslova u prvom pokušaju**, bez retry-ja:

- 519 JVM testova; stil, arhitektura, debug/release lint i build.
- Po 144 app i 13 data testa na API 26 telefonu, API 26 tabletu, API 30, API 33 i API 36; bez failures/errors/skipped.
- Tri puna optimizovana R8/jezička/runtime toka, uključujući veze, mape uma, recovery i save/reopen.
- Stvarna API 36 binarna nadogradnja sa 0.7.2, tri window i četiri adaptive slučaja.
- Dve odvojene API 36 memorijske/frame dijagnostike.
- OSV/licence/notices 155 runtime komponenti, manifest/DEX offline politika i source scan 472 fajla bez prijavljenih poznatih nalaza ili tajni.

Svih šest originalnih arhiva ima proveren SHA-256. `artifacts/release-rc-b34fc7d-evidence.json` i `release-rc-b34fc7d-readiness-validation.json` potvrđuju tačan izvor, pokušaj, inventar, upgrade/window/adaptive i dijagnostičke dokaze. Status `passed-full-readiness-validation-no-distribution` ne znači da je napravljen novi distribucioni paket.

Prethodni 19f8216 završava 4/6: svi native profili prolaze 144/13, ali verify nema 23 license metapodatka, a kasniji API 36 dijagnostički APK build pada bez unutrašnjeg stacktrace-a. Njegovi originalni artefakti ostaju u `release-rc-19f8216-evidence.json`; nije tražen retry. B34fc7d uvodi bezbedno parsiran atomski POM cache, ograničene pokušaje samo za privremene mrežne greške, osam offline kontrola i detaljan dijagnostički build stacktrace. Lokalni prolaz i nova zelena matrica ne utvrđuju nezabeležen unutrašnji uzrok starog packaging pada.

## Dodatna kvalifikacija u toku

Tooling **ac888a0ed94695f0d2bbacbcd589fa7ce181dab9** koristi zamrznut b34fc7d checkout i originalni R8 APK iz artefakta **15341013690** glavne matrice. Originalni archive SHA-256 je **7CCCA71D44B8B467040F8A65A5E246AC4C0EA0E33625B704BC024830F70CFDB4**, APK SHA-256 **D99E75DDCCD83A9D4D58601EE6B7E23EC841F84D08FB5C16DE133FBD3C4AD4D8**. Preuzimanje odbija drugi izvor, sadržaj ili istekao artefakt; nema latest fallback-a.

| Profil | CI | Status |
|---|---|---|
| Teme/fontovi, API 36 / 16 KB, 32 originalne slike | [46339238118](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339238118) | Pokrenut; potreban pregled svih 32 PNG-a |
| R8 HEX/landscape/IME, API 36 / 16 KB | [46339247498](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339247498) | Pokrenut |
| Punih 144/13 bez dijagnostičkih dodataka, API 35 / 16 KB | [46339260251](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339260251) | Pokrenut |
| Punih 144/13 sa dijagnostičkim dodacima, API 35 / 16 KB | [46339269177](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339269177) | Pokrenut |
| Punih 144/13 i pravi TalkBack servis, API 36 Google Play | [46339278730](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339278730) | Pokrenut; govor nije poslušan |

Prethodni otvoreni SQLite/JIT SIGSEGV, Google Play full-suite reopen i tamni status-bar nalazi ostaju u [ADDITIONAL-QUALIFICATION.md](ADDITIONAL-QUALIFICATION.md). Samo stvarni rezultati iste nove revizije mogu zatvoriti odgovarajući softverski nalaz.

## Pregled paketa i bezbednosti

Unsigned inspection APK ima SHA-256 **ED2A798CAF29FA411B9855A953C127950C6F5DAC6EB9638EFABEFABCCB7B30A6**. VCS/verzija/SDK, osam native biblioteka, četiri ELF64 LOAD/RELRO i ZIP-P16 prolaze. Inspection AAB SHA-256 **E4611DDAB6767965910F0F0FC2820E865B30ED94CD7A17403459184B70A6375D** prolazi zvanični bundletool 1.18.3 validate i PAGE_ALIGNMENT_16K. To nisu distribucione kopije ili vlasnički potpis.

Lokalni Gitleaks pregled na checkout-u f223ecc prijavljuje 204 skenirane od 212 dostupnih revizija bez tajni; odvojen je od CI source pregleda. Izveštaji i granice su u [RELEASE-SECURITY-REVIEW.md](RELEASE-SECURITY-REVIEW.md). Nije izvršen nezavisan pentest.

API 36 dijagnostika b34fc7d koristi drugi debug APK sa LeakCanary/Shark i tracing-om: šest editor/media ciklusa, 12 posmatranih View-ova, bez preostalih canvas instanci. Frame uzorak te instrumentovane scene ima 89 frejmova i p95 451,32 ms; to nije release FPS ili fizičko merenje odziva. Originalni `diagnostic-qualification.json` iz glavnog artefakta zadržava celu metodologiju, hash-eve i granice rezultata.

## Preostali uslovi

Posle stvarnog završetka dodatnih profila slede provera tačnih distribucionih APK/AAB kopija, poređenje tri originalna R8 payload-a, razvojni potpis za kompatibilnu lokalnu nadogradnju i vlasnički AAB upload potpis sa ponovnom validacijom. Privatni ključ ostaje izvan Git-a i CI-ja.

Fizički telefon je odložen po izboru korisnika. Govorni TalkBack, fizičko GPU/low-RAM/OEM/stylus profilisanje i nezavisna prenosiva kopija ključa nisu potvrđeni. Nema novih lokalnih SDK/system-image preuzimanja; dodatni disk limit ostaje 3.400.000.000 bajtova. Cloud, backend, AI i Play predaja ostaju van ovog izdanja i zadatka.
