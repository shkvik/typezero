use shared::read_triple;

fn gcd(one: i64, other: i64) -> i64 {
    if other == 0 {
        one
    } else {
        gcd(other, one % other)
    }
}

/// The sum of the reached places for all the limits up to the last, when all the multiples of the step are reached.
fn sum_to(last: i64, step: i64) -> i64 {
    let blocks = (last + 1) / step;
    let rest = (last + 1) % step;
    step * blocks * (blocks + 1) / 2 + rest * (blocks + 1)
}

fn main() {
    let (most, a, b) = read_triple();
    let step = gcd(a, b);
    let width = most.min(a + b);
    let mut seen = vec![false; width as usize + 1];
    let (mut count, mut total) = (1, 1);
    seen[0] = true;

    for limit in 1..=width {
        if limit >= a && seen[(limit - a) as usize] && !seen[limit as usize] {
            let mut stack = vec![limit];
            seen[limit as usize] = true;

            while let Some(place) = stack.pop() {
                count += 1;

                for next in [place - b, place + a] {
                    if (0..=limit).contains(&next) && !seen[next as usize] {
                        seen[next as usize] = true;
                        stack.push(next);
                    }
                }
            }
        }

        total += count;
    }

    println!("{}", total + sum_to(most, step) - sum_to(width, step));
}
