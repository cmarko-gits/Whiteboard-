# Završni ručni rad za prvo lokalno izdanje

Aktuelni završetak — 30. novembar 2026: [lokalni kandidat 0.8.1](LOCAL-0.8.1-CANDIDATE.md), source b34fc7d / CI 46336107291, završava glavnu matricu 6/6, dodatnih pet profila 5/5 i proveren/potpisan APK/AAB. **Sve tri završne softverske celine su završene.** Sledi sačuvana istorija svojih revizija. Raniji pregled 6/9 iz novembra ostaje zaseban plan sa tri ručne otvorene celine 5/6/9: govorni/fizički pregled i nezavisna kopija ključa; ne označavati ih kao izvršene. Granice starijih API35/16KB i userdebug sistemskih padova ostaju u konačnom izveštaju.

Aktuelno — 30. novembar 2026: radni source b34fc7da2bf6c484aab5cb6d0b3182d7873b6820 / [CI 46336107291](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46336107291), verzija 0.8.1/code 18. Prethodni 19f8216 završio je 4/6 poslova: svih pet profila prolazi 144/144 app + 13/13 data; API 36 dodatno prolazi R8/upgrade/window/adaptive, ali izrada dijagnostičkog APK-a pada pre dva dijagnostička slučaja, bez zapisanog unutrašnjeg uzroka. Verify prolazi 519 JVM i OSV 155 bez nalaza, pa pada zbog 23 nedostajuća license metapodatka; tačan HTTP uzrok nije zabeležen. Svih šest prvobitnih artefakata ostaje digest-provereno u artifacts/release-rc-19f8216-evidence.json. Nije tražen retry.

Nova CI ispravka čuva samo potpuno preuzet i bezbedno parsiran Maven XML, ograničava pokušaje za privremene mrežne greške i beleži HTTP status/uzrok; nepotpuni/HTML/DTD fajlovi ne ulaze u cache, a nerešena licenca i dalje obara notice gate. Osam offline scenarija i puna lokalna kontrola 155 licenci/notices prolaze. Lokalni dijagnostički build takođe prolazi (184 koraka / 210 s); time nije utvrđen uzrok prethodnog CI pada. Novi CI zadržava stacktrace i sve postojeće asercije, 519/144/13 inventar i dve odvojene dijagnostike. Ostaju 3 softverske celine: glavna matrica, pet dodatnih source-bound profila, završni APK/AAB pregled i pakovanje. Poslednja kvalifikovana distribucija ostaje 0.8.0/source 36cd15a. Stariji opisi ispod su istorija svojih revizija; fizički telefon je odložen po izboru korisnika, a govorni TalkBack i nezavisna kopija ključa nisu potvrđeni.

Presek dopunjen 15. novembra 2026. Merodavan status svih devet celina je u [RELEASE-READINESS.md](RELEASE-READINESS.md): **6/9 završeno, 3 otvoreno (5, 6, 9)**. [Kandidat 0.8.0/source 36cd15a](LOCAL-0.8.0-CANDIDATE.md) prolazi svih šest punih osnovnih CI poslova bez retry-ja, strict package/payload gates i vlasnički AAB potpis/bundletool proveru. Slede otvoreni dodatni softverski nalazi i ručni/hardverski koraci navedeni ispod; nije izvršena Play predaja. AI, backend, cloud i F07 ostaju van prvog izdanja.

## Pristupačnost i vizuelni pregled — celina 5

