use shared::read_ints;

fn smallest(a: usize, b: usize, c: usize, d: usize) -> String {
    let number = |start: &str, fours: usize, sevens: usize, end: &str| {
        format!("{start}{}{}{}{end}", "4".repeat(fours), "47".repeat(c), "7".repeat(sevens))
    };

    if c == d + 1 && a >= c && b >= c {
        number("", a - c, b - c, "")
    } else if c == d && a > c && b >= c {
        number("", a - c - 1, b - c, "4")
    } else if c == d && a == c && b > c {
        number("7", 0, b - c - 1, "")
    } else if d == c + 1 && a >= d && b >= d {
        number("7", a - d, b - d, "4")
    } else {
        "-1".to_string()
    }
}

fn main() {
    let numbers: Vec<usize> = read_ints().iter().map(|number| *number as usize).collect();
    println!("{}", smallest(numbers[0], numbers[1], numbers[2], numbers[3]));
}
