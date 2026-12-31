import { readPair } from "../../shared/shared.js";

const [start, mask] = readPair();

function maskOf(value) {
  const lucky = [...String(value)].filter(
    (digit) => digit === "4" || digit === "7",
  );

  return Number(lucky.join(""));
}

function main() {
  let number = start + 1;

  while (maskOf(number) !== mask) {
    number++;
  }

  console.log(number);
}

main();
