import { readText } from "../../shared/shared.js";

function main() {
  let isProper = true;

  for (let row = 0; row < 8; row++) {
    const line = readText();

    isProper &&= line === "WBWBWBWB" || line === "BWBWBWBW";
  }

  console.log(isProper ? "YES" : "NO");
}

main();
