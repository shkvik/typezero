import { readText } from "../../shared/shared.js";

const [number, exponent] = readText().split("e");
const [whole, fraction] = (number ?? "").split(".");
const shift = Number(exponent ?? "");
const digits = (fraction ?? "").padEnd(Math.max(0, shift), "0");

function main() {
  let left = `${whole ?? ""}${digits.slice(0, shift)}`;
  let right = digits.slice(shift);

  while (left.length > 1 && left.startsWith("0")) {
    left = left.slice(1);
  }

  while (right.endsWith("0")) {
    right = right.slice(0, -1);
  }

  console.log(right === "" ? left : `${left}.${right}`);
}

main();
