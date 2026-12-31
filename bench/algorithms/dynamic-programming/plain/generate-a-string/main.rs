use shared::read_triple;

fn main() {
    let (length, letter, copy) = read_triple();
    let mut best = vec![0, letter];

    for size in 2..=length as usize {
        let doubled = best[(size + 1) / 2] + copy + (size as i64 % 2) * letter;
        best.push(doubled.min(best[size - 1] + letter));
    }

    println!("{}", best[length as usize]);
}
