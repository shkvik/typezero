use shared::read_pair;

fn main() {
    let (count, start) = read_pair();
    println!("{}", 3 * count + (start - 1).min(count - start));
}
