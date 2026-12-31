use shared::read_text;

fn twice(letters: &[usize]) -> usize {
    let mut best = 0;

    for middle in 1..letters.len() {
        let (one, other) = letters.split_at(middle);
        let mut common = vec![vec![0; other.len() + 1]; one.len() + 1];

        for i in 1..=one.len() {
            for j in 1..=other.len() {
                common[i][j] = if one[i - 1] == other[j - 1] {
                    common[i - 1][j - 1] + 1
                } else {
                    common[i - 1][j].max(common[i][j - 1])
                };
            }
        }

        best = best.max(common[one.len()][other.len()]);
    }

    2 * best
}

fn common_of_three(one: &[usize], two: &[usize], three: &[usize]) -> usize {
    let depth = three.len() + 1;
    let row = (two.len() + 1) * depth;
    let mut cells = vec![0; (one.len() + 1) * row];

    for i in 1..=one.len() {
        for j in 1..=two.len() {
            let is_pair = one[i - 1] == two[j - 1];

            for k in 1..=three.len() {
                let cell = i * row + j * depth + k;
                cells[cell] = if is_pair && one[i - 1] == three[k - 1] {
                    cells[cell - row - depth - 1] + 1
                } else {
                    cells[cell - row].max(cells[cell - depth]).max(cells[cell - 1])
                };
            }
        }
    }

    cells[cells.len() - 1]
}

fn thrice(letters: &[usize]) -> usize {
    let size = letters.len();
    let mut best = 0;

    for first in 1..size {
        for second in first + 1..size {
            if first.min(second - first).min(size - second) > best {
                let own = common_of_three(&letters[..first], &letters[first..second], &letters[second..]);
                best = best.max(own);
            }
        }
    }

    3 * best
}

/// How many times a word can be taken from the text; "later" has the next place of each letter.
fn repeats(word: &[usize], later: &[[usize; 26]]) -> usize {
    let mut place = 0;
    let mut count = 0;

    loop {
        for letter in word {
            place = later[place][*letter] + 1;

            if place >= later.len() {
                return count;
            }
        }

        count += 1;
    }
}

fn many(letters: &[usize]) -> usize {
    let size = letters.len();
    let mut later = vec![[size; 26]; size + 1];

    for place in (0..size).rev() {
        later[place] = later[place + 1];
        later[place][letters[place]] = place;
    }

    let mut best = 0;
    let mut word = Vec::new();

    for block in letters.chunks(16) {
        for mask in 1..1 << block.len() {
            word.clear();
            word.extend((0..block.len()).filter(|index| mask >> index & 1 == 1).map(|index| block[index]));
            let count = repeats(&word, &later);

            if count >= 2 {
                best = best.max(count * word.len());
            }
        }
    }

    best
}

fn main() {
    let letters: Vec<usize> = read_text().bytes().map(|letter| (letter - b'a') as usize).collect();
    println!("{}", twice(&letters).max(thrice(&letters)).max(many(&letters)));
}
