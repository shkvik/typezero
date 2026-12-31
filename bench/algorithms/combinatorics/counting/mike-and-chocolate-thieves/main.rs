use shared::read_int;

fn ways(most: i64) -> i64 {
    (2..)
        .map(|factor| factor * factor * factor)
        .take_while(|cube| *cube <= most)
        .map(|cube| most / cube)
        .sum()
}

fn main() {
    let wanted = read_int();
    let mut low = 0;
    let mut high = 10_000_000_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if ways(middle) >= wanted {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{}", if ways(high) == wanted { high } else { -1 });
}
