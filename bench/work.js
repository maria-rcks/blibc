// What JavaScript programs do most outside the engine: buffers, JSON, files, timers. usage: work.js SIZE
const n = +process.argv[2], fs = require('fs'), crypto = require('crypto'), zlib = require('zlib')
const items = Array.from({ length: n }, (_, i) => ({ id: i, name: 'item ' + (i * 7919 % 9999), tags: ['a', 'b' + i % 7] }))
const text = JSON.stringify(items), back = JSON.parse(text); fs.writeFileSync('/tmp/w.json', text)
let k = 0; for (let i = 0; i < 20; i++) k += fs.readFileSync('/tmp/w.json').length
const z = zlib.gzipSync(text); console.log(back.length, k, zlib.gunzipSync(z).length, crypto.createHash('sha256').update(text).digest('hex').slice(0, 8))
