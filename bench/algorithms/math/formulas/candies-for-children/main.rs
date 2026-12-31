use shared::read_ints;

fn by_count(size: i64, last: i64, candies: i64) -> i64 {
    for sweet in (0..=size).rev() {
        let circle = size + sweet;
        let rest = (candies - 1) % circle + 1;

        for extra in 0..=1 {
            let inside = rest - last + extra;
            let outside = sweet - inside;

            if inside >= extra && inside <= last && outside >= 0 && outside <= size - last {
                return sweet;
            }
        }
    }

    -1
}

fn by_circles(size: i64, last: i64, candies: i64) -> i64 {
    let mut best = -1;

    for circles in 0..=candies / size {
        for extra in 0..=1 {
            let left = candies - circles * size - last + extra;

            if left < extra {
                continue;
            }

            let mut sweet = (left + size - last) / (circles + 1);

            if circles > 0 {
                sweet = sweet.min((left - extra) / circles);
            }

            let inside = left - circles * sweet;

            if inside >= extra && inside <= last && sweet >= inside {
                best = best.max(sweet);
            }
        }
    }

    best
}

fn main() {
    let numbers = read_ints();
    let (size, from, to, candies) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let last = (to - from + size) % size + 1;
    let solve = if size <= 2_000_000 { by_count } else { by_circles };
    println!("{}", solve(size, last, candies));
}
