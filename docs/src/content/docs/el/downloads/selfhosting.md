---
title: Selfhosting
---

![Stable release version](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Nightly release version](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

Είναι πολύ εύκολο να φιλοξενήσει το δικό σας διακομιστή web πεταλούδα.

## Απλός διακομιστής

Εγκαταστήστε το flutter και δημιουργήστε την εφαρμογή χρησιμοποιώντας:

```bash
cd app
flutter pub get
flutter build web
```

Serve files from `app/build/web` and fall back to `index.html` when no file
matches the URL. This lets users open and reload direct links such as `/embed`
and `/local/...`. For Wasm builds, serve `.mjs` as `application/javascript` and
`.wasm` as `application/wasm`.

## Προσάρτηση

### Dockerhub

You can pull the latest version of the image from Dockerhub using:

```bash
docker pull linwooddev/butterfly
```

The tags are:

- `:latest` is the current main branch
- `:dev` is the current develop branch
- `:stable` is the latest stable release (like the git tag)
- `:nightly` is the latest nightly release (like the git tag)
- Tags starting with `:v` are releases

Start the server using: `docker run -p 8080:80 -d linwooddev/butterfly`.

### Selfbuilding

Clone the repository and run `docker build -t linwood-butterfly .` from its root.
Start the server using: `docker run -p 8080:80 -d linwood-butterfly`.
