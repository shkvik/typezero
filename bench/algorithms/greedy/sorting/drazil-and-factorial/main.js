import { readInt, readText } from "../../../shared/shared.js";

const kParts = ["", "", "2", "3", "322", "5", "53", "7", "7222", "7332"];

readInt();

const digits = [...readText()].flatMap((digit) => [
  ...(kParts["0123456789".indexOf(digit)] ?? ""),
]);

console.log(
  digits
    .sort((first, second) => first - second)
    .reverse()
    .join(""),
);
