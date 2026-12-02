# Emulátor Casio fx-82CE X

Výukový emulátor pro promítání studentům a domácí procvičování. Vše v češtině.

## Soubory
- `kalkulacka.html` – zdroj (HTML + CSS + JS v jednom souboru), odkazuje na `fx-82cex.webp`.
- `fx-82CEX-emulator.html` – **vygenerovaná** jednosouborová verze pro studenty (fotka jako base64). Needitovat ručně.
- `build.py` – `python build.py` vytvoří `fx-82CEX-emulator.html` a `docs/index.html` (GitHub Pages). Spustit po každé změně `kalkulacka.html`.
- `fx-82cex.webp` – fotka 1000×1000; souřadnice kláves v `KEYS` jsou v pixelech této fotky.

## Vývoj
- Spuštění: `.claude/launch.json` (node `.claude/serve.js` na portu 8765 – python http.server v náhledu usekával soubory); otevřít `/kalkulacka.html`.
  Přes `file://` v náhledu aplikace JS neběží.
- `?test` spustí autotest výpočtů (výsledek v konzoli), `?debug` zobrazí obrysy aktivních ploch kláves.
- Nový případ do autotestu: pole `cases` v `selfTest()` – sekvence id kláves → očekávaný text displeje.

## Architektura (sekce v `<script>` jsou číslované)
- Displej je HTML ve `<foreignObject>` uvnitř SVG, rozměry v jednotkách fotky (375×144).
- Přesná aritmetika: hodnota = `{x: float, ex: [{n,d,r}] | null, pi}` – součet ≤2 členů q·√r nebo q·π (BigInt).
  Výsledky funkcí (sin, log…) se zpětně rozpoznávají funkcí `recog` (1/2, √3/2, π/6).
- Editor: řádek = pole tokenů (string) a uzlů `{k, s:[řádky]}`; kurzor = `{path:[[index,slot]…], i}`.
- Obrazovky: `S.scr` → obsluha `H[scr]` + vykreslení `screenHTML()`.
- Texty nabídek jsou podle oficiálního českého manuálu: https://wes.casio.com/manual/cs/fx82cex
  (SETUP: 3 stránky po 4 položkách, číslování 1–4 na každé stránce). fx-82CE X nemá režim Rovnice.
- Návody: pole `GUIDES` (kroky `st(idKlávesy|null, text)`), nápověda: objekt `HELP`.

## Stav uložený v prohlížeči
`save()`/`load()` – localStorage klíč `fx82cex-stav` (nastavení, paměti, režim, funkce tabulky, data statistiky, vzhled).
Během návodu se neukládá a po návodu se uložený stav obnoví. `?test` stav nenačítá.

## Podle fotek skutečné kalkulačky (složka `fotky/`)
Ověřeno: MENU, SETUP (všechny podnabídky, výzva Pev/Věd/Norm), RESET (vč. potvrzení), CONV, CONST, OPTN (hyperbolické
funkce, jednotka úhlu), Kontrast, RECALL, chyby (matematická, syntaxe, argumentu, rozsahu), statistika (typy, editor,
OPTN ve výpočtech i editoru, podnabídky, výsledky po stránkách, nápis „Statistika“), hláška po RESET.
„Statist kalk“ = 2. stránka OPTN v editoru dat (potvrzeno). Odhad: jen CHYBA zásobníku.
Hodnoty konstant: CODATA 2014 (podle PDF návodu), J▸cal při 15 °C (4,1855).
Neemulováno: QR, INS, jiné jazyky než čeština.

## Funkce panelu (sekce 13 ve skriptu)
- Historie: `REC={base, keys}`; klik na řádek → `gotoStep(i)` = obnovit `base` a přehrát klávesy. „Vyčistit“ = `recReset()`.
- Sdílený odkaz: `#postup=<base64 nastavení>.<klávesy>` (1 znak = index v `KEYS`); otevře se jako návod (`openShared`).
- Návody `GUIDES`: kroky přes `seg(úkol, [klávesa|poznámka…])` a `info(text)`; krok zpět = `guideBack()` (tiché přehrání). Krátké, `p` = úlohy na procvičení `[zadání, výsledek, 'fact'?]`), nápověda `HELP` s příklady `[text, klávesy, výsledek]`.
- `TEMP` = návod/procvičování/sdílený postup – neukládá se, po skončení `endTemp()` obnoví uložený stav.
- Velký displej: `renderBig()` kopíruje LCD přes panel. Klávesnice PC: mapa `KB`.

## Zveřejnění
GitHub Pages ze složky `docs/` (větev main). Složka `fotky/` a původní obrázek se do gitu nedávají (.gitignore).

## Další poznámky
- Odmocnina, závorky a |x| se kreslí SVG křivkou (`SV`, `RAD`, `PAL`/`PAR`, `BAR`) – natáhnou se na výšku obsahu. `rowHTML` obaluje obsah závorek do `.pg`.
- Zlomek po čísle/proměnné/závorce: `wrapFrac()` přesune hodnotu do čitatele (jako skutečná kalkulačka).
- Návody jsou v sekcích `SECS` (Obecné, Matematika, Fyzika, Chemie) podle pole `g`. Seznam konstant: `showConsts()` + `CONST_INFO`.
- Kreslené popisky kláves ve vektorovém vzhledu: `VCUSTOM`.
