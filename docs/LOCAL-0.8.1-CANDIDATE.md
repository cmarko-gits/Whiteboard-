# Lokalni kandidat 0.8.1

Aktuelni presek: 30. novembar 2026. Aplikacioni izvor je **b34fc7da2bf6c484aab5cb6d0b3182d7873b6820**, verzija **0.8.1/code 18**. Sve tri završne softverske celine su završene u navedenom lokalnom/emulatorskom opsegu: glavna matrica, pet dodatnih profila i provereni/potpisani APK/AAB. Preostale softverske celine: **0/3**. Prethodna [0.8.0](LOCAL-0.8.0-CANDIDATE.md) distribucija ostaje sačuvana. Ručne granice i stariji infrastrukturni nalazi navedeni su ispod.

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

## Završena dodatna kvalifikacija

Tooling **ac888a0ed94695f0d2bbacbcd589fa7ce181dab9** koristi zamrznut b34fc7d checkout i originalni R8 APK iz artefakta **15341013690** glavne matrice. Originalni archive SHA-256 je **7CCCA71D44B8B467040F8A65A5E246AC4C0EA0E33625B704BC024830F70CFDB4**, APK SHA-256 **D99E75DDCCD83A9D4D58601EE6B7E23EC841F84D08FB5C16DE133FBD3C4AD4D8**. Preuzimanje odbija drugi izvor, sadržaj ili istekao artefakt; nema latest fallback-a.

| Profil | CI | Status |
|---|---|---|
| Teme/fontovi, API 36 / 16 KB, 32 originalne slike | [46339238118](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339238118) | Prolazi; svih 32 originala pregledano, podešavanja vraćena |
| R8 HEX/landscape/IME, 36.1 / 16 KB, stvarno offline | [46345132023](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46345132023) | Prolazi ceo posao i health; 4 CPU/4096 MiB; stvarno offline pre/posle; originalni keyboard PNG pregledan |
| Punih 144/13 bez dijagnostičkih dodataka, nova 36.1 / 16 KB slika | [46340769347](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46340769347) | Prolazi ceo posao: 144/13, R8/capture i health |
| Punih 144/13 sa dijagnostičkim dodacima, 36.1 Google Play / 16 KB, stvarno offline | [46347000200](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46347000200) | Prolazi ceo posao: 144/13, R8/capture, stvarno offline i health; isti APK, diagnostika ostaje uključena |
| Punih 144/13 i pravi TalkBack servis, API 36 Google Play | [46339278730](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339278730) | Prolazi ceo posao, oba servisna slučaja, R8 i capture; podešavanja vraćena; govor nije poslušan |

Prethodni otvoreni SQLite/JIT SIGSEGV, Google Play full-suite reopen i tamni status-bar nalazi ostaju u [ADDITIONAL-QUALIFICATION.md](ADDITIONAL-QUALIFICATION.md). Samo stvarni rezultati iste nove revizije mogu zatvoriti odgovarajući softverski nalaz.

Prva nova tema kohorta ima artefakt **15341577164**, archive SHA-256 **C1561C1E2C089C4545744860CFF4B6D7A50FD3E18A4A59019B8BE6B2E8A8703E**. Sve 32 digest-proverene slike pregledane su kroz četiri označena kontakt lista; originali nisu izmenjeni. Tamni picker pri fontu 200% sada ima svetle statusne ikone, a HEX i Cancel/Apply ostaju vidljivi u svim picker snimcima. Font 200% koristi scroll viewport-e, prelom teksta i skraćene naslove. Dokaz: `artifacts/theme-review-b34fc7d-all32.json`. Pregled je ograničen na te EN scene i ne predstavlja merenje svih kontrasta ili govorni TalkBack.

