import { readPair } from "../../../shared/shared.js";

const [adults, kids] = readPair();

if (adults === 0 && kids > 0) {
  console.log("Impossible");
} else {
  const least = Math.max(adults, kids);
  const most = kids > 0 ? adults + kids - 1 : adults;

  console.log(`${least} ${most}`);
}
