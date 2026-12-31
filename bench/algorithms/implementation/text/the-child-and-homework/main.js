import { readText } from "../../../shared/shared.js";

const lengths = [0, 1, 2, 3].map(() => readText().length - 2);
const great = lengths
  .map((length, index) => {
    const others = lengths.filter((_, other) => other !== index);
    const short = others.every((other) => other >= 2 * length);
    const long = others.every((other) => length >= 2 * other);

    return short || long ? index : -1;
  })
  .filter((index) => index >= 0);

console.log(great.length === 1 ? ("ABCD"[great[0] ?? 0] ?? "C") : "C");
