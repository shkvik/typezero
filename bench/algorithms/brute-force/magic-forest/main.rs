use shared::read_int;

fn main() {
    let most = read_int();
    let mut triangles = 0;

    for a in 1..=most {
        for b in a..=most {
            let c = a ^ b;

            if c >= b && c <= most && a + b > c {
                triangles += 1;
            }
        }
    }

    println!("{triangles}");
}
