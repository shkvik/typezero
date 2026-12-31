import { readInt, readInts } from "../../../shared/shared.js";

const shelvesFor = (room) => {
  const rewards = readInts().reduce((sum, count) => sum + count, 0);

  return room === 0 ? 0 : Math.trunc((rewards + room - 1) / room);
};
const needed = shelvesFor(5) + shelvesFor(10);

console.log(needed <= readInt() ? "YES" : "NO");
