use shared::read_pair;

fn main() {
    let (start, end) = read_pair();
    let (time, change) = read_pair();
    let speed = |second: i64| (start + second * change).min(end + (time - 1 - second) * change);
    println!("{}", (0..time).map(speed).sum::<i64>());
}
