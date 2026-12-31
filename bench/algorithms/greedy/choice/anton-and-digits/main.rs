use shared::read_ints;

fn main() {
    let digits = read_ints();
    let (twos, threes, fives, sixes) = (digits[0], digits[1], digits[2], digits[3]);
    let big = twos.min(fives).min(sixes);
    let small = threes.min(twos - big);
    println!("{}", big * 256 + small * 32);
}
