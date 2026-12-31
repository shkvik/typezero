import { readText } from "../../shared/shared.js";

const kWord = "CODEFORCES";
const banner = readText();

function main() {
  let isPossible = false;

  for (let size = 0; size <= kWord.length; size++) {
    const start = kWord.slice(0, size);
    const end = kWord.slice(size);

    if (
      banner.length >= kWord.length &&
      banner.startsWith(start) &&
      banner.endsWith(end)
    ) {
      isPossible = true;
    }
  }

  console.log(isPossible ? "YES" : "NO");
}

main();
