import { multiply, power, readInt, readInts } from "../../../shared/shared.js";

const kModulo = 1000000007;
const size = readInt();
const share = power(100, kModulo - 2, kModulo);
const masks = 1 << size;
const without = new Array(size).fill(0);

for (let set = 0; set < masks - 1; set++) {
  for (let place = 0; place < size; place++) {
    if (((set >> place) & 1) === 0 && (set | (1 << place)) !== masks - 1) {
      without[place] = without[place] | (1 << set);
    }
  }
}

function main() {
  let states = new Map([[1, 1]]);
  let answer = 0;

  for (let row = 0; row < size; row++) {
    const chances = readInts();
    const next = new Map();

    for (const [state, chance] of states) {
      for (let edges = 0; edges < masks; edges++) {
        let own = chance;
        let goal = 0;
        let isWhole = false;

        for (let place = 0; place < size; place++) {
          const percent = chances[place];

          if (((edges >> place) & 1) === 0) {
            own = multiply(
              own,
              multiply(100 - percent, share, kModulo),
              kModulo,
            );
            continue;
          }

          own = multiply(own, multiply(percent, share, kModulo), kModulo);
          goal |= (state & without[place]) << (1 << place);
          isWhole ||= ((state >> (masks - 1 - (1 << place))) & 1) === 1;
        }

        if (row === size - 1) {
          answer = (answer + (isWhole ? own : 0)) % kModulo;
        } else if (own !== 0 && goal !== 0) {
          next.set(goal, ((next.get(goal) ?? 0) + own) % kModulo);
        }
      }
    }

    states = next;
  }

  console.log(answer);
}

main();
