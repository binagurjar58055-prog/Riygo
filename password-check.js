(()=>{'use strict';
window.riygoPasswordPrecheck=async function(password){
  if(typeof password!=='string'||password.length<12)return {ok:false,message:'पासवर्ड कम से कम 12 अक्षर का रखें।'};
  if(!/[a-z]/.test(password)||!/[A-Z]/.test(password)||!/[0-9]/.test(password)||!/[!@#$%^&*()_+\-=\[\]{};':"\\|<>?,./`~]/.test(password)){
    return {ok:false,message:'पासवर्ड में छोटा-बड़ा अक्षर, नंबर और एक विशेष चिन्ह रखें।'};
  }
  try{
    const bytes=new TextEncoder().encode(password);
    const digest=await crypto.subtle.digest('SHA-1',bytes);
    const hash=Array.from(new Uint8Array(digest),b=>b.toString(16).padStart(2,'0')).join('').toUpperCase();
    const response=await fetch('https://api.pwnedpasswords.com/range/'+hash.slice(0,5),{headers:{'Add-Padding':'true'},cache:'no-store'});
    if(!response.ok)throw new Error('Password reputation service unavailable');
    const suffix=hash.slice(5);
    const lines=(await response.text()).split(/\r?\n/);
    const match=lines.find(line=>line.split(':')[0].trim().toUpperCase()===suffix);
    if(match&&Number(match.split(':')[1])>0)return {ok:false,message:'यह पासवर्ड पहले डेटा लीक में मिला है। कृपया बिल्कुल नया पासवर्ड चुनें।'};
    return {ok:true,checked:true};
  }catch(error){
    console.warn('Free password reputation check unavailable',error);
    return {ok:true,checked:false};
  }
};
})();