use shared::read_triple;

fn main() {
    let (first, second, third) = read_triple();
    let is_side = |a: &i64| first % a == 0 && second % a == 0 && first / a * (second / a) == third;
    let a = (1..=first).find(is_side).unwrap();
    println!("{}", 4 * (a + first / a + second / a));
}
