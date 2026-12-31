use shared::{read_int, read_triple};

fn main() {
    read_int();
    let (a1, a2, a3) = read_triple();
    let (b1, b2, b3) = read_triple();
    let least = (a1 - b1 - b3).max(a2 - b2 - b1).max(a3 - b3 - b2).max(0);
    let most = a1.min(b2) + a2.min(b3) + a3.min(b1);
    println!("{least} {most}");
}
