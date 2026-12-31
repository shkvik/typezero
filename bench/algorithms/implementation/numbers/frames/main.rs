use shared::read_ints;

fn main() {
    let numbers = read_ints();
    let (count, width, first, last) = (numbers[0], numbers[1], numbers[2], numbers[3]);
    let rows = (last - 1) / width - (first - 1) / width;
    let left = (first - 1) % width;
    let right = if last == count { width - 1 } else { (last - 1) % width };
    let starts = left == 0;
    let ends = right == width - 1;
    let frames = if rows == 0 || (starts && ends) {
        1
    } else if starts || ends || rows == 1 || left == right + 1 {
        2
    } else {
        3
    };

    println!("{frames}");
}
