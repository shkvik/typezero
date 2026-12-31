import { readInts } from "../../shared/shared.js";

const [xp = 0, yp = 0, xv = 0, yv = 0] = readInts();
const isFirst = xp + yp <= Math.max(xv, yv) || (xp <= xv && yp <= yv);

console.log(isFirst ? "Polycarp" : "Vasiliy");
