import { readInt } from "../../../shared/shared.js";

const weight = readInt();

console.log(weight % 2 === 0 && weight > 2 ? "YES" : "NO");
