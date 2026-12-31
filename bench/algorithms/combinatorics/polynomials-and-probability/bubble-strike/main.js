import { readWords } from "../../../shared/shared.js";

const [first = "", second = ""] = readWords();
const maps = Number(first);
const [whole = "0", part = ""] = second.split(".");
const wanted = Number(whole) * 10000 + Number(part.padEnd(4, "0").slice(0, 4));
const pairs = (count) => Math.trunc((count * (count - 1)) / 2);
const triples = (count) => Math.trunc((count * (count - 1) * (count - 2)) / 6);

function main() {
  let studied = 0;

  while (true) {
    const other = maps - studied;
    const good =
      2 * triples(studied) +
      2 * pairs(studied) * other +
      studied * pairs(other);

    if (good * 10000 >= 2 * triples(maps) * wanted) {
      break;
    }

    studied++;
  }

  console.log(studied);
}

main();
