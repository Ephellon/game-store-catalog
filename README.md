# Game Store Catalog

## About

This is a catalog of PlayStation&reg;, Xbox&reg;, Nintendo&reg;, Epic Games&reg;, and Steam&reg; games. In lieu of a public API, this is a scrape from each store.

**Not updated regularly.**

If needed, you can [view a builder online](https://minkcbos.retool.com/app/game-store-catalog) to help make URL schemas and see examples.

If you'd like to maintain your own database(s), see [`Ephellon/store-scraper`](https://github.com/Ephellon/store-scraper).

**Starting with the next update, each store's catalog files move from `<store>/*.json` to `<store>/*.jsonl` (except `$.json`).**

For the original pretty-printed JSON version of this README, see [INITIAL_README](INITIAL_README.md).

**Note: The `.jsonl` examples below (and the per-store examples further down) are pretty-printed for readability only - in the actual `.jsonl` files, each entry is a single compact line.**

----

<!-- START REPLACEMENT --
    "name": "([^"]+)(?:[&: ]+|\([&+: ]*\)|\[[&+: ]*\])"
    "name": "$1"
-- END REPLACEMENT -->

#### PlayStation&reg;

- `/psn` &mdash; All (__18,946__<!--@psn.size-->) PlayStation&reg; (PS4&trade; & PS5&trade;) games
- `/ps5` &mdash; All (__10,639__<!--@ps5.size-->) PlayStation&reg;5&trade; games
- `/ps4` &mdash; All (__12,358__<!--@ps4.size-->) PlayStation&reg;4&trade; games

#### Xbox&reg;

- `/xbox` &mdash; All (__18,106__<!--@xbox.size-->) Xbox&reg; (Xbox&reg; & PC) games
- `/xbox-console` &mdash; All (__18,106__<!--@xbox.size-->) Xbox&reg; games
- `/xbox-pc` &mdash; All (__18,106__<!--@xbox.size-->) PC games

#### Nintendo&reg;

- `/nintendo` &mdash; All (__13,302__<!--@nintendo.size-->) Nintendo&reg; games

#### Steam&reg;

- `/steam` &mdash; All (__203,863__<!--@steam.size-->) Steam&reg; games

#### Epic Games&reg;

- `/epic` &mdash; All (__6,670__<!--@epic.size-->) Epic Games&reg; games

#### Quick links to entire libraries (large files)

| PlayStation&reg;  | Xbox&reg;         | Nintendo&reg;     | Steam&reg;        | Epic Games&reg;   |
| ----------------- | ----------------- | ----------------- | ----------------- | ----------------- |
| [PlayStation&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/!.jsonl) | [Xbox&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/!.jsonl) | [Nintendo&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/!.jsonl) | [Steam&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/!.jsonl) | [Epic Games&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/!.jsonl) |
| [PlayStation&reg;5&trade;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/ps5/!.jsonl) | [Xbox&reg; Console](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox-console/!.jsonl) | - | - | - |
| [PlayStation&reg;4&trade;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/ps4/!.jsonl) | [Xbox&reg; PC](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox-pc/!.jsonl) | - | - | - |

----

### Structures

`$.json`

```js
// $.json - Metadata
{
    "size": number,         // The number of game entries (i.e. line count of `!.jsonl`)
    "date": string,         // The (JSON) date the files were updated
    "diff": number<int>,    // The number of new entries added (or removed)
}
```

`!.jsonl`

```js
// !.jsonl - All games
// Each line is a [name, properties] pair. The file as a whole is not valid JSON;
// parse it line by line (see "Using the .jsonl files" below).
// ...
[
    name: string,                   // The game's name, UTF-16
    {
        name: string,               // The game's name, UTF-16
        type: ?string,              // The game's type (used by Xbox)
        price: string<Price:USD>,   // The game's price (USD)
        image: string<URL>,         // The game's cover image URL
        href: string<URL>,          // The game's purchase URL
        uuid: string|number,        // The game's UUID (varies per store)
        platforms: array<string>,   // The game's platform(s); e.g. "PS5", "Xbox One", "Nintendo Switch", etc.
        rating: ?string,            // The game's maturity rating, e.g. "everyone 10+"
    }
]
// ...
```

`_.jsonl` `a.jsonl` ... `z.jsonl`

