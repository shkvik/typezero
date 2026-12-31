import { readInt } from "../../../shared/shared.js";

const last = readInt();

console.log(
  last % 2 === 0 ? Math.trunc(last / 2) : Math.trunc(-(last + 1) / 2),
);
