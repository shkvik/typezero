use shared::{read_int, read_pair};

fn main() {
    let (x, y) = read_pair();
    let values = [x, y, y - x, -x, -y, x - y];
    println!("{}", values[(read_int() as usize - 1) % 6].rem_euclid(1_000_000_007));
}
