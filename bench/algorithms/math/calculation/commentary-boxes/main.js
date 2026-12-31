import { readInts } from "../../../shared/shared.js";

const [boxes = 0, delegations = 1, build = 0, demolish = 0] = readInts();

if (delegations > 0) {
  const extra = boxes % delegations;

  console.log(Math.min(extra * demolish, (delegations - extra) * build));
}
