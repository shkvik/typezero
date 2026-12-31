import { readInt } from "../../../shared/shared.js";

const length = readInt();

console.log(
  length % 2 === 1 ? 0 : Math.trunc((Math.trunc(length / 2) - 1) / 2),
);
