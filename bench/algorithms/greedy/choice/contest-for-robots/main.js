import { readInt, readInts } from "../../../shared/shared.js";

readInt();

const first = readInts();
const second = readInts();
const better = first.filter((own, index) => own > second[index]).length;
const worse = first.filter((own, index) => own < second[index]).length;

console.log(better > 0 ? Math.trunc(worse / better) + 1 : -1);
