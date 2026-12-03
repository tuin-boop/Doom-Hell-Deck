# Playing-card artwork gallery

`index.php` reads the live `assets/monsters/families/roster.json` and PNGs. It includes the twenty normal monsters and the Wild card, without Jokers. No database or dependencies are needed beyond PHP 8.

Run from the project root:

```powershell
php -S 127.0.0.1:8768 -t tools/card_graphics
```

Then open `http://127.0.0.1:8768/`.

`index.html` is a standalone preview with embedded images; double-click it to browse without running PHP. To refresh it after changing artwork, run:

```powershell
php -r "define('CARD_GALLERY_STATIC', true); require 'tools/card_graphics/index.php';" > tools/card_graphics/index.html
```

Images retain their original pixels. Search, family selection, zoom, enlargement and PNG downloads work in both versions.
