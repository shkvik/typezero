import { readInts, readPair } from "../../../shared/shared.js";

const [, step] = readPair();
const tabs = readInts();

function main() {
  let most = 0;

  for (let start = 0; start < step; start++) {
    const left = tabs.filter((_, index) => index % Math.max(1, step) !== start);

    most = Math.max(most, Math.abs(left.reduce((sum, tab) => sum + tab, 0)));
  }

  console.log(most);
}

main();
