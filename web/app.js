'use strict'

const el=id=>document.getElementById(id)
const reason=el('reason'), keyboard=el('keyboard'), chat=el('chat'), panel=el('panel')
const reduced=matchMedia('(prefers-reduced-motion: reduce)'),coarse=matchMedia('(pointer:coarse)')
let factor
// Fit the device to the viewport, including the native keyboard on touch screens.
function size(){
 const v=window.visualViewport
 factor=Math.min((innerWidth-6)/442,(innerHeight-8)/914)
 factor=Math.floor(factor*960)/960;el("device").style.setProperty("--z",factor)
 const h=v?v.height:innerHeight
 const y=reason===document.activeElement && h<innerHeight*.87 ? h/2-210*factor+(v.offsetTop||0):innerHeight/2
 el("device").style.top=Math.round(y-457*factor)/factor+"px";el("device").style.left=Math.round(innerWidth/2-221*factor)/factor+"px"
}
addEventListener('resize',size); if(window.visualViewport)visualViewport.addEventListener('resize',size);size()
// Treat composed emoji as a single character, just like Swift String.count.
const seg=typeof Intl.Segmenter==='function'?new Intl.Segmenter(undefined,{granularity:'grapheme'}):null
const segments=v=>seg?Array.from(seg.segment(v),part=>part.segment):Array.from(v)
function count(){
 let letters=segments(reason.value)
 if(letters.length>120)reason.value=letters.slice(0,120).join('')
 el('count').textContent=Math.min(120,letters.length)+'/120'
 keyboard.classList.toggle('upper',!reason.value||/[.!?]\s$/.test(reason.value))
}
reason.oninput=e=>{if(!e.isComposing)count()};reason.oncompositionend=count
let waiting=false,timers=[]
function later(fn,ms){timers.push(setTimeout(fn,reduced.matches?Math.min(ms,ms===1100?300:10):ms))}
// Simulate the applicant and admin roles on one device.
function page(name){
 for(const section of document.querySelectorAll('section')){
   const visible=section.id===name
   if(section.id==='chat'){section.inert=!visible;section.setAttribute('aria-hidden',!visible)}
   else section.hidden=!visible
 }
 size()
}
function sheet(open){
 chat.classList.toggle("closed",!open)
 el("open").disabled=open||waiting
 panel.inert=!open
}
function edit(expand){
 chat.classList.toggle('edit',expand);el('add').tabIndex=expand?-1:0
 if(expand){reason.focus({preventScroll:true});size()}
}
function reset(){
 timers.forEach(clearTimeout);timers=[];waiting=false
 reason.value='';count();edit(false);el("search").value='';el("search").hidden=true;find()
 el("message").textContent='';el('pending').hidden=true;el('send').classList.remove('busy')
 page('chat');sheet(true);layout('alpha')
}
el('add').onclick=()=>edit(true)
function closeSheet(){if(waiting)return;reason.blur();sheet(false);size()}
el("close").onclick=el('dimmer').onclick=closeSheet
el("open").onclick=()=>{sheet(true);if(chat.classList.contains('edit'))reason.focus({preventScroll:true})}
panel.onsubmit=e=>{
 e.preventDefault();if(waiting)return
 waiting=true;count()
 const s=reason.value.trim()
 el('quote').hidden=!s;el('message').textContent=s
 reason.blur();size();el('send').classList.add('busy')
 later(()=>{sheet(false);later(()=>{el('pending').hidden=false;later(()=>page('admin'),1100)},415)},190)
}
function resolve(accepted){
 reason.value='';el('message').textContent='';el('search').value=''
 el('empty').classList.toggle('dismissed',!accepted)
 el('accepted').hidden=!accepted;el('result').hidden=accepted;page("empty")
}
el('accept').onclick=()=>resolve(true)
el('dismiss').onclick=()=>resolve(false)
el('again').onclick=reset
document.querySelectorAll('.back').forEach(b=>b.onclick=reset)
function find(){
 const valid=('dervit '+el('message').textContent).toLowerCase().includes(el('search').value.toLowerCase().trim())
 el('group-label').hidden=!valid;el('card').hidden=!valid;el('noMatch').hidden=valid
}
el('filter').onclick=()=>{const s=el('search');s.hidden=!s.hidden;s.value='';find();if(!s.hidden)s.focus()}
el('search').oninput=find
addEventListener('keydown',e=>{if(e.key==='Escape'){if(!el('search').hidden){el("filter").click()}else if(reason===document.activeElement){reason.blur();if(!reason.value)edit(false)}else reset()}})
// The specular highlight follows the pointer while the button resists the drag.
for(const button of document.querySelectorAll('.glass')){
 const glint=button.querySelector('i');let start,rect
 const follow=e=>{
  if(start!==e.pointerId)return
  let x=(e.clientX-rect.x)/factor,y=(e.clientY-rect.y)/factor
  const dx=x-rect.width/factor/2,dy=y-rect.height/factor/2
  glint.style.transform='translate3d('+x+'px,'+y+'px,0)'
  button.style.setProperty('--x',Math.tanh(dx/90)*2.8+'px')
  button.style.setProperty('--y',Math.tanh(dy/55)*3.2+'px')
 }
 button.onpointerdown=e=>{
  if(!e.isPrimary)return
  start=e.pointerId;rect=button.getBoundingClientRect()
  button.style.setProperty('--s',1+Math.min(.086,20*factor/rect.width))
  button.classList.add('down');follow(e)
 }
 button.onpointermove=follow
 button.onpointerup=button.onpointerleave=button.onpointercancel=()=>{start=null;button.classList.remove('down')}
}
const head=el('head')
let drag
head.onpointerdown=e=>{if(waiting)return;drag={pos:e.clientY,id:e.pointerId,offset:chat.classList.contains('edit')?(coarse.matches?443:181):415};head.setPointerCapture(e.pointerId)}
head.onpointermove=e=>{
 if(!drag||drag.id!==e.pointerId)return
 const d=(e.clientY-drag.pos)/factor
 const y=d<0?-30*Math.tanh(-d/100):d
 panel.style.transition='none';panel.style.transform='translate3d(0,'+(drag.offset+y)+'px,0)'
 el('dimmer').style.opacity=.44*Math.max(.1,1-y/460)
}
head.onpointerup=head.onpointercancel=e=>{
 if(!drag)return
 const drop=(e.clientY-drag.pos)/factor
 drag=null;panel.style.transition='';panel.style.transform='';el('dimmer').style.opacity=''
 if(drop>84&&e.type!=='pointercancel')closeSheet()
}
// On desktop the virtual keyboard supports pointer input alongside physical keys.
let mode='alpha'
function layout(next){
 mode=next;keyboard.replaceChildren();keyboard.classList.toggle('symbols',mode!=='alpha')
 const key=(ch,x,y,w=35,small=false)=>{
  const k=document.createElement('span');k.className='key'+(small?' small':'')
  k.dataset.value=ch;k.style.cssText='left:'+(x-w/2)+'px;top:'+(y-22)+'px;width:'+w+'px;height:44px'
  k.textContent=ch
  keyboard.appendChild(k)
 }
 const rows=mode==='alpha'?['qwertyuiop','asdfghjkl','zxcvbnm']:mode==='num'?['1234567890','-/:;()$&@','.,?!’"#']:['😀😂🤣☺️🥲🥹🥰😘🤩🫶','👍👏🙌❤️😍😄😁😉📷','✨🦆🌅🐣💙🎉💯']
 rows.forEach((s,r)=>{const a=segments(s);a.forEach((ch,i)=>key(ch,201+39.3*(i-(a.length-1)/2),33+r*54))})
 key(mode==='alpha'?'⇧':'ABC',30,141,46,true);key('⌫',372,141,46,true)
 key(mode==='alpha'?'123':'ABC',34,195,54,true);key('😀',88,195,43,true)
 key('space',203,195,176,true);key('↵',347,195,94,true)
}
function pop(k,ch){
 if(reduced.matches||coarse.matches)return
 const old=el('letter');if(old)old.remove()
 const b=document.createElement('div');b.id='letter';b.textContent=ch
 b.style.left=Math.max(5,Math.min(342,k.offsetLeft-10))+'px';b.style.top=k.offsetTop-48+'px'
 keyboard.appendChild(b);b.onanimationend=()=>b.remove()
}
keyboard.onpointerdown=e=>{
 e.preventDefault()
 const k=e.target.closest('.key');if(!k)return
 let ch=k.dataset.value
 if(ch==='⇧'){keyboard.classList.toggle('upper');return}
 if(ch==='123'||ch==='ABC'||(ch==='😀'&&k.offsetTop>160)){layout(ch==='123'?'num':ch==='ABC'?'alpha':'emoji');return}
 reason.focus({preventScroll:true})
 let a=reason.selectionStart,b=reason.selectionEnd
 if(ch==='⌫'){if(a===b&&a)a-=segments(reason.value.slice(0,a)).pop().length;ch=''}
 else if(ch==='space')ch=' '
 else if(ch==='↵')ch='\n'
 else{if(keyboard.classList.contains('upper'))ch=ch.toUpperCase();pop(k,ch)}
 reason.setRangeText(ch,a,b,'end');count()
}
reason.onkeydown=e=>{
 if(!e.metaKey&&!e.ctrlKey&&/^[a-z]$/i.test(e.key)&&mode==='alpha'){
  const key=keyboard.querySelector('[data-value="'+e.key.toLowerCase()+'"]');if(key)pop(key,e.key)
 }
}
layout('alpha');count();sheet(true)
