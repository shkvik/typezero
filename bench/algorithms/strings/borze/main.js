import { readText } from "../../shared/shared.js";

console.log(
  readText().replaceAll("--", "2").replaceAll("-.", "1").replaceAll(".", "0"),
);
