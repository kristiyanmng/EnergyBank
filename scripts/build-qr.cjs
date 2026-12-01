require('esbuild').buildSync({stdin:{contents:"export {toCanvas} from 'qrcode';",resolveDir:process.cwd()},bundle:true,platform:'browser',format:'esm',outfile:'public/qrcode.js'});
