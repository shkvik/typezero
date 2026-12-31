import { readPair } from "../../../shared/shared.js";

const [houses, house] = readPair();

console.log(
  house % 2 === 1
    ? Math.trunc((house + 1) / 2)
    : Math.trunc((houses - house) / 2) + 1,
);
