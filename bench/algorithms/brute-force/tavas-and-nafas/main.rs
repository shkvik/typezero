use shared::read_int;

const SMALL: [&str; 20] = [
    "zero",
    "one",
    "two",
    "three",
    "four",
    "five",
    "six",
    "seven",
    "eight",
    "nine",
    "ten",
    "eleven",
    "twelve",
    "thirteen",
    "fourteen",
    "fifteen",
    "sixteen",
    "seventeen",
    "eighteen",
    "nineteen",
];
const TENS: [&str; 8] = ["twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"];

fn main() {
    let score = read_int() as usize;

    if score < 20 {
        println!("{}", SMALL[score]);
    } else if score % 10 == 0 {
        println!("{}", TENS[score / 10 - 2]);
    } else {
        println!("{}-{}", TENS[score / 10 - 2], SMALL[score % 10]);
    }
}
