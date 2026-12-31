use shared::read_pair;

fn main() {
    let (size, most) = read_pair();
    let mut total = 0;
    let mut ways = 1;

    for count in 0..=most {
        total += ways * [1, 0, 1, 2, 9][count as usize];
        ways = ways * (size - count) / (count + 1);
    }

    println!("{total}");
}
