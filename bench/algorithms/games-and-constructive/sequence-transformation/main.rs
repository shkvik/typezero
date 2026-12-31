use shared::read_int;

fn main() {
    let mut left = read_int();
    let mut step = 1;
    let mut result: Vec<i64> = Vec::new();

    while left > 3 {
        let odd = (left + 1) / 2;
        result.extend(vec![step; odd as usize]);
        left -= odd;
        step *= 2;
    }
    if left == 3 {
        result.extend([step, step, 3 * step]);
    } else {
        result.extend((1..=left).map(|index| index * step));
    }

    let texts: Vec<String> = result.iter().map(|value| value.to_string()).collect();
    println!("{}", texts.join(" "));
}
