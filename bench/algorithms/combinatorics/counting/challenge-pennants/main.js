import { readBigInt } from "../../../shared/shared.js";

const tables = readBigInt();
const bugs =
  ((((tables * (tables + 1n)) / 2n) * (tables + 2n)) / 3n) *
  (tables + 3n) *
  (tables + 4n);
const features = (tables * (tables + 1n) * (tables + 2n)) / 6n;

console.log(String((bugs / 20n) * features));
