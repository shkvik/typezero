import { readInt, readText } from "../../shared/shared.js";

const count = readInt();
const text = readText();
const starts = [...new Set(text)].map((letter) => text.indexOf(letter));

if (starts.length < count) {
  console.log("NO");
} else {
  const parts = starts
    .slice(0, count)
    .map((start, index) =>
      text.slice(
        start,
        index + 1 < count ? (starts[index + 1] ?? text.length) : text.length,
      ),
    );

  console.log(["YES", ...parts].join("\n"));
}
