import { readInts } from "../../../shared/shared.js";

const [rides = 0, pack = 1, single = 0, special = 0] = readInts();

if (pack > 0) {
  const packs = Math.trunc(rides / pack);
  const rest = Math.min(special, (rides % pack) * single);

  console.log(Math.min(rides * single, packs * special + rest));
}
