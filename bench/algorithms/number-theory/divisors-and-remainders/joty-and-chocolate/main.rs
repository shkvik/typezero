use shared::read_ints;

fn divisor(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        divisor(b, a % b)
    }
}

fn main() {
    let numbers = read_ints();
    let (count, red, blue) = (numbers[0], numbers[1], numbers[2]);
    let (red_price, blue_price) = (numbers[3], numbers[4]);
    let both = red / divisor(red, blue) * blue;
    let lost = count / both * red_price.min(blue_price);
    println!("{}", count / red * red_price + count / blue * blue_price - lost);
}
