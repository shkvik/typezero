import { readTriple } from "../../../shared/shared.js";

function result(up, down, unknown) {
  if (up > down + unknown) {
    return "+";
  }
  if (down > up + unknown) {
    return "-";
  }

  return up === down && unknown === 0 ? "0" : "?";
}

const [up, down, unknown] = readTriple();

console.log(result(up, down, unknown));
