import { readInt } from "../../../shared/shared.js";

const number = readInt();
const kLucky = [4, 7, 44, 47, 74, 77, 444, 447, 474, 477, 744, 747, 774, 777];
const isAlmost = kLucky.some((lucky) => lucky > 0 && number % lucky === 0);

console.log(isAlmost ? "YES" : "NO");
