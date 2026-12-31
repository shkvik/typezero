import { readPair } from "../../../shared/shared.js";

const [start, end] = readPair();
const [time, change] = readPair();

function main() {
  let path = 0;

  for (let second = 0; second < time; second++) {
    path += Math.min(
      start + second * change,
      end + (time - 1 - second) * change,
    );
  }

  console.log(path);
}

main();
