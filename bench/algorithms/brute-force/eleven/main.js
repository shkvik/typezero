import { readInt } from "../../shared/shared.js";

const length = readInt();
const members = new Set();

function main() {
  let now = 1;
  let next = 1;

  while (now <= length) {
    members.add(now);

    const sum = now + next;

    now = next;
    next = sum;
  }

  let name = "";

  for (let place = 1; place <= length; place++) {
    name += members.has(place) ? "O" : "o";
  }

  console.log(name);
}

main();
