import { readPair } from "../../../shared/shared.js";

const [copies, originals] = readPair();
const extra = copies - originals + 1;
const isPossible =
  originals > 0 &&
  extra >= 0 &&
  extra % 2 === 0 &&
  (originals > 1 || extra === 0);

console.log(isPossible ? "Yes" : "No");
