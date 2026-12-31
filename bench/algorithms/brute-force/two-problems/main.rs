use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (points, minutes) = (numbers[0], numbers[1]);
    let mut possible = points == 0;

    for first in 0..minutes {
        let one = numbers[2] - first * numbers[4];
        possible |= one == points;

        for second in 0..minutes {
            let other = numbers[3] - second * numbers[5];
            possible |= other == points || one + other == points;
        }
    }

    println!("{}", if possible { "YES" } else { "NO" });
}
