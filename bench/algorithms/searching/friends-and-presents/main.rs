use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (first, second, x, y) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let is_enough = |limit: i64| {
        limit - limit / x >= first && limit - limit / y >= second && limit - limit / (x * y) >= first + second
    };

    let mut low = 0;
    let mut high = 4_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if is_enough(middle) {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
