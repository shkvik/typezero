use shared::read_triple;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn main() {
    let (start_a, end_a, period_a) = read_triple();
    let (start_b, end_b, period_b) = read_triple();
    let step = common(period_a, period_b);
    let length_a = end_a - start_a + 1;
    let length_b = end_b - start_b + 1;
    let shift = (start_b - start_a).rem_euclid(step);
    let later = length_b.min(length_a - shift);
    let earlier = length_a.min(length_b - step + shift);
    println!("{}", later.max(earlier).max(0));
}
