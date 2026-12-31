use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let mut most = vec![0];

    for place in 1..=numbers[0] {
        let before =
            numbers[1..].iter().filter(|piece| **piece <= place).map(|piece| most[(place - piece) as usize]);
        most.push(before.max().unwrap_or(i64::MIN / 2) + 1);
    }

    println!("{}", most[numbers[0] as usize]);
}
