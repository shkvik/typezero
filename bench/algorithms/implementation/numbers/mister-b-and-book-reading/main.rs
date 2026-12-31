use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (pages, start, most, faster, again) = (numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]);
    let mut speed = start;
    let mut read = start;
    let mut days = 1;

    while read < pages {
        speed = most.min(speed + faster);
        read += speed - again;
        days += 1;
    }

    println!("{days}");
}
