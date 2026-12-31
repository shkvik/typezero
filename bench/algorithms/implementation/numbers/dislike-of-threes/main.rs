use shared::read_int;

fn main() {
    let liked: Vec<i64> = (1..).filter(|number| number % 3 != 0 && number % 10 != 3).take(1000).collect();

    for _ in 0..read_int() {
        println!("{}", liked[read_int() as usize - 1]);
    }
}
