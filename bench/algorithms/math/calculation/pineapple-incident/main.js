import { readTriple } from "../../../shared/shared.js";

const [start, period, time] = readTriple();
const passed = time - start;
const isFirst = passed === 0;
const isLater =
  period > 0 && passed >= period && [0, 1].includes(passed % period);

console.log(isFirst || isLater ? "YES" : "NO");
