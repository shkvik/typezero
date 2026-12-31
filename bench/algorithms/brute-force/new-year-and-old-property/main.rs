use shared::read_pair;

fn main() {
    let (from, to) = read_pair();
    let mut years = 0;

    for length in 2..=61 {
        let whole = (1i64 << length) - 1;

        for bit in 0..length - 1 {
            if (from..=to).contains(&(whole - (1 << bit))) {
                years += 1;
            }
        }
    }

    println!("{years}");
}
