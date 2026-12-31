import { readText } from "../../shared/shared.js";

const pages = new Set(
  readText()
    .split(",")
    .map((page) => Number(page)),
);
const parts = [];

for (let page = 1; page <= 1000; page++) {
  if (!pages.has(page)) {
    continue;
  }

  const start = page;

  while (pages.has(page + 1)) {
    page++;
  }

  parts.push(start === page ? String(page) : `${start}-${page}`);
}

console.log(parts.join(","));
