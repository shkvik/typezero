use shared::read_ints;

/// The points where the circles of one center meet the others, and the circles that meet none.
fn meet(distance: i64, count: i64, others: i64) -> (i64, i64) {
    let (mut points, mut alone) = (0, 0);

    for radius in 1..=count {
        let nearest = (distance - radius).abs();
        let farthest = distance + radius;
        let (from, to) = (nearest.max(1), farthest.min(others));

        if from > to {
            alone += 1;
            continue;
        }

        points += 2 * (to - from + 1) - (from == nearest) as i64 - (to == farthest) as i64;
    }

    (points, alone)
}

fn main() {
    let numbers = read_ints();
    let (first, second) = (numbers[0], numbers[2]);
    let distance = (numbers[1] - numbers[3]).abs();
    let (points, alone) = meet(distance, first, second);
    let (_, others) = meet(distance, second, first);
    println!("{}", points + alone + others + (alone < first) as i64 + 1);
}
