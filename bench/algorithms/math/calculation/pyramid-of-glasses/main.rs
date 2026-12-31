use shared::read_pair;

fn main() {
    let (height, seconds) = read_pair();
    let whole = 1 << height;
    let mut level = vec![seconds * whole];
    let mut full = 0;

    for _ in 0..height {
        let mut next = vec![0; level.len() + 1];

        for (index, amount) in level.iter().enumerate() {
            if *amount >= whole {
                let rest = (amount - whole) / 2;
                full += 1;
                next[index] += rest;
                next[index + 1] += rest;
            }
        }

        level = next;
    }

    println!("{full}");
}
