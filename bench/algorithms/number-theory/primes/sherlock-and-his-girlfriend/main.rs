use shared::read_int;

fn main() {
    let count = read_int() as usize;
    let mut colors = vec!["1"; count + 2];

    for price in 2..=count + 1 {
        if colors[price] == "1" {
            for other in (price * price..=count + 1).step_by(price) {
                colors[other] = "2";
            }
        }
    }

    println!("{}\n{}", if count <= 2 { 1 } else { 2 }, colors[2..].join(" "));
}
