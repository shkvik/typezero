function countSections(count, step) {
  const shift = Math.min(step, count - step);
  const sums = new Array(count + 1).fill(0);
  const answers = [];
  let sections = 1;
  let from = 1;

  const add = (place) => {
    for (let at = place; at <= count; at += at & -at) {
      sums[at] += 1;
    }
  };

  const upTo = (place) => {
    let total = 0;

    for (let at = place; at > 0; at -= at & -at) {
      total += sums[at];
    }

    return total;
  };

  for (let index = 0; index < count; index++) {
    let to = from + shift;
    let crossed = 0;

    if (to > count) {
      to -= count;
      crossed = upTo(count) - upTo(from) + upTo(to - 1);
    } else {
      crossed = upTo(to - 1) - upTo(from);
    }

    sections += crossed + 1;
    answers.push(sections);
    add(from);
    add(to);
    from = to;
  }

  return answers;
}
