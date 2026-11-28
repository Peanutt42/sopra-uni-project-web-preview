# sopra-uni-project-web-preview

Static site of web version (WASM) of the sopra project

Go to <https://sopra.peternhennig.de>

## How to add new preview build?

Run

```bash
just build-web --release
```

in Sopra project repo and copy the `dist` dir into `./public/COMMIT_HASH/`.

Then replace the `"/..."` with a `"./..."` in the `index.html`.

Lastly, add entry in `./previews.json`.