```js
// _.jsonl a.jsonl ... z.jsonl - Letter shards
// Each line is one game object. The file as a whole is not valid JSON;
// parse it line by line (see "Using the .jsonl files" below).
// ...
{
        name: string,
        type: ?string,
        price: string<Price:USD> | string<"Announced", "Early access trial", "Free", "Game Trial", "Unavailable">,
            // "Announced" -> Item price is pending
            // "Early access trial" -> Item is pending but, can be played on a trial basis
            // "Free" -> Item is free to play/own
            // "Game Trial" -> Item is on a trial basis
            // "Unavailable" -> Item can no longer be purchased
        image: string<URL>,
        href: string<URL>,
        uuid: string|number,
        platforms: array<string>,
        rating: ?string<"everyone", "everyone 10+", "rating pending", "teen", "mature 17+", "none">,
}
// ...
```

### Using the `.jsonl` files

Nothing else changes: `$.json` metadata stays pretty-printed JSON, and every line of every `.jsonl` file is exactly one entry from the corresponding old `.json` array, in the same order - just deformatted: one compact JSON value per LF-terminated UTF-8 line (a `[name, properties]` pair in `!.jsonl`, a game object in the letter shards), with no indentation. Epic's file, for example, shrinks from ~3.5 MB pretty-printed to ~2.3 MB as JSONL (6,670 lines, matching `epic/$.json`).

**Breaking change:** update any URL or filename from `.json` to `.jsonl` for every catalog file except `$.json`, and parse it line by line - `.jsonl` is JSON Lines (NDJSON), not a single JSON document, so whole-file `JSON.parse` will fail. Old `.json` URLs (except `$.json`) will stop working once the rollout lands.

Best practices:

- **Stream it, don't load it.** Read one line at a time and `JSON.parse` / `json.loads` each line; a full catalog (Steam especially) never needs to be in memory at once.
- **Sanity-check the line count.** For `!.jsonl` it should equal `size` in that store's `$.json`; for the letter shards, their line counts together should too. Skip blank lines (e.g. a trailing newline).
- **Enjoy the diffs.** One game per line means a catalog update diffs as +/- one line per changed game instead of a block of re-indented JSON. Keep lines in a stable order when regenerating, or diffs will churn.
- **Need only one letter?** Use the matching letter shard (`a.jsonl`, `s.jsonl`, ...) instead of the whole `!.jsonl`.
- **Git/LFS note for maintainers:** the deformatting is done by a *cleaner* pass, and the existing `*.json` Git LFS pattern in `.gitattributes` does not match `.jsonl` - update patterns (or drop LFS for these files) as part of the rollout so the new files are tracked as intended.

Plain JavaScript (modern browsers and Node 18+ / Deno - uses global `fetch`, no imports or build step):

```js
// Letter-shard lines are game objects directly; !.jsonl lines are [name, game] pairs.
async function loadJsonl(url) {
  const text = await (await fetch(url)).text();
  return text
    .split("\n")
    .filter(function (line) { return line.trim(); })
    .map(function (line) { return JSON.parse(line); });
}

loadJsonl("https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/a.jsonl")
  .then(function (games) { console.log(games[0].name, games[0].uuid, games[0].platforms); });

// Whole catalog: loadJsonl(".../steam/!.jsonl") resolves to [name, game][] pairs;
// use pair[1] (or const [name, game] = pair) for the game object.
```

Node:

```js
import { createReadStream } from 'node:fs';
import { createInterface } from 'node:readline';

const rl = createInterface({ input: createReadStream('steam/!.jsonl', 'utf8') });
for await (const line of rl) {
  if (!line.trim()) continue;
  const [name, game] = JSON.parse(line);
  // ... use game.uuid, game.price, game.platforms, etc.
}
```

Python:

```python
import json

with open("steam/!.jsonl", encoding="utf-8") as f:
    for line in f:
        if not line.strip():
            continue
        name, game = json.loads(line)
```

jq:

```sh
jq -c . steam/!.jsonl        # validate / re-emit compact lines
jq -s . steam/!.jsonl        # slurp back into one JSON array of pairs
jq -r 'select(.[1].platforms | index("Windows")) | .[0]' steam/!.jsonl
```
----

# PlayStation&reg;

<details><summary><b>18,946</b><!--@psn.size--> games | <b>2026-12-08T07:10:14.594Z</b><!--@psn.date--> | <b>+107</b><!--@psn.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `0 Degrees` `[PROTOTYPE™]` `#Funtime`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/psn/z.jsonl) - All games that begin with `Z`

</details>

