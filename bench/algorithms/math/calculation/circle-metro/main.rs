use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (stations, x, y) = (numbers[0], numbers[2], numbers[4]);
    let (mut daniel, mut vlad) = (numbers[1], numbers[3]);
    let mut is_met = false;

    while daniel != x && vlad != y {
        daniel = if daniel == stations { 1 } else { daniel + 1 };
        vlad = if vlad == 1 { stations } else { vlad - 1 };
        is_met |= daniel == vlad;
    }

    println!("{}", if is_met { "YES" } else { "NO" });
}
