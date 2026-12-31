use shared::{power, read_int, Factorials};

const MODULO: i64 = 1_000_000_007;

fn main() {
    let cells = read_int();
    let factorials = Factorials::new(cells, MODULO);
    let mut games = 0;

    for empty in (cells % 2..=cells / 2).step_by(2) {
        let letters = cells - empty;
        let share = cells * power(letters, MODULO - 2, MODULO) % MODULO;
        let places = share * factorials.choose(letters, empty) % MODULO;
        games = (games + 2 * (places * factorials.of(letters) % MODULO)) % MODULO;
    }

    println!("{games}");
}
