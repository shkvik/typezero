import { readInt } from "../../shared/shared.js";

const mounds = readInt();
const route = [];

for (let step = 0; step < mounds; step++) {
  route.push(
    step % 2 === 0 ? Math.trunc(step / 2) + 1 : mounds - Math.trunc(step / 2),
  );
}

console.log(route.join(" "));
