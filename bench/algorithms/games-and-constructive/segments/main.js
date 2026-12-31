import { readInt } from "../../shared/shared.js";

const size = readInt();

console.log(Math.trunc((size + 1) / 2) * Math.trunc((size + 2) / 2));
