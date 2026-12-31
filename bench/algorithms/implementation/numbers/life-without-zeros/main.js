import { readInt } from "../../../shared/shared.js";

const withoutZeros = (value) => Number(String(value).replaceAll("0", ""));
const first = readInt();
const second = readInt();
const sum = withoutZeros(first) + withoutZeros(second);

console.log(sum === withoutZeros(first + second) ? "YES" : "NO");
