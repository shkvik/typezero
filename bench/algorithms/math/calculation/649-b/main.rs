use shared::{read_pair, read_triple};

fn climb(count: i64) -> i64 {
    (5 * count).min(count + 10)
}

fn main() {
    let (porches, floors, flats) = read_triple();
    let (from, to) = read_pair();
    let first = (from - 1) / (floors * flats);
    let second = (to - 1) / (floors * flats);
    let low = (from - 1) / flats % floors;
    let high = (to - 1) / flats % floors;

    if first == second {
        println!("{}", climb((low - high).abs()));
    } else {
        let gap = (first - second).abs();
        println!("{}", climb(low) + 15 * gap.min(porches - gap) + climb(high));
    }
}
