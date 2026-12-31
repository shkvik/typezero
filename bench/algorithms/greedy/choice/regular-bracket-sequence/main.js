import { readInt } from "../../../shared/shared.js";

const opened = readInt();

readInt();

const mixed = readInt();
const closed = readInt();

console.log(opened === closed && (mixed === 0 || opened > 0) ? 1 : 0);
