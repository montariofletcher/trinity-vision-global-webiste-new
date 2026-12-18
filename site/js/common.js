/* Shared script for subpages (about, volunteer, get-help). Loaded after config.js.
 * The home page keeps its own inline copy; when you change behavior here, check index.html too.
 * Includes: external links in a new window, contact/EIN fill-in from config, mobile menu,
 * n8n form URL overrides, Google Analytics, service worker registration. */
{
const $=id=>document.getElementById(id);
// External links open in a new window. Links in the HTML already carry target="_blank";
// this also covers links the script builds (tiers, payment options, social, calendar).
document.addEventListener('click',e=>{
  const a=e.target.closest&&e.target.closest('a[href]');
  if(!a||a.target)return;
  let u;try{u=new URL(a.href,location.href)}catch{return}
  if(/^https?:$/.test(u.protocol)&&u.host!==location.host){a.target='_blank';a.rel='noopener'}
},true);
const cfg=window.TVG_CONFIG||{};
// External links open in a new window. Links in the HTML already carry target="_blank";
// this also covers links the script builds (tiers, payment options, social, calendar).
document.addEventListener('click',e=>{
  const a=e.target.closest&&e.target.closest('a[href]');
  if(!a||a.target)return;
  let u;try{u=new URL(a.href,location.href)}catch{return}
  if(/^https?:$/.test(u.protocol)&&u.host!==location.host){a.target='_blank';a.rel='noopener'}
},true);
// Rows marked data-cfg-show="key" stay hidden unless that setting has a value (D-U-N-S, SAM UEI, CAGE).
document.querySelectorAll('[data-cfg-show]').forEach(el=>{if((cfg[el.dataset.cfgShow]||'').trim())el.hidden=false});
document.querySelectorAll('[data-cfg]').forEach(el=>{
  const v=(cfg[el.dataset.cfg]||'').trim();if(!v)return;
  let node=el;
  if(el.dataset.cfg==='email'){node=document.createElement('a');node.href='mailto:'+v}
  if(el.dataset.cfg==='phone'){node=document.createElement('a');node.href='tel:'+v.replace(/[^\d+]/g,'')}
  node.textContent=v;if(node!==el)el.replaceWith(node);else el.classList.remove('fill');
});
// Mobile menu (below 960px): hamburger opens a panel from the right over a dimmed backdrop.
// Closes on a link, the backdrop, Esc, or when the screen widens to desktop.
{
  const b=document.querySelector('.burger'),m=$('mnav'),bd=$('mbd');
  const set=(o,noFocus)=>{
    b.setAttribute('aria-expanded',o);b.setAttribute('aria-label',o?'Close menu':'Open menu');
    m.classList.toggle('open',o);bd.classList.toggle('open',o);m.setAttribute('aria-hidden',!o);
    document.body.classList.toggle('lock',o);
    if(o)setTimeout(()=>m.querySelector('a').focus(),60);else if(!noFocus)b.focus();
  };
  b.addEventListener('click',()=>set(b.getAttribute('aria-expanded')!=='true'));
  bd.addEventListener('click',()=>set(false));
  m.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>set(false,true)));
  document.addEventListener('keydown',e=>{if(e.key==='Escape'&&b.getAttribute('aria-expanded')==='true')set(false)});
  matchMedia('(min-width:960px)').addEventListener('change',e=>{if(e.matches&&m.classList.contains('open'))set(false,true)});
  }
// Run non-essential work after the page has loaded and the browser is idle, so it never
// competes with the first paint (analytics, push, service worker).
const afterLoad=(fn,ms=0)=>{const run=()=>setTimeout(()=>('requestIdleCallback' in window?requestIdleCallback(fn,{timeout:3000}):fn()),ms);if(document.readyState==='complete')run();else addEventListener('load',run,{once:true})};
// Google Analytics 4 (TVG_GA_ID). Loaded only when a valid Measurement ID is configured.
// Enhanced measurement (in GA) records outbound clicks and scrolls; donate_click adds which
// payment option or monthly tier was used. Never send form contents or assistance details.
const GA=String(cfg.gaId||'').trim();
window.dataLayer=window.dataLayer||[];
function gtag(){dataLayer.push(arguments)}window.gtag=gtag;
if(/^G-[A-Z0-9]{4,20}$/.test(GA)){
  afterLoad(()=>{const sc=document.createElement('script');sc.async=true;sc.src='https://www.googletagmanager.com/gtag/js?id='+encodeURIComponent(GA);document.head.append(sc)});
  gtag('js',new Date());gtag('config',GA,{anonymize_ip:true});
  document.addEventListener('click',e=>{
    const a=e.target.closest&&e.target.closest('#ways a,#tiers a');if(!a)return;
    const tier=a.closest('#tiers');
    gtag('event','donate_click',{method:tier?'monthly':(a.firstChild?.textContent||'').trim(),value:tier?parseFloat((a.querySelector('b')?.textContent||'').replace(/[^\d.]/g,''))||undefined:undefined,currency:tier?'USD':undefined});
  },true);
}

// Progressive web app: register the service worker (needs https or localhost) and offer
// an install button when the browser supports it.
if('serviceWorker' in navigator&&window.isSecureContext&&/^https?:$/.test(location.protocol)){
  afterLoad(()=>navigator.serviceWorker.register('/sw.js').catch(err=>console.warn('Service worker not registered:',err)),3000);
}

// n8n forms embedded on this page (volunteer, get-help, sponsor): TVG_*_FORM_URL can override the URL.
for(const [k,fid,lid] of [['assistFormUrl','assistIframe','assistLink'],['volunteerFormUrl','volIframe','volLink'],['sponsorFormUrl','sponsorIframe','sponsorLink']]){
  const u=String(cfg[k]||'').trim(),f=$(fid);
  if(f&&/^https:\/\//.test(u)&&u!==f.src){f.src=u;$(lid).href=u}
}
}
