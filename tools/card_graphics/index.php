<?php
declare(strict_types=1);
// Reads the live playing-card roster; Joker artwork is never included.
$root = dirname(__DIR__, 2);
$folder = $root . '/assets/monsters/families/';
$roster = json_decode(file_get_contents($folder . 'roster.json'), true, 512, JSON_THROW_ON_ERROR);
$cards = $roster['cards'];
$cards[] = ['name' => 'WILD', 'art' => 'FAMILY_wild', 'family' => 'WILD', 'cost' => null];
$groups = array_keys($roster['families']);
$groups[] = 'Wild';
$images = [];
foreach ($cards as &$card) {
    $slug = substr($card['art'], 7);
    if (!preg_match('/^[a-z0-9_]+$/D', $slug)) { throw new RuntimeException('Invalid artwork name'); }
    $card['slug'] = $slug;
    $card['file'] = $folder . $slug . '.png';
    [$card['width'], $card['height']] = getimagesize($card['file']);
    $images[$slug] = $card['file'];
}
unset($card);
if (isset($_GET['image'])) {
    $key = $_GET['image'];
    if (!is_string($key) || !isset($images[$key])) { http_response_code(404); exit('Image not found'); }
    header('Content-Type: image/png');
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: no-cache');
    header('Content-Disposition: inline; filename="' . $key . '.png"');
    readfile($images[$key]);
    exit;
}
function esc(string $value): string { return htmlspecialchars($value, ENT_QUOTES, 'UTF-8'); }
function picture(array $card): string {
    return defined('CARD_GALLERY_STATIC')
        ? 'data:image/png;base64,' . base64_encode(file_get_contents($card['file']))
        : '?image=' . rawurlencode($card['slug']);
}
usort($cards, fn(array $a, array $b): int => [$a['cost'] ?? 0, $a['name']] <=> [$b['cost'] ?? 0, $b['name']]);
?><!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ogre &amp; Odds · Playing-card graphics</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#11201c;color:#eee9da;font:16px system-ui,sans-serif}main{max-width:1180px;margin:auto;padding:36px 24px}h1{font-size:32px;margin:0 0 8px}header p{color:#b4c6b8}.controls{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin:24px 0;position:sticky;top:0;padding:14px;background:#11201cf5;z-index:2}input,select,button,a.link{font:inherit;border:1px solid #63826d;border-radius:7px;background:#20382c;color:#f7edcf;padding:10px}input[type=search]{flex:1;min-width:170px}input[type=range]{width:120px;padding:0;accent-color:#e4c57c}label{display:flex;gap:9px;align-items:center}#count{color:#dfc078}section{margin:30px 0 38px}h2{font-size:23px;border-bottom:1px solid #476050;padding-bottom:12px}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:18px}article{padding:16px;border:2px solid #c1b586;border-radius:12px;background:#eee8db;color:#24322b;min-width:0}h3{margin:2px 0 7px;font-size:19px}article p{margin:7px 0;font-size:13px;color:#516052}.preview{border:0;background:repeating-conic-gradient(#d7d2c5 0 25%,#e6e1d5 0 50%) 0/16px 16px;width:100%;height:210px;display:grid;place-items:center;cursor:zoom-in;padding:8px}.sprite{image-rendering:pixelated;max-width:100%;max-height:190px;object-fit:contain;object-position:center}a.link{display:inline-block;text-decoration:none;padding:6px 10px;font-size:13px}.heavy{float:right;color:#644813;font-size:12px;font-weight:bold}dialog{background:#1b3025;color:#f5e8ca;border:2px solid #d5b967;border-radius:14px;max-width:92vw;min-width:280px;padding:22px;text-align:center}dialog::backdrop{background:#000b}dialog img{image-rendering:pixelated;object-fit:contain;width:320px;height:340px;max-width:75vw;display:block;margin:20px auto;background:repeating-conic-gradient(#304336 0 25%,#3b4e40 0 50%) 0/20px 20px}dialog button{cursor:pointer}[hidden]{display:none!important}
</style></head><body><main>
<header><h1>Playing-card graphics</h1><p>Ogre &amp; Odds · 20 monsters + the Wild card · Original PNG artwork, grouped by family.</p></header>
<div class="controls"><input id="search" type="search" placeholder="Find a monster…" aria-label="Search monsters"><select id="family" aria-label="Family"><option value="">All families</option><?php foreach ($groups as $group): ?><option><?= esc($group) ?></option><?php endforeach ?></select><label>Zoom <input id="scale" type="range" min="3" max="10" value="6"><span id="zoom">6×</span></label><span id="count">21 graphics</span></div>
<?php foreach ($groups as $group): ?>
<section data-group="<?= esc($group) ?>"><h2><?= esc($group) ?></h2><div class="grid">
<?php foreach ($cards as $card): if ($card['family'] !== strtoupper($group)) { continue; } $url = picture($card); $name = ucwords(strtolower($card['name'])); ?>
<article data-name="<?= esc(strtolower($card['name'])) ?>"><?php if (($card['cost'] ?? 0) >= 6): ?><span class="heavy">HEAVY</span><?php endif ?><h3><?= esc($name) ?></h3><p><?= $card['cost'] === null ? 'Fills one missing monster' : 'Rank ' . $card['cost'] ?> · <?= $card['width'] ?>×<?= $card['height'] ?> px</p>
<button class="preview" data-title="<?= esc($name . ' · ' . $group) ?>" aria-label="Enlarge <?= esc($name) ?>"><img class="sprite" src="<?= esc($url) ?>" width="<?= $card['width'] ?>" height="<?= $card['height'] ?>" data-width="<?= $card['width'] ?>" data-height="<?= $card['height'] ?>" alt="<?= esc($name) ?>"></button>
<p><a class="link" href="<?= esc($url) ?>" download="<?= esc($card['slug']) ?>.png">Download PNG</a></p></article>
<?php endforeach ?></div></section><?php endforeach ?>
</main><dialog id="viewer"><h2 id="title"></h2><img id="large" alt=""><form method="dialog"><button>Close</button></form></dialog>
<script>
const cards=[...document.querySelectorAll('article')],sections=[...document.querySelectorAll('section')],search=document.querySelector('#search'),family=document.querySelector('#family'),scale=document.querySelector('#scale'),viewer=document.querySelector('#viewer');
function filter(){let count=0;for(const section of sections){let shown=0;for(const card of section.querySelectorAll('article')){card.hidden=!(card.dataset.name.includes(search.value.toLowerCase())&&(!family.value||section.dataset.group===family.value));if(!card.hidden){shown++;count++}}section.hidden=shown===0}document.querySelector('#count').textContent=count+' graphics'}
function zoom(){for(const img of document.querySelectorAll('.sprite')){img.style.width=(Number(img.dataset.width)*Number(scale.value))+'px';img.style.height=(Number(img.dataset.height)*Number(scale.value))+'px'}document.querySelector('#zoom').textContent=scale.value+'×'}
search.addEventListener('input',filter);family.addEventListener('change',filter);scale.addEventListener('input',zoom);
for(const button of document.querySelectorAll('.preview'))button.addEventListener('click',()=>{document.querySelector('#title').textContent=button.dataset.title;const image=document.querySelector('#large');image.src=button.querySelector('img').src;image.alt=button.dataset.title;viewer.showModal()});viewer.addEventListener('click',e=>{if(e.target===viewer)viewer.close()});zoom();filter();
</script></body></html>
