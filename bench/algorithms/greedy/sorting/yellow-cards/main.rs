use shared::read_int;

fn main() {
    let first = read_int();
    let second = read_int();
    let most1 = read_int();
    let most2 = read_int();
    let cards = read_int();
    let free = first * (most1 - 1) + second * (most2 - 1);
    let mut teams = [(most1, first), (most2, second)];
    teams.sort();
    let mut left = cards;
    let mut thrown = 0;

    for (most, players) in teams {
        let count = players.min(left / most);
        thrown += count;
        left -= count * most;
    }

    println!("{} {}", (cards - free).max(0), thrown);
}
