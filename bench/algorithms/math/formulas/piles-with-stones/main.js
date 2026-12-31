import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const total = () => readInts().reduce((sum, stones) => sum + stones, 0);
const before = total();

console.log(before >= total() ? "Yes" : "No");
