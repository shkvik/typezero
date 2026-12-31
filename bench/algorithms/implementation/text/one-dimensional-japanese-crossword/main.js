import { readInt, readText } from "../../../shared/shared.js";

readInt();

const groups = readText()
  .split("W")
  .filter((group) => group !== "")
  .map((group) => group.length);

console.log(groups.length);
console.log(groups.join(" "));
