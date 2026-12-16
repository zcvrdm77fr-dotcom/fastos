# FastOS

[![ISO build and live boot](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml/badge.svg)](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml)

**Arch Linux · x86-64 · GNOME Shell · MacTahoe Dark · Wayland**

FastOS on itsenäinen Arch-pohjainen Linux-jakelu pelaamiseen ja päivittäiseen käyttöön. Sen voi käynnistää USB-tikulta ja kokeilla työpöytää ennen asennusta. Työpöytäpaketit tulevat Archin virallisista pakettivarastoista. FastOS toimittaa Shell-teeman kuvan mukana.

**[Lataa uusin koonti GitHub Actionsista](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml)** · [Rakennusohje](#rakenna-oma-iso) · [Ilmoita viasta](https://github.com/zcvrdm77fr-dotcom/fastos/issues)

> **Kehitysversio.** Kokeile ensin virtuaalikoneessa. Live-käynnistyksen testi ei testaa asennusta oikealle levylle. Ota varmuuskopio omista tiedostoista ennen osiointia tai asennusta. Jos levy katoaa ajoittain UEFI:stä, siirrä tiedostot turvaan toimivalle levylle ennen asennusta.

## Työpöytä

USB-kuva ja uusi levyasennus käyttävät oletuksena **GNOME Shelliä ja [MacTahoe Dark](https://github.com/vinceliuice/MacTahoe-gtk-theme) -teemaa**. Teema muuttaa muun muassa yläpalkkia, pika-asetuksia ja yleisnäkymää. Paina Super-näppäintä ja kirjoita sovelluksen nimi. Työpöydän kieliasettelu vaihtuu näppäimillä Alt + Shift (FI/US).

- User Themes on ainoa FastOSin oletuksena aktivoima GNOME-laajennus. Teema toimii paikallisista tiedostoista. Erillistä telakkaa tai sumennuslaajennusta ei asenneta. Sovellusten ja kirjautumisruudun ulkoasut säilyvät erillisinä.
- Voit valita asennetun järjestelmän kirjautumisruudussa **Plasma (Wayland)**. SDDM muistaa viimeksi käytetyn istunnon. Työpöydät eivät käynnisty yhtä aikaa.
- GNOMEn oman Shell-teeman saa takaisin komennolla `gsettings set org.gnome.shell.extensions.user-theme name ''`. Komento `gsettings reset org.gnome.shell.extensions.user-theme name` palauttaa FastOSin oletuksen.
- [Teeman alkuperä ja versio](vendor/mactahoe/README.md) sekä [lisenssi](overlay/usr/share/licenses/MacTahoe-Dark/COPYING). Teeman valmistaja on merkinnyt paketin GNOME 48:lle. Ulkoasu voi muuttua Archin GNOME-päivitysten mukana.

![FastOS-hallintakeskuksen työpöytänäkymä](docs/center.png)

Avaa hallintakeskus sovellusvalikosta nimellä **FastOS** tai päätteestä komennolla `fastos`. USB-kokeilussa se avautuu automaattisesti. Kuvassa on käyttöliittymän paikallinen Qt-esikatselu.

- **Työpöytä** avaa valitun istunnon järjestelmäasetukset, tiedostot ja päätteen.
- **Pelit** sisältää Vulkanin ja GameModen testit. Mesa, RADV, Intel Vulkan, GameMode ja MangoHud ovat mukana. Steam on valinnainen asennuksen jälkeen. NVIDIA:n omia ajureita ei toimiteta.
- **Suorituskyky** luo pelikohtaisen Steam-komennon. Voit rajata ruutunopeuden, nähdä ruutuajat tai käynnistää pelin kokonaan ilman MangoHudia. Kuormamittari toimii myös erikseen.
- **Ääni** käyttää PipeWireä ja WirePlumberia. EasyEffectsille toimitetaan kahdeksan taajuuskorjainasetusta.
- **Huolto** näyttää resurssit, levyjen SMART-tiedot, NVMe-laitteet ja ytimen levyvirheet. Levytesti lukee tietoja. Se ei korjaa käynnistysmerkintöjä tai muuta osioita.

Zram pakkaa sivut muistissa zstd:llä. Laitteen enimmäiskoko on fyysisen RAM-muistin määrä, kuitenkin enintään 8 GiB. Tila otetaan käyttöön tarpeen mukaan. Pelikohtaiset muutokset voi ottaa käyttöön erikseen.

### Pelaaminen 8 Gt:n koneella

Kun Linux ilmoittaa fyysisen muistin määräksi enintään 8 GiB, FastOS ottaa kevyen profiilin käyttöön kirjautuessa. Esimerkiksi 7,7 GiB kuuluu tähän ryhmään. Hetkellinen kuorma tai zramin koko ei vaikuta valintaan.

- Plasma lataa pienoisohjelmien laajennetut näkymät vasta avatessa. Ensimmäinen avaus voi kestää hieman pidempään. Itse asetettu `PLASMA_PRELOAD_POLICY` säilyy.
- GNOME käyttää FastOSin 1920 × 1080 -taustakuvaa. Myös Plasma valitsee sen kevyessä profiilissa 4K-kuvan sijaan. Myöhempi profiilin vaihto säilyttää käyttäjän taustakuvan.
- Asennetun järjestelmän hallintakeskus käynnistyy vain pyydettäessä. FastOS ei sulje avoimia sovelluksia tai muuta järjestelmän muistin loppumiseen liittyviä suojauksia.

Tarkista nykyinen profiili komennolla `fastos memory`. Näet käytettävissä olevan muistin, zramin ja enintään viisi eniten muistia käyttävää omaa prosessia. PSS jakaa yhteisten muistisivujen kustannuksen prosessien kesken. Saman sovelluksen eri prosessit näkyvät erikseen. Mittaus toimii ilman taustapalvelua.

Voit valita profiilin komennoilla `fastos memory light` ja `fastos memory normal`. Komento `fastos memory auto` palauttaa automaattisen valinnan. Kirjaudu muutoksen jälkeen ulos ja takaisin sisään.

### Valinnaisen Plasma-istunnon oletukset

Uusi käyttäjä aloittaa tyhjällä Plasma-istunnolla. Aiemman istunnon ohjelmat eivät avaudu itsestään. Baloon tiedostoindeksi ja KWin-sumennus ovat pois päältä ja animaatioiden kesto on puolet KDE:n normaalista. Sovellushaku toimii edelleen. Indeksoitua tiedostohakua varten voit ottaa tiedostohaun käyttöön KDE:n järjestelmäasetuksista. Myös istunnon palautus ja sumennus ovat muutettavissa siellä.

Live-kuvan käynnistysvalikko odottaa kolme sekuntia. Ytimen käynnistyksessä käytettävä initramfs on pakattu zstd:llä. Live-kuvasta jätettiin pois muun muassa pilvipalveluiden alustustyökalu, ylimääräinen asennin ja virtuaalikoneiden vierasagentteja. Esimerkiksi VirtualBoxin leikepöytäintegraatiota ei ole valmiina. Levyn tarkistustyökalut ja muistitesti säilyivät.

### Aiempien Plasma-kuvien käynnistysajat

[Koonti 4, 16.12.2026](https://github.com/zcvrdm77fr-dotcom/fastos/actions/runs/49751801183) käynnisti kummankin ISO:n kolme kertaa vuorotellen samalla QEMU/KVM-koneella. Testikoneessa oli 2 virtuaaliydintä, 5 GiB muistia, UEFI ja virtio-näytönohjain. Koneessa ei ollut kiintolevyä eikä verkkoyhteyttä.

| Live-kuva | ISO-koko | Valikon odotus | Käynnistysajan mediaani |
| --- | ---: | ---: | ---: |
| [Koonti 3](https://github.com/zcvrdm77fr-dotcom/fastos/commit/4e7d448260c488358def40d9e91b9d81c9f47f49) | 2 444 Mt | 15 s | 39,1 s |
| [Koonti 4](https://github.com/zcvrdm77fr-dotcom/fastos/commit/7ec34099b9ea7e0f2b116e53a22b65ee7402449b) | 2 408 Mt | 3 s | 24,1 s |

Aika QEMU:n käynnistyksestä Plasma-prosessien havaitsemiseen lyheni noin 38 %. Valikon muutos selittää 12 sekuntia 15 sekunnin erosta. Loppuero jää vieraskoneen viiden sekunnin tarkistusvälin sisälle. Mittaus ei kerro, milloin työpöytä vastaa ensimmäiseen klikkaukseen. Pelien suorituskyky ja asennus fyysiselle levylle ovat testaamatta.

## Kokeile USB-tikulta

1. Avaa viimeisin onnistunut **FastOS ISO** -ajo ja lataa **Artifacts**-kohdasta `FastOS-x86_64-…`. GitHub edellyttää kirjautumista. Koonti säilyy 7 päivää.
2. Pura ZIP ja suorita puretussa kansiossa `sha256sum -c SHA256SUMS`. Jatka vain, jos tarkistus onnistuu. Tarkistussumma havaitsee vioittuneen latauksen.
3. Kirjoita ISO esimerkiksi KDE ISO Image Writerilla tyhjälle USB-tikulle. Tarkista tikun koko ja malli ennen kirjoittamista. Tikun aiemmat tiedot häviävät.
4. Valitse UEFI:n käynnistysvalikosta USB-tikku. ISO ei sisällä Secure Boot -allekirjoitusta. Live-kuvassa on myös BIOS-käynnistysvaihtoehto. Levylle asennus vaatii UEFI:n.

Live-käyttäjä on `fastos`. Kirjautuminen on automaattinen, salasana on tyhjä ja sudo toimii ilman salasanaa vain live-kuvassa. Oletusarvoista SSH-palvelua ei käynnistetä. Live-istunnon omat muutokset katoavat sammutuksessa. Muille levyille kirjoitetut tiedot jäävät niille.

## Asenna levylle

Asennus tarvitsee internetyhteyden. Käytä ensin tyhjää virtuaalilevyä tai erillistä testilevyä. Asennin tukee yksinkertaista GPT-asettelua ilman salausta, RAIDia tai LVM:ää.

| Kohde | Edellytys |
| --- | --- |
| Järjestelmä | Tyhjä ext4- tai yhden laitteen Btrfs-osio, vähintään 30 GiB vapaata |
| EFI | GPT-tyypiltään EFI System, FAT32, vähintään 32 MiB vapaata, ei aiempaa `EFI/FastOS`-hakemistoa |

1. Yhdistä verkkoon ja avaa **FastOS → Asennus**. Tarkista levyt mallin ja koon perusteella. Tarvittaessa luo osiot **KDE:n osionhallinnassa** varaamattomaan tilaan. Älä alusta olemassa olevaa Windowsin EFI-osiota. Irrota molemmat kohdeosiot ennen jatkamista.
2. Valitse **Käynnistä asennus** tai suorita `sudo fastos-install`. Anna kummankin osion polku ja valitse uusi käyttäjätunnus. Asennin tarkistaa osiot ennen hyväksyntää.
3. Tarkista näytetyt UUID-tunnisteet. Kirjoita täsmälleen näytetty vahvistus. Asennin lataa paketit, määrittää työpöydän ja pyytää uuden salasanan. Älä katkaise virtaa kesken asennuksen.
4. GRUB asentuu polkuun `EFI/FastOS`. UEFI saa uuden käynnistysmerkinnän, mikä voi muuttaa käynnistysjärjestystä. Windowsin voi edelleen valita laiteohjelmiston valikosta, jos sen oma käynnistysmerkintä on kunnossa. FastOS ei etsi Windowsia automaattisesti GRUB-valikkoon.
5. Onnistumisviestin jälkeen käynnistä kone uudelleen ja valitse FastOS. Asennettu järjestelmä vaatii käyttäjän salasanan myös sudolle.

Jos asennus keskeytyy kirjoituksen jälkeen, osio voi sisältää osittaisen järjestelmän. Asennin ei tyhjennä sitä automaattisesti. Tarkista sisältö ja virheen syy ennen uutta yritystä.

## Pelaaminen

Aja asennuksen jälkeen näytönohjaimellesi sopiva komento. RX 580 käyttää AMD-vaihtoehtoa. Komento pyytää vahvistuksen, ottaa tarvittaessa käyttöön multilibin ja tekee koko järjestelmän päivityksen Steamin ja 32-bittisten kirjastojen asennuksen yhteydessä.

| Komento | Toiminto |
| --- | --- |
| `fastos gaming amd` | Steam ja 32-bittinen RADV |
| `fastos gaming intel` | Steam ja 32-bittinen Intel Vulkan |
| `fastos game %command%` | Steamin pelikohtainen käynnistysvalinta GameModelle ja MangoHudille |
| `fastos game --low-ram --stats %command%` | Kokeile pelikohtaista muistiasetusta ja näytä mittarit |
| `fastos game --stats %command%` | Näytä FPS, ruutuaika, CPU, GPU, RAM ja VRAM |
| `fastos game --stats --fps 60 %command%` | Sama mittaristo sekä 60 FPS:n raja |
| `fastos game --no-hud %command%` | Käynnistä peli GameModella ilman FastOSin lisäämää MangoHudia |
| `fastos perf` | Näytä muisti, zram, tuetut GPU-lukemat ja resurssien odotusajat |
| `fastos perf 60` | Kerää näytteet kerran sekunnissa minuutin ajan. Kesto voi olla 1–600 sekuntia |
| `fastos status` | Laitteisto, muisti, zram, käynnistysmerkinnät ja ääni |
| `fastos disks` | Levyjen kunto ja tämän käynnistyksen levyvirheet |
| `fastos audio` | Käynnistää oman äänipalvelun uudelleen |
| `fastos update` | Päivittää Arch-paketit komennolla `pacman -Syu` |

### Kokeile pelikohtaista muistiasetusta

**Suorituskyky → Kokeile pienempää muistinkulutusta pelissä** lisää komentoon valinnan `--low-ram`. Se asettaa glibc:n muistialueiden enimmäismääräksi neljä (`MALLOC_ARENA_MAX=4`) käynnistettävälle ohjelmalle ja sen lapsiprosesseille, jos käyttäjä ei ole jo asettanut arvoa. Pelin RAM-määrää ei rajata. Vaikutus riippuu pelin muistinhallinnasta, ja monisäikeinen peli voi hidastua. Valinta on oletuksena pois päältä.

Vertaa samaa kohtausta ensin komennolla `fastos game --stats %command%`, sitten komennolla `fastos game --low-ram --stats %command%`. Pidä muut asetukset samoina. Poista `--low-ram`, jos hyötyä ei näy tai ruutuajat heikkenevät.

### Testaa oma peli

![Suorituskyky-näkymän Qt-esikatselu, esimerkkinä 60 FPS](docs/performance.png)

1. Avaa **FastOS → Suorituskyky**. Valitse ensin ruutuajat ilman FPS-rajaa. Kopioi komento Steamin kyseisen pelin käynnistysvalintoihin. Ota vanha komento ensin talteen.
2. Käynnistä peli ja anna sen valmistella varjostimet. Aloita minuutin mittaus ja pelaa tuttu kohta läpi. Katso alinta käytettävissä olevan RAMin määrää, VRAM-huippua ja ruutuaikakäyrää.
3. Kokeile samaa kohtaa kuvataajuudella, jonka kone jaksaa ylläpitää. Esimerkiksi 60 FPS tarkoittaa noin 16,7 ms ruutua kohti. Rajasta on hyötyä, jos ruutuajat tasoittuvat ja ohjaus tuntuu hyvältä. Jos käytät pelin omaa rajoitinta, jätä FastOSin raja pois.

Mittari näyttää Linuxin PSI-odotusajan eli kuinka suuren osan ajasta vähintään yksi tehtävä odotti kyseistä resurssia. Jos RAM käy vähiin ja muistin odotusaika kasvaa, kokeile samaa kohtausta selain suljettuna. Jos VRAM täyttyy, kokeile pienempiä tekstuureja. Yksittäinen näyte ei tavoita kaikkia lyhyitä nykäisyjä. GPU-lukemat riippuvat ajurista. Mittaus ei jätä taustapalvelua käyntiin eikä lähetä tietoja verkkoon.

FastOS lisää uuden käyttäjän `gamemode`-ryhmään. GameMode pyytää rekisteröityneille peliprosesseille nice-arvoa −4. Asetus löytyy tiedostosta `~/.config/gamemode.ini`. Arvo `renice=0` poistaa prioriteetin muutoksen. Näytönohjainta ei ylikelloteta. FastOSin FPS-raja (10–999) tarvitsee MangoHudin. Valinnat `--fps` ja `--stats` asettavat pelille `MANGOHUD_CONFIG`-muuttujan, joka voi ohittaa asetustiedoston. Omat pelin argumentit säilyvät komennon perässä.

### Päivitys aiemmasta FastOSista

Seuraavat komennot päivittävät aiemman Plasma-asennuksen FastOS-työkalut. Ne eivät vaihda vanhaa työpöytää GNOMEen. Pacman päivittää Arch-paketit. FastOSin työkaluja ja oletusasetuksia ei vielä jaeta pacman-pakettina. Aiemmin asennettu FastOS voi ottaa muistiprofiilin, uuden pelikäynnistimen ja mittarin käyttöön ilman uutta levyosiota. Suorita seuraavat komennot uuden lähdekoodin juuressa **asennetussa FastOSissa** tavallisena käyttäjänä. Komennot varmuuskopioivat vanhat FastOS-ohjelmat ja säilyttävät olemassa olevan GameMode-asetustiedoston.

```bash
bash -eu <<'FASTOS'
test -f /usr/share/fastos/os-release
test ! -e /run/fastos-live
getent group gamemode >/dev/null
backup=$(mktemp -d "$HOME/fastos-backup.XXXXXXXX")
echo "$backup"
cp -a /usr/local/bin/fastos* "$backup/"
mkdir -p "$HOME/.config"
cp -n overlay/etc/skel/.config/gamemode.ini "$HOME/.config/"
profile=/etc/xdg/plasma-workspace/env/fastos-memory.sh
if test -f "$profile"; then cp -a "$profile" "$backup/"; fi
sudo install -Dm644 "overlay$profile" "$profile"
sudo install -m755 overlay/usr/local/bin/fastos{,-center,-perf,-session} /usr/local/bin/
sudo usermod -aG gamemode "$(id -un)"
FASTOS
```

Käynnistä FastOS uudelleen ja tarkista **Pelit → Testaa GameMode**. Edellä oleva päivitys ei muuta vanhan käyttäjän KDE-asetuksia tai käynnistysvalikkoa. Halutessasi voit ottaa kevyemmät työpöytäasetukset käyttöön KDE:n asetuksista.

## Rakenna oma ISO

Aja nämä komennot erillisessä Arch Linux x86-64 -ympäristössä. Varaa vähintään 30 GiB vapaata työtilaa. Archin vaihtuvat paketit voivat muuttaa koonnin kokoa ja sisältöä.

```bash
sudo pacman -Syu --needed archiso python git
git clone https://github.com/zcvrdm77fr-dotcom/fastos.git
cd fastos
bash tests/check.sh
sudo bash build-fastos-iso.sh
cd out
sha256sum -c SHA256SUMS
```

- `FASTOS_DRYRUN=1 bash build-fastos-iso.sh` luo vain profiilin. `WORKDIR` valitsee työtilan emohakemiston ja `OUTDIR` tuloshakemiston. Jokainen ajo luo yksilöllisen alihakemiston.
- [packages/desktop](packages/desktop) määrittää asennettavat paketit. [overlay](overlay) kopioituu sekä live-kuvaan että asennukseen. [live](live) sisältää ainoastaan käynnistysmedian asetuksia, asentimen ja testipalvelun.
- [Käynnistystesti](tests/boot.sh) käynnistää kuvan QEMUssa ilman verkkoa ja kiintolevyä. Anna OVMF-laiteohjelmiston polku tarvittaessa ympäristömuuttujalla `OVMF`. Testikoneella on 8 GiB RAM-muistia. Testi tarkistaa GNOME Shellin, kevyen muistiprofiilin, User Themes -laajennuksen aktiivisuuden, MacTahoe Dark -valinnan, NetworkManagerin ja zramin. Se ei arvioi ulkoasua kuvasta.
- Merkintä `[benchmark]` päähaaraan pusketun viimeisen commitin viestissä pyytää vertailua. Jos edeltävälle commitille on saatavilla onnistunut ISO ja KVM on käytössä, testi käynnistää molemmat kuvat vuorotellen kolme kertaa. Aika sisältää UEFI:n ja valikon. Testi havaitsee käynnissä olevat työpöytäprosessit viiden sekunnin välein. Se ei mittaa pelien FPS:ää tai asennetun koneen käynnistystä.
- Aiempi [Debian-rakennusskripti](legacy/build-debian-iso.sh) on tallessa historiatietona. Arch-koonti ei suorita sitä.

FastOS on itsenäinen projekti. Arch Linuxin paketit ja niiden mukana tulevat tiedostot säilyttävät omat lisenssinsä.
