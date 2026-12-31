use shared::read_pair;

fn main() {
    let (vertices, edges) = read_pair();
    let mut near = vec![0u32; vertices as usize];

    for _ in 0..edges {
        let (first, second) = read_pair();
        near[first as usize - 1] |= 1 << second;
        near[second as usize - 1] |= 1 << first;
    }

    // Two of seven vertices get the same number, and their common neighbours lose an edge.
    let mut lost = if vertices < 7 { 0 } else { edges };

    for (index, first) in near.iter().enumerate() {
        for second in &near[index + 1..] {
            lost = lost.min((first & second).count_ones() as i64);
        }
    }

    println!("{}", edges - lost);
}
