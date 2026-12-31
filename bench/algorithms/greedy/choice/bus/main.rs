use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (end, tank, station, journeys) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut left = tank - station;
    let mut count = 0;
    let mut is_possible = left >= 0;

    for journey in 1..=journeys {
        let ahead = if journey % 2 == 1 { end - station } else { station };
        let needed = if journey == journeys { ahead } else { 2 * ahead };

        if left < needed {
            left = tank;
            count += 1;
        }

        is_possible &= left >= needed;
        left -= needed;
    }

    println!("{}", if is_possible { count } else { -1 });
}
