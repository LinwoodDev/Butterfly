---
title: Alojamento próprio
---

![Versão estável](https://img.shields.io/badge/dynamic/yaml?color=c4840d&label=Stable&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fstable%2Fapp%2Fpubspec.yaml&style=for-the-badge)
![Versão noturna](https://img.shields.io/badge/dynamic/yaml?color=f7d28c&label=Nightly&query=%24.version&url=https%3A%2F%2Fraw.githubusercontent.com%2FLinwoodDev%2Fbutterfly%2Fnightly%2Fapp%2Fpubspec.yaml&style=for-the-badge)

É fácil alojar o seu próprio servidor web do Butterfly.

## Servidor simples

Instale o Flutter e o [Rust com o rustup](https://rustup.rs). Prepare uma vez as ferramentas web e depois compile a partir da raiz do repositório. O Flutter copia o analisador do OneNote gerado em `app/web/pkg` para a versão distribuída.

```bash
rustup target add wasm32-unknown-unknown
cargo install wasm-pack --version 0.15.0 --locked
dart pub get -C tools
cd app
flutter pub get
dart ../tools/build_onenote_web.dart
dart ../tools/build_onnx_web.dart
flutter build web --no-pub --wasm --no-deprecated-js-interop --release --no-web-resources-cdn
dart ../tools/build_web_service_worker.dart
```

Disponibilize os ficheiros de `app/build/web` e devolva `index.html` se nenhum corresponder ao URL. Assim é possível abrir e recarregar ligações diretas como `/embed` e `/local/...`. Nas compilações Wasm, sirva `.mjs` como `application/javascript` e `.wasm` como `application/wasm`.

## Docker

### Docker Hub

Use o comando seguinte para obter a versão mais recente da imagem no Docker Hub.

```bash
docker pull linwooddev/butterfly
```

Etiquetas disponíveis

- `:latest` corresponde ao ramo principal atual
- `:dev` corresponde ao ramo de desenvolvimento atual
- `:stable` indica a versão estável mais recente, tal como a etiqueta do Git
- `:nightly` indica a versão noturna mais recente, tal como a etiqueta do Git
- As etiquetas que começam por `:v` indicam versões publicadas

Inicie o servidor com `docker run -p 8080:80 -d linwooddev/butterfly`.

### Compilação própria

Clone o repositório e execute `docker build -t linwood-butterfly .` na raiz.
Inicie o servidor com `docker run -p 8080:80 -d linwood-butterfly`.
