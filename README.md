# FastOS

[![ISO build and live boot](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml/badge.svg)](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml)

**Arch Linux · x86-64 · KDE Plasma · Wayland**

FastOS on itsenäinen Arch-pohjainen Linux-jakelu pelaamiseen ja päivittäiseen käyttöön. Sen voi käynnistää USB-tikulta ja kokeilla työpöytää ennen asennusta. Paketit tulevat Archin virallisista pakettivarastoista.

**[Lataa uusin koonti GitHub Actionsista](https://github.com/zcvrdm77fr-dotcom/fastos/actions/workflows/iso.yml)** · [Rakennusohje](#rakenna-oma-iso) · [Ilmoita viasta](https://github.com/zcvrdm77fr-dotcom/fastos/issues)

> **Kehitysversio.** Kokeile ensin virtuaalikoneessa. Live-käynnistyksen testi ei testaa asennusta oikealle levylle. Ota varmuuskopio omista tiedostoista ennen osiointia tai asennusta. Jos levy katoaa ajoittain UEFI:stä, siirrä tiedostot turvaan toimivalle levylle ennen asennusta.

## Työpöytä

![FastOS-hallintakeskuksen työpöytänäkymä](docs/center.png)

FastOSin hallintakeskus avautuu ensimmäisellä kirjautumisella. Löydät sen myöhemmin sovellusvalikosta nimellä **FastOS** tai päätteestä komennolla `fastos`. Kuvassa on käyttöliittymän paikallinen Qt-esikatselu.

- **Työpöytä** käyttää tummaa Breeze-teemaa, kolmea virtuaalityöpöytää ja FastOSin omaa 4K-taustakuvaa. Alt + Shift vaihtaa suomalaisen ja yhdysvaltalaisen näppäimistön välillä.
- **Pelit** sisältää Vulkanin ja GameModen testit. Mesa, RADV, Intel Vulkan, GameMode ja MangoHud ovat mukana. Steam on valinnainen asennuksen jälkeen. NVIDIA:n omia ajureita ei toimiteta.
- **Ääni** käyttää PipeWireä ja WirePlumberia. EasyEffectsille toimitetaan kahdeksan taajuuskorjainasetusta.
- **Huolto** näyttää resurssit, levyjen SMART-tiedot, NVMe-laitteet ja ytimen levyvirheet. Levytesti lukee tietoja. Se ei korjaa käynnistysmerkintöjä tai muuta osioita.

Zram pakkaa sivut muistissa zstd:llä. Laitteen enimmäiskoko on fyysisen RAM-muistin määrä, kuitenkin enintään 8 GiB. Tila otetaan käyttöön tarpeen mukaan. Pelikohtaiset muutokset voi ottaa käyttöön erikseen.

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
| `fastos status` | Laitteisto, muisti, zram, käynnistysmerkinnät ja ääni |
| `fastos disks` | Levyjen kunto ja tämän käynnistyksen levyvirheet |
| `fastos audio` | Käynnistää oman äänipalvelun uudelleen |
| `fastos update` | Päivittää Arch-paketit komennolla `pacman -Syu` |

FastOSin omat tiedostot asennetaan ISO:lta. Ne eivät tällä hetkellä päivity pacmanin kautta. Säilytä omat asetukset ennen kuin vaihdat niitä uudemman koonnin tiedostoihin.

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
- [Käynnistystesti](tests/boot.sh) käynnistää kuvan QEMUssa ilman verkkoa ja kiintolevyä. Anna OVMF-laiteohjelmiston polku tarvittaessa ympäristömuuttujalla `OVMF`. Testi odottaa KWin Waylandia, Plasmaa, NetworkManageria ja zramia.
- Aiempi [Debian-rakennusskripti](legacy/build-debian-iso.sh) on tallessa historiatietona. Arch-koonti ei suorita sitä.

FastOS on itsenäinen projekti. Arch Linuxin paketit ja niiden mukana tulevat tiedostot säilyttävät omat lisenssinsä.
