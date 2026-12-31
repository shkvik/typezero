import { readPair } from "../../../shared/shared.js";

const [steps, multiple] = readPair();

if (multiple > 0) {
  const moves =
    Math.trunc((Math.trunc((steps + 1) / 2) + multiple - 1) / multiple) *
    multiple;

  console.log(moves <= steps ? moves : -1);
}
