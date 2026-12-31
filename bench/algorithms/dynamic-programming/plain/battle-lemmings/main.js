import { readInt, readInts } from "../../../shared/shared.js";

const kFar = 1000000;
const size = readInt();
const lemmings = readInts();
const shields = lemmings
  .map((own, index) => (own === 1 ? index : -1))
  .filter((index) => index >= 0);
const most = Math.trunc((size * (size - 1)) / 2);
const width = most + 1;
const pairs = (count) => Math.trunc((count * (count - 1)) / 2);

function main() {
  let open = new Array((size + 1) * width).fill(kFar);

  open[0] = 0;

  for (const [index, shield] of shields.entries()) {
    const next = new Array((size + 1) * width).fill(kFar);

    for (let before = index; before <= size; before++) {
      for (let place = before; place < size; place++) {
        const cost = Math.abs(place - shield);
        const gap = pairs(place - before);
        const from = before * width;
        const to = (place + 1) * width;

        for (let spent = 0; spent + cost <= most; spent++) {
          const own = open[from + spent] + gap;

          if (own < next[to + spent + cost]) {
            next[to + spent + cost] = own;
          }
        }
      }
    }

    open = next;
  }

  const all = pairs(size - shields.length);
  const answers = [];
  let best = kFar;

  for (let spent = 0; spent <= most; spent++) {
    for (let last = 0; last <= size; last++) {
      best = Math.min(best, open[last * width + spent] + pairs(size - last));
    }

    answers.push(all - best);
  }

  console.log(answers.join(" "));
}

main();
