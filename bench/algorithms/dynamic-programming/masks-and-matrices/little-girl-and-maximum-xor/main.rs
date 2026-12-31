use shared::read_pair;

fn main() {
    let (low, high) = read_pair();
    let different = low ^ high;
    println!("{}", if different == 0 { 0 } else { (2i64 << different.ilog2()) - 1 });
}
