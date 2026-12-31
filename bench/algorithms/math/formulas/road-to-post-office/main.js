import { minBig, readBigInts } from "../../../shared/shared.js";

const [distance = 0n, reach = 1n, drive = 0n, walk = 0n, repair = 0n] =
  readBigInts();

if (distance <= reach || reach <= 0n) {
  console.log(String(distance * drive));
} else if (repair + reach * drive >= reach * walk) {
  console.log(String(reach * drive + (distance - reach) * walk));
} else {
  const parts = distance / reach;
  const rest = distance % reach;
  const whole = parts * reach * drive + (parts - 1n) * repair;

  console.log(String(whole + minBig(repair + rest * drive, rest * walk)));
}
