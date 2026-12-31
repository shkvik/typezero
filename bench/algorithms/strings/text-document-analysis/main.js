import { readInt, readText } from "../../shared/shared.js";

readInt();

function main() {
  let longest = 0;
  let inside = 0;

  for (const [index, part] of readText()
    .replaceAll(")", "(")
    .split("(")
    .entries()) {
    const words = part.split("_").filter((word) => word !== "");

    if (index % 2 === 1) {
      inside += words.length;
    } else {
      longest = Math.max(longest, ...words.map((word) => word.length));
    }
  }

  console.log(`${longest} ${inside}`);
}

main();
