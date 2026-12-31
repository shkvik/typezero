import { readText } from "../../shared/shared.js";

const number = readText();
const kinds = [
  { name: "byte", most: "127" },
  { name: "short", most: "32767" },
  { name: "int", most: "2147483647" },
  { name: "long", most: "9223372036854775807" },
];
const fits = kinds.find(
  ({ most }) =>
    number.length < most.length ||
    (number.length === most.length && number <= most),
);

console.log(fits?.name ?? "BigInteger");
