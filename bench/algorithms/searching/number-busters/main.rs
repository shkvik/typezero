use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (a, b, w, x, c) = (numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    let mut low = -1;
    let mut high = 10_000_000_000_000;

    while high - low > 1 {
        let middle = (low + high) / 2;
        let taken = middle * x - b;
        let steps = if taken > 0 { (taken - 1) / w + 1 } else { 0 };

        if c - middle <= a - steps {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
