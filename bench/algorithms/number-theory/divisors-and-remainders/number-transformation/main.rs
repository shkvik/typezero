use shared::read_triple;

fn common(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        common(b, a % b)
    }
}

fn seconds(start: i64, goal: i64, most: i64) -> i64 {
    let mut steps = vec![0];

    for value in goal + 1..=start {
        let least = (2..=most).map(|divisor| value - value % divisor).filter(|next| *next >= goal).min();
        let next = least.unwrap_or(value).min(value - 1);
        steps.push(steps[(next - goal) as usize] + 1);
    }

    steps[(start - goal) as usize]
}

fn main() {
    let (from, to, most) = read_triple();
    let block = (2..=most).fold(1, |block, divisor| block / common(block, divisor) * divisor);
    let blocks = from / block - to / block;

    if blocks == 0 {
        println!("{}", seconds(from % block, to % block, most));

        return;
    }

    let middle = if blocks > 1 { (blocks - 1) * seconds(block, 0, most) } else { 0 };
    println!("{}", seconds(from % block, 0, most) + middle + seconds(block, to % block, most));
}
