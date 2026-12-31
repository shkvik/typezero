import { readInt } from "../../../shared/shared.js";

const layers = new Array(readInt())
  .fill(0)
  .map((_, index) => (index % 2 === 0 ? "I hate" : "I love"));

console.log(`${layers.join(" that ")} it`);
