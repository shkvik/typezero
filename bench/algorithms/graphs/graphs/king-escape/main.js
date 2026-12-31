import { readInt, readPair } from "../../../shared/shared.js";

readInt();

const [queenX, queenY] = readPair();
const [fromX, fromY] = readPair();
const [toX, toY] = readPair();
const isSafe =
  fromX < queenX === toX < queenX && fromY < queenY === toY < queenY;

console.log(isSafe ? "YES" : "NO");
