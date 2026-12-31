import { powerBig, readBigTriple } from "../../../shared/shared.js";

const kModulo = 1000000007n;
const [rows, columns, product] = readBigTriple();

if (product === -1n && rows % 2n !== columns % 2n) {
  console.log(String(0n));
} else {
  console.log(
    String(powerBig(powerBig(2n, rows - 1n, kModulo), columns - 1n, kModulo)),
  );
}
