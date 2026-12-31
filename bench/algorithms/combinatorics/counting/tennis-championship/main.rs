use shared::read_int;

fn main() {
    let players = read_int();
    let (mut now, mut next) = (1, 2);
    let mut games = 0;

    while next <= players {
        (now, next) = (next, now + next);
        games += 1;
    }

    println!("{games}");
}
