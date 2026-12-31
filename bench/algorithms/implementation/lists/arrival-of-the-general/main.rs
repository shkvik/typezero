use shared::{read_int, read_ints};

fn main() {
    read_int();
    let heights = read_ints();
    let highest = heights.iter().max().unwrap();
    let lowest = heights.iter().min().unwrap();
    let first = heights.iter().position(|height| height == highest).unwrap();
    let last = heights.iter().rposition(|height| height == lowest).unwrap();
    println!("{}", first + heights.len() - 1 - last - (first > last) as usize);
}
