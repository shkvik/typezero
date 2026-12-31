use shared::read_int;

/// The cost of the numbers in order, the last of them turned around.
fn cost_of(size: i64, start: i64) -> i64 {
    let products = (1..=size).map(|place| place * if place < start { place } else { size + start - place });
    let list: Vec<i64> = products.collect();
    list.iter().sum::<i64>() - list.iter().max().unwrap()
}

fn main() {
    for _ in 0..read_int() {
        let size = read_int();
        println!("{}", (1..=size).map(|start| cost_of(size, start)).max().unwrap());
    }
}
