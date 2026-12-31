import { readText } from "../../../shared/shared.js";

const [, part = ""] = readText().split(".");
const [start = "", rest = ""] = part.split("(");
const period = rest.replaceAll(")", "");
const tenPower = (length) => Number("1".padEnd(length + 1, "0"));

function common(a, b) {
  return b === 0 ? a : common(b, a % b);
}

const head = Number(start);
const nines = tenPower(period.length) - 1;
const over = head * nines + Number(period);
const under = nines * tenPower(start.length);
const shared = Math.max(1, common(over, under));

console.log(`${Math.trunc(over / shared)}/${Math.trunc(under / shared)}`);
