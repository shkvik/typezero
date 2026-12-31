use shared::read_triple;

fn main() {
    let (plates, first, second) = read_triple();
    let best = (1..=first.min(second)).rev().find(|pieces| first / pieces + second / pieces >= plates);
    println!("{}", best.unwrap());
}
