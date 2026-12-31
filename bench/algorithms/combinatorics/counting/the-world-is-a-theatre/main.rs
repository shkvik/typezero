use shared::read_triple;

fn choose(all: i64, taken: i64) -> i64 {
    if taken > all {
        return 0;
    }

    (1..=taken).fold(1, |ways, index| ways * (all - taken + index) / index)
}

fn main() {
    let (boys, girls, actors) = read_triple();
    println!("{}", (4..actors).map(|count| choose(boys, count) * choose(girls, actors - count)).sum::<i64>());
}
