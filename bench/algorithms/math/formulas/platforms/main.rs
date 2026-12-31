use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (platforms, jump, step, length) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let mut place = 0;

    for index in 0..platforms {
        let start = index * step;

        if place < start {
            break;
        }

        place = place.max(((start + length) / jump + 1) * jump);
    }

    println!("{place}");
}
