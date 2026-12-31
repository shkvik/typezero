use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (have, one, two, three) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut best = i64::MAX;

    for a in 0..4 {
        for b in 0..4 {
            for c in 0..4 {
                if (have + a + 2 * b + 3 * c) % 4 == 0 {
                    best = best.min(a * one + b * two + c * three);
                }
            }
        }
    }

    println!("{best}");
}
