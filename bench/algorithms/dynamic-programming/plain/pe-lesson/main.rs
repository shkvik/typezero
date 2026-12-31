use shared::{read_int, read_ints};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let students = read_int();
    let single = read_ints().iter().filter(|limit| **limit == 1).count() as i64;
    let (mut before, mut ways) = (1, 1);

    for count in 2..=single {
        (before, ways) = (ways, (ways + (count - 1) * before) % MODULO);
    }

    println!("{}", (single + 1..=students).fold(ways, |ways, count| ways * count % MODULO));
}
