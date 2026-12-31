use shared::read_int;

fn is_enough(candies: i64, portion: i64) -> bool {
    let mut left = candies;
    let mut eaten = 0;

    while left > 0 {
        let own = portion.min(left);
        eaten += own;
        left -= own;
        left -= left / 10;
    }

    eaten >= candies - eaten
}

fn main() {
    let candies = read_int();
    let mut low = 0;
    let mut high = candies;

    while high - low > 1 {
        let middle = low + (high - low) / 2;

        if is_enough(candies, middle) {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
