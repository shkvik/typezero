import { readInts } from "../../../shared/shared.js";

const [pages = 0, start = 1, most = 1, faster = 0, again = 0] = readInts();

function main() {
  let speed = start;
  let read = start;
  let days = 1;

  while (read < pages) {
    speed = Math.min(most, speed + faster);
    read += speed - again;
    days++;
  }

  console.log(days);
}

main();
