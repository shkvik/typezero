use shared::read_int;

fn main() {
    let games = read_int();
    let mut watching = 3;
    let mut is_possible = true;

    for _ in 0..games {
        let winner = read_int();
        is_possible &= winner != watching;
        watching = 6 - winner - watching;
    }

    println!("{}", if is_possible { "YES" } else { "NO" });
}
