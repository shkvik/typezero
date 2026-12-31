use shared::read_pair;

fn main() {
    let (mut low, mut high) = read_pair();
    let mut minutes = 0;

    while low > 0 && high > 0 && (low > 1 || high > 1) {
        if low > high {
            (low, high) = (high, low);
        }

        low += 1;
        high -= 2;
        minutes += 1;
    }

    println!("{minutes}");
}
