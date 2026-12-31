import { readInt } from "../../../shared/shared.js";

const count = readInt();
const places = [];

for (let scooter = 1; scooter <= count; scooter++) {
  const alone = readInt() - scooter;
  const behind = (places.at(-1) ?? -1000000) + 1;

  places.push(Math.max(alone, behind));
}

console.log(places.join("\n"));
