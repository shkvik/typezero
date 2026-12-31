use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (sections, room) = (numbers[0], numbers[3]);
    let (mut left, mut spare) = (numbers[1], numbers[2]);
    let mut boxes = 0;

    while left > 0 {
        let used = spare.min(sections - 1);
        spare -= used;
        left -= (used + 1) * room;
        boxes += 1;
    }

    println!("{boxes}");
}
