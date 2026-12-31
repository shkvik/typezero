import { readText } from "../../shared/shared.js";

const parts = readText().split("@");
const last = parts.length - 1;
const isGood =
  last > 0 &&
  parts.every((part, index) =>
    index === 0 || index === last ? part.length >= 1 : part.length >= 2,
  );

if (isGood) {
  const joined = parts.map((part, index) =>
    index === 0 || index === last
      ? part
      : `${part.slice(0, 1)},${part.slice(1)}`,
  );

  console.log(joined.join("@"));
} else {
  console.log("No solution");
}
