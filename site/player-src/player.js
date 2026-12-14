// The Dot & Dash player: 6502.ts's embeddable emulator, Stellerator (MIT,
// Christian Speckner and contributors), with the console's switches as page
// buttons. Taken from Long Haul's site/player-src, which took it from Wake
// Diver's and Deep Six's. Built into ../player/player.js by `npm run build`.
//
//   DotDashPlayer.mount({ canvas, rom: 'dot-and-dash.bin', worker: 'player/worker.js',
//                         keys: element, onState: fn })
//   -> { start(rom, type), reset(down), select(down), colour(on), sound(on), resize(), stop() }
//
// start() with no arguments runs the arcade game, 8K with F8 bankswitching.
// start('open-world.bin', '32k') runs the open-world game, 32K with F4
// bankswitching and the Superchip's RAM. The type is set, not guessed.
import * as stelleratorModule from '6502.ts/lib/web/embedded/stellerator/Stellerator';

// The module is CommonJS and bundlers wrap its export in different ways.
function unwrap(m) {
  let v = m;
  while (v && typeof v !== 'function' && 'Stellerator' in v) v = v.Stellerator;
  while (v && typeof v !== 'function' && 'default' in v) v = v.default;
  return v;
}
const Stellerator = unwrap(stelleratorModule);

const VOLUME = 0.5;     // Stellerator's own default
const TYPES = { '8k': 'bankswitch_8k_F8', '32k': 'bankswitch_32k_F4' };

function mount({ canvas, rom, worker, keys, onState }) {
  const s = new Stellerator(canvas, worker, {
    keyboardTarget: keys || document,
    fullscreenViaKeyboard: false,
    pauseViaKeyboard: false,
    resetViaKeyboard: false,
    enableGamepad: true,
    enableTouch: true,
    pauseViaTouch: false,
    fullscreenViaTouch: false,
    tvEmulation: 'composite',
    scalingMode: 'qis',
    phosphorLevel: 0.3,
    scanlineLevel: 0.15,
    volume: VOLUME,
  });
  const panel = () => s.getControlPanel();
  const say = (state) => onState && onState(state);
  const roms = {};      // each ROM is fetched once
  return {
    async start(file = rom, type = '8k') {
      say('loading');
      if (!roms[file]) {
        const r = await fetch(file, { cache: 'no-cache' });
        if (!r.ok) throw new Error(`Could not load ${file}: ${r.status}`);
        roms[file] = new Uint8Array(await r.arrayBuffer());
      }
      const state = await s.run(roms[file], 'ntsc', { cartridgeType: TYPES[type] });
      if (state === 'error') throw s.lastError() || new Error('The emulator could not start the game.');
      say('running');
      s.resize();
    },
    // The console's switches. RESET and SELECT are buttons: held while down.
    reset(down) { panel().reset().toggle(down); },
    select(down) { panel().select().toggle(down); },
    // The Colour/B&W switch: colour is night in this game, B&W is day.
    colour(on) { panel().color().toggle(on); },
    // Sound off sets the volume to nothing; the game plays on as before.
    sound(on) { s.setVolume(on ? VOLUME : 0); },
    resize() { s.resize(); },
    async stop() { await s.stop(); say('stopped'); },
  };
}

window.DotDashPlayer = { mount };