```js
/* PlayStation® */
// ...
{
    "name": "Jack Move",
    "price": "$19.99",
    "image": "https://image.api.playstation.com/vulcan/ap/rnd/202208/0311/QNhcccNfqdO0Yf8gMo4yVnv0.png",
    "href": "https://store.playstation.com/en-us/product/UP4416-CUSA32154_00-8667761992349718",
    "uuid": "UP4416-CUSA32154_00-8667761992349718",
    "platforms": [
        "PS4"
    ],
    "rating": null
}
// ...
```

----

# Xbox&reg;

<details><summary><b>18,106</b><!--@xbox.size--> games | <b>2026-12-08T07:10:07.070Z</b><!--@xbox.date--> | <b>+75</b><!--@xbox.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `20XX` `3on3 FreeStyle` `890B`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/xbox/z.jsonl) - All games that begin with `Z`

</details>

```js
/* Xbox™ */
// ...
{
    "name": "Jack Move",
    "type": "Product",
    "price": "$19.99",
    "image": "https://store-images.s-microsoft.com/image/apps.29635.13536821765519749.cfbde45b-cbb1-4694-a1bd-57f40c566293.65bcd4ae-e8e3-4b8a-a47f-c99cb9da90cc?w=200",
    "href": "https://www.xbox.com/en-us/games/store/jack-move/9N9J1FSDWZ6L",
    "uuid": "9N9J1FSDWZ6L",
    "platforms": [
        "Xbox Series X|S",
        "Xbox One"
    ],
    "rating": "none"
}
// ...
```

----

# Nintendo&reg;

<details><summary><b>13,302</b><!--@nintendo.size--> games | <b>2026-12-08T07:05:53.449Z</b><!--@nintendo.date--> | <b>+63</b><!--@nintendo.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `密室のサクリファイス／ABYSS OF THE SACRIFICE` `3D ADVANTIME` `8Doors: Arum's Afterlife Adventure`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/nintendo/z.jsonl) - All games that begin with `Z`

</details>

```js
/* Nintendo® */
// ...
{
    "name": "Jack Move",
    "price": "$19.99",
    "image": "https://assets.nintendo.com/image/upload/store/software/switch/70010000049263/36b3750b1fe7228279b369bfd915c6b7125a662464be29ac0927c0d9f06a26ea",
    "href": "https://www.nintendo.com/store/products/jack-move-switch/",
    "uuid": "70010000049263",
    "platforms": [
        "Nintendo Switch"
    ],
    "rating": "everyone 10+"
}
// ...
```

----

# Steam&reg;

<details><summary><b>203,863</b><!--@steam.size--> games | <b>2026-12-08T07:43:14.511Z</b><!--@steam.date--> | <b>+1,489</b><!--@steam.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/_.jsonl) - All games that begin with a non-alphabetic (Latin) character (`0` `[` etc.)

  - e.g. `890B` `Àrengard-Invasion` `执谕者：坠月之兆（Archenemy: Lunafall）`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/steam/z.jsonl) - All games that begin with `Z`

</details>

```js
/* Steam® */
// ...
{
    "name": "Jack Move",
    "price": "$19.99",
    "image": "https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/1099640/header.jpg?t=1729093888",
    "href": "https://store.steampowered.com/app/1099640",
    "uuid": "1099640",
    "platforms": [
        "Windows",
        "Mac"
    ],
    "rating": "none"
}
// ...
```

----

# Epic Games&reg;

<details><summary><b>6,670</b><!--@epic.size--> games | <b>2026-12-08T07:04:12.032Z</b><!--@epic.date--> | <b>+74</b><!--@epic.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/_.jsonl) - All games that begin with a non-alphabetic (Latin) character (`0` `[` etc.)

  - e.g. `2 in 1 Experience Hidden Objects` `"Buy The Game, I Have a Gun" -Sheesh-Man` `[REDACTED]`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/main/epic/z.jsonl) - All games that begin with `Z`

</details>

```js
/* Epic Games® */
// ...
{
    "name": "Jack Move",
    "type": "game",
    "price": "$19.99",
    "image": "https://cdn1.epicgames.com/spt-assets/2dce877db2224e6a9ffff78f805fe96a/jack-move-offer-11v6t.png",
    "href": "https://store.epicgames.com/en-us/p/jack-move-8f3b25",
    "uuid": "jack-move-8f3b25",
    "platforms": [
        "Windows"
    ],
    "rating": null
}
// ...
```

----

## Legal

Not affiliated with Sony Interactive Entertainment (LLC), Microsoft Corp. &copy;, Nintendo&reg;, Epic Games&reg;, or Valve&reg;; nor either's partners, subsidiaries, et al.
