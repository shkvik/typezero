import { readPair } from "../../shared/shared.js";

const [length, distinct] = readPair();

if (distinct > length || (distinct === 1 && length > 1)) {
  console.log(-1);
} else if (distinct === 1) {
  console.log("a");
} else {
  const pairs = Math.max(0, length - distinct + 2);
  const start = "ab"
    .repeat(Math.max(1, Math.trunc(pairs / 2) + 1))
    .slice(0, pairs);

  console.log(`${start}${"cdefghijklmnopqrstuvwxyz".slice(0, distinct - 2)}`);
}
