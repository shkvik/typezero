use shared::read_int;

fn main() {
    let count = read_int();
    let people = read_int();
    let benches: Vec<i64> = (0..count).map(|_| read_int()).collect();
    let most = *benches.iter().max().unwrap();
    let sum = benches.iter().sum::<i64>() + people;
    println!("{} {}", most.max((sum + count - 1) / count), most + people);
}
