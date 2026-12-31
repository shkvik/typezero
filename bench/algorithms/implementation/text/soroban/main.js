import { readText } from "../../../shared/shared.js";

for (const letter of [...readText()].reverse()) {
  const digit = "0123456789".indexOf(letter);
  const ones = Math.max(0, digit % 5);
  const five = digit >= 5 ? "-O" : "O-";

  console.log(
    `${five}|${"O".repeat(ones)}-${"O".repeat(Math.max(0, 4 - ones))}`,
  );
}
