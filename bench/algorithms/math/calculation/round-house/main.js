import { readTriple } from "../../../shared/shared.js";

const [entrances, start, walk] = readTriple();

if (entrances > 0) {
  console.log(((start - 1 + (walk % entrances) + entrances) % entrances) + 1);
}
