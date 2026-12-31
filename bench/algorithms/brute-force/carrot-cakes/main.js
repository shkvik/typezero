import { readInts } from "../../shared/shared.js";

const [cakes = 1, time = 1, batch = 1, build = 1] = readInts();
const batches = Math.trunc((cakes + batch - 1) / Math.max(1, batch));

console.log((batches - 1) * time > build ? "YES" : "NO");
