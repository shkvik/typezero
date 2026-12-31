import { readTriple } from "../../shared/shared.js";

const [needed, speed, length] = readTriple();

if (speed > 0) {
  console.log(Math.trunc(((needed - speed) * length + speed - 1) / speed));
}
