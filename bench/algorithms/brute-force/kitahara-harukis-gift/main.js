import { readInt, readInts } from "../../shared/shared.js";

readInt();

const apples = readInts();
const small = apples.filter((apple) => apple === 100).length;
const large = apples.length - small;
const isFair = small % 2 === 0 && (large % 2 === 0 || small > 0);

console.log(isFair ? "YES" : "NO");
