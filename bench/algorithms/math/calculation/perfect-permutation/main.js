import { readInt } from "../../../shared/shared.js";

const size = readInt();

if (size % 2 === 1) {
  console.log(-1);
} else {
  const numbers = Array.from({ length: Math.max(0, size) }, (_, index) =>
    index % 2 === 0 ? index + 2 : index,
  );

  console.log(numbers.join(" "));
}
