import { readInts } from "../../../shared/shared.js";

const [steps = 0, known = 0, least = 0, most = 0] = readInts();
const temperatures = readInts();
const isInside = temperatures.every((own) => own >= least && own <= most);
const missing =
  (temperatures.includes(least) ? 0 : 1) +
  (temperatures.includes(most) ? 0 : 1);

console.log(isInside && steps - known >= missing ? "Correct" : "Incorrect");
