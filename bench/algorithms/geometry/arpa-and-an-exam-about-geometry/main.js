import { readBigInts } from "../../shared/shared.js";

const [ax = 0n, ay = 0n, bx = 0n, by = 0n, cx = 0n, cy = 0n] = readBigInts();
const squared = (x, y) => x * x + y * y;
const isEqual = squared(ax - bx, ay - by) === squared(bx - cx, by - cy);
const isLine = (bx - ax) * (cy - by) === (by - ay) * (cx - bx);

console.log(isEqual && !isLine ? "Yes" : "No");
