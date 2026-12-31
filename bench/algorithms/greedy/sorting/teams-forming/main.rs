use shared::{read_int, read_ints};

fn main() {
    read_int();
    let mut skills = read_ints();
    skills.sort();
    println!("{}", skills.chunks(2).map(|pair| pair[1] - pair[0]).sum::<i64>());
}
