use shared::read_pair;

fn main() {
    let (twos, threes) = read_pair();
    let fits = |height: &i64| {
        height / 2 >= twos && height / 3 >= threes && height / 2 + height / 3 - height / 6 >= twos + threes
    };

    println!("{}", (0..).find(fits).unwrap());
}
