import { readInt } from "../../../shared/shared.js";

const first = readInt();
const distance = Math.abs(first - readInt());
const tired = (steps) => Math.trunc((steps * (steps + 1)) / 2);

console.log(
  tired(Math.trunc(distance / 2)) + tired(distance - Math.trunc(distance / 2)),
);
