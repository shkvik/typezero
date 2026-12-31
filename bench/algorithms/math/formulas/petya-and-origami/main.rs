use shared::read_pair;

fn main() {
    let (friends, sheets) = read_pair();
    let books: i64 = [2, 5, 8].iter().map(|count| (count * friends + sheets - 1) / sheets).sum();
    println!("{books}");
}
