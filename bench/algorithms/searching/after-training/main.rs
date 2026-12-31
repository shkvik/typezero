use shared::read_pair;

fn main() {
    let (balls, baskets) = read_pair();
    let mut order: Vec<i64> = (1..=baskets).collect();
    order.sort_by_key(|basket| (baskets + 1 - 2 * basket).abs());

    for basket in order.iter().cycle().take(balls as usize) {
        println!("{basket}");
    }
}
