import { readPair } from "../../../shared/shared.js";

const kModulo = 998244353;
const [size, first] = readPair();
const answer = new Array(size + 1).fill(0);

function main() {
  let ways = new Array(size + 1).fill(0);
  let least = 0;

  ways[0] = 1;

  for (let step = first; least + step <= size; step++) {
    const next = new Array(size + 1).fill(0);

    least += step;

    for (let place = least; place <= size; place++) {
      const sum = ways[place - step] + next[place - step];
      const own = sum >= kModulo ? sum - kModulo : sum;

      next[place] = own;
      answer[place] += own;
    }

    ways = next;
  }

  console.log(
    answer
      .slice(1)
      .map((value) => value % kModulo)
      .join(" "),
  );
}

main();
