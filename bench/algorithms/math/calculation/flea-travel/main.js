import { readInt } from "../../../shared/shared.js";

const hassocks = readInt();
const isPower = (hassocks & (hassocks - 1)) === 0;

console.log(isPower ? "YES" : "NO");
