use shared::read_pair;

fn main() {
    let (walruses, mut left) = read_pair();
    let mut place = 1;

    while left >= place {
        left -= place;
        place = place % walruses + 1;
    }

    println!("{left}");
}
