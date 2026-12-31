use shared::read_text;

fn main() {
    println!("{}", read_text().replace("--", "2").replace("-.", "1").replace('.', "0"));
}
