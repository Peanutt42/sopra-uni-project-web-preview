# sopra-uni-project-web-preview

Static site of web version (WASM) of the sopra project

Go to <https://sopra.peternhennig.de>

## How to add new preview build?

```bash
# 3 is the sprint nr.
# (jq is required to be installed)
./add_entry.sh 3 ~/Projects/uni/sopra/
```

## How to push to <https://sopra.peternhennig.de>?

```bash
./push_to_pi.sh
```
