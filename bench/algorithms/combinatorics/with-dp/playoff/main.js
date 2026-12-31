import { readInt, readText } from "../../../shared/shared.js";

const phases = readInt();
const high = [...readText()].filter((phase) => phase === "1").length;
const winning = [];

if (phases >= high) {
  const last = (1 << Math.max(0, phases)) - (1 << (phases - high)) + 1;

  for (let skill = 1 << high; skill <= last; skill++) {
    winning.push(skill);
  }
}

console.log(winning.join(" "));
