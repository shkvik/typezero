import { readInts, readPair } from "../../../shared/shared.js";

const [songs, duration] = readPair();
const singing = readInts().reduce((sum, time) => sum + time, 0);
const busy = singing + 10 * (songs - 1);

console.log(busy > duration ? -1 : Math.trunc((duration - singing) / 5));
