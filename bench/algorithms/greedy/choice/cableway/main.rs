use shared::read_ints;

fn main() {
    let last = read_ints()
        .into_iter()
        .zip(0..)
        .filter(|(students, _)| *students > 0)
        .map(|(students, color)| 3 * ((students - 1) / 2) + color);
    println!("{}", last.max().unwrap() + 30);
}
