import { readInt, readText } from "../../../shared/shared.js";

const size = readInt();
const place = readText().indexOf("0");

console.log(place < 0 ? size : place + 1);
