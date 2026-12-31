import { readInts } from "../../shared/shared.js";

const [x = 0, y = 0, a = 0, b = 0] = readInts();
const outcomes = [];

for (let vasya = a; vasya <= x; vasya++) {
  for (let petya = b; petya <= Math.min(y, vasya - 1); petya++) {
    outcomes.push(`${vasya} ${petya}`);
  }
}

console.log([String(outcomes.length), ...outcomes].join("\n"));
