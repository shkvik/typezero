import { readInts } from "../../../shared/shared.js";

const coins = readInts().reduce((sum, own) => sum + own, 0);

console.log(coins > 0 && coins % 5 === 0 ? Math.trunc(coins / 5) : -1);
