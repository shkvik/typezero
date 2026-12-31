import { readWords } from "../../../shared/shared.js";

const [first = "", second = ""] = readWords();
const logins = [];

for (let size = 1; size <= first.length; size++) {
  logins.push(`${first.slice(0, size)}${second.slice(0, 1)}`);
}

console.log(logins.sort()[0] ?? "");
