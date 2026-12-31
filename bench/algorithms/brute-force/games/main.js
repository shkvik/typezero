import { readInt, readPair } from "../../shared/shared.js";

const count = readInt();
const home = [];
const guest = [];

for (let team = 0; team < count; team++) {
  const [first, second] = readPair();

  home.push(first);
  guest.push(second);
}

console.log(
  home.reduce(
    (sum, own) => sum + guest.filter((other) => other === own).length,
    0,
  ),
);
