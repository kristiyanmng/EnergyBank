const fs=require('node:fs');
fs.copyFileSync(require.resolve('qrcode/package.json').replace(/package\.json$/,'build/qrcode.js'),'public/qrcode.js');
