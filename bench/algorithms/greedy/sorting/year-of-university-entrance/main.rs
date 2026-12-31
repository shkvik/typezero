use shared::{read_int, read_ints};

fn main() {
    let count = read_int() as usize;
    let mut years = read_ints();
    years.sort();
    println!("{}", years[count / 2]);
}
