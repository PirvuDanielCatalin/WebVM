# WebVM (fork personalizat)

Fork al [leaningtech/WebVM](https://github.com/leaningtech/webvm): un mediu Linux (Debian) care rulează complet în browser, prin [CheerpX](https://cheerpx.leaningtech.com/) (emulare x86 → WebAssembly, client-side).

Instanța desfășurată include [Tailscale](https://tailscale.com/) preinstalat: la pornire, VM-ul se conectează automat la tailnet-ul propriu și primește același IP `100.x.y.z` la fiecare boot (identitate persistentă, salvată în imaginea `ext2` la build).

## Deployment

Totul se face prin GitHub Actions: workflow-ul [`deploy.yml`](.github/workflows/deploy.yml) construiește o imagine `ext2` dintr-un Dockerfile `i386` (`dockerfiles/debian_mini`) și o publică pe GitHub Pages, împreună cu UI-ul WebVM.

**Rulare:** tab-ul *Actions* → *Deploy* → *Run workflow*, cu:

| Input | Valoare |
|---|---|
| `DOCKERFILE_PATH` | `dockerfiles/debian_mini` |
| `IMAGE_SIZE` | `950M` (limita GitHub Pages este ~1 GB) |
| `DEPLOY_TO_GITHUB_PAGES` | `true` |
| `GITHUB_RELEASE` | `false` |

Pagina rezultată este servită prin GitHub Pages la URL-ul repo-ului.

## Configurare Tailscale

1. În consola de administrare Tailscale → *Settings* → *Keys*, generează un **auth key** cu opțiunile **Reusable** și **Pre-approved** (expirare cât mai lungă).
2. Adaugă-l ca secret GitHub, cu numele `TAILSCALE_AUTH_KEY` (*Settings* → *Secrets and variables* → *Actions*).
3. După prima rulare reușită, în consola Tailscale găsește nodul `danel-webvm` și dezactivează **Key expiry** pe el — altfel nodul va fi deconectat automat la expirarea cheii.

Dacă secretul lipsește, VM-ul pornește oricum, doar că fără Tailscale conectat (pașul de autentificare este non-fatal).

## Note tehnice

- La build, `tailscaled` rulează (userspace networking) și `tailscale up` se autentifică cu cheia din secret; starea nodului (`/var/lib/tailscale/tailscaled.state`) este exportată în imaginea `ext2`, de aceea IP-ul persistă fără cheie la boot.
- Cheia de autentificare nu ajunge niciodată în pagina publică: variabilele de mediu ale containerului sunt filtrate (`TAILSCALE_AUTH_KEY`) înainte de generarea fișierului de configurare.
- Build-urile `i386` necesită pasul de binfmt/QEMU din workflow: sandbox-ul GitHub Actions nu implementează syscall-urile de socket pe 32 de biți nativ.
