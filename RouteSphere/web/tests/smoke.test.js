const test=require('node:test');const assert=require('node:assert/strict');
test('RouteSphere app source includes dashboard and sign-in',()=>{const fs=require('node:fs');const s=fs.readFileSync('app/page.tsx','utf8');assert.match(s,/Good evening, Dispatcher/);assert.match(s,/auth\/login/)});
