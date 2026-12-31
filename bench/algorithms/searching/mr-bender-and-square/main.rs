use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (size, x, y, wanted) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let walls = [x - 1, size - y, size - x, y - 1];
    let lit = |time: i64| {
        let mut count = 2 * time * (time + 1) + 1;

        for (index, gap) in walls.iter().enumerate() {
            let over = (time - gap).max(0);
            let corner = (time - gap - walls[(index + 1) % 4] - 1).max(0);
            count += corner * (corner + 1) / 2 - over * over;
        }

        count
    };

    let mut low = -1;
    let mut high = 100_000;

    while high - low > 1 {
        let middle = (low + high) / 2;

        if lit(middle) >= wanted {
            high = middle;
        } else {
            low = middle;
        }
    }

    println!("{high}");
}
