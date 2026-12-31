import { readInt, readText } from "../../../shared/shared.js";

const tests = readInt();

for (let test = 0; test < tests; test++) {
  const parts = readText().split("+");

  console.log(parts.reduce((sum, part) => sum + Number(part), 0));
}
