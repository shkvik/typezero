use shared::read_int;

fn main() {
    println!("{}", format!("{:o}", read_int()).matches('1').count());
}
