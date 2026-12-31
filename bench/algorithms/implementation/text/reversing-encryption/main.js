import { readInt, readText } from "../../../shared/shared.js";

const length = readInt();

function decrypted(text) {
  let result = text;

  for (let size = 1; size <= length; size++) {
    if (length % size === 0) {
      const start = [...result.slice(0, size)].reverse().join("");

      result = start + result.slice(size);
    }
  }

  return result;
}

console.log(decrypted(readText()));