Radni [0.8.1/code 18](DIALOG-SYSTEM-BARS.md), source 19f8216 / [CI 46331150384](https://github.com/cmarko-gits/Whiteboard-/actions/runs/46331150384), koriguje smer liste i potvrde testnih akcija na pomerajućim dijalozima. C77ed04 završava 2/6 poslova; svi data slučajevi prolaze, native API 26 telefon i API 30 imaju 144/144. Originalni pre-cleanup folder i R8 snimci potvrđuju otvorene dijaloge nakon fizičkih klikova; native People row ostaje iznad viewport-a na API 33/36. Nova lokalna kompilacija/stil/arhitektura i pogođene host provere prolaze; puna nova matrica radi. Posle nje slede eksplicitno source-bound vizuelne/TalkBack/16 KB provere i pakovanje. 0.8.0 ostaje poslednja kvalifikovana distribucija.

Dopuna 13. novembra: [pravi TalkBack servis prolazi oba integraciona slučaja](ADDITIONAL-QUALIFICATION.md), uz vraćena početna podešavanja. Govor nije poslušan. Dodatna puna Google Play grupa ima 139/140 app: ponovni pronalazak kartice table posle long-press/duplicate/Undo/Redo/save toka zahteva ciljanu dijagnozu; ne zatvarati kao prolaz samo na osnovu uspešne standardne matrice.

- Sa stvarno uključenim TalkBack servisom poslušati onboarding, biblioteku/pretragu, foldere/Trash i kreiranje table. Potvrditi razumljive nazive, redosled i povratak pristupačnog fokusa.
- Proći izbor objekata i akcije bez preciznih poteza: tekst, beleške, oblici/bojenje, veze, mape uma, stranice, izbor/pomeranje, Undo/Redo i čuvanje.
- Proveriti sve modalne unose i birač boje: unos/greška/potvrda/odustajanje, rotacija, zatvaranje tastature i ponovni izričit unos. Keyboard fokus i TalkBack fokus nisu isto stanje.
- Proći import, editable ZIP backup/restore, raster/PDF izvoz i sistemsko deljenje, uključujući razumljivu poruku pri oštećenom fajlu ili izgubljenom pristupu odredištu.
- Vizuelno pregledati Light/Dark/System, srpski/engleski, font 150/200% i korisnički izabrane boje. Potvrditi čitljivost, kontrast, fokus i dostupnost kontrola, ne samo postojanje njihovih oznaka u hijerarhiji.

Automatizovani native/semantički testovi i screenshots imaju svoj source i dokaz. Ranija 0.4 TalkBack integracija i nova kompilacija RealTalkBackTest ne predstavljaju izvršen govorni pregled konačnog izdanja.

## Fizičko profilisanje — celina 6

Dopuna 13. novembra: dodatni API 35/16 KB dijagnostički proces pada u SQLite/JIT toku nakon 72 uspešna app slučaja i 13 data. Obična konfiguracija bez dijagnostičkih dodataka prolazi svih 140 app + 13 data, a originalni R8 APK zaseban napredni funkcionalni tok na istoj 16 KB slici. To ne utvrđuje uzrok prvog pada. [ADDITIONAL-QUALIFICATION.md](ADDITIONAL-QUALIFICATION.md) čuva originalni stack, source, hash-eve i granice kontrola; ceo kontrolni posao takođe nije zelen zbog kasnijeg QA toka/sistemske tastature. Ne proglašavati 16 KB kvalifikaciju kompletnom bez dokaza.

- Prema [PERFORMANCE.md](PERFORMANCE.md), zabeležiti tačan release APK/potpis, model, API, RAM, refresh rate i termalno stanje reprezentativnog telefona/tableta.
- Izmeriti stvarne Window/GPU frejmove i p50/p95/p99, crtanje/pomeranje/zoom i odziv unosa na dogovorenim scenama. Emulator/tracing rezultat ne proglašavati fizičkim FPS prolazom.
- Ponoviti male i velike dokumente, slike/PDF, čuvanje/izvoz i dužu sesiju; posmatrati peak/retained memoriju, low-RAM ponašanje, zagrevanje i potrošnju baterije.
- Proveriti olovku/prst/dlan i stvarne OS providere, IME i promenu prozora. Za instalaciju/nadogradnju čuvati postojeće podatke i prethodno napraviti proverenu editable rezervnu kopiju.
- Zasebno proveriti podržane 16 KB runtime uređaje/okruženje i stvarnu in-place OS nadogradnju. ELF/ZIP/BundleConfig provere potvrđuju strukturu paketa; postojeća API 26/30/33/36 matrica sama ne dokazuje te runtime slučajeve. API 36.1 i dodatne OEM varijante nisu deo ove matrice; novi lokalni image-i nisu preuzimani u ograničenju prostora.

Korisnik je prethodno izabrao nastavak bez fizičkog telefona. Ne treba prikazivati nedostupan hardver kao testiran. CI dijagnostički paket sa LeakCanary/Shark ima zasebne hash-eve i svrhu od optimizovanog release paketa.

## Nezavisna kopija upload ključa — celina 9

- Lokalni vlasnički ključ je izvan Git-a, u privatnom Windows direktorijumu pod ACL/DPAPI zaštitom. Privatni ključ i lozinka ne pripadaju repozitorijumu, CI artefaktima ili razgovoru.
- AAB 0.8.0 već je potpisan i strict owner/bundletool proveren; potpisni deo ove celine je završen. Javni upload sertifikat SHA-256 je 67158377779CBECE20CBED2E46F0D44EB337128E547F2B980FE648D720A3A522. To nije Google Play App Signing sertifikat.
- Potrebno je konkretno bezbedno odredište izvan C: diska. Druga kopija na istom disku ne štiti od njegovog kvara; odredište je zatraženo, ali još nije navedeno.
- Kopija mora omogućiti oporavak i ključa i njegove lozinke nezavisno od ovog Windows profila. Sam DPAPI password fajl nije prenosiv način oporavka.
- Proveriti otvaranje rezervne kopije i isti javni SHA-256 sertifikata. Dok to nije urađeno, nezavisna kopija nije završena.

Potpisivanje lokalnog AAB-a nije Play predaja. Play App Signing, nalog, listing/politike i eventualni obavezni test track ostaju zaseban vlasnički P opseg iz [LOCAL-REMAINING-TASKS.md](LOCAL-REMAINING-TASKS.md); nisu izvršeni ovim spiskom. Postojeći razvojni preview koristi svoj razvojni identitet, a upload ključ ima drugu ulogu.
