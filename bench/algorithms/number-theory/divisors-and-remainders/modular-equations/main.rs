use shared::read_pair;

fn main() {
    let (a, b) = read_pair();

    if a == b {
        println!("infinity");

        return;
    }

    let gap = a - b;
    let mut count = 0;
    let mut divisor = 1;

    while divisor * divisor <= gap {
        if gap % divisor == 0 {
            let other = gap / divisor;
            count += (divisor > b) as i64 + (other > b && other != divisor) as i64;
        }

        divisor += 1;
    }

    println!("{count}");
}
