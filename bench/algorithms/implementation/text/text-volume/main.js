import { readInt, readText } from "../../../shared/shared.js";

readInt();

const volumes = readText()
  .split(" ")
  .map((word) => word.replace(/[^A-Z]/g, "").length);

console.log(Math.max(0, ...volumes));
