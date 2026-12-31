import { readPair, readTriple } from "../../../shared/shared.js";

const [days, count] = readPair();
const exams = [];
const left = new Array(count + 1).fill(0);
const plan = new Array(days + 1).fill(0);

for (let number = 1; number <= count; number++) {
  const [start, day, needed] = readTriple();

  exams.push({ start, day, number });
  left[number] = needed;
  plan[day] = count + 1;
}

exams.sort((a, b) => a.day - b.day);

for (let day = 1; day <= days; day++) {
  if (plan[day] !== 0) {
    continue;
  }

  const next = exams.find(
    (exam) => exam.start <= day && day < exam.day && left[exam.number] > 0,
  );

  if (next !== undefined) {
    plan[day] = next.number;
    left[next.number] += -1;
  }
}

if (left.some((needed) => needed > 0)) {
  console.log(-1);
} else {
  console.log(plan.slice(1).join(" "));
}
