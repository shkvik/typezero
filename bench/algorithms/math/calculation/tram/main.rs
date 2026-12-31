use shared::{read_pair, read_triple};

fn main() {
    let (end, from, to) = read_triple();
    let (tram_pace, own_pace) = read_pair();
    let (mut place, mut step) = read_pair();
    let wanted = if to > from { 1 } else { -1 };
    let mut meters = 0;

    while place != from || step != wanted {
        if place + step < 0 || place + step > end {
            step = -step;

            if place == from && step == wanted {
                break;
            }
        }

        place += step;
        meters += 1;
    }

    let distance = (from - to).abs();
    println!("{}", (distance * own_pace).min((meters + distance) * tram_pace));
}
