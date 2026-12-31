use shared::read_int;

fn main() {
    let size = read_int() as usize;
    let mut gains: Vec<i64> = (1..=size).map(|number| -((size / number) as i64)).collect();

    for divisor in 1..=size {
        for number in (divisor..=size).step_by(divisor) {
            gains[number - 1] += 1;
        }
    }

    gains.sort_by(|a, b| b.cmp(a));
    let mut sum = 0;
    let costs: Vec<String> = gains
        .iter()
        .map(|gain| {
            sum += gain;
            sum.to_string()
        })
        .collect();
    println!("{}", costs.join(" "));
}
