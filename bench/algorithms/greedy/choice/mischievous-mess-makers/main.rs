use shared::read_pair;

fn main() {
    let (cows, minutes) = read_pair();
    let mut left = cows;
    let mut messiness = 0;

    for _ in 0..minutes {
        if left <= 1 {
            break;
        }

        messiness += 2 * left - 3;
        left -= 2;
    }

    println!("{messiness}");
}
