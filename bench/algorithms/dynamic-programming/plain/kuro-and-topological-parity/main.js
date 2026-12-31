import { multiply, readInts, readPair } from "../../../shared/shared.js";

const kModulo = 1_000_000_007;
const [count, parity] = readPair();
const colors = readInts();

function main() {
  let states = new Array(8).fill(0);
  let arrows = 1;
  let half = 0;

  states[0] = 1;

  for (let place = 0; place < count; place++) {
    const next = new Array(8).fill(0);
    const painted = colors[place];

    for (const [state, ways] of states.entries()) {
      for (let color = 0; color < 2; color++) {
        if (painted >= 0 && painted !== color) {
          continue;
        }

        const odd = (state ^ 1) | (2 << color);
        const met = (state & (4 >> color)) !== 0;

        next[odd] += multiply(ways, met ? half : arrows, kModulo);

        if (met) {
          next[state] += multiply(ways, half, kModulo);
        }
      }
    }

    states = next.map((ways) => ways % kModulo);
    half = arrows;
    arrows = (arrows * 2) % kModulo;
  }

  let answer = 0;

  for (const [state, ways] of states.entries()) {
    if (state % 2 === parity) {
      answer += ways;
    }
  }

  console.log(answer % kModulo);
}

main();
