use shared::read_int;

fn main() {
    let numbers: Vec<i64> = (0..6).map(|_| read_int()).collect();
    let (ties, scarves, vests, jackets) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let cost = |suits: i64| {
        let rest = scarves.min(vests).min(jackets - suits);
        suits * numbers[4] + rest * numbers[5]
    };

    println!("{}", (0..=ties.min(jackets)).map(cost).max().unwrap());
}
