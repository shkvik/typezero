use shared::read_pair;

fn main() {
    let (lines, factor) = read_pair();
    let written = |start: i64| {
        let mut sum = 0;
        let mut own = start;

        while own > 0 {
            sum += own;
            own /= factor;
        }

        sum
    };

    let mut low = 0;
    let mut high = lines;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if written(middle) >= lines {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
