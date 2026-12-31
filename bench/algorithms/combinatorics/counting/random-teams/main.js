import { readBigPair } from "../../../shared/shared.js";

const [people, teams] = readBigPair();
const pairs = (count) => (count * (count - 1n)) / 2n;

if (teams > 0n) {
  const size = people / teams;
  const extra = people % teams;
  const least = extra * pairs(size + 1n) + (teams - extra) * pairs(size);

  console.log(`${least} ${pairs(people - teams + 1n)}`);
}
