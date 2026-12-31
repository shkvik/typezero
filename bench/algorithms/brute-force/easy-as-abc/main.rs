use shared::read_text;

fn is_near(one: usize, other: usize) -> bool {
    one != other && (one / 3).abs_diff(other / 3) <= 1 && (one % 3).abs_diff(other % 3) <= 1
}

fn main() {
    let grid: Vec<char> = (read_text() + &read_text() + &read_text()).chars().collect();
    let mut words = Vec::new();

    for i in 0..9 {
        for j in 0..9 {
            for k in 0..9 {
                if is_near(i, j) && is_near(j, k) && i != k {
                    words.push(format!("{}{}{}", grid[i], grid[j], grid[k]));
                }
            }
        }
    }

    println!("{}", words.iter().min().unwrap());
}
