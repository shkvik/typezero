use shared::read_int;

fn main() {
    let ones = read_int();
    let side = (1..).step_by(2).find(|side| (side * side + 1) / 2 >= ones).unwrap();
    println!("{}", if ones == 3 { 5 } else { side });
}
