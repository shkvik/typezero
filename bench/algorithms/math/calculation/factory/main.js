import { readPair } from "../../../shared/shared.js";

function main() {
  let [details, modulo] = readPair();
  let stopped = false;

  for (let day = 0; day < modulo; day++) {
    details = (2 * details) % Math.max(1, modulo);
    stopped = stopped || details === 0;
  }

  console.log(stopped ? "Yes" : "No");
}

main();
