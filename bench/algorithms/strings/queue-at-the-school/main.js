import { readPair, readText } from "../../shared/shared.js";

const [, seconds] = readPair();

function main() {
  let queue = readText();

  for (let second = 0; second < seconds; second++) {
    queue = queue.replaceAll("BG", "GB");
  }

  console.log(queue);
}

main();
