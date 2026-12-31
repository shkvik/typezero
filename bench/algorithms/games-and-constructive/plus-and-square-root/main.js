import { readInt } from "../../shared/shared.js";

const presses = Array.from({ length: readInt() }, (_, index) => {
  const level = index + 1;

  return level === 1 ? 2 : level * (level + 1) * (level + 1) - (level - 1);
});

console.log(presses.join("\n"));
