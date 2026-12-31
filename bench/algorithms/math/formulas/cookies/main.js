import { power, readInt } from "../../../shared/shared.js";

const size = readInt();

console.log(size === 0 ? 1 : power(3, size - 1, 1000003));
