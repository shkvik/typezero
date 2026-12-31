import { readWords } from "../../../shared/shared.js";

const [day = "", , unit = ""] = readWords();
const number = Number(day);

if (unit === "week") {
  console.log(number === 5 || number === 6 ? 53 : 52);
} else {
  console.log(number === 31 ? 7 : number === 30 ? 11 : 12);
}