Prvi input [46339247498](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339247498) završio je ceo stvarni HEX/landscape/IME/recovery/save/reopen tok. Originalni keyboard PNG SHA-256 **6506FC4FDA5778BCEDC34754907FBC8CD4C51DFAD4FF888750BA489DB3FD6D97** prikazuje ceo `65B7F2`, dostupne akcije i otvoren Gboard. Ceo posao ipak ostaje neuspešan: završni health zapis sadrži `com.google.android.as` / `SmartspaceService` / `NoSuchElementException: Death link does not exist`. Greška nije obrisana ili izuzeta iz health uslova.

Originalni API 35 [standardni 46339260251](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339260251) i [dijagnostički 46339269177](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46339269177) nisu pokrenuli native app/data testove. Prvi beleži `system_server` SIGSEGV tokom boot-a, drugi NexusLauncher SIGSEGV pri početnom preview checkpoint-u. Oba koriste sliku `15/AE3A.240806.043/12960925` i emulator 37.3.10. Njihovi artefakti **15341610868** / **15341990412** ostaju digest-provereni; to ne utvrđuje unutrašnji uzrok starijeg SQLite/JIT pada aplikacije.

Tooling **073d5d4f30bc3616d322f0b8e7c6cce9c6255417** zato koristi noviju sliku `android-36.1` za dva puna 16 KB profila i input profil. Dostupnost revision 4 u channel-0 potvrđena je iz zvaničnih [Google APIs metapodataka](https://dl.google.com/android/repository/sys-img/google_apis/sys-img2-3.xml) i [Google Play metapodataka](https://dl.google.com/android/repository/sys-img/google_apis_playstore/sys-img2-3.xml). To je promena testnog okruženja, uz isti b34fc7d source/APK i svih 144/13 slučajeva; svi health uslovi ostaju. Ne predstavlja API 35 prolaz ili dijagnozu prethodnih padova. Novi profil beleži requested image, instalirane package/source metapodatke, stvarni major API i PAGE_SIZE; lokalni SDK nije menjan.

Prvi 36.1 input 46340794012 staje na stvarnom IME uslovu: LMKD u 02:30:27.621 UTC gasi aktivni `com.google.android.inputmethod.latin` (PID 5792, oom_score_adj 200), a dumpsys potvrđuje `mCurMethod=null` / `mInputShown=false`. Ima 4096 MiB guest RAM-a; to nije minimalni RAM zahtev aplikacije. Zaseban offline 46341533276 otvara tastaturu i stiže do landscape Apply; fizička akcija ne završava dijalog, a postojeća naknadna connected dijagnostika ga otvara uz tačan package/label ACK i JUnit prolaz. Originalni error ostaje failure; `color-apply-probe.json` beleži `canvas-opened-after-connected-accessibility-action`.

Dijagnostički 36.1 46340783900 prolazi punih **144 app + 13 data** bez prethodnog SQLite/JIT pada, ali završni health otkriva raniji `com.google.android.gms.persistent` / `SIM_STATE_CHANGED` startup ANR. Ceo posao ostaje neuspešan. Novi tooling **9eb6e073f908a79c4b3046a6c13a964f9d37a2c8** zato proverava izričitu offline mrežnu konfiguraciju i koristi jednu connected Apply akciju u CI-ju, bez fizičkog fallback-a ili ponavljanja kroz diagnostic handler. Lokalni običan smoke ostaje na postojećem fizičkom putu ako opcija nije izabrana. Pet pogođenih host provera i shell syntax prolaze; to nije zamena za nova dva stvarna CI rezultata u tabeli.

Korekcija mrežnog dokaza: f854025/46341533276 je proveravao samo Settings zastavice 1/0/0, a njegov connectivity dump i dalje ima aktivnu MOBILE/LTE mrežu 101. Taj zapis nije dokaz stvarnog offline režima. Dva 9eb6e07 pokušaja 46343405045/46343413162 zaustavljena su još tokom pripreme tog nepouzdanog uslova, pre testova. **B1a461b683e342202cef62b78a0087251c8ad418** zato odjavljuje emulirani modem i zahteva stvarno stanje Wi-Fi servisa `disabled`, airplane=1 i tačno jedan `Active default network: none`, i pre i posle celog toka. Stanje se čuva i kada priprema ne uspe. Host provera odbija pet negativnih primera, uključujući upravo opaženi aktivni network 101 uprkos isključenim zastavicama. Novi dokazi ne preimenuju stare pokušaje u prolaz. Model emulator modema je opisan u [zvaničnoj dokumentaciji konzole](https://developer.android.com/studio/run/emulator-console); značenje connectivity dump-a provereno je u [AOSP ConnectivityService izvoru](https://android.googlesource.com/platform/packages/modules/Connectivity/+/4231cf5957078dc9a9e8a2343147e4c85b54abcf/service/src/com/android/server/ConnectivityService.java).

B1a461b input 46344178106 prolazi stvarni offline/IME/HEX/recovery/save/reopen tok, ali health beleži `com.android.vending` / `SIM_STATE_CHANGED` ANR. Dijagnostički 46344186239 staje pre native testova zbog odgovarajućeg GMS startup ANR-a. Logovi beleže guest CPU pressure `some avg10` oko 91% i I/O pressure oko 33–36%; to nije dokaz unutrašnjeg uzroka. Svi originalni neuspesi ostaju sačuvani, bez brisanja logova ili izuzetaka iz health kriterijuma.

Tooling **7f6855062b0cabd852bf336ad3611c6ce2997de4** sprovodi zasebnu, ograničenu 4 CPU/4096 MiB kontrolu za input i dijagnostički profil. Zahteva najmanje četiri stvarna host CPU-a i dovoljno host memorije, beleži host/guest konfiguraciju i zadržava iste aplikacione asercije i rokove. Default konfiguracija ostalih profila ostaje 2 CPU; host test proverava idempotentnost i odbijanje nedozvoljenog CPU/RAM override-a. Input kontrola je prošla na host-u sa 4 CPU i 16078392 KiB RAM-a. Njen originalni keyboard PNG SHA-256 **E78C2E8DEF8AF3755B1097F212350FBC0702F3D53DBD0815B7DDD4B7EFF18BB4** prikazuje ceo `65B7F2`, Cancel/Apply i otvoren Gboard. Ovaj prolaz ne utvrđuje uzrok starih ANR-ova ili minimalni RAM telefona. Odvojeni source secret pregled ovog QA tooling-a obuhvata 475 fajlova bez nalaza. U tom trenutku četiri od pet dodatnih profila su bila završena; završni prolaz petog je naveden u tabeli.

Dijagnostički 7f68550/46345140871 prolazi **144/144 app i 13/13 data**, kao i ANR/Java-fatal proveru posle native toka. Odvojeni native health ipak otkriva `/system/bin/traced` SIGABRT: Perfetto abort navodi `Memory watchdog trigger`, RSS prozor **36012032** bajta prema sopstvenom limitu **33554432** bajta. Ceo posao ostaje neuspešan, a oba sirova test izlaza i originalni native stack su sačuvani. **C1de46722415acbd0dbe4e9d962f41167fe3ee35** zato zadržava b34fc7d, sve dijagnostičke zavisnosti, 144/13, 4 CPU/4096 MiB, stvarni offline režim i sve health/OS watchdog limite; menja samo 36.1 16 KB image flavor iz Google APIs `userdebug` u Google Play `user`, isti flavor na kome je input kontrola prošla. Novi 46347000200 rezultat prolazi ceo posao u prvom pokušaju, uključujući 144/13, napredni R8 tok, capture, stvarno offline stanje i health. Izbor druge slike ne predstavlja utvrđenu ispravku starog Perfetto uzroka ili API 35 kvalifikaciju.

## Pregled paketa i bezbednosti

Unsigned inspection APK ima SHA-256 **ED2A798CAF29FA411B9855A953C127950C6F5DAC6EB9638EFABEFABCCB7B30A6**. VCS/verzija/SDK, osam native biblioteka, četiri ELF64 LOAD/RELRO i ZIP-P16 prolaze. Inspection AAB SHA-256 **E4611DDAB6767965910F0F0FC2820E865B30ED94CD7A17403459184B70A6375D** prolazi zvanični bundletool 1.18.3 validate i PAGE_ALIGNMENT_16K. To nisu distribucione kopije ili vlasnički potpis.

Lokalni Gitleaks pregled na checkout-u f223ecc prijavljuje 204 skenirane od 212 dostupnih revizija bez tajni; odvojen je od CI source pregleda. Izveštaji i granice su u [RELEASE-SECURITY-REVIEW.md](RELEASE-SECURITY-REVIEW.md). Nije izvršen nezavisan pentest.

API 36 dijagnostika b34fc7d koristi drugi debug APK sa LeakCanary/Shark i tracing-om: šest editor/media ciklusa, 12 posmatranih View-ova, bez preostalih canvas instanci. Frame uzorak te instrumentovane scene ima 89 frejmova i p95 451,32 ms; to nije release FPS ili fizičko merenje odziva. Originalni `diagnostic-qualification.json` iz glavnog artefakta zadržava celu metodologiju, hash-eve i granice rezultata.

## Završni paketi i preostale ručne granice

Svi dodatni profili su digest-provereni i vezani za b34fc7d i isti originalni R8 APK: `artifacts/release-b34fc7d-supplemental-qualified.json`. Provereni su stvarni 144/13 izlazi, oba prava TalkBack slučaja, vraćena podešavanja, sva 32 pregledana originala i stvarno offline stanje pre/posle input i dijagnostičkog profila. Glavni strict package gate ponovo potvrđuje 519/144/13, tri R8 toka, dve dijagnostike, upgrade, window/adaptive i tačan source.

Razvojni preview APK `artifacts/whiteboard-local-0.8.1-preview.apk`, **2582659** bajtova, SHA-256 **F6628217C9C8117A2AD115B212E25FE98B1DA57B5B54A6B54365AAE1C496B2A8**, ima proveren v2/v3 razvojni potpis i isti lokalni razvojni identitet prethodnog preview-a. Svih **381** payload/manifest stavki jednako je u sva tri originalna R8 APK-a; nula payload razlika. Isključene su samo četiri imenovane signer .RSA/.SF stavke i namerno različiti signing blokovi.

Vlasnički upload AAB `artifacts/whiteboard-0.8.1-play-upload.aab` ima SHA-256 **97695FCEB567D072613A59604C0FDD1971BA607F70A4EE525C8D100A15B19D96**. Strict jarsigner potvrđuje upload sertifikat **67158377779CBECE20CBED2E46F0D44EB337128E547F2B980FE648D720A3A522**; svih **390** originalnih AAB stavki ostaje nepromenjeno, DEX/native sadržaj jednak je kvalifikovanom preview-u i potpisani AAB ponovo prolazi zvanični bundletool validate. To nije Google Play App Signing sertifikat niti izvršena Play predaja. Privatni ključ ostaje izvan Git-a i CI-ja.

Dokazi: `artifacts/release-rc-b34fc7d-{packages,release-content-match}.json`, `artifacts/whiteboard-0.8.1-owner-signing.json` i povezani bundle/security izveštaji. APK/AAB nisu instalirani na fizički telefon.

Fizički telefon je odložen po izboru korisnika. Govorni TalkBack, fizičko GPU/low-RAM/OEM/stylus profilisanje i nezavisna prenosiva kopija ključa nisu potvrđeni. Nema novih lokalnih SDK/system-image preuzimanja; dodatni disk limit ostaje 3.400.000.000 bajtova. Cloud, backend, AI i Play predaja ostaju van ovog izdanja i zadatka.
