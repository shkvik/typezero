import { readInts, readTriple } from "../../../shared/shared.js";

const [, devices, sockets] = readTriple();
const filters = readInts().sort((a, b) => b - a);

function main() {
  let free = sockets;
  let used = 0;

  while (free < devices && used < filters.length) {
    free += filters[used] - 1;
    used++;
  }

  console.log(free >= devices ? used : -1);
}

main();
