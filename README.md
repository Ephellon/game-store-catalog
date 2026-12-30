# Game Store Catalog

## About

This is a catalog of PlayStation&reg;, Xbox&reg;, Nintendo&reg;, Epic Games&reg;, and Steam&reg; games. In lieu of a public API, this is a scrape from each store.

**Not updated regularly.**

**January 31, 2027**: `.jsonl` files will be used, instead of `.json`.

If needed, you can [view a builder online](https://minkcbos.retool.com/app/game-store-catalog) to help make URL schemas and see examples.

If you'd like to maintain your own database(s), see [`Ephellon/store-scraper`](https://github.com/Ephellon/store-scraper).

**The examples below are pretty-printed for readability only; in the actual `.json`/`.jsonl` files, each entry is a single compact line.**

* [`json` branch](https://github.com/Ephellon/game-store-catalog/tree/json) → the normal JSON files
* [`jsonl` branch](https://github.com/Ephellon/game-store-catalog/tree/jsonl) → the new JSONL files

----

#### PlayStation&reg;

- `/psn` &mdash; All (__19,232__<!--@psn.size-->) PlayStation&reg; (PS4&trade; & PS5&trade;) games
- `/ps5` &mdash; All (__10,865__<!--@ps5.size-->) PlayStation&reg;5&trade; games
- `/ps4` &mdash; All (__12,474__<!--@ps4.size-->) PlayStation&reg;4&trade; games

#### Xbox&reg;

- `/xbox` &mdash; All (__18,272__<!--@xbox.size-->) Xbox&reg; (Xbox&reg; & PC) games
- `/xbox-console` &mdash; All (__18,272__<!--@xbox.size-->) Xbox&reg; games
- `/xbox-pc` &mdash; All (__18,272__<!--@xbox.size-->) PC games

#### Nintendo&reg;

- `/nintendo` &mdash; All (__15,332__<!--@nintendo.size-->) Nintendo&reg; games

#### Steam&reg;

- `/steam` &mdash; All (__211,085__<!--@steam.size-->) Steam&reg; games

#### Epic Games&reg;

- `/epic` &mdash; All (__6,921__<!--@epic.size-->) Epic Games&reg; games

#### Quick links to entire libraries (large files)

| PlayStation&reg;  | Xbox&reg;         | Nintendo&reg;     | Steam&reg;        | Epic Games&reg;   |
| ----------------- | ----------------- | ----------------- | ----------------- | ----------------- |
| [PlayStation&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/!.jsonl) | [Xbox&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/!.jsonl) | [Nintendo&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/!.jsonl) | [Steam&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/!.jsonl) | [Epic Games&reg;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/!.jsonl) |
| [PlayStation&reg;5&trade;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/ps5/!.jsonl) | [Xbox&reg; Console](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox-console/!.jsonl) | - | - | - |
| [PlayStation&reg;4&trade;](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/ps4/!.jsonl) | [Xbox&reg; PC](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox-pc/!.jsonl) | - | - | - |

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

Files (**except** `$.json`) will be transitioned to `.jsonl` format.

- In `!.jsonl`: one line = one `[name, gameObject]` pair.
- In the letter files (`a.jsonl`, `s.jsonl`, …): one line = one game object.

For example, Epic shrinks from ~3.5 MB to ~2.3 MB (6,670 lines), and keeps all of its information (checked against `epic/$.json`).

#### What is JSONL?

A normal `.json` file is **one** big document, usually spread over many indented lines for readability.

A `.jsonl` file has **no outer brackets and no commas between entries**. Each line is a complete, self-contained JSON value:

JSON
```json
[
    ["Example Game", {"price": 10}],
    ["Another Game", {"price": 20}]
]
```

JSONL
```jsonl
["Example Game", {"price": 10}]
["Another Game", {"price": 20}]
```

#### Breaking changes

- Rename every catalog file from `.json` to `.jsonl` — except `$.json`.
- Parse it **line by line**, not as one whole file. Whole-file `JSON.parse` (or `json.loads`) will fail.
- Old `.json` URLs (except `$.json`) will stop working when this rolls out.

Plain JavaScript:

```js
// Letter-shard lines are game objects directly; !.jsonl lines are [name, game] pairs.
async function loadJsonl(url) {
  const text = await (await fetch(url)).text();
  return text
    .split("\n")
    .filter(function (line) { return line.trim(); })
    .map(function (line) { return JSON.parse(line); });
}

loadJsonl("https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/a.jsonl")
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

<details><summary><b>19,232</b><!--@psn.size--> games | <b>2026-12-29T07:12:53.385Z</b><!--@psn.date--> | <b>+45</b><!--@psn.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `0 Degrees` `[PROTOTYPE™]` `#Funtime`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/psn/z.jsonl) - All games that begin with `Z`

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

<details><summary><b>18,272</b><!--@xbox.size--> games | <b>2026-12-29T07:14:05.178Z</b><!--@xbox.date--> | <b>+26</b><!--@xbox.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `20XX` `3on3 FreeStyle` `890B`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/xbox/z.jsonl) - All games that begin with `Z`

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

<details><summary><b>15,332</b><!--@nintendo.size--> games | <b>2026-12-29T07:08:14.461Z</b><!--@nintendo.date--> | <b>+105</b><!--@nintendo.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/_.jsonl) - All games that begin with a non-alphabetic character (`0` `[` etc.)

  - e.g. `密室のサクリファイス／ABYSS OF THE SACRIFICE` `3D ADVANTIME` `8Doors: Arum's Afterlife Adventure`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/nintendo/z.jsonl) - All games that begin with `Z`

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

