use shared::read_int;

fn main() {
    println!("{}", if read_int() % 2 == 0 { "white\n1 2" } else { "black" });
}
