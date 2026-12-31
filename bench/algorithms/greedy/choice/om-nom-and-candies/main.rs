use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (most, red_joy, blue_joy) = (numbers[0], numbers[1], numbers[2]);
    let (red, blue) = (numbers[3], numbers[4]);
    let mut best = 0;

    for count in 0..=100_000 {
        if count * red <= most {
            best = best.max(count * red_joy + (most - count * red) / blue * blue_joy);
        }
        if count * blue <= most {
            best = best.max(count * blue_joy + (most - count * blue) / red * red_joy);
        }
    }

    println!("{best}");
}
