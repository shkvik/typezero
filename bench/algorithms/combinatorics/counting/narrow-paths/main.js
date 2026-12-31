import { Factorials, readPair } from "../../../shared/shared.js";

const kModulo = 1000000007;
const [columns, blocked] = readPair();
const factorials = new Factorials(2 * columns, kModulo);
const counts = [0];

function main() {
  let some = 0;

  for (let paths = 1; paths <= columns; paths++) {
    const free = columns - 1 - paths;
    const inner =
      free >= 1 ? free * factorials.choose(free - 1, blocked - 2) : 0;
    const outer = free >= 0 ? 2 * factorials.choose(free, blocked - 1) : 0;
    const count = (inner + outer) % kModulo;

    counts.push(count);
    some += count;
  }

  const all = factorials.choose(2 * columns - 2, blocked);

  counts[0] = (((all - some) % kModulo) + kModulo) % kModulo;
  console.log(counts.join(" "));
}

main();
