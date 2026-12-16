/* Read-only record viewer: no thumbnail requests until a record is opened. */
(()=>{
const el=(tag,cls,value)=>{const n=document.createElement(tag);if(cls)n.className=cls;if(value!==undefined)n.textContent=value;return n};
function build(v,name,kind='person'){
 const d=el('details','sd101Archive'),summary=el('summary','','상세 · 실제 기록 사진'),body=el('div','sd101ArchiveBody'),frame=el('div','sd101ArchiveFrame');
 const link=el('a','','기록 사진 출처');link.href=v.source;link.target='_blank';link.rel='noopener noreferrer';
 const credit=el('small','',v.credit+' · '+v.license);d.dataset.sd101Archive=kind;d.append(summary,body);body.append(frame,link,credit);
 if(v.licenseUrl){const a=el('a','','라이선스 전문');a.href=v.licenseUrl;a.target='_blank';a.rel='noopener noreferrer';body.append(a)}
 d.addEventListener('toggle',()=>{
  frame.replaceChildren();if(!d.open)return;const img=el('img','sd101RecordPhoto');img.alt=name+' 실제 기록 사진';img.decoding='async';img.referrerPolicy='no-referrer';
  img.addEventListener('error',()=>{if(d.open&&img.parentNode===frame)frame.replaceChildren(el('small','','사진을 불러오지 못했습니다. 출처 링크에서 확인할 수 있습니다.'))});frame.append(img);img.src=v.image;
 });
 return d;
}
const css=el('style');css.textContent='.sd101Archive{min-width:0;max-width:440px;margin:5px 0;color:#dce3d9}.sd101Archive>summary{min-height:44px;display:flex;align-items:center;gap:6px;color:#f0d7a2;font-size:12px;cursor:pointer}.sd101Archive>summary::before{content:"▸"}.sd101Archive[open]>summary::before{content:"▾"}.sd101ArchiveBody{min-width:0;padding:6px;background:#162f3c;border:1px solid #8f9077}.sd101ArchiveBody a,.sd101ArchiveBody small{display:block;overflow-wrap:anywhere;font-size:11px;line-height:1.4;margin:4px 0}.sd101ArchiveFrame img{display:block;width:100%;max-height:220px;object-fit:contain;background:#182c39}.sd84Frame svg{width:100%;height:100%;display:block}';document.head.append(css);
window.sd101Archive={build};
})();
