import { readBigPair } from "../../../shared/shared.js";

const [points, area] = readBigPair();

if (points > 0n) {
  console.log(String((area + points - 1n) / points));
}
