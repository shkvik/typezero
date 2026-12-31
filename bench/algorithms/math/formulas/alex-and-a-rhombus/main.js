import { readInt } from "../../../shared/shared.js";

const order = readInt();

console.log(2 * order * (order - 1) + 1);
