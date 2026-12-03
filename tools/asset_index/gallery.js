'use strict';
const PAGE_SIZE = 120;
function filterAssets(items, state, favorites = new Set()) {
  const words = state.query.toLowerCase().trim().split(/\s+/).filter(Boolean);
  const seen = new Set();
  return items.filter(item => {
    if (state.scale !== 'all' && item.scale !== state.scale) return false;
    if (state.top !== 'all' && item.top !== state.top) return false;
    if (state.directory) {
      if (state.recursive===false ? item.folder!==state.directory : !(item.folder===state.directory || item.folder.startsWith(state.directory+'/'))) return false;
    } else if (state.view==='directories' && state.recursive===false && item.folder!=='') return false;
    if (state.kind !== 'all' && item.kind !== state.kind) return false;
    if (state.dimensions && state.dimensions!=='all') {
      if (state.dimensions==='other') {
        if (item.width===item.height && [16,32,48].includes(item.width)) return false;
      } else if (item.width!==Number(state.dimensions) || item.height!==Number(state.dimensions)) return false;
    }
    if (state.sheets && !item.sheet) return false;
    if (state.favorites && !favorites.has(item.path)) return false;
    const text = item.path.toLowerCase();
    if (!words.every(word => text.includes(word))) return false;
    if (state.unique) {
      if (seen.has(item.hash)) return false;
      seen.add(item.hash);
    }
    return true;
  }).sort((a, b) => {
    if (state.sort === 'largest') return b.bytes - a.bytes || a.id - b.id;
    if (state.sort === 'smallest') return a.bytes - b.bytes || a.id - b.id;
    return (state.sort === 'name' ? a.name : a.path).localeCompare(state.sort === 'name' ? b.name : b.path, undefined, {numeric:true}) || a.id-b.id;
  });
}
if (typeof module !== 'undefined') module.exports = {filterAssets, PAGE_SIZE};
if (typeof document !== 'undefined') {
  const $ = id => document.getElementById(id);
  const {items, meta, folders=[], families=[]} = window.ASSET_CATALOGUE;
  const state = {scale:'all', top:'all', kind:'Images', query:'', sort:'path', unique:false, sheets:false, favorites:false, page:0, background:'checker', dimensions:'all',view:'files',directory:'',recursive:true};
  let favorites;
  try { favorites = new Set(JSON.parse(localStorage.getItem('tuin-asset-shortlist') || '[]')); } catch { favorites = new Set(); }
  let filtered = [], current = null, searchTimer;
  const nf = n => n.toLocaleString();
  const size = n => n >= 1048576 ? (n/1048576).toFixed(1)+' MB' : n >= 1024 ? (n/1024).toFixed(1)+' KB' : n+' B';
  const scaleName = value => ({'1x':'16px / 1×','2x':'32px / 2×','3x':'48px / 3×',shared:'Other / overview',all:'All scales'})[value];
  function node(tag, className, text) {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (text !== undefined) element.textContent = text;
    return element;
  }
  function toggleFavorite(item) {
    if (favorites.has(item.path)) favorites.delete(item.path); else favorites.add(item.path);
    try { localStorage.setItem('tuin-asset-shortlist', JSON.stringify([...favorites])); } catch {}
    if (current) $('favorite-item').textContent = favorites.has(current.path) ? '★ Remove from shortlist' : '☆ Add to shortlist';
    render();
  }
  function chooseScale(scale) {
    if(state.view==='directories' && ['1x','2x','3x'].includes(scale) && /^[123]x\//.test(state.directory)) {
      const next=state.directory.replace(/^[123]x\//,scale+'/');
      if(folders.some(folder=>folder.path===next))state.directory=next;
    }
    state.scale = scale;
    state.page = 0;
    location.hash = scale;
    render();
  }
  function render() {
    document.querySelectorAll('[data-view]').forEach(button=>button.classList.toggle('active',button.dataset.view===state.view));
    $('directory-panel').hidden=state.view!=='directories';
    $('family-panel').hidden=state.view!=='families';
    for (const selector of ['.resultline','#grid','#empty','.bottom'])document.querySelector(selector).hidden=state.view==='families';
    $('kind').disabled=$('sort').disabled=$('unique').disabled=$('sheets').disabled=$('dimensions-filter').disabled=state.view==='families';
    if(state.view==='directories')renderDirectory();
    if(state.view==='families')renderFamilies();
    filtered = state.view==='families' ? matchingFamilies().flatMap(f=>f.members.map(m=>items[m.source])) : filterAssets(items,state,favorites);
    const pages = Math.max(1,Math.ceil(filtered.length/PAGE_SIZE));
    state.page = Math.min(state.page,pages-1);
    document.querySelectorAll('#scales button').forEach(button => button.classList.toggle('active',button.dataset.scale===state.scale));
    document.querySelectorAll('#folders button').forEach(button => button.classList.toggle('active',button.dataset.folder===state.top));
    $('favorites').classList.toggle('active',state.favorites);
    $('favorites').querySelector('span').textContent = nf(favorites.size);
    $('section').textContent = state.favorites ? 'Your shortlist' : state.view==='directories' ? 'Files in '+(state.directory||'the pack root') : (state.top==='all' ? 'All assets' : state.top);
    const start = state.page*PAGE_SIZE;
    $('count').textContent = `${nf(filtered.length)} matching files · ${scaleName(state.scale)}${filtered.length ? ` · showing ${nf(start+1)}–${nf(Math.min(start+PAGE_SIZE,filtered.length))}` : ''}`;
    document.querySelectorAll('.page').forEach(span => span.textContent = `${state.page+1} / ${pages}`);
    document.querySelectorAll('.prev').forEach(button => button.disabled = state.page===0);
    document.querySelectorAll('.next').forEach(button => button.disabled = state.page>=pages-1);
    $('empty').hidden = state.view==='families'||filtered.length>0;
    const fragment = document.createDocumentFragment();
    for (const item of filtered.slice(start,start+PAGE_SIZE)) {
      const card = node('article','card');
      const preview = node('button','preview '+state.background);
      preview.setAttribute('aria-label','Inspect '+item.name);
      if (item.thumb) {
        const image = node('img');
        image.src = item.thumb;
        image.loading = 'lazy';
        image.alt = item.name;
        // Uniform enlargement for tiny icons, preserving integer-ish pixel structure.
        const factor = Math.min(4,110/Math.max(1,item.width),110/Math.max(1,item.height));
        if (factor>=1) { image.style.width = (item.width*Math.max(1,Math.floor(factor)))+'px'; image.style.height='auto'; }
        preview.append(image);
      } else preview.append(node('span','icon',({Fonts:'Aa',Documents:'≡',Archives:'▣'})[item.kind] || '◇'));
      preview.onclick = () => openItem(item);
      const star = node('button','star',favorites.has(item.path)?'★':'☆');
      star.setAttribute('aria-label',(favorites.has(item.path)?'Remove from':'Add to')+' shortlist: '+item.name);
      star.onclick = () => toggleFavorite(item);
      const body = node('div','card-body');
      const name = node('button','card-name',item.name);
      name.onclick = () => openItem(item);
      const path = node('small','',item.folder || 'Pack overview');
      path.title = item.path;
      const tags = node('div','meta');
      tags.append(node('span','tag',item.kind==='Images'?`${item.width} × ${item.height}`:item.kind));
      if (item.frames>1) tags.append(node('span','tag',`GIF · ${item.frames} frames`));
      else if (item.sheet) tags.append(node('span','tag','Sheet / overview'));
      tags.append(node('span','tag',size(item.bytes)));
      body.append(name,path,tags);
      card.append(preview,star,body);
      fragment.append(card);
    }
    $('grid').replaceChildren(fragment);
  }
  function openFolder(path) {
    state.view='directories';state.directory=path;state.top='all';state.query='';state.page=0;state.favorites=false;
    state.dimensions='all';state.sheets=false;state.kind='Images';
    const root=path.split('/')[0];
    const scale=root.match(/^([123])x/);
    if(scale)state.scale=scale[1]+'x';
    $('search').value='';$('sheets').checked=false;$('dimensions-filter').value='all';$('kind').value='Images';
    render();window.scrollTo({top:240,behavior:'smooth'});
  }
  function renderDirectory() {
    const crumbs=node('div','crumbs');
    const root=node('button','','Asset pack');root.onclick=()=>openFolder('');crumbs.append(root);
    let path='';
    for(const part of state.directory.split('/').filter(Boolean)) {
      path+=(path?'/':'')+part;const destination=path;
      crumbs.append(node('span','','/'));
      const crumb=node('button','',part);crumb.onclick=()=>openFolder(destination);crumbs.append(crumb);
    }
    $('breadcrumbs').replaceChildren(crumbs);
    const children=folders.filter(folder=>folder.path!=='' && folder.path.split('/').slice(0,-1).join('/')===state.directory);
    const here=folders.find(folder=>folder.path===state.directory);
    $('directory-summary').textContent=`${nf(here?.count||0)} files in this folder tree · ${nf(here?.direct||0)} directly here · ${children.length} subfolders. Open a folder to keep its original neighbors together.`;
    const query=state.query.toLowerCase();
    const grid=node('div','folder-cards');
    for(const folder of children.filter(child=>!query||child.path.toLowerCase().includes(query)||items.some(item=>(item.folder===child.path||item.folder.startsWith(child.path+'/'))&&item.path.toLowerCase().includes(query)))) {
      const button=node('button','folder-card');
      const childNames=folders.filter(f=>f.path.split('/').slice(0,-1).join('/')===folder.path).map(f=>f.name);
      button.append(node('span','folder-symbol','▰'),node('strong','',folder.name),node('small','',`${nf(folder.count)} files · ${childNames.length} subfolders`));
      if(childNames.length)button.append(node('p','',childNames.slice(0,7).join(' · ')+(childNames.length>7?' …':'')));
      else {
        const names=items.filter(item=>item.folder===folder.path).map(i=>i.name).slice(0,3);
        button.append(node('p','',names.join(' · ')));
      }
      button.onclick=()=>openFolder(folder.path);grid.append(button);
    }
    $('directory-grid').replaceChildren(grid);
  }
  function renderFamilies() {
    const fragment=document.createDocumentFragment();
    for(const family of matchingFamilies()) {
      const card=node('article','family-card');
      const heading=node('div','family-heading');
      const title=node('div');title.append(node('div','eyebrow','ORIGINAL PACK GROUP'),node('h3','',family.name),node('p','',family.description));
      const browse=node('button','',`Browse ${family.members.length} creatures →`);
      const scale=['1x','2x','3x'].includes(state.scale)?state.scale:'1x';
      browse.onclick=()=>openFolder(`${scale}/${family.name}`);
      heading.append(title,browse);card.append(heading);
      const members=node('div','family-members');
      for(const member of family.members) {
        const box=node('div','family-member');
        const portrait=node('button','monster-preview '+state.background);
        portrait.setAttribute('aria-label','Inspect '+member.name+' idle sheet');
        const image=node('img');image.src=member.preview;image.alt=member.name;image.loading='lazy';
        const factor=Math.min(3,110/member.width,110/member.height);
        image.style.width=(member.width*factor)+'px';image.style.height=(member.height*factor)+'px';
        portrait.append(image);portrait.onclick=()=>openItem(items[member.source]);
        const name=node('strong','',member.name);
        const files=node('button','member-files','See animations ↗');files.onclick=()=>openFolder(member.folders[scale]||member.folders['1x']);
        const star=node('button','member-star',favorites.has(items[member.source].path)?'★ Shortlisted':'☆ Shortlist');
        star.onclick=()=>toggleFavorite(items[member.source]);
        box.append(portrait,name,files,star);members.append(box);
      }
      card.append(members,node('small','family-path',`Original folders: 1x / ${family.name} • 2x / ${family.name} • 3x / ${family.name}`));
      fragment.append(card);
    }
    if(!fragment.childNodes.length)fragment.append(node('p','','No monster families match that search.'));
    $('family-grid').replaceChildren(fragment);
  }
  function matchingFamilies() {
    const query=state.query.toLowerCase().trim();
    return families.filter(f=>!query||[f.name,f.description,...f.members.map(m=>m.name)].join(' ').toLowerCase().includes(query));
  }
  function applyZoom() {
    if (!current) return;
    const image = $('full');
    if ($('zoom').value==='fit') {
      image.style.width = current.width<160 ? Math.min(current.width*4,380)+'px' : 'auto';
      image.style.height='auto'; image.style.maxWidth='100%'; image.style.maxHeight='72vh';
    } else {
      image.style.width=(current.width*Number($('zoom').value))+'px';
      image.style.height=(current.height*Number($('zoom').value))+'px';
      image.style.maxWidth='none'; image.style.maxHeight='none';
    }
  }
  function openItem(item) {
    current = item;
    $('name').textContent = item.name;
    $('detailkind').textContent = `${item.kind.toUpperCase()} / ${scaleName(item.scale)}`;
    $('dimensions').textContent = `${item.width?`${item.width} × ${item.height} pixels · `:''}${size(item.bytes)}${item.frames>1?` · ${item.frames} animation frames`:''}`;
    $('path').textContent = item.absolute;
    $('original').href = item.url;
    $('original').textContent = 'Open original ↗';
    $('badges').replaceChildren(node('span','tag',item.sheet?'Sprite sheet / overview':item.kind==='Images'?'Individual image':item.kind));
    $('stage').className = 'image-stage '+state.background;
    $('full').hidden = !item.thumb;
    $('fileplaceholder').hidden = !!item.thumb;
    if (item.thumb) { $('full').src=item.url; $('full').alt=item.name; }
    else { $('full').removeAttribute('src'); $('fileplaceholder').textContent=item.kind==='Fonts'?'Aa':'≡'; }
    $('favorite-item').textContent = favorites.has(item.path)?'★ Remove from shortlist':'☆ Add to shortlist';
    $('copy').textContent='Copy file path';
    $('zoom').value='fit';
    $('zoom').disabled=!item.thumb;
    applyZoom();
    if (!$('viewer').open) $('viewer').showModal();
    $('previous-item').disabled = filtered.indexOf(item)<=0;
    $('next-item').disabled = filtered.indexOf(item)>=filtered.length-1;
  }
  function stepItem(offset) {
    const index = filtered.indexOf(current)+offset;
    if (index>=0 && index<filtered.length) openItem(filtered[index]);
  }
  $('stats').replaceChildren(...[[nf(meta.images),'images'],[nf(meta.files),'total files'],[size(meta.bytes),'original pack']].map(([value,label])=>{const box=node('div');box.append(node('strong','',value),node('small','',label));return box;}));
  $('source').textContent = meta.source;
  for (const button of document.querySelectorAll('#scales button')) {
    const scale=button.dataset.scale;
    button.querySelector('small').textContent=nf(scale==='all'?meta.files:meta.scales[scale]||0)+' files';
    button.onclick=()=>chooseScale(scale);
  }
  const roots = [...new Set(items.map(item=>item.top))].sort((a,b)=>a.localeCompare(b,undefined,{numeric:true}));
  for (const folder of ['all',...roots]) {
    const button=node('button','',folder==='all'?'Everything':folder);
    button.dataset.folder=folder;
    button.append(node('span','',nf(folder==='all'?items.length:items.filter(i=>i.top===folder).length)));
    button.onclick=()=>{if(state.view==='directories'){openFolder(folder==='all'?'':folder);return;}state.top=folder;state.view='files';state.page=0;render();};
    $('folders').append(button);
  }
  $('search').oninput=()=>{clearTimeout(searchTimer);searchTimer=setTimeout(()=>{state.query=$('search').value;state.page=0;render();},140);};
  for (const id of ['kind','sort','unique','sheets']) $(id).onchange=()=>{state[id]=['unique','sheets'].includes(id)?$(id).checked:$(id).value;state.page=0;render();};
  $('background').onchange=()=>{state.background=$('background').value;render();};
  $('dimensions-filter').onchange=()=>{state.dimensions=$('dimensions-filter').value;state.page=0;render();};
  $('favorites').onclick=()=>{state.favorites=!state.favorites;state.view='files';state.directory='';state.top='all';state.page=0;render();};
  $('reset').onclick=()=>{Object.assign(state,{scale:'all',top:'all',kind:'Images',query:'',sort:'path',unique:false,sheets:false,favorites:false,page:0,dimensions:'all',view:'files',directory:'',recursive:true});for(const id of ['search','kind','sort'])$(id).value=({search:'',kind:'Images',sort:'path'})[id];$('recursive').checked=true;$('dimensions-filter').value='all';$('unique').checked=$('sheets').checked=false;location.hash='all';render();};
  $('recursive').onchange=()=>{state.recursive=$('recursive').checked;state.page=0;render();};
  document.querySelectorAll('[data-view]').forEach(button=>button.onclick=()=>{state.view=button.dataset.view;state.directory='';state.top='all';state.favorites=false;state.page=0;render();});
  document.querySelectorAll('.prev,.next').forEach(button=>button.onclick=()=>{state.page+=button.classList.contains('next')?1:-1;render();window.scrollTo({top:215,behavior:'smooth'});});
  $('close').onclick=()=>$('viewer').close();
  $('viewer').onclick=event=>{if(event.target===$('viewer')){const rect=$('viewer').getBoundingClientRect();if(event.clientX<rect.left||event.clientX>rect.right||event.clientY<rect.top||event.clientY>rect.bottom)$('viewer').close();}};
  $('zoom').onchange=applyZoom;
  $('favorite-item').onclick=()=>toggleFavorite(current);
  $('previous-item').onclick=()=>stepItem(-1);
  $('next-item').onclick=()=>stepItem(1);
  $('copy').onclick=async()=>{try{await navigator.clipboard.writeText(current.absolute);$('copy').textContent='Copied!';}catch{const range=document.createRange();range.selectNodeContents($('path'));window.getSelection().removeAllRanges();window.getSelection().addRange(range);$('copy').textContent='Path selected — press Ctrl+C';}};
  $('export').onclick=()=>{
    const selected=items.filter(item=>favorites.has(item.path));
    const escape=value=>'"'+String(value).replaceAll('"','""')+'"';
    const csv='\ufeff'+[['Name','Scale','Dimensions','File path'],...selected.map(i=>[i.name,scaleName(i.scale),i.width+'x'+i.height,i.absolute])].map(row=>row.map(escape).join(',')).join('\r\n');
    const url=URL.createObjectURL(new Blob([csv],{type:'text/csv;charset=utf-8'}));
    const link=node('a');link.href=url;link.download='Tuin-asset-shortlist.csv';link.click();setTimeout(()=>URL.revokeObjectURL(url),2000);
  };
  window.addEventListener('keydown',event=>{
    if ($('viewer').open && !['SELECT','INPUT'].includes(event.target.tagName)) {
      if(event.key==='ArrowRight')stepItem(1);if(event.key==='ArrowLeft')stepItem(-1);
    } else if(event.key==='/'&&!['INPUT','SELECT','TEXTAREA'].includes(event.target.tagName)) {event.preventDefault();$('search').focus();}
  });
  window.addEventListener('hashchange',()=>{const scale=location.hash.slice(1);if(['all','1x','2x','3x','shared'].includes(scale)){state.scale=scale;state.page=0;render();}});
  if(['all','1x','2x','3x','shared'].includes(location.hash.slice(1)))state.scale=location.hash.slice(1);
  render();
}
