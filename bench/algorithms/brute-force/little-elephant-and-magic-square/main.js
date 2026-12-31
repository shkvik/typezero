import { readInts } from "../../shared/shared.js";

const lines = [readInts(), readInts(), readInts()];
const sum = Math.trunc(
  lines.reduce(
    (total, line) => total + line.reduce((part, value) => part + value, 0),
    0,
  ) / 2,
);

for (const [index, line] of lines.entries()) {
  const missing = sum - line.reduce((part, value) => part + value, 0);

  console.log(
    line.map((value, column) => (column === index ? missing : value)).join(" "),
  );
}
