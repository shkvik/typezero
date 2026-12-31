import { readInts } from "../../../shared/shared.js";

const [a = 0, b = 0, c = 0, d = 0] = readInts();
const points = (cost, minute) =>
  Math.max(Math.trunc((3 * cost) / 10), cost - Math.trunc(cost / 250) * minute);
const misha = points(a, c);
const vasya = points(b, d);

console.log(misha > vasya ? "Misha" : misha < vasya ? "Vasya" : "Tie");
