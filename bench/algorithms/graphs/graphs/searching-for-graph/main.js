import { readInt, readPair } from "../../../shared/shared.js";

function* pairs(count) {
  for (let first = 1; first <= count; first++) {
    for (let second = first + 1; second <= count; second++) {
      yield `${first} ${second}`;
    }
  }
}

for (let left = readInt(); left > 0; left--) {
  const [vertices, extra] = readPair();
  let edges = 2 * vertices + extra;

  for (const pair of pairs(vertices)) {
    if (edges === 0) {
      break;
    }

    console.log(pair);
    edges--;
  }
}
