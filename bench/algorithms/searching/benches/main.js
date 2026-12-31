import { readInt } from "../../shared/shared.js";

const count = readInt();
const people = readInt();
const benches = [];

for (let bench = 0; bench < count; bench++) {
  benches.push(readInt());
}

const most = Math.max(0, ...benches);
const sum = benches.reduce((total, own) => total + own, people);

if (count > 0) {
  console.log(
    `${Math.max(most, Math.trunc((sum + count - 1) / count))} ${most + people}`,
  );
}
