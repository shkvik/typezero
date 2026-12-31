use shared::read_pair;

fn main() {
    let (sticks, taken) = read_pair();
    println!("{}", if sticks / taken % 2 == 1 { "YES" } else { "NO" });
}
