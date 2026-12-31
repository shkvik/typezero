import { readTriple } from "../../shared/shared.js";

const [plates, table, plate] = readTriple();

function isEnough() {
  if (plates === 1) {
    return plate <= table;
  }

  if (plates === 2) {
    return 2 * plate <= table;
  }

  if (plate > table) {
    return false;
  }

  const angle = Math.PI / Math.max(1, plates);
  const half = (table - plate) * Math.sin(angle);

  return half + 0.00000001 >= plate;
}

console.log(isEnough() ? "YES" : "NO");