<details><summary><b>211,085</b><!--@steam.size--> games | <b>2026-12-29T07:40:20.276Z</b><!--@steam.date--> | <b>+1,485</b><!--@steam.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/_.jsonl) - All games that begin with a non-alphabetic (Latin) character (`0` `[` etc.)

  - e.g. `890B` `Àrengard-Invasion` `执谕者：坠月之兆（Archenemy: Lunafall）`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/steam/z.jsonl) - All games that begin with `Z`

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

<details><summary><b>6,921</b><!--@epic.size--> games | <b>2026-12-29T07:21:36.773Z</b><!--@epic.date--> | <b>+86</b><!--@epic.diff|s--></summary>

[`!.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/!.jsonl) - All games (large file size)

  - Saved as JSONL - one `[name:string, properties:object]` pair per line (see Using !.jsonl below)

[`_.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/_.jsonl) - All games that begin with a non-alphabetic (Latin) character (`0` `[` etc.)

  - e.g. `2 in 1 Experience Hidden Objects` `"Buy The Game, I Have a Gun" -Sheesh-Man` `[REDACTED]`

[`a.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/a.jsonl) - All games that begin with `A`

[`b.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/b.jsonl) - All games that begin with `B`

[`c.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/c.jsonl) - All games that begin with `C`

[`d.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/d.jsonl) - All games that begin with `D`

[`e.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/e.jsonl) - All games that begin with `E`

[`f.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/f.jsonl) - All games that begin with `F`

[`g.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/g.jsonl) - All games that begin with `G`

[`h.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/h.jsonl) - All games that begin with `H`

[`i.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/i.jsonl) - All games that begin with `I`

[`j.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/j.jsonl) - All games that begin with `J`

[`k.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/k.jsonl) - All games that begin with `K`

[`l.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/l.jsonl) - All games that begin with `L`

[`m.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/m.jsonl) - All games that begin with `M`

[`n.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/n.jsonl) - All games that begin with `N`

[`o.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/o.jsonl) - All games that begin with `O`

[`p.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/p.jsonl) - All games that begin with `P`

[`q.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/q.jsonl) - All games that begin with `Q`

[`r.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/r.jsonl) - All games that begin with `R`

[`s.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/s.jsonl) - All games that begin with `S`

[`t.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/t.jsonl) - All games that begin with `T`

[`u.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/u.jsonl) - All games that begin with `U`

[`v.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/v.jsonl) - All games that begin with `V`

[`w.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/w.jsonl) - All games that begin with `W`

[`x.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/x.jsonl) - All games that begin with `X`

[`y.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/y.jsonl) - All games that begin with `Y`

[`z.jsonl`](https://raw.githubusercontent.com/Ephellon/game-store-catalog/jsonl/epic/z.jsonl) - All games that begin with `Z`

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
