// A model of a SaveKey for the checker: a 32K memory chip on two wires of the
// right-hand joystick port (the clock on bit 3 of SWCHA, the data on bit 2).
// The checker's emulator has no SaveKey, so this adds one to it.
//
// Use:  SAVEKEY_FILE=build/key.bin node -r ./tools/savekey_model.cjs CHECKER rom.bin ...
// The chip's contents are read from the file at the start, if it exists, and
// written back whenever the game finishes a write. SAVEKEY_LOG=1 prints each
// thing the game says to the chip.
const fs = require('fs');
const path = require('path');
const os = require('os');

const scripts = process.env.CHECK_DIR || path.join(os.homedir(), '.claude/skills/atari-2600/scripts');
let Pia = require(path.join(scripts, 'node_modules/6502.ts/lib/machine/stella/Pia'));
Pia = Pia.default || Pia;

const file = process.env.SAVEKEY_FILE;
const log = process.env.SAVEKEY_LOG ? (...a) => console.log('SAVEKEY:', ...a) : () => {};
const mem = new Uint8Array(0x8000).fill(0xff);
if (file && fs.existsSync(file)) mem.set(fs.readFileSync(file).subarray(0, 0x8000));

let out = 0, ddr = 0;          // what the console last wrote to the port, and which lines it drives
let scl = 1, sda = 1;          // the two wires as they stand
let slave = 1;                 // 0 while the chip pulls the data line low
let state = 'idle';            // idle, dev, hi, lo, write, read
let bits = 0, shift = 0;       // the byte going past
let addr = 0, wrote = false, sendByte = 0, rbits = 0, more = false;

function wires() {
  const s = ddr & 0x08 ? (out >> 3) & 1 : 1;
  const master = ddr & 0x04 ? (out >> 2) & 1 : 1;
  return [s, master & slave, master];
}

function gotByte(b) {
  if (state === 'dev') {
    if ((b & 0xfe) !== 0xa0) { state = 'idle'; return false; }
    if (b & 1) { state = 'read'; log('read from', addr.toString(16)); } else state = 'hi';
    return true;
  }
  if (state === 'hi') { addr = (b & 0x7f) << 8; state = 'lo'; return true; }
  if (state === 'lo') { addr |= b; state = 'write'; log('address', addr.toString(16)); return true; }
  if (state === 'write') {
    log('write', addr.toString(16), '=', b.toString(16));
    mem[addr] = b;
    addr = (addr & 0x7fc0) | ((addr + 1) & 0x3f);   // a write stays inside its page of 64
    wrote = true;
    return true;
  }
  return false;
}

function change() {
  const [s, , master] = wires();
  const d = master & slave;
  if (scl && s) {                                   // the clock is high: a start or a stop
    if (sda && !master) { state = 'dev'; bits = 0; shift = 0; slave = 1; log('start'); }
    else if (!sda && master && slave) {
      log('stop');
      if (wrote && file) fs.writeFileSync(file, mem);
      wrote = false; state = 'idle'; slave = 1;
    }
  } else if (!scl && s) {                           // the clock rises: a bit is read
    if (state === 'read') {
      if (rbits === -2) rbits = -1;                 // the console reads the chip's "yes"
      else if (rbits < 8) rbits++;                  // the console reads a bit
      else { more = !master; rbits = 9; }           // the console says "more" by pulling low
    } else if (state !== 'idle') {
      if (bits < 8) shift = ((shift << 1) | master) & 0xff;
      bits++;
    }
  } else if (scl && !s) {                           // the clock falls: the chip may change the line
    if (state === 'read') {
      if (rbits === -1 || (rbits === 9 && more)) {
        rbits = 0; sendByte = mem[addr];
        log('send', addr.toString(16), '=', sendByte.toString(16));
        addr = (addr + 1) & 0x7fff;
      } else if (rbits === 9) { state = 'idle'; }
      slave = state === 'read' && rbits >= 0 && rbits < 8 ? (sendByte >> (7 - rbits)) & 1 : (rbits === -2 ? 0 : 1);
    } else if (state !== 'idle') {
      if (bits === 8) {
        const ok = gotByte(shift);
        slave = ok ? 0 : 1;
        if (state === 'read') rbits = -2;
      } else if (bits === 9) { slave = 1; bits = 0; shift = 0; }
    } else slave = 1;
  }
  scl = s;
  sda = wires()[1];
}

const readIo = Pia.prototype._readIo;
Pia.prototype._readIo = function (address) {
  let v = readIo.call(this, address);
  if ((address & 0x0283) === 0x0280) v = (v & ~0x04) | (wires()[1] << 2);
  return v;
};
Pia.prototype._writeIo = function (address, value) {
  const reg = address & 0x0283;
  if (reg === 0x0280) out = value;
  else if (reg === 0x0281) ddr = value;
  else return;
  change();
};
