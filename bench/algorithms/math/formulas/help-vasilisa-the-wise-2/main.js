import { readPair } from "../../../shared/shared.js";

const [firstRow, secondRow] = readPair();
const [firstColumn, secondColumn] = readPair();
const [main, side] = readPair();

function scheme() {
  for (let gem = 1; gem < 10; gem++) {
    const right = firstRow - gem;
    const lower = firstColumn - gem;
    const last = main - gem;
    const gems = [gem, right, lower, last];
    const fits = gems.every((own) => own > 0 && own < 10);
    const different = new Set(gems).size === 4;
    const rows = lower + last === secondRow && right + last === secondColumn;

    if (fits && different && rows && right + lower === side) {
      return `${gem} ${right}\n${lower} ${last}`;
    }
  }

  return "-1";
}

console.log(scheme());
